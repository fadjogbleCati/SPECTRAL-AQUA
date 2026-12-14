"""Worked example: train the S-17 leak / burst classifier on the DAF Parquet lake and package
it for SPECTRAL.

    python train.py --lake ../../../data/daf          # writes s17_leak_classifier.onnx + report
    python -m spectral_sdk validate s17_leak_classifier.onnx --lake ../../../data/daf

Steps every model follows:
  1. read the spec (features, window, sample period, classes)
  2. build windows with the reference window builder (same rules as the live sidecar)
  3. split by TIME inside each run (no shuffling: neighbouring windows overlap)
  4. train, evaluate on the held-out tail
  5. export to ONNX with the contract input x [N, W, F] and outputs label / probabilities
  6. finalize(): contract metadata + training record, then validate
"""
import argparse
import os
import sys

import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, confusion_matrix
from skl2onnx import to_onnx

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", ".."))
from spectral_sdk import contract, lake  # noqa: E402

here = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument("--lake", default=os.path.join(here, "..", "..", "..", "data", "daf"))
ap.add_argument("--out", default=os.path.join(here, "s17_leak_classifier.onnx"))
ap.add_argument("--test-fraction", type=float, default=0.3)
a = ap.parse_args()

# 1-2. spec and windows
spec = contract.load_spec(os.path.join(here, "spectral_model.yaml"))
feats, d, classes = contract.feature_names(spec), spec["data"], spec["outputs"]["classes"]
label = spec["outputs"]["label_column"]
df = lake.load_signals(a.lake, columns=feats + [label])
w = lake.make_windows(df, feats, d["window"], d["sample_period_s"], d["max_gap_s"],
                      label=label, label_map={c: i for i, c in enumerate(classes)})
print(f"{len(w.x)} windows ({w.dropped} not scorable), runs: {sorted(set(w.run_id))}")
print("class counts:", {c: int((w.y == i).sum()) for i, c in enumerate(classes)})

# 3. time split per run: first (1 - f) of each run trains, the tail tests
train = np.zeros(len(w.x), bool)
for rid in set(w.run_id):
    idx = np.flatnonzero(w.run_id == rid)
    train[idx[: int(len(idx) * (1 - a.test_fraction))]] = True
missing = [c for i, c in enumerate(classes) if not (w.y[train] == i).any()]
if missing:   # the model must output one probability column per class in the spec
    sys.exit(f"no training windows for class(es) {missing}: record more data "
             "(scripts/daf_campaign.py) before training")
X = w.x.reshape(len(w.x), -1)           # time-major flatten, same as contract.flatten_window_input

# 4. train / evaluate
clf = RandomForestClassifier(n_estimators=150, max_depth=12, min_samples_leaf=3, class_weight="balanced",
                             random_state=0, n_jobs=-1).fit(X[train], w.y[train])
pred = clf.predict(X[~train])
labels = list(range(len(classes)))
report = classification_report(w.y[~train], pred, labels=labels, target_names=classes, zero_division=0, output_dict=True)
print(classification_report(w.y[~train], pred, labels=labels, target_names=classes, zero_division=0))
print("confusion (rows = truth):\n", confusion_matrix(w.y[~train], pred, labels=labels))

# 5. ONNX: the classifier on [N, W*F], then the contract input x [N, W, F] in front
onx = to_onnx(clf, X[:1].astype(np.float32), target_opset={"": 17, "ai.onnx.ml": 3},
              options={id(clf): {"zipmap": False}})
onx = contract.flatten_window_input(onx, d["window"], len(feats))

# 6. contract metadata + training record
training = {
    "lake_runs": sorted(set(w.run_id)), "windows": int(len(w.x)), "train_windows": int(train.sum()),
    "test_windows": int((~train).sum()), "split": f"time, last {a.test_fraction:.0%} of each run",
    "algorithm": "sklearn RandomForestClassifier(150 trees, depth 12, balanced)",
    "metrics_test": {c: {k: round(v, 4) for k, v in report[c].items()} for c in classes},
    "accuracy_test": round(report["accuracy"], 4),
}
path = contract.finalize(onx, spec, training, a.out, rename_outputs={})
print("wrote", path)
