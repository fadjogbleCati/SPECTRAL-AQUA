"""python -m spectral_sdk validate <model.onnx> [--lake DIR] [--json OUT]
   python -m spectral_sdk lake <DIR>          summary of the DAF Parquet lake"""
import argparse
import json
import sys

from . import contract, lake


def main(argv=None):
    ap = argparse.ArgumentParser(prog="spectral_sdk")
    sub = ap.add_subparsers(dest="cmd", required=True)
    v = sub.add_parser("validate", help="check a model against the SPECTRAL sidecar ONNX contract")
    v.add_argument("model"); v.add_argument("--lake"); v.add_argument("--json", help="write the report here")
    s = sub.add_parser("lake", help="summarise a DAF Parquet lake")
    s.add_argument("root")
    a = ap.parse_args(argv)

    if a.cmd == "validate":
        rep = contract.validate(a.model, a.lake)
        print(rep.text())
        out = a.json or a.model.rsplit(".", 1)[0] + ".validation.json"
        json.dump({"model": a.model, "contract": contract.CONTRACT, "result": "PASS" if rep.ok else "FAIL",
                   "checks": [dict(status=s, check=n, detail=d) for s, n, d in rep.items]}, open(out, "w"), indent=2)
        print("report:", out)
        return 0 if rep.ok else 1

    runs = lake.runs(a.root)
    df = lake.load_signals(a.root, columns=["label.leak", "alarms"])
    print(f"{len(runs)} run(s), {len(df)} samples, {len(lake.tag_units(a.root))} tags")
    for r in runs:
        g = df[df.run_id == r["runId"]]
        if len(g):
            print(f"  {r['runId']}  {len(g):7d} samples  process {g.process_time_s.min() / 3600:7.2f} - "
                  f"{g.process_time_s.max() / 3600:7.2f} h  time scale {r.get('timeScale')}")
    if "label.leak" in df:
        print("label.leak:", df["label.leak"].value_counts().to_dict())
    return 0


if __name__ == "__main__":
    sys.exit(main())
