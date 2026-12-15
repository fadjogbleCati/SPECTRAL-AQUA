using System.Text.Json;
using System.Text.Json.Nodes;
using System.Threading.Channels;
using Parquet;
using Parquet.Schema;

namespace WaterGateway;

/// <summary>
/// DAF Parquet recorder: persists everything the gateway hands to the DAF as Parquet files
/// that data scientists can train sidecar models on.
///
/// Layout under <c>Daf:Root</c> (Hive-style partitions, readable as one dataset by
/// pyarrow / pandas / DuckDB / Spark):
/// <code>
///   signals/date=YYYY-MM-DD/&lt;run&gt;_&lt;seq&gt;.parquet   one row per PLC status sample (wide)
///   events/date=YYYY-MM-DD/&lt;run&gt;_&lt;seq&gt;.parquet    alarms, mode changes, commands (long)
///   runs/&lt;run&gt;.json                                    tag dictionary (unit), run metadata
/// </code>
/// Signals row: run_id, time_utc, process_time_s, hour, scan, time_scale, one DOUBLE column per
/// DAF tag (named exactly like the tag, e.g. "WTP.FT01.RawFlow"), bad_tags (tags whose quality
/// is not "good"), alarms (active PLC alarms, comma-separated), mode.* (program modes) and
/// label.* (simulator fault injections: ground truth, present only in simulation).
///
/// A run is one continuous PLC session: a new run starts when the PLC (re)connects or its process
/// time goes backwards (simulator reset). Files are written as hidden .name.tmp and renamed when complete,
/// so a reader never sees a half-written file; a file is closed every RollMinutes, when the tag
/// set changes, at a new run, on POST /api/daf/recorder/rotate and on shutdown.
///
/// The operator controls it from the HMI (DAF signals tab), POST /api/daf/recorder/{action}:
/// <list type="bullet">
/// <item>pause - stop writing; the run stays open. resume continues the same run; the gap is
///   written into the run manifest (<c>pauses</c>) and the events table, so a model never
///   trains across it.</item>
/// <item>stop - end the run; start begins a new one.</item>
/// </list>
/// The state is kept in <c>recorder.state.json</c> under the root, so a restart keeps it.
/// (<c>Daf:Enabled = false</c> still turns the recorder off completely.)
/// </summary>
public sealed class DafRecorder(IConfiguration config, ILogger<DafRecorder> log, IHostEnvironment env)
    : BackgroundService
{
    public const string SchemaVersion = "daf-water/1";

    private readonly Channel<object> _queue = Channel.CreateBounded<object>(
        new BoundedChannelOptions(50_000) { FullMode = BoundedChannelFullMode.DropOldest, SingleReader = true });

    private readonly bool _enabled = config.GetValue("Daf:Enabled", true);
    private readonly string _root = Path.GetFullPath(Path.Combine(env.ContentRootPath, config["Daf:Root"] ?? "../../data/daf"));
    private readonly double _samplePeriod = config.GetValue("Daf:SamplePeriodS", 0.0);
    private readonly TimeSpan _roll = TimeSpan.FromMinutes(config.GetValue("Daf:RollMinutes", 10.0));
    private readonly TimeSpan _rowGroup = TimeSpan.FromSeconds(config.GetValue("Daf:RowGroupSeconds", 60.0));

    // state owned by the writer loop
    private string _runId = "";
    private double _lastProcessTime = double.NegativeInfinity, _lastKept = double.NegativeInfinity;
    private readonly TableWriter _signals = new("signals"), _events = new("events");
    private long _rows, _eventRows, _files, _dropped;
    private string? _lastError;
    private bool _newRunRequested = true;
    private readonly List<EventMsg> _early = [];
    private JsonObject? _manifest;
    private DateTime? _pausedUtc;
    private double? _pausedProcessTime;

    // operator control: "recording" | "paused" | "stopped" (set by the API, kept on disk)
    private readonly object _ctl = new();
    private volatile string _mode = "recording";
    private DateTime _modeSinceUtc = DateTime.UtcNow;
    private long _skipped;
    private bool _stateLoaded;

    private string StateFile => Path.Combine(_root, "recorder.state.json");

    private void LoadState()
    {
        lock (_ctl)
        {
            if (_stateLoaded) return;
            _stateLoaded = true;
            try
            {
                if (!File.Exists(StateFile)) return;
                var j = JsonNode.Parse(File.ReadAllText(StateFile));
                var m = j?["mode"]?.ToString();
                if (m is "recording" or "paused" or "stopped") _mode = m;
                if (j?["sinceUtc"]?.GetValue<DateTime>() is { } t) _modeSinceUtc = t;
            }
            catch (Exception ex) { log.LogWarning(ex, "DAF recorder: cannot read {File}", StateFile); }
        }
    }

    /// <summary>Operator command from the HMI: start, pause, resume or stop.</summary>
    public (bool ok, string? reason) Control(string action)
    {
        if (!_enabled) return (false, "the recorder is turned off in the gateway configuration (Daf:Enabled)");
        LoadState();
        lock (_ctl)
        {
            var to = (action, _mode) switch
            {
                ("start", "stopped") => "recording",
                ("resume" or "start", "paused") => "recording",
                ("pause", "recording") => "paused",
                ("stop", "recording" or "paused") => "stopped",
                _ => null
            };
            if (to is null)
                return (false, action is "start" or "resume" or "pause" or "stop" ? $"cannot {action} while {_mode}" : "unknown action");
            var from = _mode;
            _mode = to;
            _modeSinceUtc = DateTime.UtcNow;
            try
            {
                Directory.CreateDirectory(_root);
                File.WriteAllText(StateFile, JsonSerializer.Serialize(new { mode = _mode, sinceUtc = _modeSinceUtc }));
            }
            catch (Exception ex) { log.LogWarning(ex, "DAF recorder: cannot save {File}", StateFile); }
            _queue.Writer.TryWrite(new ControlMsg(DateTime.UtcNow, from, to));
            log.LogInformation("DAF recorder: {From} -> {To}", from, to);
            return (true, null);
        }
    }

    // ---- producer side (called by PlcGateway, never blocks) ------------------------------
    public void OnStatus(JsonObject status)
    {
        if (!_enabled) return;
        if (!_stateLoaded) LoadState();
        if (_mode != "recording") { Interlocked.Increment(ref _skipped); return; }
        if (!_queue.Writer.TryWrite(new StatusMsg(DateTime.UtcNow, status.DeepClone().AsObject())))
            Interlocked.Increment(ref _dropped);
    }

    public void OnEvent(string severity, string message, string source = "PLC", string kind = "event",
        string? command = null, bool? accepted = null, string? reason = null, JsonObject? payload = null)
    {
        if (_enabled && _mode == "recording")
            _queue.Writer.TryWrite(new EventMsg(DateTime.UtcNow, severity, kind, source, command, accepted, reason, message,
                payload?.ToJsonString()));
    }

    public void NewRun() { if (_enabled) _queue.Writer.TryWrite(new NewRunMsg()); }

    public void Rotate() { if (_enabled) _queue.Writer.TryWrite(new RotateMsg()); }

    public object Info() => InfoCore();

    private object InfoCore()
    {
        if (_enabled && !_stateLoaded) LoadState();
        return new
    {
        enabled = _enabled, mode = _enabled ? _mode : "off", sinceUtc = _modeSinceUtc,
        root = _root, schemaVersion = SchemaVersion, runId = _runId,
        samplesSkipped = Interlocked.Read(ref _skipped),
        samplePeriodS = _samplePeriod, rollMinutes = _roll.TotalMinutes,
        rowsWritten = Interlocked.Read(ref _rows), eventRowsWritten = Interlocked.Read(ref _eventRows),
        filesWritten = Interlocked.Read(ref _files), dropped = Interlocked.Read(ref _dropped),
        currentFile = _signals.CurrentPath, lastError = _lastError
    };
    }

    // ---- writer loop ----------------------------------------------------------------------
    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        if (!_enabled) { log.LogInformation("DAF Parquet recorder disabled"); return; }
        Directory.CreateDirectory(_root);
        LoadState();
        log.LogInformation("DAF Parquet recorder writing to {Root} ({Mode})", _root, _mode);
        using var tick = new PeriodicTimer(TimeSpan.FromSeconds(1));
        var reader = _queue.Reader;
        var tickTask = tick.WaitForNextTickAsync(ct).AsTask();
        try
        {
            while (!ct.IsCancellationRequested)
            {
                var readTask = reader.WaitToReadAsync(ct).AsTask();
                var done = await Task.WhenAny(readTask, tickTask);
                if (done == tickTask) { tickTask = tick.WaitForNextTickAsync(ct).AsTask(); await HousekeepAsync(); }
                while (reader.TryRead(out var msg)) await HandleAsync(msg);
            }
        }
        catch (OperationCanceledException) { }
        finally
        {
            while (reader.TryRead(out var msg)) await HandleAsync(msg);
            await CloseAllAsync();
        }
    }

    private async Task HandleAsync(object msg)
    {
        try
        {
            switch (msg)
            {
                case NewRunMsg: _newRunRequested = true; break;
                case ControlMsg c: await OnControlAsync(c); break;
                case RotateMsg: await CloseAllAsync(); break;
                case StatusMsg s: await OnStatusRowAsync(s); break;
                case EventMsg e: await OnEventRowAsync(e); break;
            }
        }
        catch (Exception ex)
        {
            _lastError = $"{DateTime.UtcNow:O} {ex.Message}";
            log.LogError(ex, "DAF recorder");
        }
    }

    private async Task OnStatusRowAsync(StatusMsg m)
    {
        var st = m.Status;
        var pt = Num(st["processTime"]) ?? 0;
        if (pt < _lastProcessTime) _newRunRequested = true;       // simulator reset
        _lastProcessTime = pt;
        if (_newRunRequested) await StartRunAsync(m.Time, st);
        if (_samplePeriod > 0 && pt - _lastKept < _samplePeriod) return;
        _lastKept = pt;

        var row = new Dictionary<string, object?>
        {
            ["run_id"] = _runId, ["time_utc"] = m.Time, ["process_time_s"] = pt, ["hour"] = Num(st["hour"]),
            ["scan"] = (long?)Num(st["scan"]), ["time_scale"] = Num(st["timeScale"])
        };
        var bad = new List<string>();
        var cols = new List<Col>
        {
            new("run_id", ColKind.String), new("time_utc", ColKind.Time), new("process_time_s", ColKind.Double),
            new("hour", ColKind.Double), new("scan", ColKind.Long), new("time_scale", ColKind.Double)
        };
        foreach (var s in st["signals"] as JsonArray ?? [])
        {
            var tag = s?["tag"]?.ToString();
            if (tag is null) continue;
            cols.Add(new(tag, ColKind.Double));
            row[tag] = Num(s!["value"]);
            if (s["quality"]?.ToString() is { } q && q != "good") bad.Add(tag);
        }
        cols.Add(new("bad_tags", ColKind.String)); row["bad_tags"] = string.Join(",", bad);
        cols.Add(new("alarms", ColKind.String));
        row["alarms"] = string.Join(",", (st["alarms"] as JsonArray ?? []).Select(a => a?.ToString()));
        foreach (var (sec, key) in new[] { ("treatment", "mode"), ("pumpStation", "mode"), ("quality", "mode") })
        {
            var name = $"mode.{sec}";
            cols.Add(new(name, ColKind.String)); row[name] = st[sec]?[key]?.ToString();
        }
        if (st["sim"] is JsonObject sim) Flatten("label.", sim, cols, row);

        await _signals.AppendAsync(cols, row, () => PathFor("signals", m.Time), Metadata(), OnClosed);
        Interlocked.Increment(ref _rows);
    }

    private static readonly List<Col> EventCols =
    [
        new("run_id", ColKind.String), new("time_utc", ColKind.Time), new("process_time_s", ColKind.Double),
        new("severity", ColKind.String), new("kind", ColKind.String), new("source", ColKind.String),
        new("command", ColKind.String), new("accepted", ColKind.Bool), new("reason", ColKind.String),
        new("message", ColKind.String), new("payload", ColKind.String)
    ];

    private async Task OnEventRowAsync(EventMsg e)
    {
        if (_runId == "" || _newRunRequested) { _early.Add(e); return; }   // held until the run starts
        var row = new Dictionary<string, object?>
        {
            ["run_id"] = _runId, ["time_utc"] = e.Time,
            ["process_time_s"] = double.IsFinite(_lastProcessTime) ? _lastProcessTime : null,
            ["severity"] = e.Severity, ["kind"] = e.Kind, ["source"] = e.Source, ["command"] = e.Command,
            ["accepted"] = e.Accepted, ["reason"] = e.Reason, ["message"] = e.Message, ["payload"] = e.Payload
        };
        await _events.AppendAsync(EventCols, row, () => PathFor("events", e.Time), Metadata(), OnClosed);
        Interlocked.Increment(ref _eventRows);
    }

    private async Task OnControlAsync(ControlMsg c)
    {
        var haveRun = _runId != "" && !_newRunRequested;
        if (c.To == "paused" && haveRun)
        {
            _pausedUtc = c.Time; _pausedProcessTime = double.IsFinite(_lastProcessTime) ? _lastProcessTime : null;
            await RecorderEventAsync(c.Time, "recording paused by the operator: no data until it is resumed");
            await CloseAllAsync();
        }
        else if (c.From == "paused" && c.To == "recording" && haveRun && _pausedUtc is { } from)
        {
            // same run; the gap goes into the manifest so a model never trains across it
            if (_manifest is not null)
            {
                if (_manifest["pauses"] is not JsonArray pauses) _manifest["pauses"] = pauses = [];
                pauses.Add(new JsonObject
                {
                    ["fromUtc"] = from, ["toUtc"] = c.Time, ["fromProcessTimeS"] = _pausedProcessTime
                });
                await WriteManifestAsync();
            }
            _pausedUtc = null;
            await RecorderEventAsync(c.Time, $"recording resumed after {(c.Time - from).TotalMinutes:0.#} min (gap in this run, see the run manifest)");
        }
        else if (c.To == "stopped")
        {
            if (haveRun)
            {
                if (_manifest is not null) { _manifest["stoppedUtc"] = c.Time; await WriteManifestAsync(); }
                await RecorderEventAsync(c.Time, "recording stopped by the operator: run ended");
            }
            await CloseAllAsync();
            _newRunRequested = true; _pausedUtc = null;
        }
        else if (c.To == "recording")
        {
            _newRunRequested = true;          // start (after stop, or resume with no open run): a new run
            _early.Add(new EventMsg(c.Time, "info", "recorder", "HMI", null, null, null,
                "recording started by the operator", null));
        }
    }

    private async Task RecorderEventAsync(DateTime t, string message) =>
        await OnEventRowAsync(new EventMsg(t, "info", "recorder", "HMI", null, null, null, message, null));

    private async Task WriteManifestAsync()
    {
        if (_manifest is null) return;
        var dir = Path.Combine(_root, "runs");
        Directory.CreateDirectory(dir);
        await File.WriteAllTextAsync(Path.Combine(dir, _runId + ".json"),
            _manifest.ToJsonString(new JsonSerializerOptions { WriteIndented = true }));
    }

    private async Task StartRunAsync(DateTime t, JsonObject st)
    {
        await CloseAllAsync();
        _newRunRequested = false;
        _lastKept = double.NegativeInfinity;
        _runId = $"{t:yyyyMMdd'T'HHmmss'Z'}-{Guid.NewGuid().ToString("N")[..6]}";
        var tags = (st["signals"] as JsonArray ?? []).Where(s => s?["tag"] is not null)
            .Select(s => new { tag = s!["tag"]!.ToString(), unit = s["unit"]?.ToString() }).ToArray();
        var manifest = new
        {
            schemaVersion = SchemaVersion, runId = _runId, startedUtc = t,
            startProcessTimeS = Num(st["processTime"]), timeScale = Num(st["timeScale"]),
            source = "SPECTRAL-AQUA water gateway (MATLAB soft-PLC + simulated plant)",
            simulated = st["sim"] is not null, samplePeriodS = _samplePeriod,
            // the distribution network the data comes from: models trained on one network
            // must be checked again before they run on another (see model-template/CONTRACT.md)
            networkHash = st["network"]?["topology"]?["hash"]?.ToString(),
            network = st["network"]?["topology"]?.DeepClone(),
            tags
        };
        _manifest = JsonSerializer.SerializeToNode(manifest)!.AsObject();
        await WriteManifestAsync();
        log.LogInformation("DAF recorder: new run {Run} ({Tags} tags)", _runId, tags.Length);
        var early = _early.ToArray();
        _early.Clear();
        foreach (var e in early) await OnEventRowAsync(e);
    }

    private async Task HousekeepAsync()
    {
        try
        {
            await _signals.HousekeepAsync(_rowGroup, _roll, OnClosed);
            await _events.HousekeepAsync(_rowGroup, _roll, OnClosed);
        }
        catch (Exception ex) { _lastError = $"{DateTime.UtcNow:O} {ex.Message}"; log.LogError(ex, "DAF recorder"); }
    }

    private async Task CloseAllAsync()
    {
        await _signals.CloseAsync(OnClosed);
        await _events.CloseAsync(OnClosed);
    }

    private void OnClosed(string path)
    {
        Interlocked.Increment(ref _files);
        log.LogInformation("DAF recorder: wrote {File}", Path.GetRelativePath(_root, path));
    }

    private string PathFor(string table, DateTime t) =>
        Path.Combine(_root, table, $"date={t:yyyy-MM-dd}", $"{_runId}_{DateTime.UtcNow:HHmmss}.parquet");

    private Dictionary<string, string> Metadata() => new()
    {
        ["spectral.schema_version"] = SchemaVersion, ["spectral.run_id"] = _runId, ["spectral.source"] = "SPECTRAL-AQUA"
    };

    private static void Flatten(string prefix, JsonObject o, List<Col> cols, Dictionary<string, object?> row)
    {
        foreach (var (k, v) in o)
        {
            switch (v?.GetValueKind())
            {
                case JsonValueKind.True or JsonValueKind.False:
                    cols.Add(new(prefix + k, ColKind.Bool)); row[prefix + k] = v.GetValue<bool>(); break;
                case JsonValueKind.Number:
                    cols.Add(new(prefix + k, ColKind.Double)); row[prefix + k] = v.GetValue<double>(); break;
                case JsonValueKind.String:
                    cols.Add(new(prefix + k, ColKind.String)); row[prefix + k] = v.GetValue<string>(); break;
                case JsonValueKind.Array:
                    var a = v.AsArray();
                    for (var i = 0; i < a.Count; i++)
                        if (a[i]?.GetValueKind() is JsonValueKind.True or JsonValueKind.False)
                        { cols.Add(new($"{prefix}{k}{i + 1}", ColKind.Bool)); row[$"{prefix}{k}{i + 1}"] = a[i]!.GetValue<bool>(); }
                        else if (a[i]?.GetValueKind() == JsonValueKind.Number)
                        { cols.Add(new($"{prefix}{k}{i + 1}", ColKind.Double)); row[$"{prefix}{k}{i + 1}"] = a[i]!.GetValue<double>(); }
                    break;
            }
        }
    }

    private static double? Num(JsonNode? n) => n?.GetValueKind() switch
    {
        JsonValueKind.Number => n.GetValue<double>(),
        JsonValueKind.True => 1,
        JsonValueKind.False => 0,
        _ => null
    };

    private sealed record StatusMsg(DateTime Time, JsonObject Status);
    private sealed record EventMsg(DateTime Time, string Severity, string Kind, string Source, string? Command,
        bool? Accepted, string? Reason, string Message, string? Payload);
    private sealed record NewRunMsg;
    private sealed record RotateMsg;
    private sealed record ControlMsg(DateTime Time, string From, string To);
}

public enum ColKind { Double, Long, Bool, String, Time }

public sealed record Col(string Name, ColKind Kind);

/// <summary>One Parquet table: an open file (.tmp) with buffered rows, flushed as row groups.</summary>
internal sealed class TableWriter(string table)
{
    private List<Col>? _cols;
    private ParquetSchema? _schema;
    private FileStream? _stream;
    private ParquetWriter? _writer;
    private string? _path;
    private DateTime _opened, _lastFlush;
    private readonly List<Dictionary<string, object?>> _buffer = [];

    public string? CurrentPath => _path;

    public async Task AppendAsync(List<Col> cols, Dictionary<string, object?> row, Func<string> pathFor,
        Dictionary<string, string> meta, Action<string> onClosed)
    {
        if (_cols is not null && !SameSchema(_cols, cols)) await CloseAsync(onClosed);   // tag set changed
        if (_writer is null)
        {
            _cols = cols;
            _schema = new ParquetSchema(cols.Select(Field));
            _path = pathFor();
            Directory.CreateDirectory(Path.GetDirectoryName(_path)!);
            _stream = new FileStream(TmpPath(_path), FileMode.Create, FileAccess.ReadWrite);
            _writer = await ParquetWriter.CreateAsync(_schema, _stream,
                new ParquetOptions { CompressionMethod = CompressionMethod.Zstd });
            _writer.CustomMetadata = meta;
            _opened = _lastFlush = DateTime.UtcNow;
        }
        _buffer.Add(row);
        if (_buffer.Count >= 50_000) await FlushAsync();
    }

    public async Task HousekeepAsync(TimeSpan rowGroup, TimeSpan roll, Action<string> onClosed)
    {
        if (_writer is null) return;
        if (DateTime.UtcNow - _opened >= roll) await CloseAsync(onClosed);
        else if (DateTime.UtcNow - _lastFlush >= rowGroup) await FlushAsync();
    }

    public async Task CloseAsync(Action<string> onClosed)
    {
        if (_writer is null) return;
        await FlushAsync();
        var hadRows = _rowsInFile > 0;
        await _writer.DisposeAsync();
        await _stream!.DisposeAsync();
        var tmp = TmpPath(_path!);
        if (hadRows) { File.Move(tmp, _path!, overwrite: true); onClosed(_path!); }
        else File.Delete(tmp);
        _writer = null; _stream = null; _cols = null; _schema = null; _path = null; _rowsInFile = 0;
    }

    private long _rowsInFile;

    private async Task FlushAsync()
    {
        _lastFlush = DateTime.UtcNow;
        if (_buffer.Count == 0 || _writer is null) return;
        using var rg = _writer.CreateRowGroup();
        var fields = _schema!.GetDataFields();
        for (var c = 0; c < _cols!.Count; c++)
        {
            var name = _cols[c].Name;
            var f = fields[c];
            switch (_cols[c].Kind)
            {
                case ColKind.Double:
                    await rg.WriteAsync<double>(f, _buffer.Select(r => r.GetValueOrDefault(name) as double?).ToArray());
                    break;
                case ColKind.Long:
                    await rg.WriteAsync<long>(f, _buffer.Select(r => r.GetValueOrDefault(name) as long?).ToArray());
                    break;
                case ColKind.Bool:
                    await rg.WriteAsync<bool>(f, _buffer.Select(r => r.GetValueOrDefault(name) as bool?).ToArray());
                    break;
                case ColKind.Time:
                    await rg.WriteAsync<DateTime>(f, _buffer.Select(r => (DateTime)r[name]!).ToArray());
                    break;
                default:
                    await rg.WriteAsync(f, _buffer.Select(r => r.GetValueOrDefault(name)?.ToString()).ToArray()!);
                    break;
            }
        }
        _rowsInFile += _buffer.Count;
        _buffer.Clear();
    }

    private static Field Field(Col c) => c.Kind switch
    {
        ColKind.Time => new DateTimeDataField(c.Name, DateTimeFormat.Timestamp, isAdjustedToUTC: true, unit: DateTimeTimeUnit.Millis),
        ColKind.Double => new DataField(c.Name, typeof(double), isNullable: true),
        ColKind.Long => new DataField(c.Name, typeof(long), isNullable: true),
        ColKind.Bool => new DataField(c.Name, typeof(bool), isNullable: true),
        _ => new DataField(c.Name, typeof(string), isNullable: true)
    };

    // ".name.parquet.tmp": Parquet readers (pyarrow, Spark, DuckDB globs) skip dot files
    private static string TmpPath(string path) =>
        Path.Combine(Path.GetDirectoryName(path)!, "." + Path.GetFileName(path) + ".tmp");

    private static bool SameSchema(List<Col> a, List<Col> b) =>
        a.Count == b.Count && a.Zip(b).All(p => p.First == p.Second);

    public override string ToString() => table;
}
