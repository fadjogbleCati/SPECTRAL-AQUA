using System.Collections.Concurrent;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.SignalR;

namespace WaterGateway;

/// <summary>SignalR hub the React HMI subscribes to ("status", "connection", "event", "ack").</summary>
public class PlcHub : Hub;

public record PlcEvent(DateTimeOffset Time, string Severity, string Message);

public record CommandResult(bool Ok, string Message, string? Reason = null, string? RequestId = null);

public enum CommandSource { Hmi, Spectral }

/// <summary>
/// Gateway between the MATLAB water soft-PLC and the HMI / SPECTRAL.
/// Listens on TCP (default 5021); the PLC connects and streams one JSON status line per
/// scan, plus one "ack" line per command. Commands are written back as JSON lines.
/// Same protocol and behaviour as the irrigation gateway (newest connection wins,
/// 2 s watchdog), plus: each command waits for the PLC's ack, and the source of a
/// command is set here, never taken from the caller.
/// </summary>
public sealed class PlcGateway(IHubContext<PlcHub> hub, IConfiguration config, ILogger<PlcGateway> log, DafRecorder daf)
    : BackgroundService
{
    private static readonly HashSet<string> HmiCommands =
    [
        // treatment works
        "setTreatmentMode", "setIntake", "setIntakeEnabled", "setIntakeDuty", "setClearWellBand", "setCoagDose",
        "startBackwash", "setFilterEnabled",
        // pump station
        "setMode", "setPump", "setPumpEnabled", "setDuty", "setTankBand", "setAssistBand",
        // dosing
        "setDosingMode", "setChlorineSetpoint", "setManualDose",
        // network (local only)
        "setValve", "setAuthority", "setClosedLoopAllowed", "setBurstAutoIsolate", "setLowPressure", "setMnfLimit",
        "resetAlarms",
        // network topology (engineering, from the network configuration page; the PLC
        // accepts it only while the pump station is OFF)
        "loadNetwork",
        // simulation
        "setEStop", "setPowerFail", "injectPumpFault", "closeDischarge", "injectLeak", "injectContamination",
        "injectValveStuck", "injectPressureSensorFault", "injectAnalyzerFault", "setTimeScale", "setTimeOfDay",
        "injectIntakeFault", "injectCoagPumpFault", "injectBlowerFault", "injectBwPumpFault", "injectRawAnalyzerFault"
    ];

    private static readonly HashSet<string> SpectralCommands = ["remoteValve", "confirmRemote", "rollbackRemote"];

    private readonly SemaphoreSlim _writeLock = new(1, 1);
    private readonly Lock _stateLock = new();
    private readonly LinkedList<PlcEvent> _events = new();
    private readonly ConcurrentQueue<TaskCompletionSource<JsonObject>> _pendingAcks = new();
    private StreamWriter? _writer;
    private JsonObject? _status;
    private DateTimeOffset _lastUpdate = DateTimeOffset.MinValue;
    private bool _online;
    private string? _remote;

    public object Snapshot()
    {
        lock (_stateLock)
            return new { online = _online, plc = _remote, lastUpdate = _lastUpdate, status = _status?.DeepClone() };
    }

    /// <summary>Copy of the latest PLC status, or null while offline.</summary>
    public JsonObject? CurrentStatus()
    {
        lock (_stateLock) return _online ? _status?.DeepClone() as JsonObject : null;
    }

    public object Signals()
    {
        lock (_stateLock)
            return new { online = _online, time = _lastUpdate, signals = _status?["signals"]?.DeepClone() };
    }

    public PlcEvent[] Events()
    {
        lock (_stateLock) return [.. _events];
    }

    public async Task<CommandResult> SendCommandAsync(JsonObject cmd, CommandSource source, CancellationToken ct)
    {
        var name = cmd["cmd"]?.GetValueKind() == JsonValueKind.String ? cmd["cmd"]!.GetValue<string>() : null;
        var allowed = source == CommandSource.Spectral ? SpectralCommands : HmiCommands;
        if (name is null || !allowed.Contains(name))
            return new(false, $"Command '{name}' not allowed from {(source == CommandSource.Spectral ? "SPECTRAL" : "the HMI")}");
        cmd["source"] = source == CommandSource.Spectral ? "SPECTRAL" : "HMI";   // never trust the caller
        var rid = cmd["requestId"]?.ToString();

        var writer = _writer;
        if (writer is null || !_online) return new(false, "PLC offline", RequestId: rid);

        var tcs = new TaskCompletionSource<JsonObject>(TaskCreationOptions.RunContinuationsAsynchronously);
        await _writeLock.WaitAsync(ct);
        try
        {
            _pendingAcks.Enqueue(tcs);            // same order as the PLC answers
            await writer.WriteLineAsync(cmd.ToJsonString());
            await writer.FlushAsync(ct);
        }
        catch (IOException ex)
        {
            return new(false, $"PLC link error: {ex.Message}", RequestId: rid);
        }
        finally { _writeLock.Release(); }

        var timeout = TimeSpan.FromMilliseconds(config.GetValue("Plc:AckTimeoutMs", 2000));
        JsonObject ack;
        try { ack = await tcs.Task.WaitAsync(timeout, ct); }
        catch (TimeoutException) { return new(false, "No acknowledgement from the PLC", RequestId: rid); }

        var ok = ack["ok"]?.GetValueKind() == JsonValueKind.True;
        var reason = ack["reason"]?.ToString();
        var who = source == CommandSource.Spectral ? "SPECTRAL" : "Operator";
        var text = ok ? $"{who} command: {Describe(cmd)}" : $"{who} command REFUSED by PLC ({reason}): {Describe(cmd)}";
        daf.OnEvent(ok ? "info" : "warning", text, source == CommandSource.Spectral ? "SPECTRAL" : "HMI", "command",
            name, ok, string.IsNullOrEmpty(reason) ? null : reason, cmd);
        if (ok) await AddEventAsync(source == CommandSource.Spectral ? "warning" : "info", text, record: false);
        else await AddEventAsync("warning", text, record: false);
        return new(ok, ok ? "accepted" : "refused", string.IsNullOrEmpty(reason) ? null : reason, rid);
    }

    public async Task<bool> SendHeartbeatAsync(CancellationToken ct)
    {
        var writer = _writer;
        if (writer is null || !_online) return false;
        await _writeLock.WaitAsync(ct);
        try
        {
            await writer.WriteLineAsync("""{"cmd":"heartbeat","source":"SPECTRAL"}""");
            await writer.FlushAsync(ct);
            return true;
        }
        catch (IOException) { return false; }
        finally { _writeLock.Release(); }
    }

    private static string Describe(JsonObject c)
    {
        var copy = (JsonObject)c.DeepClone();
        copy.Remove("source");
        if (copy["topology"] is JsonObject t)       // keep the event log readable
            copy["topology"] = $"{t["name"]} v{t["version"]}: {(t["dmas"] as JsonArray)?.Count} DMAs, " +
                $"{(t["valves"] as JsonArray)?.Count} valves, {(t["segments"] as JsonArray)?.Count ?? 0} segments";
        return copy.ToJsonString();
    }

    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        var port = config.GetValue("Plc:Port", 5021);
        var listener = new TcpListener(IPAddress.Loopback, port);
        listener.Start();
        log.LogInformation("Waiting for the MATLAB water soft-PLC on tcp://127.0.0.1:{Port}", port);
        _ = WatchdogAsync(ct);

        while (!ct.IsCancellationRequested)
        {
            TcpClient client;
            try { client = await listener.AcceptTcpClientAsync(ct); }
            catch (OperationCanceledException) { break; }
            _ = HandlePlcAsync(client, ct);   // newest connection wins
        }
        listener.Stop();
    }

    private async Task HandlePlcAsync(TcpClient client, CancellationToken ct)
    {
        var remote = client.Client.RemoteEndPoint?.ToString();
        log.LogInformation("PLC connected from {Remote}", remote);
        using (client)
        {
            var stream = client.GetStream();
            var writer = new StreamWriter(stream, new UTF8Encoding(false)) { NewLine = "\n" };
            FailPendingAcks();
            _writer = writer;
            _remote = remote;
            using var reader = new StreamReader(stream, Encoding.UTF8);
            try
            {
                while (!ct.IsCancellationRequested && await reader.ReadLineAsync(ct) is { } line)
                {
                    if (JsonNode.Parse(line) is not JsonObject msg) continue;
                    switch (msg["type"]?.GetValue<string>())
                    {
                        case "status": await OnStatusAsync(msg); break;
                        case "ack": await OnAckAsync(msg); break;
                    }
                }
            }
            catch (Exception ex) when (ex is IOException or JsonException or OperationCanceledException)
            {
                log.LogWarning("PLC link error: {Message}", ex.Message);
            }
            if (_writer == writer) { _writer = null; FailPendingAcks(); }
        }
        log.LogInformation("PLC {Remote} disconnected", remote);
    }

    private async Task OnAckAsync(JsonObject ack)
    {
        if (_pendingAcks.TryDequeue(out var tcs)) tcs.TrySetResult(ack);
        await hub.Clients.All.SendAsync("ack", ack);
    }

    private void FailPendingAcks()
    {
        while (_pendingAcks.TryDequeue(out var tcs))
            tcs.TrySetResult(new JsonObject { ["ok"] = false, ["reason"] = "PLC link lost" });
    }

    private async Task OnStatusAsync(JsonObject status)
    {
        JsonObject? previous;
        lock (_stateLock)
        {
            previous = _status;
            _status = status;
            _lastUpdate = DateTimeOffset.UtcNow;
        }
        if (!_online) await SetOnlineAsync(true);
        daf.OnStatus(status);
        await DetectEventsAsync(previous, status);
        await hub.Clients.All.SendAsync("status", status);
    }

    /// <summary>Marks the PLC offline when status lines stop arriving.</summary>
    private async Task WatchdogAsync(CancellationToken ct)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMilliseconds(500));
        while (await timer.WaitForNextTickAsync(ct))
            if (_online && DateTimeOffset.UtcNow - _lastUpdate > TimeSpan.FromSeconds(2))
                await SetOnlineAsync(false);
    }

    private async Task SetOnlineAsync(bool online)
    {
        _online = online;
        if (online) daf.NewRun();
        await hub.Clients.All.SendAsync("connection", new { online });
        await AddEventAsync(online ? "info" : "alarm", online ? "PLC communication established" : "PLC communication lost");
    }

    // ---- event detection ---------------------------------------------------------
    private static readonly string[] Dma = ["DMA1", "DMA2", "DMA3"];

    private static (string sev, string text) AlarmText(string a)
    {
        string D(string s) => int.TryParse(s, out var i) && i is >= 1 and <= 3 ? Dma[i - 1] : s;
        return a switch
        {
            _ when a.StartsWith("intakeFault") => ("alarm", $"Intake pump IP-{a[^1]} FAULT - no running feedback, standby takes over"),
            "rawTurbidityHigh" => ("alarm", "RAW WATER turbidity HIGH - intake stopped, clear well rides through"),
            "analyzerRaw" => ("alarm", "Raw-water turbidity analyzer FAULT - coagulant dose held"),
            "coagulantPumpFault" => ("alarm", "Coagulant dosing pump DP-2 FAULT - no running feedback"),
            "settledTurbidityHigh" => ("warning", "Settled water turbidity HIGH - check coagulation"),
            _ when a.StartsWith("sludgeHigh") => ("alarm", $"Clarifier {a[^1]} sludge blanket HIGH-HIGH - carry-over risk"),
            _ when a.StartsWith("filterHeadLoss") => ("warning", $"Filter F{a[^1]} head loss HIGH"),
            "backwashFault" => ("alarm", "BACKWASH ABORTED - blower / wash pump feedback missing, filter held out of service"),
            "noFilterInService" => ("alarm", "NO FILTER IN SERVICE - intake blocked"),
            _ when a.StartsWith("pumpFault") => ("alarm", $"Pump PU-{a[^1]} FAULT - no running feedback, standby pump takes over"),
            "reservoirLow" => ("alarm", "Reservoir R1 LOW - pumps blocked (dry-run protection)"),
            "tankHighHigh" => ("alarm", "Tank T1 HIGH-HIGH - pumps stopped (overflow protection)"),
            "deadHead" => ("alarm", "Pump station DEAD-HEAD - discharge closed, pumps tripped"),
            "powerFail" => ("alarm", "Pump station MAINS FAILURE"),
            "qualityHold" => ("alarm", "QUALITY HOLD - plant turbidity high, tank filling stopped"),
            "eStop" => ("alarm", "EMERGENCY STOP active"),
            _ when a.StartsWith("lowPressure") => ("alarm", $"{D(a[^1..])} LOW PRESSURE at the critical node"),
            _ when a.StartsWith("burst") => ("alarm", $"{D(a[^1..])} BURST suspected - inlet flow far above baseline"),
            _ when a.StartsWith("nightFlow") => ("warning", $"{D(a[^1..])} minimum night flow above limit - leak suspected"),
            _ when a.StartsWith("pressureSensor") => ("alarm", $"{D(a[^1..])} pressure transmitter FAULT"),
            _ when a.StartsWith("valveFault:") => ("alarm", $"Valve {a["valveFault:".Length..]} FAULT - limit not reached"),
            "spectralLinkLost" => ("alarm", "SPECTRAL link LOST - remote valve writes refused"),
            _ when a.StartsWith("analyzer") => ("alarm", $"Chlorine analyzer FAULT ({a["analyzer".Length..]})"),
            "overdose" => ("alarm", "Chlorine OVERDOSE - dosing stopped"),
            "plantTurbidity" => ("alarm", "Plant turbidity HIGH"),
            _ when a.StartsWith("chlorineLow") => ("warning", $"{D(a[^1..])} chlorine residual LOW"),
            _ when a.StartsWith("chlorineHigh") => ("warning", $"{D(a[^1..])} chlorine residual HIGH"),
            _ when a.StartsWith("turbidity") => ("warning", $"{D(a[^1..])} turbidity HIGH"),
            _ when a.StartsWith("ph") => ("warning", $"{D(a[^1..])} pH out of range"),
            _ => ("warning", a)
        };
    }

    private async Task DetectEventsAsync(JsonObject? prev, JsonObject cur)
    {
        if (prev is null) return;
        static HashSet<string> Names(JsonNode? n) =>
            n is JsonArray arr ? [.. arr.Select(x => x?.ToString() ?? "")] : [];
        var was = Names(prev["alarms"]); var now = Names(cur["alarms"]);
        foreach (var a in now.Except(was)) { var (s, t) = AlarmText(a); await AddEventAsync(s, t); }
        foreach (var a in was.Except(now)) await AddEventAsync("info", $"Cleared: {AlarmText(a).text}");

        if (prev["pumpStation"]?["mode"]?.ToString() != cur["pumpStation"]?["mode"]?.ToString())
            await AddEventAsync("info", $"Pump station mode: {cur["pumpStation"]?["mode"]}");
        if (prev["quality"]?["mode"]?.ToString() != cur["quality"]?["mode"]?.ToString())
            await AddEventAsync("info", $"Dosing mode: {cur["quality"]?["mode"]}");
        if (prev["treatment"]?["mode"]?.ToString() != cur["treatment"]?["mode"]?.ToString())
            await AddEventAsync("info", $"Treatment works mode: {cur["treatment"]?["mode"]}");
        string[] stepName = ["in service", "DRAIN", "AIR SCOUR", "WATER WASH", "RINSE TO WASTE", "disabled", "ABORTED"];
        var ps = prev["treatment"]?["filters"]?["step"]?.AsArray(); var cs = cur["treatment"]?["filters"]?["step"]?.AsArray();
        if (ps is not null && cs is not null)
            for (var i = 0; i < Math.Min(ps.Count, cs.Count); i++)
            {
                int a = ps[i]?.GetValue<int>() ?? 0, b = cs[i]?.GetValue<int>() ?? 0;
                if (a == b) continue;
                var txt = b == 1 ? $"Filter F{i + 1} BACKWASH started (drain)"
                    : b == 0 && a == 4 ? $"Filter F{i + 1} backwash complete - back in service"
                    : $"Filter F{i + 1}: {stepName[Math.Clamp(b, 0, 6)]}";
                await AddEventAsync(b == 6 ? "alarm" : "info", txt);
            }
        var pi = prev["treatment"]?["intakeRunning"]?.AsArray(); var ci = cur["treatment"]?["intakeRunning"]?.AsArray();

        static bool B(JsonNode? n) => n?.GetValueKind() == JsonValueKind.True;
        if (pi is not null && ci is not null)
            for (var i = 0; i < Math.Min(pi.Count, ci.Count); i++)
                if (B(pi[i]) != B(ci[i])) await AddEventAsync("info", $"Intake pump IP-{i + 1} {(B(ci[i]) ? "STARTED" : "STOPPED")}");
        var pr = prev["pumpStation"]?["pumpRunning"]?.AsArray(); var cr = cur["pumpStation"]?["pumpRunning"]?.AsArray();
        if (pr is not null && cr is not null)
            for (var i = 0; i < Math.Min(pr.Count, cr.Count); i++)
                if (B(pr[i]) != B(cr[i])) await AddEventAsync("info", $"Pump PU-{i + 1} {(B(cr[i]) ? "STARTED" : "STOPPED")}");

        if (B(prev["network"]?["linkAlive"]) != B(cur["network"]?["linkAlive"]))
            await AddEventAsync("info", B(cur["network"]?["linkAlive"]) ? "SPECTRAL heartbeat received" : "SPECTRAL heartbeat stopped");

        var pv = prev["network"]?["valves"]?.AsArray(); var cv = cur["network"]?["valves"]?.AsArray();
        if (pv is null || cv is null) return;
        for (var i = 0; i < Math.Min(pv.Count, cv.Count); i++)
        {
            var id = cv[i]?["id"]?.ToString();
            var src = cv[i]?["source"]?.ToString();
            if (B(pv[i]?["closed"]) != B(cv[i]?["closed"]) && B(cv[i]?["closed"]))
                await AddEventAsync("info", $"Valve {id} CLOSED (read-back, by {src})");
            if (B(pv[i]?["open"]) != B(cv[i]?["open"]) && B(cv[i]?["open"]))
                await AddEventAsync("info", $"Valve {id} OPEN (read-back, by {src})");
            if (pv[i]?["source"]?.ToString() != src && src == "REVERTED")
                await AddEventAsync("warning", $"Valve {id}: Mode 5 action not confirmed in time - REVERTED by the PLC");
            if (pv[i]?["authority"]?.ToString() != cv[i]?["authority"]?.ToString())
                await AddEventAsync("info", $"Valve {id} authority: {cv[i]?["authority"]}");
            if (B(pv[i]?["closedLoopAllowed"]) != B(cv[i]?["closedLoopAllowed"]))
                await AddEventAsync("info", $"Valve {id} {(B(cv[i]?["closedLoopAllowed"]) ? "added to" : "removed from")} the Mode 5 envelope");
        }
    }

    private async Task AddEventAsync(string severity, string message, bool record = true)
    {
        var ev = new PlcEvent(DateTimeOffset.UtcNow, severity, message);
        if (record) daf.OnEvent(severity, message);
        lock (_stateLock)
        {
            _events.AddFirst(ev);
            while (_events.Count > 200) _events.RemoveLast();
        }
        await hub.Clients.All.SendAsync("event", ev);
    }
}
