# SPECTRAL model template for data scientists

Step-by-step guide: [`docs/guide/05-model-template.md`](../docs/guide/05-model-template.md) and the
tutorial [`docs/guide/06-build-your-own-model.md`](../docs/guide/06-build-your-own-model.md).

This kit takes you from the **DAF Parquet lake** (the twin's recorded signals) to a model that
can be **registered in SPECTRAL** and run in a model sidecar.

| File | What it is |
|---|---|
| `CONTRACT.md` | The ONNX contract (`spectral-sidecar-onnx/1`): one input `x [N, W, F]` in raw DAF units, outputs per task, required metadata, how the sidecar builds windows, life cycle (shadow → advisory) |
| `spectral_model.template.yaml` | The model spec to copy and fill in. It is the single source of truth for features, window, sample period, classes and honesty labels. |
| `spectral_sdk/lake.py` | Reads the lake (`load_signals`, `load_events`, `runs`, `tag_units`) and builds windows with the **same rules as the live sidecar** (`make_windows`) |
| `spectral_sdk/contract.py` | `flatten_window_input` (puts the contract input in front of a 2-D model), `finalize` (metadata from the spec plus the training record), `validate` |
| `examples/s17_leak_classifier/` | Worked example: a leak / burst classifier for segment S-17, from the lake to a validated ONNX file |
| `examples/t1_level_forecast/` | Tutorial example: a 30-minute forecast of tank T1's level (regression, no labels needed, features inside the graph). Walkthrough: [`docs/guide/06-build-your-own-model.md`](../docs/guide/06-build-your-own-model.md) |
| `sample-data/daf/` | A 15-hour sample lake (one simulated run with leaks, bursts and confounding faults) to try the kit without running the twin |
| `../scripts/daf_campaign.py` | Generates labelled data: random leaks, bursts and confounding faults injected into a simulated twin while the recorder runs |

## 1. The data

The gateway (`backend/WaterGateway`, `DafRecorder.cs`) records every PLC status sample to
`data/daf/` (configured under `Daf` in `appsettings.json`):

```
data/daf/signals/date=2026-12-14/<run>_<hhmmss>.parquet   wide: 1 row per sample
data/daf/events/date=2026-12-14/<run>_<hhmmss>.parquet    alarms, mode changes, commands, fault injections
data/daf/runs/<run>.json                                   tag dictionary (tag -> unit), time scale, start
```

Columns of the `signals` table:

| Column | Content |
|---|---|
| `run_id` | One continuous PLC session. Never build a window across runs. |
| `time_utc` | Wall clock |
| `process_time_s` | **Plant time**. Use this one: the simulator runs faster than real time (`time_scale`). |
| `hour` | Process clock (0–24 h) |
| `scan` | PLC scan counter |
| `time_scale` | Process seconds per real second |
| one column per DAF tag | 78 doubles, named exactly like the tag (`DMA3.FT01.Flow`, `T1.LT01.Level`, ...) |
| `bad_tags` | Tags whose quality was not good in that sample |
| `alarms` | The PLC's own active alarms. Useful as a baseline to beat. |
| `mode.treatment`, `mode.pumpStation`, `mode.quality` | OFF / AUTO / MANUAL |
| `label.*` | **Ground truth** for faults injected in the simulator: `label.leak` (none/leak/burst), `label.pumpFault1`, `label.pressureSensorFault3`, ... |

`label.*` columns exist only in simulated data. On a real site, labels have to come from work
orders and operator confirmations; plan for that early.

```python
from spectral_sdk import lake
df = lake.load_signals("data/daf", columns=["DMA3.FT01.Flow", "label.leak"])   # pandas
lake.runs("data/daf"); lake.tag_units("data/daf")
```

Any Parquet tool also works: pyarrow, pandas, DuckDB, Spark, Polars, MATLAB `parquetread`.

To get more labelled data quickly, run a simulated twin (`start.bat`), then:
```
python scripts/daf_campaign.py --gateway http://localhost:5081 --hours 48 --time-scale 120 --seed 7
```

## 2. Train

1. Copy `spectral_model.template.yaml` and fill it in. Name features exactly as the DAF tags are named.
2. Build windows with `lake.make_windows(...)`. Do not write your own resampling: the live
   sidecar uses these rules, so anything else causes a difference between training and serving.
3. Split by **time** (or by run), never at random. Neighbouring windows overlap.
4. Train with whatever library you like, as long as it exports to ONNX:
   - **scikit-learn, XGBoost, LightGBM:** `skl2onnx` / `onnxmltools`, then `contract.flatten_window_input(...)`
     to accept `x [N, W, F]` (see the example).
   - **PyTorch:** take `x` as `[N, W, F]` directly and keep the scaling inside `forward()`:
     ```python
     torch.onnx.export(model, torch.zeros(1, W, F), "m.onnx", input_names=["x"],
                       output_names=["probabilities"], dynamic_axes={"x": {0: "N"}, "probabilities": {0: "N"}},
                       opset_version=17)
     ```
   - Put all scaling and feature engineering in the graph. The sidecar feeds raw engineering units.

## 3. Package and validate

```python
from spectral_sdk import contract
contract.finalize(onnx_model, spec, training_info, "my_model.onnx")
```
```
python -m spectral_sdk validate my_model.onnx --lake data/daf
```

The validator checks:
- file size, opsets and external data;
- metadata and spec;
- input name, type and shape;
- the outputs for the task;
- that every feature exists in the DAF with the right unit;
- finite outputs on random windows and on real lake windows;
- determinism, and latency (p99 at batch 1).

It writes `my_model.validation.json`. **Register only on PASS.**

## 4. Register

Send the registration package to the SPECTRAL model registry:
- `my_model.onnx`;
- `my_model.validation.json`;
- a model card.

The model then starts in **shadow mode**. See `CONTRACT.md` §6.

## The worked example

```
cd examples/s17_leak_classifier
python train.py --lake ../../sample-data/daf        (or ../../../data/daf for your own recordings)
python -m spectral_sdk validate examples/s17_leak_classifier/s17_leak_classifier.onnx --lake sample-data/daf   (from model-template/)
```

Results and limits of the example: `examples/s17_leak_classifier/README.md` (bursts found, small
leaks mostly missed: a realistic starting point).

Tests of the kit itself: `python -m pytest tests -q`.

Requirements: `pip install -r requirements.txt` (Python 3.10+).
