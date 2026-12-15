"""Unit tests for the reference window builder (CONTRACT.md section 3) and the validator.
    python -m pytest tests -q        (from model-template/)"""
import json
import os
import sys

import numpy as np
import onnx
import pandas as pd
import pyarrow as pa
import pyarrow.parquet as pq
import pytest
from onnx import TensorProto, helper

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from spectral_sdk import contract, lake  # noqa: E402

SPEC = {
    "contract": contract.CONTRACT,
    "model": {"id": "aqua.test-model", "version": "1.0.0", "name": "test", "task": "anomaly",
              "model_class": "DataDriven", "input_basis": "Simulated", "may_default": False, "owner": "tests",
              "intended_use": "unit test", "limitations": "none"},
    "data": {"daf_schema": "daf-water/1", "sample_period_s": 10, "window": 3, "max_gap_s": 20},
    "features": [{"tag": "A.FT01.Flow", "unit": "m3/h"}, {"tag": "hour", "unit": "h"}],
    "outputs": {"threshold": 0.5},
}


def write_lake(root, rows, run="R1"):
    d = os.path.join(root, "signals", "date=2026-12-14"); os.makedirs(d, exist_ok=True)
    pq.write_table(pa.Table.from_pandas(pd.DataFrame(rows)), os.path.join(d, f"{run}_000000.parquet"))
    os.makedirs(os.path.join(root, "runs"), exist_ok=True)
    json.dump({"runId": run, "startedUtc": "2026-12-14T00:00:00Z", "tags": [{"tag": "A.FT01.Flow", "unit": "m3/h"}]},
              open(os.path.join(root, "runs", run + ".json"), "w"))
    # an in-progress file must be ignored
    open(os.path.join(d, f".{run}_999999.parquet.tmp"), "w").close()


def rows(run, n, t0=0.0, bad=(), nan=()):
    return [{"run_id": run, "time_utc": pd.Timestamp("2026-12-14", tz="UTC") + pd.Timedelta(seconds=i),
             "process_time_s": t0 + 10.0 * i, "hour": (t0 + 10.0 * i) / 3600,
             "A.FT01.Flow": np.nan if i in nan else float(i), "bad_tags": "A.FT01.Flow" if i in bad else ""}
            for i in range(n)]


def test_windows_newest_last_and_gap_rules(tmp_path):
    write_lake(tmp_path, rows("R1", 12, bad={4}, nan={8, 9, 10}))
    df = lake.load_signals(str(tmp_path))
    w = lake.make_windows(df, ["A.FT01.Flow", "hour"], 3, 10, 20)
    flows = [list(x[:, 0]) for x in w.x]
    assert flows[0] == [0, 1, 2]                     # oldest first, newest last
    assert [3, 3, 5] in flows                        # bad quality at 4 -> forward filled from 3
    assert [7, 7, 7] in flows                        # 8, 9 filled (gap 20 s = 2 samples) ...
    assert all(not (np.isnan(x).any()) for x in w.x)
    assert w.dropped == 2                            # ... 10 is a 3rd missing sample: the 2 windows holding it are dropped
    assert len(w.x) == 8


def test_windows_never_cross_runs(tmp_path):
    write_lake(tmp_path, rows("R1", 4), run="R1")
    write_lake(tmp_path, rows("R2", 4, t0=0.0), run="R2")
    df = lake.load_signals(str(tmp_path))
    w = lake.make_windows(df, ["A.FT01.Flow", "hour"], 3, 10, 20)
    assert len(w.x) == 4 and set(w.run_id) == {"R1", "R2"}   # 2 windows per run, none spanning both


def test_windows_skip_missing_rows(tmp_path):
    # recorder paused inside a run: rows 6..11 (60 s) are missing, longer than max_gap_s = 20
    write_lake(tmp_path, [r for r in rows("R1", 16) if not 6 <= int(r["process_time_s"] // 10) <= 11])
    df = lake.load_signals(str(tmp_path))
    w = lake.make_windows(df, ["A.FT01.Flow", "hour"], 3, 10, 20)
    flows = [list(x[:, 0]) for x in w.x]
    assert [5, 5, 5] in flows                        # 2 grid points inside max_gap_s reuse the last row
    assert all(f != [5, 5, 12] and f != [5, 12, 13] for f in flows)   # nothing spans the pause
    assert all(not np.isnan(x).any() for x in w.x)
    assert [12, 13, 14] in flows and w.dropped > 0


def anomaly_model(window, n_features, opset=17):
    """score = sigmoid(mean(x) - 5): a minimal contract-conforming graph."""
    g = helper.make_graph(
        [helper.make_node("ReduceMean", ["x"], ["m"], keepdims=0, axes=[1, 2]),
         helper.make_node("Sub", ["m", "five"], ["d"]), helper.make_node("Sigmoid", ["d"], ["score"])],
        "anomaly", [helper.make_tensor_value_info("x", TensorProto.FLOAT, ["N", window, n_features])],
        [helper.make_tensor_value_info("score", TensorProto.FLOAT, ["N"])],
        [helper.make_tensor("five", TensorProto.FLOAT, [], [5.0])])
    return helper.make_model(g, opset_imports=[helper.make_opsetid("", opset)])


def test_finalize_and_validate_pass(tmp_path):
    write_lake(tmp_path, rows("R1", 30))
    p = contract.finalize(anomaly_model(3, 2), SPEC, {"note": "unit test"}, str(tmp_path / "m.onnx"))
    rep = contract.validate(p, str(tmp_path))
    assert rep.ok, rep.text()


def test_validate_catches_wrong_window(tmp_path):
    write_lake(tmp_path, rows("R1", 30))
    p = contract.finalize(anomaly_model(4, 2), SPEC, {}, str(tmp_path / "m.onnx"))
    rep = contract.validate(p, str(tmp_path))
    assert not rep.ok and any(n.startswith("input x") and s == "FAIL" for s, n, _ in rep.items)


def test_spec_errors_are_reported():
    bad = json.loads(json.dumps(SPEC)); bad["model"]["id"] = "NoDomain"; bad["model"]["task"] = "magic"
    probs = contract.check_spec(bad)
    assert any("model.id" in p for p in probs) and any("model.task" in p for p in probs)


def test_flatten_window_input_is_time_major():
    inner = helper.make_model(helper.make_graph(
        [helper.make_node("Identity", ["t"], ["y"])], "id",
        [helper.make_tensor_value_info("t", TensorProto.FLOAT, ["N", 6])],
        [helper.make_tensor_value_info("y", TensorProto.FLOAT, ["N", 6])]), opset_imports=[helper.make_opsetid("", 17)])
    m = contract.flatten_window_input(inner, 3, 2)
    import onnxruntime as ort
    x = np.arange(12, dtype=np.float32).reshape(2, 3, 2)
    y = ort.InferenceSession(m.SerializeToString()).run(None, {"x": x})[0]
    assert np.array_equal(y, x.reshape(2, -1))
