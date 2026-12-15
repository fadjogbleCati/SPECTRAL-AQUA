# SPECTRAL-AQUA

An adaptive digital twin of a drinking-water system, built to be supervised by **SPECTRAL**. The
system has these parts: a treatment works, chlorine dosing, a pump station with an elevated tank,
and a distribution network of district metered areas (DMAs). The network is configured on the
HMI's **Network setup** page: add DMAs, connect them with valves, add pipe segments, and load the
result into the PLC. The default has three DMAs.

The SPECTRAL write path is enforced at the PLC: Mode 4 (operator-approved) and Mode 5
(closed loop), with an envelope, revert, rollback and local protection.

```
 MATLAB soft-PLC ──JSON/TCP 5021──► .NET gateway (REST + SignalR :5081) ──► React HMI (:5174)
 (or the generated IEC 61131-3 ST         │  DAF Parquet recorder ──► data/daf/… (training data)
  on a real PLC)                          └► /api/spectral  ◄── SPECTRAL (Mode 4 / Mode 5)
                                                        sidecar models (ONNX) ◄── model-template/
```

## Documentation

Start with the **[user and developer guide](docs/guide/README.md)**: architecture, installation,
the HMI tab by tab, recording data, the ONNX model template, and a tutorial that builds a model
from recorded data.

## Contents

| Folder | What it is |
|---|---|
| `plc-matlab/` | MATLAB soft-PLC: treatment, quality, pump station and network programs, the simulated plant, a 100 ms runtime and tests. See its README. |
| `plc-simulink/` | The same four programs as Simulink PLC block diagrams, sized for up to 8 DMAs and 24 valves (the network is an input), plus equivalence tests against the MATLAB classes on several networks and the Structured Text that Simulink PLC Coder generates from them (checked scan by scan) |
| `backend/WaterGateway/` | .NET 10 gateway: PLC link, REST / SignalR, SPECTRAL endpoint, DAF Parquet recorder (`DafRecorder.cs`, see `docs/DAF-PARQUET-LAKE.md`) |
| `frontend/` | React HMI built on the SPECTRAL theme: schematic, treatment, logic FBD with drill-down, valves, DAF signals, network setup |
| `model-template/` | Template for data scientists. It covers how to train a model on the DAF Parquet data, export it to ONNX against the SPECTRAL sidecar contract, and validate it before it is registered. |
| `scripts/daf_campaign.py` | Fault-injection campaign that generates labelled training data in the Parquet lake |
| `docs/` | The guide (`docs/guide/`), the Parquet lake design, the plan (`WATER-TWIN-SPECTRAL-PLAN-v1.md`) and the architecture deck |

## Run

Prerequisites: .NET 10 SDK, Node.js, and MATLAB R2026b. Simulink and PLC Coder are needed only for `plc-simulink`.

```bat
start.bat            :: gateway + HMI + MATLAB soft-PLC (headless)
start.bat desktop    :: gateway + HMI; run water_plc_main yourself in MATLAB
stop.bat
```

HMI: http://localhost:5174 · gateway: http://localhost:5081 · recorder status: http://localhost:5081/api/daf/recorder

The gateway records everything it hands to the DAF into `data/daf/` (Parquet, not in git).
Data scientists start in `model-template/README.md`.

## Licence

MIT, see `LICENSE`.
