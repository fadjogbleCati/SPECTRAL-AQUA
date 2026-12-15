# 7. Reference

## 7.1 Ports

| Port | Who listens | What |
|---|---|---|
| 5081 | gateway | REST API, SignalR hub, built HMI (if `npm run build` was run) |
| 5021 | gateway | PLC link: the MATLAB soft-PLC connects here and sends one JSON line per scan |
| 5174 | Vite dev server | HMI; proxies `/api` and `/hubs` to 5081 |

The irrigation demo uses 5080 / 5020 / 5173, so both demos can run side by side.

## 7.2 REST API (gateway, http://localhost:5081)

| Method | Path | Body | Answer |
|---|---|---|---|
| GET | `/api/plc/status` | — | `{online, status}`: the latest PLC status (treatment, pump station, quality, network, sim, alarms, process time, scan) |
| GET | `/api/plc/events` | — | the latest events (alarms, state changes, commands) |
| GET | `/api/plc/signals` | — | the DAF signal bus, status and alarm points, with units and quality |
| POST | `/api/plc/command` | a PLC command (7.4) | `200 {ok, message}`, or `400 {ok: false, message, reason}` |
| POST | `/api/spectral/command` | `remoteValve`, `confirmRemote`, `rollbackRemote` only | as above; the source is `SPECTRAL`. Needs `X-Spectral-Key` if `Spectral:ApiKey` is set. |
| POST | `/api/spectral/heartbeat` | — | keeps the SPECTRAL link alive; send every few seconds |
| GET | `/api/daf/recorder` | — | `{enabled, mode, sinceUtc, runId, rowsWritten, filesWritten, samplesSkipped, dropped, lastError, ...}` |
| POST | `/api/daf/recorder/{start\|pause\|resume\|stop}` | — | `200 {ok, recorder}`, or `400 {ok: false, reason}` |
| POST | `/api/daf/recorder/rotate` | — | closes the open Parquet file now |
| GET | `/api/network/history` | — | every network version loaded into the PLC |
| GET | `/api/network/history/{version}` | — | one version's topology |
| POST | `/api/network/apply` | `{topology, comment}` | `200 {ok, version}`, or `400 {ok: false, reason}` |

Examples (PowerShell users: type `curl.exe`, because `curl` is an alias there):

```bash
curl http://localhost:5081/api/plc/status
curl -X POST http://localhost:5081/api/plc/command -H "Content-Type: application/json" \
     -d '{"cmd":"setMode","value":"OFF"}'
curl -X POST http://localhost:5081/api/spectral/heartbeat
curl -X POST http://localhost:5081/api/spectral/command -H "Content-Type: application/json" \
     -d '{"cmd":"remoteValve","valve":"V-ISO-17","value":false,"mode":"OperatorApproved","requestId":"ISO-S17-001"}'
```

```python
import json, urllib.request
def post(path, body=None):
    req = urllib.request.Request("http://localhost:5081" + path, method="POST",
                                 data=json.dumps(body or {}).encode(), headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as r:
        return json.load(r)

post("/api/plc/command", {"cmd": "setTimeScale", "value": 60})
post("/api/daf/recorder/pause")
```

## 7.3 SignalR hub `/hubs/plc`

| Message | When | Content |
|---|---|---|
| `status` | every PLC scan | the full status, the same as `GET /api/plc/status` |
| `ack` | after each command | `{ok, cmd, source, reason, ...}` |
| `event` | an alarm, a state change, a command | `{time, severity, message}` |
| `connection` | the PLC connects or disconnects | `{online}` |

```ts
import * as signalR from '@microsoft/signalr'
const hub = new signalR.HubConnectionBuilder().withUrl('/hubs/plc').withAutomaticReconnect().build()
hub.on('status', s => console.log(s.processTime, s.network.dmaIds))
await hub.start()
```

The HMI's types for these messages are in `frontend/src/plc.ts`.

## 7.4 PLC commands

Send them as JSON to `POST /api/plc/command`. The PLC checks each one and acknowledges it, or
refuses it with a reason.

**Treatment works**

| Command | Fields | Example |
|---|---|---|
| `setTreatmentMode` | `value`: AUTO / MANUAL / OFF | `{"cmd":"setTreatmentMode","value":"AUTO"}` |
| `setIntake` | `pump` 1–2, `value` (MANUAL) | `{"cmd":"setIntake","pump":1,"value":true}` |
| `setIntakeEnabled` | `pump`, `value` | `{"cmd":"setIntakeEnabled","pump":2,"value":false}` |
| `setIntakeDuty` | `value` 1–2 | `{"cmd":"setIntakeDuty","value":2}` |
| `setClearWellBand` | `start`, `stop` (%) | `{"cmd":"setClearWellBand","start":75,"stop":92}` |
| `setCoagDose` | `value` (mg/L, MANUAL) | `{"cmd":"setCoagDose","value":15}` |
| `startBackwash` | `filter` 1–4 | `{"cmd":"startBackwash","filter":3}` |
| `setFilterEnabled` | `filter`, `value` | `{"cmd":"setFilterEnabled","filter":3,"value":false}` |

**Pump station**

| Command | Fields | Example |
|---|---|---|
| `setMode` | `value`: AUTO / MANUAL / OFF | `{"cmd":"setMode","value":"OFF"}` |
| `setPump` | `pump` 1–2, `value` (MANUAL) | `{"cmd":"setPump","pump":1,"value":true}` |
| `setPumpEnabled` | `pump`, `value` | `{"cmd":"setPumpEnabled","pump":2,"value":false}` |
| `setDuty` | `value` 1–2 | `{"cmd":"setDuty","value":2}` |
| `setTankBand` | `start`, `stop` (%) | `{"cmd":"setTankBand","start":45,"stop":90}` |
| `setAssistBand` | `start`, `stop` (%) | `{"cmd":"setAssistBand","start":30,"stop":45}` |

**Dosing and quality**

| Command | Fields | Example |
|---|---|---|
| `setDosingMode` | `value`: AUTO / MANUAL / OFF | `{"cmd":"setDosingMode","value":"AUTO"}` |
| `setChlorineSetpoint` | `value` (mg/L) | `{"cmd":"setChlorineSetpoint","value":0.8}` |
| `setManualDose` | `value` (mg/L, MANUAL) | `{"cmd":"setManualDose","value":1.0}` |

**Network** (`valve` is a valve id from the network, for example `V-ISO-17`)

| Command | Fields | Who | Notes |
|---|---|---|---|
| `setValve` | `valve`, `value` (true = open) | HMI | local operator move |
| `setAuthority` | `valve`, `value`: LOCAL / REMOTE | HMI only | |
| `setClosedLoopAllowed` | `valve`, `value` | HMI only | the Mode 5 envelope |
| `setBurstAutoIsolate` | `dma`, `value` | HMI only | PLC isolates a burst DMA by itself |
| `setLowPressure` | `value` 0.5–5 bar | HMI | low-pressure alarm level |
| `setMnfLimit` | `dma`, `value` (m³/h) | HMI | night-flow alarm limit |
| `remoteValve` | `valve`, `value`, `mode`: OperatorApproved / ClosedLoop, `requestId` | SPECTRAL | Mode 4 / Mode 5 |
| `confirmRemote` | `valve` | HMI or SPECTRAL | keeps a Mode 5 move (stops the revert) |
| `rollbackRemote` | `valve` | HMI or SPECTRAL | puts the valve back where it was |
| `loadNetwork` | `topology` | HMI (Network setup) | only with the pump station OFF; use `/api/network/apply` |
| `resetAlarms` | — | HMI | |

Typical refusal reasons: `authority LOCAL`, `SPECTRAL link not alive`, `valve not in the Mode 5
envelope`, `Mode 5 limit reached`, `another valve is moving`, `valve fault`, `unknown valve`,
`SPECTRAL must use remoteValve`, `nothing to confirm`, `no remote action to roll back`.

**Simulator and runtime** (act on the simulated plant, not on PLC logic)

| Command | Fields |
|---|---|
| `injectLeak` | `value`: none / leak / burst, optional `at`: a segment or DMA id |
| `injectPumpFault`, `injectIntakeFault` | `pump` 1–2, `value` |
| `injectPressureSensorFault` | `dma` (1-based), `value` |
| `injectAnalyzerFault` | `index` (1 = plant, 2… = DMAs in order), `value` |
| `injectValveStuck` | `valve`, `value` |
| `injectCoagPumpFault`, `injectBlowerFault`, `injectBwPumpFault`, `injectRawAnalyzerFault`, `injectContamination` | `value` |
| `setEStop`, `setPowerFail`, `closeDischarge` | `value` |
| `setTimeScale` | `value` 1–600 (process s per real s) |
| `setTimeOfDay` | `value` 0–24 (h) |

## 7.5 DAF tag names

Tags are named `<area>.<instrument>.<signal>`:

| Area | Examples |
|---|---|
| `WTP` (treatment works) | `WTP.FT01.RawFlow`, `WTP.AIT01.RawTurb`, `WTP.AIT02.SetTurb`, `WTP.DP02.DoseSP` |
| `R1` (clear well) | `R1.LT01.Level` |
| `PS1` (pump station) | `PS1.FT01.Flow`, `PS1.PT01.Pressure`, `PS1.PU1.Running`, `PS1.AIT01.Cl` |
| `T1` (elevated tank) | `T1.LT01.Level` |
| `DMA<n>` | `DMA3.FT01.Flow`, `DMA3.PT01.Pressure`, `DMA3.AIT01.Cl`, `DMA3.AIT02.Turb`, `DMA3.AIT03.pH` |
| valves | `V-DMA3.…`, `V-ISO-17.…`, `V-BYP-23.…` (position, command) |

The full list with units: `lake.tag_units("data/daf")`, `GET /api/plc/signals`, or the DAF
signals tab.

## 7.6 Files written at run time (not in git)

| Path | Written by | Content |
|---|---|---|
| `data/daf/` | gateway | the Parquet lake (chapter 4) |
| `data/daf/recorder.state.json` | gateway | recorder mode |
| `data/network/network-v<NNNN>.json` | gateway | every network version loaded |
| `plc-matlab/network.retain.json` | PLC | the loaded network, kept across PLC restarts |
| `plc-matlab/plc.stop` | `stop.bat` | asks the PLC to stop; deleted by the PLC |

## 7.7 Repository layout

| Path | Content |
|---|---|
| `plc-matlab/WaterPlc.m` | the PLC: scan order, command routing, status |
| `plc-matlab/TreatmentPlantController.m`, `PumpStationController.m`, `QualityController.m`, `NetworkController.m` | the four PLC programs |
| `plc-matlab/WaterNetworkPlant.m` | the simulated plant |
| `plc-matlab/water_plc_main.m` | the 100 ms runtime and the TCP link to the gateway |
| `plc-matlab/water_topology_parse.m` | checks a network topology and turns it into PLC arrays |
| `plc-matlab/WaterNetwork.st` | hand-written Structured Text port of the network program |
| `plc-simulink/build_water_plc_model.m`, `generate_water_st.m` | build the Simulink model; generate ST with PLC Coder |
| `plc-simulink/generated_st/` | generated IEC 61131-3 ST |
| `backend/WaterGateway/PlcGateway.cs` | PLC link, commands, SignalR |
| `backend/WaterGateway/DafRecorder.cs` | Parquet recorder |
| `backend/WaterGateway/NetworkStore.cs` | network history |
| `frontend/src/App.tsx` | tabs and pages |
| `frontend/src/Schematic.tsx`, `Treatment.tsx`, `Valves.tsx`, `Panels.tsx` | operator screens |
| `frontend/src/LogicView.tsx`, `Fbd.tsx`, `Drill*.tsx` | PLC logic diagrams and drill-down |
| `frontend/src/DafView.tsx` | DAF signals and recorder controls |
| `frontend/src/NetworkSetup.tsx`, `topology.ts` | network editor and its checks |
| `model-template/spectral_sdk/` | the SDK |
| `scripts/daf_campaign.py` | fault campaign |

Back to the [guide index](README.md).
