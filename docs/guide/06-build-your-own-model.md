# 6. Tutorial: build your own model

This tutorial builds a new model from recorded data, end to end, with the template from chapter 5.
The model **forecasts the level of tank T1 30 minutes ahead**. It is a good first model because:
- it needs **no labels**: the target is a recorded tag, 30 minutes later, so the same recipe works
  on measured data from a real site, where there are no `label.*` columns;
- it is a **regression**, so it shows the third output type of the contract (chapter 5 showed
  classification);
- it shows how to put **feature engineering inside the ONNX graph**, which the contract requires.

The finished code is in
[`model-template/examples/t1_level_forecast/`](../../model-template/examples/t1_level_forecast/).
Follow the steps below to write your own model the same way.

```mermaid
flowchart LR
    S1["1–2 · Question, baseline,<br/>spec (YAML)"] --> S3["3–4 · Windows, labels,<br/>time split"] --> S5["5 · Features<br/>and training"] --> S6["6–7 · ONNX graph,<br/>finalize(), check"] --> S8["8–9 · Validate,<br/>model card, register"]
```

All commands run from `model-template/`, with the Python environment from chapter 2.7.

## Step 1 · Write down the question and the baseline

> *Where will the tank level be in 30 minutes?* The operator sees a low tank coming before the PLC's
> level bands act, and SPECTRAL can plan pumping.

Decide what "good" means **before** you train. Here the baseline is the naive forecast: *the
level stays where it is*. A model that cannot beat it is not worth registering. For a leak
classifier, the baseline is the PLC's own alarms in the `alarms` column.

## Step 2 · Write the spec

Copy `spectral_model.template.yaml` into a new folder and fill it in:

```yaml
contract: spectral-sidecar-onnx/1
model:
  id: aqua.t1-level-forecast
  version: 0.1.0
  name: Tank T1 level, 30 min ahead
  task: regression
  model_class: DataDriven
  input_basis: Simulated
  may_default: false
  owner: SPECTRAL-AQUA data science
  citation: ""
  intended_use: Forecasts the level of elevated tank T1 30 minutes ahead ...
  limitations: Trained on the simulator only (default 3-DMA network, AUTO pump station) ...
data:
  daf_schema: daf-water/1
  sample_period_s: 60        # one value per process minute
  window: 15                 # the last 15 minutes
  max_gap_s: 300
features:
  - {tag: T1.LT01.Level, unit: "%"}
  - {tag: PS1.FT01.Flow, unit: m3/h}       # pump station flow into the tank
  - {tag: DMA1.FT01.Flow, unit: m3/h}      # demand out of the tank ...
  - {tag: DMA2.FT01.Flow, unit: m3/h}
  - {tag: DMA3.FT01.Flow, unit: m3/h}
outputs:
  targets:
    - {tag: T1.LT01.Level, unit: "%", horizon_s: 1800}
```

Tips:
- Choose `sample_period_s` from how fast the thing you predict changes. A tank changes over
  minutes, so 60 s is enough; a burst shows in seconds.
- Choose `window` from how much history a person would look at. Here that is 15 minutes.
- Pick features you can **explain**. Water into the tank minus water out of the tank decides the
  level, so those are the features.

## Step 3 · Build windows and labels

```python
spec = contract.load_spec("spectral_model.yaml")
feats, d = contract.feature_names(spec), spec["data"]
target = spec["outputs"]["targets"][0]
P, W, H = d["sample_period_s"], d["window"], target["horizon_s"]

df = lake.load_signals(lake_dir, columns=feats)
w = lake.make_windows(df, feats, W, P, d["max_gap_s"])          # x [N, 15, 5], newest last

# label: the target tag H seconds after the newest sample of each window, on the same grid
grid = lake.resample(df, [target["tag"]], P, d["max_gap_s"])
future = {(r, t): v for r, t, v in zip(grid.run_id, grid.process_time_s, grid[target["tag"]])}
y = np.array([future.get((r, t + H), np.nan) for r, t in zip(w.run_id, w.end_time)])
keep = np.isfinite(y)                     # the last 30 min of a run have no future: drop them
```

Two rules:
- Build windows **only** with `lake.make_windows`. The sidecar uses the same rules, so what you
  train on is what the model will see live.
- Look up the future value **inside the same run** (`(run_id, time)` as the key). A label must
  never come from another run.

## Step 4 · Split by time

```python
train = np.zeros(len(X), bool)
for rid in set(run_id):
    idx = np.flatnonzero(run_id == rid)
    train[idx[: int(len(idx) * 0.7)]] = True     # first 70 % of every run trains, the rest tests
```

Never split at random. Neighbouring windows share 14 of their 15 minutes, so a random split puts
nearly the same window in train and test, and the score looks far better than it is. With
several runs, holding out whole runs is even better.

## Step 5 · Features and training

The physics is a mass balance: the level changes with *inflow minus outflow*. So the model learns
the **change** of level from two features:

```python
def features(x):
    """[N, W, F] -> [N, 2]: level slope (%/sample) and flow balance (m3/h) at the newest sample."""
    slope = (x[:, -1, LVL] - x[:, -1 - 5, LVL]) / 5
    balance = x[:, -1, PS] - x[:, -1, DMA].sum(axis=1)       # PS1 flow - (DMA1 + DMA2 + DMA3)
    return np.stack([slope, balance], axis=1)

now = X[:, -1, LVL]
reg = LinearRegression().fit(features(X[train]), (y - now)[train])
pred = now[~train] + reg.predict(features(X[~train]))
```

Run it:

```bash
python examples/t1_level_forecast/train.py --lake sample-data/daf
```
```
871 windows with a known future (0 not scorable, 30 without a future)
coefficients: slope x-0.05, flow balance x0.0349 %/(m3/h), intercept 0.130 %
test MAE 0.69 %  (naive 'no change' forecast: 1.21 %)  on 262 windows
wrote ...\t1_level_forecast.onnx (ONNX output checked against the Python model)
```

The model's error is **0.69 %** of the tank level, against **1.21 %** for the naive forecast:
**43 % lower**.

The coefficient can be checked against physics:
- 1 m³/h of surplus for 30 minutes is 0.5 m³.
- In the 1 200 m³ tank, that is 0.042 % of the level.
- The model learned 0.035, close to that. It is a little lower because the balance does not stay
  constant for the whole 30 minutes.

A model whose numbers you can explain is easier to trust, and easier to defend when SPECTRAL shows
it to an operator.

![Measured tank level and the forecast made 30 minutes earlier](images/t1-forecast.png)

*Blue: the measured level. Red: what the model forecast 30 minutes before. The grey area is the
held-out test period. The jumps in the red line are moments when the pumps start or stop: the
model cannot know about a pump start that has not happened yet.*

**What we tried first, and why it was worse:** a gradient-boosted forest and a ridge regression,
both on all 75 raw window values, scored 1.9 % and 4.5 %. Both are *worse* than the naive
forecast, because 15 hours of data are not enough to learn the mass balance from scratch.
Physical features beat a bigger model here. Always compare against the baseline.

## Step 6 · Put the model, features included, into the ONNX graph

The sidecar sends `x [N, 15, 5]` in raw units, so the slope, the balance and "level now + change"
must be computed in the graph. Here every step is linear in `x`. So the whole model folds into one
weight per input value, and the graph is a reshape, one matrix product and one addition:

```python
wv = np.zeros((W, F))                                   # one weight per input value
wv[-1, LVL] += 1 + reg.coef_[0] / 5                     # level now (+ its part of the slope)
wv[-1 - 5, LVL] -= reg.coef_[0] / 5                     # level 5 min ago (slope)
wv[-1, PS] += reg.coef_[1]                              # + c * inflow
wv[-1, DMA] -= reg.coef_[1]                             # - c * outflow of each DMA

graph = helper.make_graph(
    [helper.make_node("Reshape", ["x", "flat"], ["xf"]),
     helper.make_node("MatMul", ["xf", "w"], ["xw"]),
     helper.make_node("Add", ["xw", "c0"], ["y"]),
     helper.make_node("Mul", ["y", "zero"], ["y0"]),
     helper.make_node("Add", ["y0", "train_var"], ["y_var"])],   # constant variance
    "t1_level_forecast",
    [helper.make_tensor_value_info("x", TensorProto.FLOAT, ["N", W, F])],
    [helper.make_tensor_value_info("y", TensorProto.FLOAT, ["N", 1]),
     helper.make_tensor_value_info("y_var", TensorProto.FLOAT, ["N", 1])],
    [...initializers: flat shape, w, c0, zero, train_var...])
```

`y_var` is optional. Without it the registry marks the model "no UQ" (no uncertainty). The
variance of the training residuals is the simplest honest estimate.

**With other libraries**, the same idea:

| Library | How to get `x [N, W, F]` in front |
|---|---|
| scikit-learn, XGBoost, LightGBM | train on `x.reshape(N, -1)`, export with `skl2onnx` / `onnxmltools`, then `contract.flatten_window_input(onx, W, F)` (the S-17 example). Put feature code in a sklearn `Pipeline`, or as extra ONNX nodes in front. |
| PyTorch | take `x` as `[N, W, F]` in `forward()`, put scaling and features there, and export (below) |
| Hand-written (this tutorial) | `onnx.helper`: Slice, Sub, ReduceMean, MatMul, ... |

```python
# PyTorch
model.eval()
torch.onnx.export(model, torch.zeros(1, W, F), "my_model.onnx", input_names=["x"],
                  output_names=["y"], dynamic_axes={"x": {0: "N"}, "y": {0: "N"}}, opset_version=17)
onx = onnx.load("my_model.onnx")
```

## Step 7 · finalize() and check against Python

```python
training = {"lake_runs": sorted(set(run_id)), "windows": int(len(X)), "split": "time, last 30% of each run",
            "algorithm": "...", "metrics_test": {"mae_pct": mae, "mae_naive_pct": mae_naive}}
path = contract.finalize(onx, spec, training, "t1_level_forecast.onnx")

got = ort.InferenceSession(path).run(["y"], {"x": X[~train].astype(np.float32)})[0][:, 0]
assert np.allclose(got, pred, atol=1e-2)       # the ONNX file gives the Python model's answers
```

`finalize()` writes the metadata from the spec and the training record. Always compare the ONNX
output with your Python model: a wrong axis order (time-major vs feature-major) passes every
format check but gives wrong numbers.

## Step 8 · Validate

```bash
python -m spectral_sdk validate examples/t1_level_forecast/t1_level_forecast.onnx --lake sample-data/daf
```
```
PASS  input x float32 [N, W, F]      [('x', 'tensor(float)', ['N', 15, 5])] expected W=15 F=5
PASS  required outputs               have ['y', 'y_var'], need ['y']
PASS  features exist in DAF (units)  5 features
PASS  y [N, T] float32 (random)      (64, 1)
PASS  y_var [N, T] >= 0 (random)
PASS  latency p99 (batch 1)          0.01 ms (max 20.0 ms)
PASS  real windows from the lake     901 windows, 0 not scorable (gaps)
...
RESULT: PASS (spectral-sidecar-onnx/1)
```

## Step 9 · Model card and registration

Fill in [`MODEL_CARD.template.md`](../../model-template/MODEL_CARD.template.md). The tutorial's
card is [`examples/t1_level_forecast/README.md`](../../model-template/examples/t1_level_forecast/README.md).
Be precise about the **limits**. This model is not valid:
- with the pump station in MANUAL or OFF;
- during a burst, which breaks the balance;
- on a network with other DMAs, because the features name DMA1–DMA3.

Then register the three files (chapter 5.7).

## Train on your own recordings

1. Run the twin (`start.bat`). Check that the recorder tile says **Recording**.
2. Make the data you need:
   - **regression or anomaly models:** let it run at ×60 for a few process days, and change
     the clock and the modes now and then, so the data covers more situations;
   - **classifiers:** run a fault campaign (chapter 4.3), for example
     `python scripts/daf_campaign.py --hours 48 --time-scale 120 --seed 7`.
3. Check what you have: `python -m spectral_sdk lake ../data/daf`.
4. Train on it: `python examples/t1_level_forecast/train.py --lake ../data/daf`.
5. Validate against the same lake: `python -m spectral_sdk validate <model>.onnx --lake ../data/daf`.

More runs on different days beat a bigger model. If you change the network (Network setup), the
new data is in new runs with a new network fingerprint. Train per network, or make features that
do not depend on DMA names.

## Checklist for your own model

| | Check |
|---|---|
| ☐ | The question, the target and the **baseline** are written down before training |
| ☐ | `spectral_model.yaml` filled in; tag names and units copied from `lake.tag_units()` |
| ☐ | Windows only from `lake.make_windows`; labels looked up inside the same run |
| ☐ | Split by time or by run, never at random |
| ☐ | The model beats the baseline on the held-out part |
| ☐ | Every scaling and feature is **inside** the ONNX graph; input `x [N, W, F]` in raw DAF units |
| ☐ | `finalize()` called; the ONNX output equals the Python output |
| ☐ | `python -m spectral_sdk validate ... --lake ...` says **PASS** |
| ☐ | Model card with intended use, honesty labels and limits |
| ☐ | Version bumped for any change to the graph or the spec |

## Ideas for next models

| Model | Task | Features | Label |
|---|---|---|---|
| Night-flow leak detector per DMA | anomaly | DMA inflow at 02:00–04:00 vs the previous nights, pressure | `label.leak` (sim), repair work orders (site) |
| Pressure transmitter fault vs real pressure drop | classification | the DMA's pressure and flow, its neighbours' pressure | `label.pressureSensorFault*` |
| Chlorine decay at the DMA | regression | plant Cl, dose, tank level (water age), DMA flow | `DMA*.AIT01.Cl` 1–3 h ahead |
| Filter backwash need | regression | head loss and turbidity trend of each filter | head loss at the next backwash |
| Pump health | anomaly | pump running, flow, discharge pressure at the same duty | `label.pumpFault*` |

Next: [7. Reference](07-reference.md).
