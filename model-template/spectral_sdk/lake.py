"""Reading the DAF Parquet lake, and the reference window builder (CONTRACT.md section 3).

The gateway's DafRecorder writes:
    <root>/signals/date=YYYY-MM-DD/<run>_<hhmmss>.parquet   one row per PLC status sample
    <root>/events/date=YYYY-MM-DD/<run>_<hhmmss>.parquet    alarms, modes, commands, fault injections
    <root>/runs/<run>.json                                   tag dictionary (tag -> unit), run metadata
"""
from __future__ import annotations

import glob
import json
import os
from dataclasses import dataclass

import numpy as np
import pandas as pd
import pyarrow.dataset as ds

CONTEXT_COLUMNS = {"hour": "h"}          # non-tag features a model may use


def runs(root: str) -> list[dict]:
    """Run manifests (runs/*.json), oldest first."""
    out = [json.load(open(p, encoding="utf-8")) for p in glob.glob(os.path.join(root, "runs", "*.json"))]
    return sorted(out, key=lambda r: r["startedUtc"])


def tag_units(root: str) -> dict[str, str]:
    """Tag dictionary over all runs: tag -> unit (DAF spelling, e.g. 'm3/h', '[NTU]')."""
    units: dict[str, str] = {}
    for r in runs(root):
        for t in r["tags"]:
            units.setdefault(t["tag"], t.get("unit") or "")
    return units


def load_signals(root: str, columns: list[str] | None = None, run_ids: list[str] | None = None,
                 dates: tuple[str, str] | None = None) -> pd.DataFrame:
    """Signals table as pandas, reading only the columns asked for.

    columns: extra columns besides run_id, time_utc, process_time_s, bad_tags (None = all)
    run_ids: keep only these runs; dates: ('2026-12-01', '2026-12-31') on the date partition
    """
    d = ds.dataset(os.path.join(root, "signals"), format="parquet", partitioning="hive")
    base = ["run_id", "time_utc", "process_time_s", "bad_tags"]
    cols = None if columns is None else list(dict.fromkeys(base + [c for c in columns if c in d.schema.names]))
    filt = None
    if run_ids:
        filt = ds.field("run_id").isin(run_ids)
    if dates:
        f2 = (ds.field("date") >= dates[0]) & (ds.field("date") <= dates[1])
        filt = f2 if filt is None else filt & f2
    df = d.to_table(columns=cols, filter=filt).to_pandas()
    return df.sort_values(["run_id", "process_time_s"], kind="stable").reset_index(drop=True)


def load_events(root: str) -> pd.DataFrame:
    return ds.dataset(os.path.join(root, "events"), format="parquet", partitioning="hive").to_table().to_pandas()


@dataclass
class Windows:
    x: np.ndarray            # float32 [N, W, F]
    end_time: np.ndarray     # process time of the newest sample of each window
    run_id: np.ndarray
    y: np.ndarray | None     # label at the newest sample (if a label column was asked for)
    dropped: int             # windows not scored (gap longer than max_gap_s)


def resample(df: pd.DataFrame, features: list[str], period_s: float, max_gap_s: float,
             extra: list[str] = ()) -> pd.DataFrame:
    """Rules 1-3 of CONTRACT.md section 3, per run: newest value at or before each grid point,
    bad quality -> missing, forward fill up to max_gap_s."""
    parts = []
    for rid, g in df.groupby("run_id", sort=False):
        g = g.copy()
        if "bad_tags" in g:                                   # rule 2
            bad = [set(s.split(",")) if s else () for s in g["bad_tags"].fillna("")]
            for tag in features:
                if tag in g:
                    g.loc[np.array([tag in b for b in bad], dtype=bool), tag] = np.nan
        t0, t1 = g["process_time_s"].iloc[0], g["process_time_s"].iloc[-1]
        grid = np.arange(np.ceil(t0 / period_s) * period_s, t1 + 1e-9, period_s)
        cols = list(dict.fromkeys(features + list(extra)))
        # last observation (row) at or before each grid point (rule 1) ...
        pt = g["process_time_s"].to_numpy()
        idx = np.searchsorted(pt, grid, side="right") - 1
        r = g[cols].iloc[idx].reset_index(drop=True)
        # ... and forward fill of missing values, limited to max_gap_s (rule 3). This covers
        # missing values and missing rows alike: a row older than max_gap_s at a grid point
        # (recorder paused, PLC offline inside a run) is not reused.
        stale = (grid - pt[idx]) > max_gap_s
        r.loc[stale, features] = np.nan
        limit = int(np.floor(max_gap_s / period_s))
        r[features] = r[features].ffill(limit=limit) if limit > 0 else r[features]
        r.loc[stale, features] = np.nan
        r.insert(0, "process_time_s", grid)
        r.insert(0, "run_id", rid)
        parts.append(r)
    return pd.concat(parts, ignore_index=True) if parts else pd.DataFrame()


def make_windows(df: pd.DataFrame, features: list[str], window: int, period_s: float, max_gap_s: float,
                 label: str | None = None, label_map: dict | None = None) -> Windows:
    """Windows [N, W, F] per CONTRACT.md section 3; never across runs (rule 4).
    Windows with any value still missing are dropped (the sidecar would answer insufficient-data)."""
    r = resample(df, features, period_s, max_gap_s, extra=[label] if label else [])
    xs, ts, rids, ys, dropped = [], [], [], [], 0
    for rid, g in r.groupby("run_id", sort=False):
        v = g[features].to_numpy(dtype=np.float64)
        n = len(g) - window + 1
        if n <= 0:
            continue
        w = np.lib.stride_tricks.sliding_window_view(v, (window, v.shape[1]))[:, 0]   # [n, W, F]
        ok = ~np.isnan(w).any(axis=(1, 2))
        dropped += int((~ok).sum())
        xs.append(w[ok].astype(np.float32))
        ts.append(g["process_time_s"].to_numpy()[window - 1:][ok])
        rids.append(np.full(int(ok.sum()), rid))
        if label:
            lab = g[label].to_numpy()[window - 1:][ok]
            ys.append(np.array([label_map[v] for v in lab]) if label_map else lab)
    cat = lambda a, shape: np.concatenate(a) if a else np.zeros(shape)
    return Windows(cat(xs, (0, window, len(features))).astype(np.float32), cat(ts, (0,)), cat(rids, (0,)),
                   cat(ys, (0,)) if label else None, dropped)
