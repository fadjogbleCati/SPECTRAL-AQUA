# DAF Parquet lake: training data for the SPECTRAL sidecar models

## The idea, and what changed in the build

The idea: persist everything that goes to SPECTRAL's DAF as Parquet, so that data scientists
can train the models that run in SPECTRAL's sidecars. It is sound. Parquet is the right format:
- it is columnar, typed and compressed;
- every data-science tool reads it (pandas, pyarrow, DuckDB, Spark, Polars, MATLAB).

The build makes eight decisions on top of the raw idea, because training data has needs that
a plain dump would miss.

1. **Record where the DAF data is produced. Keep the recorder movable.** In this twin, the DAF
   data comes out of the .NET gateway, so the recorder sits there (`DafRecorder.cs`). It is a
   separate service with its own queue, so it can never slow down the PLC link. In production,
   the system of record for history should be **SPECTRAL's DAF or historian**, not an edge
   gateway. Move the same writer behind the DAF ingestion then. The file layout and schema
   stay the same.

2. **Use plant time, not wall time.** The simulator runs up to 60–120× faster than real time.
   Every row therefore carries `process_time_s` (plant time) as well as `time_utc`. Models are
   built on plant time.

3. **Split the data into runs.** A new `run_id` starts when the PLC (re)connects, the
   simulator is reset, or a new network topology is loaded. Each run manifest records the network
   (`network`, `networkHash`), so a model can be checked against the network it runs on. A window must never span two runs. Without runs, a reset would teach a
   model that the tank can jump from 90 % to 50 % in one second.

4. **Record the labels, not only the signals.** Supervised models need ground truth.
   - The simulator's injected faults are written next to the signals as `label.*` columns.
   - Every operator and SPECTRAL command goes to the `events` table, with its source, the PLC's
     verdict and the reason for any refusal.
   - On a real site there is no `label.*`. Plan early for labels from work orders, leak repairs
     and operator confirmations.

5. **Keep quality and context in the data.** These columns are recorded:
   - `bad_tags` (tags whose quality was not good);
   - `alarms` (the PLC's own detections, a baseline a model has to beat);
   - `mode.*` (OFF / AUTO / MANUAL).

   Without the mode, a model learns that "flow dropped to 0" means a fault when the operator
   just switched the pumps off.

6. **Wide table, typed columns, stable names.** Each sample is one row, with one DOUBLE column
   per tag, named exactly like the DAF tag. That is the shape ML code wants, and the same names
   appear in the model spec and in the live sidecar. When the tag set changes, the recorder
   closes the file and starts a new one. Readers then merge the schemas by column name.

7. **Write files safely.** Files are partitioned Hive-style by `date=` and stored with Zstd
   compression.
   - A file is written as a hidden `.name.tmp` file and renamed only when complete, so a reader
     never sees half a file.
   - A file is closed every 10 minutes, at a new run, when the tag set changes, on
     `POST /api/daf/recorder/rotate`, on pause or stop, and on shutdown. A crash loses at most the open file.
   - The queue drops the oldest samples rather than block the gateway. The drop count is
     reported.

8. **Build training and live windows with the same code.** The model spec
   (`model-template/`) declares the window: sample period, length, gap policy. `lake.py` is the
   reference implementation, and the sidecar must apply the same rules. This removes the most
   common cause of models that do well offline and badly live.

## Volumes

The PLC publishes one sample per 100 ms. Recorded at full rate, that is 864 000 rows a day,
roughly 150–300 MB a day with Zstd. Two settings change the volume:
- `Daf:SamplePeriodS`: decimate to N process seconds per row (for example 1 or 5 s);
- `Daf:Enabled`: turn the recorder off completely.

## Start, pause and stop (from the HMI)

The "Parquet recorder" card on the HMI's **DAF signals** tab has the controls:

| Button | What it does |
|---|---|
| **Pause recording** | Stops writing and closes the open files. The run stays open. |
| **Resume** | Continues the same run. The gap goes into the run manifest (`pauses`: from / to UTC, process time at the pause) and the events table. |
| **Stop** | Ends the run: the manifest gets `stoppedUtc`, and the files are closed. |
| **Start recording** | Begins a new run. |
| **close file** | Closes the open Parquet file now; recording goes on in a new file. |

- **Events table:** every change is an event of kind `recorder` ("recording paused by the operator", ...).
- **Not recorded while paused or stopped:** samples and events are counted ("not recorded" on the card).
- **Restart:** the state is kept in `recorder.state.json` under `Daf:Root`, so a paused or stopped
  recorder stays that way after a gateway restart. After a restart, Resume or Start begins a new run.
- **Model windows never cross a pause.** Process time keeps running while the recorder is paused, so
  the pause is a gap in `process_time_s`. `model-template`'s `lake.py` drops any window with a gap
  longer than `max_gap_s`.
- **New runs:** a network load or a PLC reconnect while paused also means a new run when recording
  continues.

## Configuration (`appsettings.json`)

```json
"Daf": { "Enabled": true, "Root": "../../data/daf", "SamplePeriodS": 0, "RollMinutes": 10, "RowGroupSeconds": 60 }
```

Endpoints:
- `GET /api/daf/recorder`: status (run, rows, files, dropped, last error).
- `POST /api/daf/recorder/rotate`: close the current file now.
- `POST /api/daf/recorder/{start|pause|resume|stop}`: the operator controls above. A change that does
  not apply (for example resume while recording) is refused with a reason.

The HMI's DAF page shows this as the "Parquet recorder" card, with the buttons.

## Still open

- Move the writer behind SPECTRAL's DAF ingestion. Add retention (for example 90 days raw, then
  1-minute aggregates) and a catalogue (Iceberg or Delta tables if the lake grows past one site).
- Labels for real sites: a small "confirm / reject" action on alarms in the HMI, written to the events table.
- A drift baseline: per-feature statistics of each training set, stored with the model for SPECTRAL's shadow mode.
