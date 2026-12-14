# SPECTRAL-AQUA

An adaptive digital twin of a drinking-water system, built to be supervised by **SPECTRAL**. The
system has these parts: a treatment works, chlorine dosing, a pump station with an elevated tank,
and a three-DMA distribution network.

The SPECTRAL write path is enforced at the PLC: Mode 4 (operator-approved) and Mode 5
(closed loop), with an envelope, revert, rollback and local protection.

```
 MATLAB soft-PLC ──JSON/TCP 5021──► .NET gateway (REST + SignalR :5081) ──► React HMI (:5174)
 (or the generated IEC 61131-3 ST         │
  on a real PLC)                          └► /api/spectral  ◄── SPECTRAL (Mode 4 / Mode 5)
```

## Contents

| Folder | What it is |
|---|---|
| `plc-matlab/` | MATLAB soft-PLC: treatment, quality, pump station and network programs, the simulated plant, a 100 ms runtime and tests. See its README. |
| `plc-simulink/` | The same four programs as Simulink PLC block diagrams, plus equivalence tests against the MATLAB classes and the Structured Text that Simulink PLC Coder generates from them (checked scan by scan) |
| `backend/WaterGateway/` | .NET 8 gateway: PLC link, REST / SignalR, SPECTRAL endpoint |
| `frontend/` | React HMI built on the SPECTRAL theme: schematic, treatment, logic FBD with drill-down, valves, DAF signals |
| `docs/` | Plan (`WATER-TWIN-SPECTRAL-PLAN-v1.md`) and architecture deck |

## Run

Prerequisites: .NET 8 SDK, Node.js, and MATLAB R2026b. Simulink and PLC Coder are needed only for `plc-simulink`.

```bat
start.bat            :: gateway + HMI + MATLAB soft-PLC (headless)
start.bat desktop    :: gateway + HMI; run water_plc_main yourself in MATLAB
stop.bat
```

HMI: http://localhost:5174 · gateway: http://localhost:5081

## Licence

MIT, see `LICENSE`.
