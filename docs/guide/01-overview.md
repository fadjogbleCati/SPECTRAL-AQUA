# 1. Overview and architecture

## What the application does

SPECTRAL-AQUA simulates a small drinking-water utility and controls it the way a real plant is
controlled: by a PLC program that reads field inputs every 100 ms and writes field outputs. On
top of the PLC you get:
- an **operator HMI** in the browser;
- a **write path for SPECTRAL**, the supervising AI system, which the PLC checks on every request;
- a **recorder** that writes every signal, alarm and command to Parquet files;
- a **model template** to turn those files into ONNX models that SPECTRAL runs in sidecars.

The plant:

```
river → intake IP-1/IP-2 → coagulation → clarifiers CL-1/CL-2 → rapid sand filters F1–F4 → clear well R1
      → pump station PS1 (PU-1/PU-2, chlorine dosing DP-1) → elevated tank T1 → trunk main
      → DMA inlet valves → DMA1, DMA2, DMA3 (default; 2–8 DMAs can be configured)
```

## The parts

```mermaid
flowchart TB
    subgraph PLC["Soft-PLC (MATLAB) — plc-matlab/"]
        P1[Treatment works program]
        P2[Quality / dosing program]
        P3[Pump station program]
        P4[Network program<br/>DMAs, valves, Mode 4/5]
        SIM[(Simulated plant<br/>WaterNetworkPlant)]
    end
    subgraph GW[".NET gateway — backend/WaterGateway/ :5081"]
        LINK[PLC link<br/>TCP :5021]
        API[REST /api/plc, /api/network]
        SPX[REST /api/spectral]
        HUB[SignalR /hubs/plc]
        REC[DAF Parquet recorder]
        NET[Network store<br/>history]
    end
    HMI["React HMI — frontend/ :5174"]
    LAKE[("data/daf/<br/>Parquet lake")]
    SPECTRAL["SPECTRAL<br/>(Safety Gateway, sidecars)"]
    TPL["model-template/<br/>spectral_sdk"]
    ONNX[["model.onnx<br/>+ validation report"]]

    PLC -- "status JSON every scan" --> LINK
    LINK -- "commands, acks" --> PLC
    LINK --> HUB --> HMI
    HMI -- "commands" --> API --> LINK
    LINK --> REC --> LAKE
    SPECTRAL -- "Mode 4 / Mode 5 requests,<br/>heartbeat" --> SPX --> LINK
    LAKE --> TPL --> ONNX --> SPECTRAL
```

| Part | Folder | Technology | Role |
|---|---|---|---|
| Soft-PLC | `plc-matlab/` | MATLAB R2026b | Four PLC programs plus a simulated plant. The PLC is a TCP client of the gateway. |
| PLC as block diagrams | `plc-simulink/` | Simulink, Simulink PLC Coder | The same four programs as Simulink models, and the IEC 61131-3 Structured Text generated from them for a real PLC. Optional. |
| Gateway | `backend/WaterGateway/` | .NET 10, ASP.NET Core, SignalR, Parquet.Net | Links PLC, HMI and SPECTRAL. Records the Parquet lake. Stores the network history. |
| HMI | `frontend/` | React 19, Vite, Tailwind, SPECTRAL theme | The operator screens. |
| Model template | `model-template/` | Python, pandas, pyarrow, ONNX | Reads the lake, builds windows, exports and validates ONNX models. |
| Campaign script | `scripts/daf_campaign.py` | Python (standard library) | Injects random faults into a running twin, to record labelled data. |

## How one PLC scan flows

```mermaid
sequenceDiagram
    autonumber
    participant PLC as Soft-PLC (MATLAB)
    participant GW as Gateway :5081
    participant REC as DAF recorder
    participant HMI as HMI (browser)
    participant SP as SPECTRAL
    loop every 100 ms (plant time × time scale)
        PLC->>PLC: read inputs → run Treatment, Quality, Pump station, Network → write outputs
        PLC->>GW: status line (JSON over TCP 5021)
        GW-->>HMI: SignalR "status"
        GW->>REC: sample (queued, never blocks the link)
    end
    HMI->>GW: POST /api/plc/command {"cmd":"setMode","value":"OFF"}
    GW->>PLC: command
    PLC-->>GW: ack {ok, reason}
    GW-->>HMI: SignalR "ack" (+ "event")
    SP->>GW: POST /api/spectral/command {"cmd":"remoteValve",...}
    GW->>PLC: command, source SPECTRAL
    PLC-->>GW: ack: accepted, or refused with a reason
```

## Words used everywhere

| Word | Meaning |
|---|---|
| **DMA** | District metered area: a part of the network fed through metered **inlet valves**, so its inflow is known. Leaks show up as night flow that does not drop (**MNF**, minimum night flow). DMAs can be joined by normally closed **boundary valves**, and pipe **segments** inside a DMA have **isolation valves** at both ends. |
| **Network** | The DMAs, valves and segments. You build it on the HMI's *Network setup* tab and load it into the PLC. The default is 3 DMAs, 6 valves and segment S-17 in DMA3. Limits: 2–8 DMAs, 2–24 valves, 0–8 segments. |
| **Authority** | Per valve: `LOCAL` (only the operator moves it) or `REMOTE` (SPECTRAL may ask). Set only from the HMI, never by SPECTRAL. |
| **Mode 4** | *Operator-approved*: SPECTRAL proposes a valve move, a person approves it, and the PLC checks authority, link, faults and interlocks before moving the valve. |
| **Mode 5** | *Closed loop*: SPECTRAL moves a valve by itself, but only valves inside the **envelope** set on the HMI, at most 2 valves away from normal at a time, with a live heartbeat. Each Mode 5 move **reverts after 15 min** unless an operator confirms it, and can be rolled back. |
| **Process time** | The plant's own clock. The simulator runs faster than real time (the **time scale**, for example ×60), so models and windows use process time, not wall time. |
| **DAF** | SPECTRAL's Data Acquisition Framework. The PLC's signals are named as DAF tags, for example `DMA3.FT01.Flow` (flow transmitter 1 of DMA3) or `T1.LT01.Level`. |
| **Run** | One continuous PLC session in the recorded data. A new run starts when the PLC reconnects, the simulator resets, a new network is loaded, or the operator presses *Start recording*. Training windows never span two runs. |
| **Lake** | The folder of Parquet files written by the recorder (`data/daf/`). |
| **Sidecar** | The process next to SPECTRAL that runs registered ONNX models on live DAF data. The model template builds windows with the same rules. |

Next: [2. Installation for developers](02-install.md).
