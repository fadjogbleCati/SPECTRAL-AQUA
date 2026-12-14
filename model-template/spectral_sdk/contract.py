"""Packaging a trained model as a SPECTRAL sidecar ONNX file, and validating it
(CONTRACT.md, spectral-sidecar-onnx/1)."""
from __future__ import annotations

import datetime as dt
import json
import os
import platform
import re
import time

import numpy as np
import onnx
import yaml
from onnx import TensorProto, helper

CONTRACT = "spectral-sidecar-onnx/1"
TASKS = {"classification", "anomaly", "regression"}
MODEL_CLASSES = {"Physics", "Empirical", "Heuristic", "DataDriven"}
INPUT_BASIS_KNOWN = {"Simulated", "Representative", "Measured"}     # confirm against SPECTRAL's InputBasis enum
REQUIRED_META = ["spectral.contract", "spectral.model_id", "spectral.version", "spectral.task",
                 "spectral.model_class", "spectral.input_basis", "spectral.may_default", "spectral.advisory",
                 "spectral.spec", "spectral.daf_schema", "spectral.training"]
MAX_BYTES = 50 * 1024 * 1024
LATENCY_P99_MS = 20.0


# ---- spec --------------------------------------------------------------------------------
def load_spec(path: str) -> dict:
    spec = yaml.safe_load(open(path, encoding="utf-8"))
    problems = check_spec(spec)
    if problems:
        raise ValueError("spec " + path + ":\n  " + "\n  ".join(problems))
    return spec


def check_spec(spec: dict) -> list[str]:
    p = []
    m, d, o = spec.get("model", {}), spec.get("data", {}), spec.get("outputs", {})
    if spec.get("contract") != CONTRACT:
        p.append(f"contract must be {CONTRACT}")
    if not re.fullmatch(r"[a-z0-9]+(\.[a-z0-9-]+)+", str(m.get("id", ""))):
        p.append("model.id must look like <domain>.<name>, lower case (e.g. aqua.s17-leak-classifier)")
    if not re.fullmatch(r"\d+\.\d+\.\d+", str(m.get("version", ""))):
        p.append("model.version must be semantic (1.2.3)")
    if m.get("task") not in TASKS:
        p.append(f"model.task must be one of {sorted(TASKS)}")
    if m.get("model_class") not in MODEL_CLASSES:
        p.append(f"model.model_class must be one of {sorted(MODEL_CLASSES)}")
    if not m.get("input_basis"):
        p.append("model.input_basis is required")
    for k in ("owner", "intended_use", "limitations"):
        if not m.get(k):
            p.append(f"model.{k} is required")
    for k in ("sample_period_s", "window", "max_gap_s", "daf_schema"):
        if d.get(k) in (None, ""):
            p.append(f"data.{k} is required")
    if not spec.get("features"):
        p.append("features: at least one")
    if m.get("task") == "classification" and len(o.get("classes", [])) < 2:
        p.append("outputs.classes: at least two for classification")
    if m.get("task") == "anomaly" and not 0 < float(o.get("threshold", -1)) < 1:
        p.append("outputs.threshold in (0, 1) for anomaly")
    if m.get("task") == "regression" and not o.get("targets"):
        p.append("outputs.targets required for regression")
    return p


def feature_names(spec: dict) -> list[str]:
    return [f["tag"] for f in spec["features"]]


# ---- packaging ---------------------------------------------------------------------------
def flatten_window_input(model: onnx.ModelProto, window: int, n_features: int) -> onnx.ModelProto:
    """For models trained on 2-D tables (scikit-learn, XGBoost, ...): puts the contract input
    x [N, W, F] in front and reshapes it to [N, W*F] (time-major: all features of the oldest
    sample first), which is what np.reshape(x, (N, -1)) gives in training."""
    inner = model.graph.input[0].name
    opset = next(o.version for o in model.opset_import if o.domain in ("", "ai.onnx"))
    pre = helper.make_model(
        helper.make_graph(
            [helper.make_node("Reshape", ["x", "flat_shape"], ["x_flat"])],
            "flatten_window",
            [helper.make_tensor_value_info("x", TensorProto.FLOAT, ["N", window, n_features])],
            [helper.make_tensor_value_info("x_flat", TensorProto.FLOAT, ["N", window * n_features])],
            [helper.make_tensor("flat_shape", TensorProto.INT64, [2], [-1, window * n_features])]),
        opset_imports=list(model.opset_import), ir_version=model.ir_version)
    return onnx.compose.merge_models(pre, model, io_map=[("x_flat", inner)])


def finalize(model: onnx.ModelProto, spec: dict, training: dict, path: str,
             rename_outputs: dict[str, str] | None = None) -> str:
    """Renames outputs to the contract names, writes the spectral.* metadata from the spec and
    saves the model. `training` = what the model was trained on and how well it does."""
    if rename_outputs:
        g = model.graph
        for out in g.output:
            if out.name in rename_outputs:
                new = rename_outputs[out.name]
                g.node.append(helper.make_node("Identity", [out.name], [new]))
                out.name = new
    m = spec["model"]
    meta = {
        "spectral.contract": CONTRACT, "spectral.model_id": m["id"], "spectral.version": str(m["version"]),
        "spectral.task": m["task"], "spectral.model_class": m["model_class"], "spectral.input_basis": m["input_basis"],
        "spectral.may_default": str(bool(m.get("may_default", False))).lower(), "spectral.advisory": "true",
        "spectral.spec": json.dumps(spec, default=str), "spectral.daf_schema": spec["data"]["daf_schema"],
        "spectral.training": json.dumps({**training, "created_utc": dt.datetime.now(dt.UTC).isoformat(timespec="seconds"),
                                         "python": platform.python_version(), "onnx": onnx.__version__}, default=str),
    }
    del model.metadata_props[:]
    for k, v in meta.items():
        model.metadata_props.append(onnx.StringStringEntryProto(key=k, value=v))
    model.producer_name = "spectral_sdk"
    model.model_version = int(m["version"].split(".")[0]) * 10000 + int(m["version"].split(".")[1]) * 100 + int(m["version"].split(".")[2])
    model.doc_string = f"{m.get('name', m['id'])} - {m['intended_use']}"
    onnx.checker.check_model(model, full_check=True)
    onnx.save(model, path)
    return path


# ---- validation --------------------------------------------------------------------------
class Report:
    def __init__(self):
        self.items: list[tuple[str, str, str]] = []

    def add(self, ok, name, detail=""):
        status = "WARN" if isinstance(ok, str) and ok == "warn" else "PASS" if bool(ok) else "FAIL"
        self.items.append((status, name, str(detail)))

    @property
    def ok(self):
        return all(s != "FAIL" for s, _, _ in self.items)

    def text(self):
        w = max(len(n) for _, n, _ in self.items)
        lines = [f"{s:4s}  {n:{w}s}  {d}" for s, n, d in self.items]
        return "\n".join(lines + [f"\nRESULT: {'PASS' if self.ok else 'FAIL'} ({CONTRACT})"])


def validate(path: str, lake: str | None = None, max_windows: int = 2000) -> Report:
    import onnxruntime as ort
    r = Report()
    size = os.path.getsize(path)
    r.add(size <= MAX_BYTES, "file size", f"{size / 1024:.0f} KiB (max {MAX_BYTES // 2**20} MiB)")
    model = onnx.load(path, load_external_data=False)
    try:
        onnx.checker.check_model(model, full_check=True); r.add(True, "onnx checker")
    except Exception as e:  # noqa: BLE001
        r.add(False, "onnx checker", e)
    ext = [t.name for t in model.graph.initializer if t.data_location == TensorProto.EXTERNAL]
    r.add(not ext, "no external data", ", ".join(ext))
    ops = {o.domain or "ai.onnx": o.version for o in model.opset_import}
    bad_dom = [d for d in ops if d not in ("ai.onnx", "ai.onnx.ml")]
    r.add(not bad_dom and 13 <= ops.get("ai.onnx", 0) <= 21 and ops.get("ai.onnx.ml", 0) <= 3, "opsets", ops)

    meta = {p.key: p.value for p in model.metadata_props}
    missing = [k for k in REQUIRED_META if k not in meta]
    r.add(not missing, "metadata keys", "missing: " + ", ".join(missing) if missing else f"{len(REQUIRED_META)} present")
    if missing:
        return r
    r.add(meta["spectral.contract"] == CONTRACT, "spectral.contract", meta["spectral.contract"])
    r.add(meta["spectral.advisory"] == "true", "spectral.advisory", meta["spectral.advisory"])
    r.add(meta["spectral.model_class"] in MODEL_CLASSES, "spectral.model_class", meta["spectral.model_class"])
    r.add(True if meta["spectral.input_basis"] in INPUT_BASIS_KNOWN else "warn", "spectral.input_basis",
          meta["spectral.input_basis"] + ("" if meta["spectral.input_basis"] in INPUT_BASIS_KNOWN else " (not a known value)"))
    try:
        spec = json.loads(meta["spectral.spec"]); json.loads(meta["spectral.training"])
        problems = check_spec(spec)
        r.add(not problems, "spectral.spec", "; ".join(problems) or f"{spec['model']['id']} {spec['model']['version']}")
    except Exception as e:  # noqa: BLE001
        r.add(False, "spec / training JSON", e)
        return r
    task, W, F = spec["model"]["task"], int(spec["data"]["window"]), len(spec["features"])
    r.add(meta["spectral.task"] == task and meta["spectral.model_id"] == spec["model"]["id"]
          and meta["spectral.version"] == str(spec["model"]["version"]), "metadata matches spec")

    sess = ort.InferenceSession(path, providers=["CPUExecutionProvider"])
    ins = sess.get_inputs()
    shape = ins[0].shape if ins else None
    in_ok = (len(ins) == 1 and ins[0].name == "x" and ins[0].type == "tensor(float)" and len(shape) == 3
             and not isinstance(shape[0], int) and shape[1] == W and shape[2] == F)
    r.add(in_ok, "input x float32 [N, W, F]", f"{[(i.name, i.type, i.shape) for i in ins]} expected W={W} F={F}")
    outs = {o.name: o for o in sess.get_outputs()}
    need = {"classification": ["probabilities"], "anomaly": ["score"], "regression": ["y"]}[task]
    r.add(all(n in outs for n in need), "required outputs", f"have {list(outs)}, need {need}")
    if not in_ok or not all(n in outs for n in need):
        return r

    # tags and units against the lake's tag dictionary
    if lake:
        from .lake import CONTEXT_COLUMNS, tag_units
        units = {**tag_units(lake), **CONTEXT_COLUMNS}
        unknown = [f["tag"] for f in spec["features"] if f["tag"] not in units]
        wrong = [f"{f['tag']} {f.get('unit')}!={units[f['tag']]}" for f in spec["features"]
                 if f["tag"] in units and f.get("unit") is not None and f.get("unit") != units[f["tag"]]]
        r.add(not unknown and not wrong, "features exist in DAF (units)", "; ".join(unknown + wrong) or f"{F} features")

    # random windows around plausible magnitudes: finite, shapes, determinism, latency
    rng = np.random.default_rng(0)
    x = (rng.normal(1.0, 0.5, (64, W, F)) * rng.uniform(0.1, 50, F)).astype(np.float32)
    o1 = sess.run(None, {"x": x}); o2 = sess.run(None, {"x": x})
    named = dict(zip(outs, o1))
    _check_outputs(r, named, task, spec, 64, "random")
    r.add(all(np.array_equal(a, b) for a, b in zip(o1, o2)), "deterministic")
    lat = []
    for i in range(200):
        t = time.perf_counter(); sess.run(None, {"x": x[i % 64: i % 64 + 1]}); lat.append((time.perf_counter() - t) * 1000)
    p99 = float(np.percentile(lat, 99))
    r.add(p99 <= LATENCY_P99_MS, "latency p99 (batch 1)", f"{p99:.2f} ms (max {LATENCY_P99_MS} ms)")

    if lake:   # replay real windows built by the reference window builder
        from .lake import load_signals, make_windows
        d = spec["data"]
        feats = feature_names(spec)
        lab = spec["outputs"].get("label_column")
        df = load_signals(lake, columns=feats + ([lab] if lab else []))
        wins = make_windows(df, feats, W, d["sample_period_s"], d["max_gap_s"], label=lab,
                            label_map={c: i for i, c in enumerate(spec["outputs"].get("classes", []))} if lab and task == "classification" else None)
        r.add(len(wins.x) > 0, "real windows from the lake", f"{len(wins.x)} windows, {wins.dropped} not scorable (gaps)")
        if len(wins.x):
            sel = wins.x[np.linspace(0, len(wins.x) - 1, min(max_windows, len(wins.x))).astype(int)]
            named = dict(zip(outs, sess.run(None, {"x": sel})))
            _check_outputs(r, named, task, spec, len(sel), "lake")
            if lab and task == "classification":
                idx = np.linspace(0, len(wins.x) - 1, min(max_windows, len(wins.x))).astype(int)
                acc = float((named["probabilities"].argmax(1) == wins.y[idx]).mean())
                r.add(True, "lake accuracy (info; includes training data)", f"{acc:.3f} on {len(idx)} windows")
    return r


def _check_outputs(r: Report, o: dict, task: str, spec: dict, n: int, what: str):
    fin = all(np.isfinite(np.asarray(v, dtype=np.float64)).all() for v in o.values())
    r.add(fin, f"outputs finite ({what})")
    if task == "classification":
        p = o["probabilities"]; C = len(spec["outputs"]["classes"])
        r.add(p.shape == (n, C) and p.dtype == np.float32, f"probabilities [N, C] float32 ({what})", f"{p.shape} {p.dtype}, C={C}")
        r.add(bool(np.allclose(p.sum(1), 1, atol=1e-4)) and (p >= 0).all(), f"probabilities sum to 1 ({what})")
        if "label" in o:
            r.add(o["label"].shape == (n,) and o["label"].dtype == np.int64 and o["label"].min() >= 0
                  and o["label"].max() < C, f"label int64 index ({what})")
    elif task == "anomaly":
        s = o["score"]
        r.add(s.shape == (n,) and s.dtype == np.float32 and (s >= 0).all() and (s <= 1).all(), f"score [N] in [0,1] ({what})")
    else:
        T = len(spec["outputs"]["targets"]); y = o["y"]
        r.add(y.shape == (n, T) and y.dtype == np.float32, f"y [N, T] float32 ({what})", y.shape)
        if "y_var" in o:
            r.add(o["y_var"].shape == (n, T) and (o["y_var"] >= 0).all(), f"y_var [N, T] >= 0 ({what})")
        else:
            r.add("warn", "y_var", "absent: registry will mark the model 'no UQ'")
