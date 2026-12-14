using System.Text.Json;
using System.Text.Json.Nodes;

namespace WaterGateway;

public record NetworkVersion(int Version, string Name, DateTimeOffset AppliedUtc, string Source, string? Comment,
    string? Hash, int Dmas, int Valves, int Segments);

/// <summary>
/// Network topology versions (schema water-network/1) for the network configuration page.
/// The PLC is the authority on what runs: it checks every topology again and keeps the
/// loaded one in its retentive memory. This store keeps the history of what was
/// applied, one JSON file per version under Network:Root, so an engineer can see what
/// changed and restore an earlier version from the HMI. A topology found running on
/// the PLC that is not in the history yet (first start, PLC restarted with another
/// one) is added as found.
/// </summary>
public sealed class NetworkStore(IConfiguration config, IHostEnvironment env, PlcGateway gw, DafRecorder daf,
    ILogger<NetworkStore> log)
{
    private static readonly JsonSerializerOptions Pretty = new() { WriteIndented = true };
    private readonly string _root = Path.GetFullPath(Path.Combine(env.ContentRootPath,
        config["Network:Root"] ?? "../../data/network"));
    private readonly SemaphoreSlim _lock = new(1, 1);

    public async Task<NetworkVersion[]> HistoryAsync(CancellationToken ct)
    {
        await _lock.WaitAsync(ct);
        try
        {
            CaptureRunning();
            return [.. Load().Select(e => e.Meta).OrderByDescending(m => m.Version)];
        }
        finally { _lock.Release(); }
    }

    public JsonObject? Get(int version) =>
        Load().FirstOrDefault(e => e.Meta.Version == version).Topology?.DeepClone() as JsonObject;

    public async Task<(bool Ok, string Message, int Version)> ApplyAsync(JsonObject topology, string? comment,
        CancellationToken ct)
    {
        await _lock.WaitAsync(ct);
        try
        {
            if (gw.CurrentStatus() is null) return (false, "PLC offline", 0);
            CaptureRunning();
            var running = (int?)Num(gw.CurrentStatus()?["network"]?["topology"]?["version"]) ?? 0;
            var version = Math.Max(running, Load().Select(e => e.Meta.Version).DefaultIfEmpty(0).Max()) + 1;
            var t = (JsonObject)topology.DeepClone();
            t.Remove("hash");
            t["schema"] = "water-network/1";
            t["version"] = version;
            var r = await gw.SendCommandAsync(new JsonObject { ["cmd"] = "loadNetwork", ["topology"] = t.DeepClone() },
                CommandSource.Hmi, ct);
            if (!r.Ok) return (false, r.Reason ?? r.Message, 0);
            Save(t, "applied from the HMI", comment, hash: null);
            daf.NewRun();               // new tag set: the recorder starts a new run
            log.LogInformation("Network topology v{Version} loaded on the PLC", version);
            return (true, "loaded", version);
        }
        finally { _lock.Release(); }
    }

    // ---------------------------------------------------------------------------------
    private void CaptureRunning()
    {
        if (gw.CurrentStatus()?["network"]?["topology"] is not JsonObject live) return;
        var v = (int?)Num(live["version"]) ?? 0;
        var hash = live["hash"]?.ToString();
        var known = Load().Select(e => e.Meta).ToList();
        var same = known.FirstOrDefault(m => m.Version == v);
        if (same is not null && (same.Hash is null || same.Hash == hash)) return;
        var t = (JsonObject)live.DeepClone();
        t.Remove("hash");
        if (same is not null) t["version"] = known.Max(m => m.Version) + 1;   // same number, other content
        Save(t, "found running on the PLC", null, hash);
    }

    private void Save(JsonObject t, string source, string? comment, string? hash)
    {
        Directory.CreateDirectory(_root);
        var v = (int)(Num(t["version"]) ?? 0);
        var doc = new JsonObject
        {
            ["version"] = v, ["name"] = t["name"]?.ToString() ?? "", ["appliedUtc"] = DateTimeOffset.UtcNow,
            ["source"] = source, ["comment"] = comment, ["hash"] = hash, ["topology"] = t.DeepClone()
        };
        var path = Path.Combine(_root, $"network-v{v:0000}.json");
        var tmp = path + ".tmp";
        File.WriteAllText(tmp, doc.ToJsonString(Pretty));
        File.Move(tmp, path, overwrite: true);
    }

    private IEnumerable<(NetworkVersion Meta, JsonObject? Topology)> Load()
    {
        if (!Directory.Exists(_root)) yield break;
        foreach (var f in Directory.EnumerateFiles(_root, "network-v*.json"))
        {
            JsonObject? d;
            try { d = JsonNode.Parse(File.ReadAllText(f)) as JsonObject; }
            catch (Exception ex) { log.LogWarning("Skipping {File}: {Error}", f, ex.Message); continue; }
            if (d?["topology"] is not JsonObject t) continue;
            yield return (new NetworkVersion((int)(Num(d["version"]) ?? 0), d["name"]?.ToString() ?? "",
                d["appliedUtc"]?.GetValue<DateTimeOffset>() ?? DateTimeOffset.MinValue, d["source"]?.ToString() ?? "",
                d["comment"]?.ToString(), d["hash"]?.ToString(),
                (t["dmas"] as JsonArray)?.Count ?? 0, (t["valves"] as JsonArray)?.Count ?? 0,
                (t["segments"] as JsonArray)?.Count ?? 0), t);
        }
    }

    // a JsonValue built from an int does not convert to double with TryGetValue: go through the JSON text
    private static double? Num(JsonNode? n) =>
        n is JsonValue v && v.GetValueKind() == JsonValueKind.Number
            ? double.Parse(v.ToJsonString(), System.Globalization.CultureInfo.InvariantCulture) : null;
}
