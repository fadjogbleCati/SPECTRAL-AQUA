# 5. The ONNX model template

`model-template/` is the kit that takes a data scientist from the Parquet lake to a model that
SPECTRAL can register and run in a sidecar. This chapter explains the pieces and walks through the
worked example that ships with it, the **S-17 leak / burst classifier**. Chapter 6 then builds a
new model from scratch with the same recipe.

## 5.1 The pipeline

```mermaid
flowchart TB
    LAKE[("Parquet lake<br/>data/daf or sample-data/daf")] --> SPEC
    SPEC["spectral_model.yaml<br/>features, window,<br/>sample period, outputs"] --> WIN
    WIN["lake.make_windows()<br/>x [N, W, F]<br/>same rules as the sidecar"] --> SPLIT
    SPLIT["split by time<br/>(never at random)"] --> TRAIN
    TRAIN["train<br/>sklearn, XGBoost,<br/>PyTorch, ..."] --> EXP
    EXP["export to ONNX<br/>input x [N, W, F]<br/>scaling inside the graph"] --> FIN
    FIN["contract.finalize()<br/>metadata from the spec<br/>+ training record"] --> VAL
    VAL{"python -m spectral_sdk validate<br/>model.onnx --lake ..."}
    VAL -- FAIL --> TRAIN
    VAL -- PASS --> REG["register in SPECTRAL:<br/>model.onnx + validation.json<br/>+ model card"]
    REG --> SH["shadow mode"] --> ADV["advisory"]
```

| File | What it is |
|---|---|
| `CONTRACT.md` | The contract `spectral-sidecar-onnx/1`: input, outputs, metadata, window rules, life cycle |
| `spectral_model.template.yaml` | The model spec to copy and fill in |
| `spectral_sdk/lake.py` | Reads the lake; `resample` and `make_windows` (the reference window builder) |
| `spectral_sdk/contract.py` | `load_spec`, `feature_names`, `flatten_window_input`, `finalize`, `validate` |
| `spectral_sdk/__main__.py` | The command line: `validate` and `lake` |
| `examples/s17_leak_classifier/` | Worked example: classification (this chapter) |
| `examples/t1_level_forecast/` | Tutorial example: regression (chapter 6) |
| `sample-data/daf/` | A 15-hour sample lake: one simulated run with leaks, bursts and confounding faults |
| `MODEL_CARD.template.md` | The model card to fill in |
| `tests/test_sdk.py` | Tests of the kit itself |

## 5.2 The contract in one page

**One input**, named `x`, `float32`, shape `[N, W, F]`:
- `N` is the batch and must be dynamic. The sidecar sends 1 window live, and many on replay.
- `W` is `data.window` samples. `x[:, -1, :]` is the **newest** sample.
- `F` is the features, in the order of the spec. Each feature is a DAF tag in its DAF unit, or
  `hour`.

**The sidecar sends raw engineering units.** Every scaling, difference or feature you compute
must be inside the ONNX graph.

**Outputs** depend on `model.task`:

| Task | Required | Optional |
|---|---|---|
| `classification` | `probabilities` float32 `[N, C]`, rows sum to 1 | `label` int64 `[N]` |
| `anomaly` | `score` float32 `[N]` in [0, 1]; the alert level is `outputs.threshold` | — |
| `regression` | `y` float32 `[N, T]`, one column per target | `y_var` float32 `[N, T]` (variance, for SPECTRAL's uncertainty) |

**Metadata** (`spectral.contract`, `spectral.model_id`, `spectral.version`, `spectral.task`,
`spectral.model_class`, `spectral.input_basis`, `spectral.may_default`, `spectral.advisory`,
`spectral.spec`, `spectral.daf_schema`, `spectral.training`): `finalize()` writes all of them from
the spec. Nobody types them by hand. A model is **always advisory**: any valve or pump action still
goes through Mode 4 / Mode 5, and the PLC checks it again.

The full text is in [`model-template/CONTRACT.md`](../../model-template/CONTRACT.md).

## 5.3 How a window is built

Training and the live sidecar build windows with the same four rules. `lake.make_windows` is the
reference implementation, so **never write your own resampling**.

```mermaid
flowchart TD
    R["Rows of one run<br/>(irregular, process time)"] --> G["1 · Grid every sample_period_s of process time<br/>each grid point takes the newest row at or before it"]
    G --> B["2 · Bad quality → missing<br/>(tag listed in bad_tags)"]
    B --> F["3 · Forward-fill missing values for at most max_gap_s.<br/>A row older than max_gap_s is not reused (pauses, outages)."]
    F --> W["Slide a window of W grid points"]
    W --> Q{"any value<br/>still missing?"}
    Q -- yes --> D["window not scored<br/>(sidecar: insufficient-data)"]
    Q -- no --> X["x[i] = W × F values, newest last"]
    R -.-|"4 · never across runs"| W
```

Example with `sample_period_s: 60`, `window: 10`, `max_gap_s: 300`: each window is the last 10
process minutes, one value per minute. A gap of up to 5 minutes is filled from the last good
value. A longer gap, such as a recorder pause or a broken transmitter, makes the windows that
touch it unscorable.

## 5.4 The model spec

Copy `spectral_model.template.yaml` next to your training code. It is the single source of truth:
- training reads it to build windows;
- `finalize()` copies it into the ONNX file;
- the sidecar reads it back from the file to build the live windows.

```yaml
contract: spectral-sidecar-onnx/1
model:
  id: aqua.s17-leak-classifier       # <domain>.<name>, stable across versions
  version: 0.1.0                     # bump on any change to graph or spec
  name: S-17 leak / burst classifier
  task: classification               # classification | anomaly | regression
  model_class: DataDriven            # SPECTRAL honesty label
  input_basis: Simulated             # Simulated | Representative | Measured
  may_default: false
  owner: SPECTRAL-AQUA data science
  intended_use: Flags a probable leak or burst on segment S-17 (DMA3) ...
  limitations: Trained on the simulator only ... Not valid when V-DMA3 or V-ISO-17/18 are closed ...
data:
  daf_schema: daf-water/1
  sample_period_s: 60                # process-time grid
  window: 10                         # W
  max_gap_s: 300                     # longest gap the sidecar may forward-fill
features:                            # order = last axis F; names exactly as in the DAF
  - {tag: DMA3.FT01.Flow, unit: m3/h}
  - {tag: DMA3.PT01.Pressure, unit: bar}
  - {tag: DMA2.FT01.Flow, unit: m3/h}
  - {tag: DMA2.PT01.Pressure, unit: bar}
  - {tag: PS1.PT01.Pressure, unit: bar}
  - {tag: hour, unit: h}
outputs:
  classes: [none, leak, burst]
  label_column: label.leak
```

To find tag names and units, run `lake.tag_units("data/daf")`, or look at the DAF signals tab of
the HMI. The validator checks every feature and unit against the lake.

## 5.5 Walkthrough: the S-17 leak / burst classifier

[`examples/s17_leak_classifier/train.py`](../../model-template/examples/s17_leak_classifier/train.py)
follows the six steps every model follows:

| Step | Code | What it does |
|---|---|---|
| 1 Spec | `contract.load_spec(...)` | reads features, window, classes |
| 2 Windows | `lake.load_signals(...)`, `lake.make_windows(..., label=..., label_map=...)` | `x [N, 10, 6]`, label = `label.leak` at the newest sample |
| 3 Split | first 70 % of each run trains, the last 30 % tests | neighbouring windows overlap, so a random split would leak test data into training |
| 4 Train | `RandomForestClassifier(150 trees, depth 12, balanced)` on `x.reshape(N, -1)` | a 2-D table model |
| 5 Export | `to_onnx(...)` then `contract.flatten_window_input(onx, W, F)` | puts the contract input `x [N, W, F]` in front of the forest's `[N, W·F]` input |
| 6 Package | `contract.finalize(onx, spec, training, path)` | metadata and training record, then `onnx.checker` |

Run it on the sample lake (from `model-template/`):

```bash
python examples/s17_leak_classifier/train.py --lake sample-data/daf
```
```
831 windows (75 not scorable), runs: ['20261214T121900Z-db6c2a']
class counts: {'none': 415, 'leak': 298, 'burst': 118}
              precision    recall  f1-score   support

        none       0.45      0.96      0.61        93
        leak       0.92      0.18      0.30       129
       burst       0.93      0.93      0.93        28

confusion (rows = truth):
 [[ 89   2   2]
 [106  23   0]
 [  2   0  26]]
wrote .../s17_leak_classifier.onnx
```

What this says:
- **Bursts are found reliably:** 26 of 28 are found, and almost no false alarms.
- **Small leaks are mostly missed:** 106 of 129 leak windows are called *none*. Chapter 4 showed
  why: a leak's extra flow is smaller than the daily swing in demand. A forest on raw values from
  one 15-hour run cannot separate the two.

That is a realistic starting point. The next step is better features: the flow compared with the
same hour's baseline, the night-flow trend, or the residuals of SPECTRAL's estimator. Chapter 6
shows how to put such features inside the graph.

## 5.6 Validate

```bash
python -m spectral_sdk validate examples/s17_leak_classifier/s17_leak_classifier.onnx --lake sample-data/daf
```
```
PASS  file size                                     203 KiB (max 50 MiB)
PASS  onnx checker
PASS  no external data
PASS  opsets                                        {'ai.onnx.ml': 1, 'ai.onnx': 17}
PASS  metadata keys                                 11 present
PASS  spectral.contract                             spectral-sidecar-onnx/1
PASS  spectral.advisory                             true
PASS  spectral.model_class                          DataDriven
PASS  spectral.input_basis                          Simulated
PASS  spectral.spec                                 aqua.s17-leak-classifier 0.1.0
PASS  metadata matches spec
PASS  input x float32 [N, W, F]                     [('x', 'tensor(float)', ['N', 10, 6])] expected W=10 F=6
PASS  required outputs                              have ['label', 'probabilities'], need ['probabilities']
PASS  features exist in DAF (units)                 6 features
PASS  outputs finite (random)
PASS  probabilities [N, C] float32 (random)         (64, 3) float32, C=3
PASS  probabilities sum to 1 (random)
PASS  label int64 index (random)
PASS  deterministic
PASS  latency p99 (batch 1)                         0.16 ms (max 20.0 ms)
PASS  real windows from the lake                    831 windows, 75 not scorable (gaps)
PASS  outputs finite (lake)
PASS  probabilities [N, C] float32 (lake)           (831, 3) float32, C=3
PASS  probabilities sum to 1 (lake)
PASS  label int64 index (lake)
PASS  lake accuracy (info; includes training data)  0.864 on 831 windows

RESULT: PASS (spectral-sidecar-onnx/1)
report: examples/s17_leak_classifier/s17_leak_classifier.validation.json
```

The checks, and what to do when one fails:

| Check | Fails when | Fix |
|---|---|---|
| file size, external data | the file is over 50 MiB, or weights are in a separate file | a smaller model; save without external data |
| opsets | opset outside 13–21, or a custom domain | export with `opset_version=17` (`target_opset` in skl2onnx) |
| metadata keys, spec | `finalize()` was not called, or the spec has an error | call `finalize()`; the message names the field |
| input x float32 [N, W, F] | wrong name, a fixed batch size, or W / F that differ from the spec | name it `x`; a dynamic axis 0; for table models use `flatten_window_input` |
| required outputs | outputs not named as the contract says | `finalize(..., rename_outputs={"old": "probabilities"})` |
| features exist in DAF (units) | a tag spelled wrong, or a unit that is not the DAF unit | copy names and units from `lake.tag_units()` |
| outputs finite, probabilities sum to 1 | NaN or infinity on some input; missing softmax | clip or guard in the graph; for sklearn use `zipmap: False` |
| deterministic | random ops in the graph (dropout left on) | `model.eval()` before export |
| latency p99 | over 20 ms for one window | a smaller model |
| real windows from the lake | no window can be built | wrong tags, or the lake has gaps everywhere |

The report is written next to the model as `<model>.validation.json`. **Register only on PASS.**

## 5.7 Register

Send the SPECTRAL model registry three files:
1. `model.onnx`;
2. `model.validation.json`;
3. a model card: copy [`MODEL_CARD.template.md`](../../model-template/MODEL_CARD.template.md). The S-17
   example's [`README.md`](../../model-template/examples/s17_leak_classifier/README.md) is a filled-in one.

SPECTRAL then runs it in **shadow mode** first: it scores live data and is logged, but operators
do not see it, and drift is checked. An engineer promotes it to **advisory**, where its outputs
appear with their honesty labels (`DataDriven`, `Simulated`). A model trained on one network is
validated again before it runs on another: the training record carries the runs, and each run
manifest carries the network fingerprint.

Next: [6. Tutorial: build your own model](06-build-your-own-model.md).
