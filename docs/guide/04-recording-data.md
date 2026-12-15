# 4. Recording data

The gateway records everything the PLC publishes into a **Parquet lake**: one row per PLC sample,
plus a table of events, plus a manifest for each run. This is the training data for SPECTRAL's
sidecar models. The design is explained in [`docs/DAF-PARQUET-LAKE.md`](../DAF-PARQUET-LAKE.md).
This chapter is the practical side.

## 4.1 Start, pause and stop

The **Parquet recorder** tile is on the **DAF signals** tab.

![Parquet recorder tile](images/hmi-recorder-tile.png)

```mermaid
stateDiagram-v2
    [*] --> Recording: gateway starts the first time
    Recording --> Paused: Pause recording
    Paused --> Recording: Resume (same run)
    Recording --> Stopped: Stop (run ends)
    Paused --> Stopped: Stop
    Stopped --> Recording: Start recording (new run)
```

| You see | Meaning |
|---|---|
| ● **Recording** · rows · files | samples are written. *close file* closes the open file now; recording goes on in a new one. |
| ● **Paused since hh:mm** · *N not recorded* | nothing is written; the run stays open. |
| ● **Stopped since hh:mm** | the run is closed; *Start recording* opens a new one. |
| **Off** | `Daf:Enabled` is `false` in the gateway configuration. |

Good to know:
- The state survives a gateway restart (`recorder.state.json` in the lake folder). A recorder you
  paused stays paused.
- Pause and stop never slow down the PLC: the recorder has its own queue.
- Every change is also written to the events table as kind `recorder`, so you can see later why
  data is missing.
- Training windows never cross a pause, because the pause is a gap in process time. The model
  template drops windows with gaps longer than `max_gap_s` (chapter 5).

The same thing over HTTP (for scripts):
```bash
curl -X POST http://localhost:5081/api/daf/recorder/pause      # pause | resume | stop | start
curl http://localhost:5081/api/daf/recorder                    # mode, runId, rows, files, samplesSkipped, ...
```
An invalid change (for example `resume` while recording) answers `400` with a `reason`.

## 4.2 What is in the lake

```
data/daf/
├── signals/date=2026-12-14/<run>_<hhmmss>.parquet   one row per PLC sample (wide)
├── events/date=2026-12-14/<run>_<hhmmss>.parquet    alarms, mode changes, commands, faults, recorder changes
├── runs/<run>.json                                   run manifest: tag dictionary, time scale, network, pauses
└── recorder.state.json                               recording / paused / stopped
```

```mermaid
erDiagram
    RUN ||--o{ SIGNALS : "run_id"
    RUN ||--o{ EVENTS : "run_id"
    RUN {
        string runId
        string startedUtc
        number timeScale
        bool simulated
        list tags "tag + unit"
        object network "topology + networkHash"
        list pauses "fromUtc, toUtc"
        string stoppedUtc
    }
    SIGNALS {
        string run_id
        timestamp time_utc
        double process_time_s "plant time: use this"
        double hour "process clock 0-24"
        double tag_columns "78 DAF tags, e.g. DMA3.FT01.Flow"
        string bad_tags "quality not good"
        string alarms "PLC's own alarms"
        string mode_columns "mode.treatment, ..."
        string label_columns "label.leak, label.pumpFault1, ... (simulator only)"
    }
    EVENTS {
        string run_id
        double process_time_s
        string severity
        string kind "event, command, recorder"
        string source "PLC, HMI, SPECTRAL"
        string command
        bool accepted
        string reason
        string message
    }
```

Notes:
- **Use `process_time_s`, not `time_utc`.** At ×60 one real second is one process minute.
- **`label.*`** columns hold the simulator's ground truth: `label.leak` (`none` / `leak` /
  `burst`), `label.pumpFault1`, `label.pressureSensorFault3`, `label.valveStuck2`, and so on. They
  exist only in simulated data.
- **`alarms`** holds the PLC's own detections, for example `burst3`. They are the baseline a
  model must beat.
- **Runs:** a new run starts when the PLC reconnects, the simulator resets, a network is loaded,
  or someone presses *Start recording*. Never build a window across runs.

The repo ships a 15-hour sample lake in `model-template/sample-data/daf/`, so you can try
everything below without running the twin.

## 4.3 Record labelled data with a fault campaign

The HMI's *Simulation* panel injects one fault at a time by hand. For training data, let the
campaign script do it: it injects random leaks, bursts and **confounding faults**, while the
recorder runs. Confounding faults are things a leak detector must *not* call a leak: a broken
pressure transmitter, an analyzer fault, a pump trip.

```bash
# the twin must be running (start.bat), the recorder in Recording
python scripts/daf_campaign.py --gateway http://localhost:5081 --hours 24 --time-scale 120 --seed 1
```

| Option | Default | Meaning |
|---|---|---|
| `--hours` | 24 | process hours to run |
| `--time-scale` | 120 | process seconds per real second (1–600); 24 h at ×120 take 12 real minutes |
| `--quiet A B` | 30 120 | quiet gap between faults, drawn between A and B process minutes |
| `--compress` | 1 | divide fault durations and gaps by this: more events per hour, for slow machines |
| `--seed` | 1 | random seed: the same seed gives the same schedule |

```mermaid
gantt
    title One campaign (process time), example schedule
    dateFormat HH:mm
    axisFormat %H:%M
    section Faults
    leak on S-17 (1–4 h)          :a1, 00:40, 150m
    quiet                         :after a1, 60m
    burst on S-17 (20–60 min)     :a2, 04:10, 40m
    pump PU-1 fault (confounder)  :a3, 06:00, 30m
    PT DMA3 fault (confounder)    :a4, 08:00, 45m
```

Each fault appears:
- in the `label.*` columns, while it is active;
- as a command row in the events table.

**Ctrl+C** stops the campaign cleanly and clears every fault it set.

Use a twin you can disturb. The campaign injects faults into that plant.

## 4.4 Read the data

**Quick summary** (from `model-template/`):
```bash
python -m spectral_sdk lake ../data/daf
```

**pandas, with the SDK** (only the columns you ask for are read):
```python
import sys; sys.path.insert(0, "model-template")
from spectral_sdk import lake

df = lake.load_signals("data/daf", columns=["DMA3.FT01.Flow", "label.leak", "alarms"])
ev = lake.load_events("data/daf")
units = lake.tag_units("data/daf")          # {'DMA3.FT01.Flow': 'm3/h', ...}
runs = lake.runs("data/daf")                # manifests, oldest first
```

**pyarrow only** (no SDK). Run on the sample lake, this prints DMA3's inflow by label:
```python
import pyarrow.dataset as ds
d = ds.dataset("model-template/sample-data/daf/signals", format="parquet", partitioning="hive")
df = d.to_table(columns=["run_id", "process_time_s", "DMA3.FT01.Flow", "label.leak"]).to_pandas()
print(df.groupby("label.leak")["DMA3.FT01.Flow"].agg(["count", "mean", "min", "max"]).round(1))
```
```
            count   mean    min    max
label.leak
burst        1205  132.1  109.2  150.4
leak         2975   52.8   43.7   69.8
none         4977   53.2   34.3   92.4
```

This is the whole modelling problem in four lines:
- A burst is obvious.
- A small leak has the *same average flow* as no leak, because the daily swing in demand is much
  larger than the leak. A model has to compare like with like: the same hour, night flow,
  neighbouring DMAs.

**DuckDB** (SQL over the files, `pip install duckdb`):
```sql
SELECT run_id, count(*) AS samples, max(process_time_s) / 3600 AS hours
FROM read_parquet('data/daf/signals/*/*.parquet', hive_partitioning = true, union_by_name = true)
GROUP BY run_id;
```

Spark, Polars and MATLAB (`parquetread`) read the files too. Use `union_by_name` (or the
equivalent) because a new file starts when the tag set changes.

Next: [5. The ONNX model template](05-model-template.md).
