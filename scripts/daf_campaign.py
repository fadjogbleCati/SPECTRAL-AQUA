"""daf_campaign.py - Generates labelled training data for the SPECTRAL sidecar models.

Runs a randomized fault-injection campaign against a running water twin (gateway +
MATLAB soft-PLC with its simulated plant) while the gateway's DAF Parquet recorder
writes everything to the data lake. Each injected fault shows up in the Parquet
`label.*` columns (ground truth) and as a command row in the events table, so
models can be trained supervised.

Faults are drawn on the plant's own process time (not wall time), so the schedule
holds at any time scale:
    leak on segment S-17 (1-4 h), burst on S-17 (20-60 min),
    DMA pressure transmitter fault, DMA analyzer fault, pump fault (confounders:
    things a leak detector must NOT call a leak), quiet periods in between.

    python scripts/daf_campaign.py --gateway http://localhost:5081 --hours 24 --time-scale 120 --seed 1

Use a gateway with its own simulated PLC: the campaign injects faults into that plant.
Stops cleanly on Ctrl+C (clears every fault it set).
"""
import argparse
import json
import random
import time
import urllib.request

FAULTS = [
    # (weight, name, set command, clear command, min/max duration [process min])
    (4, "leak", {"cmd": "injectLeak", "value": "leak"}, {"cmd": "injectLeak", "value": "none"}, (60, 240)),
    (3, "burst", {"cmd": "injectLeak", "value": "burst"}, {"cmd": "injectLeak", "value": "none"}, (20, 60)),
    (1, "pressure sensor DMA3", {"cmd": "injectPressureSensorFault", "dma": 3, "value": True},
     {"cmd": "injectPressureSensorFault", "dma": 3, "value": False}, (20, 90)),
    (1, "analyzer DMA3", {"cmd": "injectAnalyzerFault", "index": 4, "value": True},
     {"cmd": "injectAnalyzerFault", "index": 4, "value": False}, (20, 90)),
    (1, "pump PU-1", {"cmd": "injectPumpFault", "pump": 1, "value": True},
     {"cmd": "injectPumpFault", "pump": 1, "value": False}, (20, 60)),
]


def call(gw, path, body=None):
    req = urllib.request.Request(gw + path, method="POST" if body is not None else "GET",
                                 data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        return json.load(e)


def process_time(gw):
    st = call(gw, "/api/plc/status")
    if not st.get("online"):
        raise SystemExit("PLC offline at " + gw)
    return st["status"]["processTime"]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--gateway", default="http://localhost:5081")
    ap.add_argument("--hours", type=float, default=24, help="process hours to run")
    ap.add_argument("--time-scale", type=int, default=120, help="process s per real s (1..600)")
    ap.add_argument("--quiet", type=float, nargs=2, default=(30, 120), help="quiet gap between faults [process min]")
    ap.add_argument("--compress", type=float, default=1.0,
                    help="divide fault durations and quiet gaps by this (more events per process hour, "
                         "for slow machines where the PLC lags behind the time scale)")
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    rnd = random.Random(a.seed)
    gw = a.gateway.rstrip("/")
    print(call(gw, "/api/plc/command", {"cmd": "setTimeScale", "value": a.time_scale}))
    t0 = process_time(gw)
    end = t0 + a.hours * 3600
    active, until = None, t0 + rnd.uniform(*a.quiet) * 60 / a.compress
    try:
        while (pt := process_time(gw)) < end:
            if pt >= until:
                if active:
                    call(gw, "/api/plc/command", active[3])
                    call(gw, "/api/plc/command", {"cmd": "resetAlarms"})
                    print(f"{(pt - t0) / 3600:6.2f} h  clear {active[1]}")
                    active, until = None, pt + rnd.uniform(*a.quiet) * 60 / a.compress
                else:
                    active = rnd.choices(FAULTS, weights=[f[0] for f in FAULTS])[0]
                    r = call(gw, "/api/plc/command", active[2])
                    until = pt + rnd.uniform(*active[4]) * 60 / a.compress
                    print(f"{(pt - t0) / 3600:6.2f} h  set   {active[1]:22s} for {(until - pt) / 60:4.0f} min  {r.get('message')}")
            time.sleep(0.25)
    finally:
        if active:
            call(gw, "/api/plc/command", active[3])
        call(gw, "/api/daf/recorder/rotate", {})
        print("done; recorder:", call(gw, "/api/daf/recorder"))


if __name__ == "__main__":
    main()
