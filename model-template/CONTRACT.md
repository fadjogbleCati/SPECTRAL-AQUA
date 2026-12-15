# SPECTRAL sidecar ONNX contract — `spectral-sidecar-onnx/1`

This is the contract a model must meet before it can be registered in SPECTRAL and served by a
model sidecar. It applies to the **DataDriven** models that work on DAF time series: detectors,
classifiers, soft sensors and short-horizon forecasts.

Physics and Empirical models are not covered: the WNTR hydraulics, the estimator (EKF/EnKF,
particle filter) and the optimiser stay Python HTTP sidecars on the SPECTRAL sidecar kit. The
GNN surrogate needs a graph contract of its own (see the last section).

`spectral_sdk validate` checks every rule marked **[checked]**.

## 1. File

- **ONNX file:**
  - one self-contained `.onnx` file, no external data, at most 50 MB [checked];
  - opset `ai.onnx` between 13 and 21, plus `ai.onnx.ml` at most 3; no custom operators or
    domains [checked];
  - it runs on `onnxruntime` CPU [checked];
  - it is deterministic: two runs on the same input give the same output [checked];
  - latency: p99 of at most 20 ms for one window on one CPU core [checked, reported].
- **Preprocessing:** all of it lives inside the graph (scaling, encoding, derived features). The
  sidecar feeds raw engineering units and runs no Python code of the data scientist.

## 2. Input

Exactly one input, named **`x`**, `float32`, shape **`[N, W, F]`** [checked]:

| Axis | Meaning |
|---|---|
| `N` | Batch. It must be dynamic: the sidecar sends 1 live window, or many on replay. |
| `W` | `data.window` samples. `x[:, -1, :]` is the newest sample, `x[:, 0, :]` the oldest. |
| `F` | `len(features)`, in the order listed in the spec |

Each feature is either:
- a DAF tag, named exactly as the DAF names it (for example `DMA3.FT01.Flow`), in the unit of the DAF tag dictionary [checked against `runs/*.json`]; or
- a context column: `hour` (process clock, 0–24 h).

A model with no time window uses `W = 1`.

## 3. How the sidecar builds a window

`spectral_sdk/lake.py` is the reference implementation. Training uses it, and the SPECTRAL
sidecar implements the same rules:

1. **Timeline:** samples are taken on the plant's **process time** (`process_time_s`) every
   `data.sample_period_s`. Each grid point takes the newest value at or before it.
2. **Bad values:** a value whose tag is listed in `bad_tags` (quality not good) counts as missing.
3. **Gaps:** a missing value is forward-filled from the last good value, for at most `data.max_gap_s`.
   The same limit applies to missing rows (recorder paused, PLC offline inside a run): a sample
   older than `data.max_gap_s` at a grid point is not reused.
   If it is still missing, the window is **not scored**: the sidecar reports
   `insufficient-data` and never sends NaN to the model.
4. **Runs:** a window never spans two runs (`run_id`); a run is one continuous PLC session.

## 4. Outputs (by `model.task`) [checked]

| Task | Outputs | Notes |
|---|---|---|
| `classification` | `probabilities` float32 `[N, C]`; optional `label` int64 `[N]` | `C = len(outputs.classes)`. Rows sum to 1. `label` is the index into `classes`. |
| `anomaly` | `score` float32 `[N]` in [0, 1] | `outputs.threshold` is the alert level |
| `regression` | `y` float32 `[N, T]`; optional `y_var` float32 `[N, T]` | `T = len(outputs.targets)`, each target in its DAF unit. `y_var` (variance) feeds SPECTRAL's uncertainty quantifier; without it the registry marks the model "no UQ". |

Every output is finite for every valid window [checked on random and, with `--lake`, on real data].

## 5. Metadata (`metadata_props`) [checked]

| Key | Content |
|---|---|
| `spectral.contract` | `spectral-sidecar-onnx/1` |
| `spectral.model_id` | Stable id, `<domain>.<name>`, for example `aqua.s17-leak-classifier` |
| `spectral.version` | Semantic version. A new version is needed for any change to the graph or the spec. |
| `spectral.task` | `classification` \| `anomaly` \| `regression` |
| `spectral.model_class` | SPECTRAL honesty label: `DataDriven` for anything trained on data |
| `spectral.input_basis` | What the training data was. For example: `Simulated` (this twin's simulator), `Representative` (a similar real system), `Measured` (this site). Confirm the exact values against SPECTRAL's `InputBasis` enum before registering. |
| `spectral.may_default` | `true` \| `false`: whether SPECTRAL may fall back to a default value when the model can't score |
| `spectral.advisory` | Always `true`. A model only advises. Any valve or pump action goes through SPECTRAL's Mode 4 / Mode 5 path, where the PLC checks it again. |
| `spectral.spec` | The full model spec as JSON: features, window, outputs, owner, citation, intended use, limitations |
| `spectral.daf_schema` | DAF schema the model was trained on, for example `daf-water/1` |
| `spectral.training` | JSON: runs, rows, date range, split, metrics, library versions, created (UTC), and the `networkHash` of the network topology the runs come from (in each run manifest). A model trained on one network is validated again before it runs on another. |

`spectral_sdk.finalize()` writes all of these from the spec. Nobody types them by hand.

## 6. Registration and life cycle

1. The data scientist trains the model, runs `finalize()`, and then runs
   `python -m spectral_sdk validate model.onnx --lake <lake>`. It must PASS.
2. The registration package goes to the SPECTRAL model registry. It contains:
   - `model.onnx`;
   - the validator report (`model.validation.json`);
   - the model card (`README.md` or `model_card.md`).
3. SPECTRAL runs it in **shadow mode** first: it scores live data and is logged, but nothing is
   shown to operators. Drift is checked against the training statistics.
4. An engineer promotes it to advisory. Its outputs appear with its honesty labels and are
   never acted on without the normal approval path.

## Not covered yet (proposals)

- **Graph models (GNN surrogate):** input `node_x [N, V, Fn]`, `edge_index` (a constant in the
  graph), output `node_y`. PyTorch Geometric scatter operators export to ONNX only partly, so
  this needs its own profile (`spectral-sidecar-onnx-graph/1`).
- **Stateful models** (RNN state carried between calls): not allowed in v1. Pass a longer window instead.
