"""Tutorial: forecast the tank T1 level 30 minutes ahead, trained on the DAF Parquet lake.

    python train.py --lake ../../sample-data/daf            # the sample lake shipped with the template
    python train.py --lake ../../../data/daf                # your own recordings
    python -m spectral_sdk validate examples/t1_level_forecast/t1_level_forecast.onnx --lake sample-data/daf

A regression model: the label is the future value of a recorded tag, so it needs no simulator
labels (label.*) and the same recipe works on measured data. Walkthrough:
docs/guide/06-build-your-own-model.md.

The model is deliberately small and physical: the tank level in 30 min is the level now, plus
a multiple of its recent slope, plus a multiple of the flow balance (pump-station flow in minus
DMA demand out). Both features are linear in the window, so the whole model is one weight per
input value and exports to ONNX as a single MatMul + Add.
"""
import argparse
import os
import sys

import numpy as np
from onnx import TensorProto, helper
from sklearn.linear_model import LinearRegression

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", ".."))
from spectral_sdk import contract, lake  # noqa: E402

here = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument("--lake", default=os.path.join(here, "..", "..", "sample-data", "daf"))
ap.add_argument("--out", default=os.path.join(here, "t1_level_forecast.onnx"))
ap.add_argument("--test-fraction", type=float, default=0.3)
a = ap.parse_args()

# 1. the spec: features, window, sample period, target
spec = contract.load_spec(os.path.join(here, "spectral_model.yaml"))
feats, d = contract.feature_names(spec), spec["data"]
target = spec["outputs"]["targets"][0]
P, W, H, F = d["sample_period_s"], d["window"], target["horizon_s"], len(feats)
LVL, PS = feats.index("T1.LT01.Level"), feats.index("PS1.FT01.Flow")
DMA = [i for i, f in enumerate(feats) if f.startswith("DMA") and f.endswith(".FT01.Flow")]
LAG = 5                                         # slope over the last 5 samples (5 min)

# 2. windows with the reference builder (same rules as the live sidecar) ...
df = lake.load_signals(a.lake, columns=feats)
w = lake.make_windows(df, feats, W, P, d["max_gap_s"])
# ... and the label: the target tag H seconds after the newest sample, on the same grid
grid = lake.resample(df, [target["tag"]], P, d["max_gap_s"])
future = {(r, t): v for r, t, v in zip(grid.run_id, grid.process_time_s, grid[target["tag"]])}
y = np.array([future.get((r, t + H), np.nan) for r, t in zip(w.run_id, w.end_time)])
keep = np.isfinite(y)
X, y, run_id = w.x[keep].astype(np.float64), y[keep], w.run_id[keep]
print(f"{len(X)} windows with a known future ({w.dropped} not scorable, {int((~keep).sum())} without a future)")

# 3. split by time inside each run: the last part of every run is the test set
train = np.zeros(len(X), bool)
for rid in set(run_id):
    idx = np.flatnonzero(run_id == rid)
    train[idx[: int(len(idx) * (1 - a.test_fraction))]] = True


# 4. features, train, and compare with the naive forecast "the level stays where it is"
def features(x):
    """[N, W, F] -> [N, 2]: level slope (%/sample) and flow balance (m3/h) at the newest sample."""
    slope = (x[:, -1, LVL] - x[:, -1 - LAG, LVL]) / LAG
    balance = x[:, -1, PS] - x[:, -1, DMA].sum(axis=1)
    return np.stack([slope, balance], axis=1)


now = X[:, -1, LVL]
reg = LinearRegression().fit(features(X[train]), (y - now)[train])   # learn the CHANGE of level
pred = now[~train] + reg.predict(features(X[~train]))
mae = float(np.mean(np.abs(pred - y[~train])))
mae_naive = float(np.mean(np.abs(now[~train] - y[~train])))
var = float(np.var(now[train] + reg.predict(features(X[train])) - y[train]))
print(f"coefficients: slope x{reg.coef_[0]:.2f}, flow balance x{reg.coef_[1]:.4f} %/(m3/h), intercept {reg.intercept_:.3f} %")
print(f"test MAE {mae:.2f} %  (naive 'no change' forecast: {mae_naive:.2f} %)  on {int((~train).sum())} windows")

# 5. ONNX. y = now + c_s * slope + c_b * balance + c0 is linear in x, so fold it into one weight per
#    input value: y = reshape(x, [N, W*F]) @ wv + c0. Scaling and features live in the graph.
wv = np.zeros((W, F))
wv[-1, LVL] += 1 + reg.coef_[0] / LAG
wv[-1 - LAG, LVL] -= reg.coef_[0] / LAG
wv[-1, PS] += reg.coef_[1]
wv[-1, DMA] -= reg.coef_[1]
graph = helper.make_graph(
    [helper.make_node("Reshape", ["x", "flat"], ["xf"]),
     helper.make_node("MatMul", ["xf", "w"], ["xw"]),
     helper.make_node("Add", ["xw", "c0"], ["y"]),
     helper.make_node("Mul", ["y", "zero"], ["y0"]),
     helper.make_node("Add", ["y0", "train_var"], ["y_var"])],      # constant variance: simple, honest UQ
    "t1_level_forecast",
    [helper.make_tensor_value_info("x", TensorProto.FLOAT, ["N", W, F])],
    [helper.make_tensor_value_info("y", TensorProto.FLOAT, ["N", 1]),
     helper.make_tensor_value_info("y_var", TensorProto.FLOAT, ["N", 1])],
    [helper.make_tensor("flat", TensorProto.INT64, [2], [-1, W * F]),
     helper.make_tensor("w", TensorProto.FLOAT, [W * F, 1], wv.reshape(-1).tolist()),
     helper.make_tensor("c0", TensorProto.FLOAT, [1], [float(reg.intercept_)]),
     helper.make_tensor("zero", TensorProto.FLOAT, [], [0.0]),
     helper.make_tensor("train_var", TensorProto.FLOAT, [], [var])])
onx = helper.make_model(graph, opset_imports=[helper.make_opsetid("", 17)], ir_version=9)

# 6. contract metadata + training record, then save
training = {
    "lake_runs": sorted(set(run_id)), "windows": int(len(X)), "train_windows": int(train.sum()),
    "test_windows": int((~train).sum()), "split": f"time, last {a.test_fraction:.0%} of each run",
    "algorithm": "linear regression of the 30-min level change on level slope and flow balance",
    "coefficients": {"slope": round(float(reg.coef_[0]), 4), "balance": round(float(reg.coef_[1]), 6),
                     "intercept": round(float(reg.intercept_), 4)},
    "metrics_test": {"mae_pct": round(mae, 3), "mae_naive_pct": round(mae_naive, 3)},
    "y_var": "constant: variance of the training residuals",
}
path = contract.finalize(onx, spec, training, a.out)

# check: the ONNX file gives the same forecast as the Python model
import onnxruntime as ort  # noqa: E402
got = ort.InferenceSession(path, providers=["CPUExecutionProvider"]).run(["y"], {"x": X[~train].astype(np.float32)})[0][:, 0]
assert np.allclose(got, pred, atol=1e-2), "ONNX and Python disagree"
print("wrote", path, "(ONNX output checked against the Python model)")
