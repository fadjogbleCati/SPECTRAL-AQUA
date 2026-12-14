# Water network soft-PLC (MATLAB)

MATLAB soft-PLC for the water twin's field controls. It is built on the same pattern as
the irrigation soft-PLC (`C:\Projects\lyfs.ai\MatLab\01Project-Test\plc-matlab`):

- handle-class programs with `scan(in, dt)` (read inputs → logic → write outputs);
- IEC-style `Ton` timers, latched alarms, hysteresis and interlocks;
- a simulated plant with `readInputs()` / `step()`;
- a 100 ms runtime that speaks newline-delimited JSON to a gateway (here on TCP 5021);
- a `plc.stop` file for a graceful stop;
- `runtests` suites;
- an IEC 61131-3 Structured Text port.

It is the **reference implementation and simulator** for the controls that SPECTRAL will supervise. It is not the
production runtime: on site the same logic runs on a real PLC (`WaterNetwork.st`), and MathWorks tools stay at
engineering time. This is the same rule as the irrigation project.

## The installation it controls

```
 river ─► IP-1/IP-2 intake ─► flash mix (DP-2 coagulant) ─► CL-1/CL-2 clarifiers (BD-1/2 blow-down)
          AIT raw turbidity                                  ─► F1…F4 rapid sand filters (AB-1 air, BWP-1 wash)
                                                             ─► R1 clear well ─► PS1 pump station ─► rising main ─► T1 elevated tank
                                                PU-1 / PU-2 (duty/assist)                 │
                                                DP-1 hypochlorite dosing                  │ trunk main
                                                AIT Cl / turbidity                        ▼
            ┌───────────────────────────────┬───────────────────────────────┬─────────────────────────┐
         V-DMA1 ─► DMA1                  V-DMA2 ─► DMA2 ──── V-BYP-23 (NC) ──── DMA3 ◄─ V-DMA3
         FT/PT/AIT                       FT/PT/AIT                          FT/PT/AIT  │
                                                                     V-ISO-17 ─ segment S-17 ─ V-ISO-18
```

This is the **default network**. The distribution part is configurable: see *Network topology* below.

## Network topology (configurable from the HMI)

The DMAs, their valves and the pipe segments come from a topology (schema `water-network/1`,
default in `water_default_topology.m`). An engineer edits it on the HMI's **Network setup** page
and loads it into the PLC; nobody edits a file.

| Part | What it is |
|---|---|
| DMA | `DMA1` … `DMA9` (2 to 8 per network), name, base demand, critical-node elevation, water age (chlorine decay), background leakage, night-flow limit. Signals `DMA<n>.FT01.Flow`, `.PT01.Pressure`, `.AIT01-03`; alarms `burst<n>`, `lowPressure<n>`, … |
| Inlet valve | trunk main → DMA, the metered inlet. Every DMA needs at least one. |
| Boundary valve | DMA → DMA, normally closed. When open, the "from" DMA (fed from the trunk) also feeds the "to" DMA: re-supply after an isolation. One way in this model; a real two-way solve is the hydraulic sidecar's job. |
| Isolation valve + segment | A segment is part of a DMA (a share of its demand) that its isolation valves cut off. Leaks are injected in a segment or a DMA. Signal `S-<id>.Supplied`. |

- **Who checks it:** `water_topology_parse.m` checks every topology (ids, ranges, references, an inlet per
  DMA, isolation valves per segment) and turns it into the PLC arrays. The HMI shows the same checks
  while editing, but the PLC is the final judge.
- **When it loads:** `{"cmd":"loadNetwork","topology":{…}}` is accepted only while the pump station is OFF
  and no pump runs. It restarts the network program: normal valve positions, authority LOCAL, no Mode 5
  envelope, alarms cleared. SPECTRAL cannot send it.
- **Retentive memory:** the PLC keeps the loaded topology in `network.retain.json` (not in git) and
  starts with it after a restart. A test PLC can use its own file:
  `water_plc_main("127.0.0.1", 5022, inf, "C:/tmp/net.json")`.
- **Fingerprint:** each topology has a fingerprint of its content (`hash`), reported in the status and
  written into every DAF run manifest, so data and models say which network they come from.
- **History:** the gateway keeps every loaded version in `data/network/network-v<NNNN>.json`
  (`GET /api/network/history`, `POST /api/network/apply`), and the page restores any of them.
- **Fixed in phase 1:** the Simulink model and the generated ST still have the three-DMA layout (see
  `../plc-simulink/README.md`). The MATLAB soft-PLC runs any topology.

## Files

| File | What it is |
|---|---|
| `Ton.m` | IEC on-delay timer (identical to the irrigation project) |
| `TreatmentPlantController.m` | Treatment works program: intake duty/assist on the clear-well band (start 75 / stop 92 %, assist 55 / 75 %), duty rotation, failover, stagger, min run/off; **river protection** (raw turbidity > 100 NTU for 120 s stops the intake, < 70 NTU for 300 s resumes it); flow-proven, flow-paced coagulant dose from a jar-test curve (10 + 0.5 × raw NTU, max 60 mg/L, held on analyzer fault); alternating timed clarifier blow-down plus extra blow-down on a thick blanket; filter backwash requests on head loss, filtrate turbidity, run time or operator; a 4-step backwash sequencer (drain, air scour, water wash, rinse), one filter at a time, with permissives (clear well > 35 %, ≥ 2 other filters in service) and blower / wash-pump supervision |
| `PumpStationController.m` | Pump station program: tank T1 fill band (45 → 90 %), assist pump below 30 % (10 s stagger), duty rotation each cycle, failover on feedback fault, min run 120 s / min off 60 s, interlocks: E-stop, mains failure, reservoir dry run (15/30 %), tank high-high 97 %, dead-head 5.5 bar for 10 s, **quality hold** |
| `QualityController.m` | Chlorine dosing: flow-paced feed-forward 0.9 mg/L + PI trim on the plant residual (set point 0.8 mg/L, anti-windup); doses only on proven flow; holds on analyzer fault (keeps disinfecting); overdose trip > 2.5 mg/L. Turbidity > 1 NTU for 60 s withdraws **QualityOK** (pumps stop filling the tank). DMA chlorine low/high, turbidity, pH alarms |
| `NetworkController.m` | The motorised valves and DMAs of the loaded topology (`configure`); DMA supervision; **SPECTRAL write path** (Mode 4 / Mode 5) |
| `water_default_topology.m`, `water_topology_parse.m`, `water_topology_echo.m` | Default network; topology checks and conversion to PLC arrays (with the fingerprint); back to JSON for the status and the retained copy |
| `WaterPlc.m` | PLC main task: Treatment → Quality → PumpStation → Network every scan; routes commands; refuses everything from SPECTRAL except `remoteValve`, `confirmRemote`, `rollbackRemote` |
| `WaterNetworkPlant.m` | Simulated system: river (diurnal turbidity, raw-water event 150 NTU), intake, coagulation efficiency, clarifier sludge balance, filter head loss and breakthrough, backwash water from the clear well, pump curves (H0 60 m) against the tank head, pressure-driven demand with a diurnal pattern, background leakage, valve stroke 30 s, leak 8 m³/h and burst 70 m³/h in S-17, chlorine transport and decay, intrusion at low pressure, analyzer lag, fault injection |
| `water_plc_main.m` | Runtime: 100 ms scan, timeScale 60 (1 day = 24 min), ≤1 s sub-steps, TCP client to `127.0.0.1:5021`, retries every 2 s, status snapshot every scan, `ack` per command |
| `water_signal_bus.m` | The 78 field signals as `{tag, value, unit (UCUM), quality}`, the shape of the SPECTRAL DAF signal bus |
| `water_alarm_list.m` | Active alarm names (logs, events, HMI) |
| `simulate_water_day.m` | Offline closed-loop run (no gateway), any hours, with scheduled events; `'Plot', true` |
| `run_water_demo.m`, `water_plc_stop.m` | One-command start (`"live"` or `"offline"`); graceful stop |
| `test_treatment.m`, `test_pump_station.m`, `test_quality.m`, `test_network.m`, `test_scenarios.m`, `test_topology.m` | 63 tests, all passing. `test_topology` covers the checks, the round trip and a five-DMA network (burst in a new segment, isolation, re-supply through a boundary valve) |
| `WaterNetwork.st` | IEC 61131-3 port (treatment program not yet ported): `FB_PumpStation`, `FB_Quality`, `FB_Network` (with the SPECTRAL mailbox), `PLC_Main` |

## Run

```matlab
cd plc-matlab
runtests(["test_treatment" "test_pump_station" "test_quality" "test_network" "test_scenarios"])   % 60 tests
run_water_demo("offline")      % 24 h, burst at 02:00: no action vs Mode 5 isolation, plotted
run_water_demo                 % live: starts gateway + HMI (http://localhost:5174) and the PLC
water_plc_stop                 % from another session: stop at the next scan
```

Offline demo result (24 h, burst in S-17 at 02:00):

| | no action | Mode 5 isolates S-17 at 02:20 |
|---|---|---|
| water lost to the burst | 1476 m³ | 30 m³ |
| demand not served | 148 m³ | 138 m³ (the S-17 customers, until the repair) |
| minimum tank level | 0 % | 38 % |
| alarms at 24:00 | `burst3`, `nightFlow3`, `filterHeadLoss2`, `burst1`, `burst2` | `burst3`, `nightFlow3` |

Without action the burst also hurts the treatment works. The clear well stays below 35 % from 11:00, so the
backwash permissive (wash water) blocks every wash: F2 clogs (`filterHeadLoss2`, 2.8 m) at 20:22. The clear
well hits dry-run protection (15 %) at 14:50, the tank empties, and `burst1` / `burst2` latch at 21:18 when
the flows jump on refill. With Mode 5 none of this happens.

**Raw-water event** (`injectContamination`): the river rises to 150 NTU. The treatment program stops the intake
after 2 min above 100 NTU; the clear well rides through (about 60 %), the town keeps clean water and there is no
quality hold. The intake restarts by itself 5 min after the river is back below 70 NTU. A quality hold now comes only from
dirty filtered water, for example a filter breakthrough when backwashes fail (`test_scenarios`).

## Valve write path: how Mode 4 and Mode 5 are enforced at the PLC

SPECTRAL decides. **The PLC is the last line that enforces what the utility allowed.**

| Rule | Where it is set | What the PLC does |
|---|---|---|
| Authority per valve `LOCAL` / `REMOTE` | local HMI only (`setAuthority`) | `remoteValve` on a `LOCAL` valve is refused |
| Mode 5 envelope per valve | local HMI only (`setClosedLoopAllowed`): the Engineer's signed playbook | `ClosedLoop` on a valve outside it is refused |
| At most 2 valves away from normal by Mode 5 | constant `MaxClosedLoopActive = 2` | a third is refused (`"Mode 5 limit reached"`) |
| SPECTRAL heartbeat | `{"cmd":"heartbeat","source":"SPECTRAL"}` every ≤ 5 s | no heartbeat for 10 s: remote writes refused, `spectralLinkLost` alarm |
| Rollback | `ClosedLoop` action reverts after 15 min unless `confirmRemote`; `rollbackRemote` at any time | returns the valve to its state before the action |
| Water hammer | one valve moves at a time, 5 s gap | the second command is refused (`"another valve is moving"`) |
| Operator override | HMI `setValve` | always accepted; cancels a pending revert |
| Read-back | limit switches ZSO/ZSC in the snapshot and on the bus | valve fault if the limit is not reached in 60 s |

Each command gets an `ack` line with `ok`, `reason` and SPECTRAL's `requestId`. SPECTRAL's Safety Gateway
writes that ack to its audit trail and checks the read-back before it reports the action done.

Burst detection is armed 10 min after a PLC restart, while the flow baseline settles. In that window,
low pressure and SPECTRAL's own leak filter still apply. Automatic local isolation on a burst
(`setBurstAutoIsolate`) is **off** by default, and only the local HMI can switch it on.

## Wire protocol (same as the irrigation gateway, port 5021)

```text
PLC -> gateway  {"type":"status","scan":..,"hour":..,"alarms":[..],"pumpStation":{..},"network":{"valves":[..],..},
                 "quality":{..},"logic":{..},"kpi":{..},"sim":{..},"signals":[{"tag","value","unit","quality"}..]}
PLC -> gateway  {"type":"ack","cmd":"remoteValve","source":"SPECTRAL","ok":false,"reason":"authority LOCAL","requestId":"ISO-1"}
gateway -> PLC  {"cmd":"remoteValve","source":"SPECTRAL","valve":"V-ISO-17","value":false,"mode":"ClosedLoop","requestId":"ISO-1"}
```

**Commands.**

- **Treatment works:** `setTreatmentMode`, `setIntake {pump}`, `setIntakeEnabled {pump}`, `setIntakeDuty`, `setClearWellBand {start, stop}`,
  `setCoagDose`, `startBackwash {filter}`, `setFilterEnabled {filter}`.
- **Pump station:** `setMode`, `setPump`, `setPumpEnabled`, `setDuty`, `setTankBand`, `setAssistBand`.
- **Dosing:** `setDosingMode`, `setChlorineSetpoint`, `setManualDose`.
- **Network:**
  - local only: `setValve`, `setAuthority`, `setClosedLoopAllowed`, `setBurstAutoIsolate`, `setLowPressure`, `setMnfLimit`;
  - SPECTRAL: `remoteValve`, `confirmRemote`, `rollbackRemote`, `heartbeat`.
- **All programs:** `resetAlarms`.
- **Simulation only:** `setEStop`, `setPowerFail`, `injectPumpFault {pump}`, `closeDischarge`,
  `injectLeak none|leak|burst`, `injectContamination`, `injectValveStuck {valve}`,
  `injectPressureSensorFault {dma}`, `injectAnalyzerFault {index}`, `injectIntakeFault {pump}`, `injectCoagPumpFault`,
  `injectBlowerFault`, `injectBwPumpFault`, `injectRawAnalyzerFault`, `setTimeScale`, `setTimeOfDay`.

## SPECTRAL integration mapping (for later)

| Soft-PLC | SPECTRAL |
|---|---|
| `signals` in each status line (tag, value, UCUM unit, quality) | **DAF** source: a JSON-lines/TCP source adapter publishes them onto the normalised signal bus unchanged. Later, the same tags come from a real PLC through the DAF **OPC UA** source |
| Tags `WTP.*`, `PS1.*`, `T1.*`, `R1.*`, `DMAn.*`, `V-*` | Water domain pack `EntityState` instances (pump, tank, reservoir, DMA, valve) and the WNTR model's node and link names |
| `DMAn.FT01.Flow`, `DMAn.PT01.Pressure`, `*.AIT*` | Observations for the EKF/EnKF (roughness, demand multipliers) and the leak particle filter; NIS and coverage checks |
| `remoteValve` with `mode` `OperatorApproved` / `ClosedLoop` | Safety Gateway sink for **Mode 4** (after approval) and **Mode 5** (inside the signed playbook); the isolation planner's valve list becomes one `remoteValve` per valve, in sequence |
| `ack` + ZSO/ZSC read-back | Safety Gateway: audit record, read-back confirmation, automatic rollback request on mismatch |
| `heartbeat` | Safety Gateway liveness; Mode 5 also needs the clock within 2 s (checked on the SPECTRAL side) |
| PLC alarms (`burst3`, `nightFlow3`, `chlorineLow2`, ...) | Events in the operator timeline; inputs (with provenance `Physics/Heuristic`) to the leak hypothesis ranking |
| `Authority` / `AllowClosedLoop` per valve | Per-valve mode commissioning by a named Engineer (phase P4); shown read-only in SPECTRAL |
| `?embed=1` HMI views | Embedded live PLC views in the SPECTRAL dashboard (iframe, `&theme=` follows SPECTRAL) |

## Gateway and HMI

The stack mirrors the irrigation demo. It uses its own ports so both demos can run side by side.

| Part | Where | Port |
|---|---|---|
| MATLAB soft-PLC (TCP client) | `plc-matlab/water_plc_main.m` | connects to 5021 |
| .NET 10 gateway (REST, SignalR, PLC link) | `backend/WaterGateway` | 5081 (PLC link 5021) |
| React 19 HMI (Vite, Tailwind 4, **SPECTRAL theme**) | `frontend` | 5174 (dev); the build is served by the gateway on 5081 |

```powershell
start.bat            # gateway + HMI + headless MATLAB PLC, opens http://localhost:5174
start.bat desktop    # gateway + HMI only; run water_plc_main (or run_water_demo) in MATLAB
stop.bat             # graceful PLC stop (plc.stop), then gateway and HMI
```

**Gateway API**

| Endpoint | Caller | What it does |
|---|---|---|
| `GET /api/plc/status`, `GET /api/plc/events` | HMI | Last snapshot; the last 200 events |
| `GET /api/plc/signals` | SPECTRAL DAF | The 78-signal bus (tag, value, UCUM unit, quality), for polling |
| `POST /api/plc/command` | local HMI | Operator and simulation commands. The gateway sets `source = HMI` |
| `POST /api/spectral/command` | SPECTRAL Safety Gateway | Only `remoteValve`, `confirmRemote`, `rollbackRemote`. The gateway sets `source = SPECTRAL`; optional `X-Spectral-Key` (`Spectral:ApiKey`) |
| `POST /api/spectral/heartbeat` | SPECTRAL | Forwarded to the PLC; required for remote writes |
| hub `/hubs/plc` | HMI | `status`, `connection`, `event`, `ack` |

Every command waits for the PLC's `ack`, so the caller gets the PLC's own verdict (`{"ok":false,"reason":"Mode 5 limit reached","requestId":…}`), not just "sent".
The rest is the same as the irrigation gateway: the newest PLC connection wins, and the PLC is marked offline after 2 s with no data.
Events: alarms raised and cleared (with plain-language text), mode changes, pump start/stop, valve open/close by read-back
(with who commanded it), authority and envelope changes, Mode 5 reverts, the SPECTRAL heartbeat, and refused commands.

**HMI views**

- **Operator:** treatment works schematic (river → intake → coagulation → clarifiers → filters → clear well) and card (mode, intake pumps, manual coagulant dose, per-filter enable and Backwash), distribution schematic, control bar (modes, reset, E-stop), pump station, dosing and quality, simulation and fault injection (including the treatment faults), trends, event log.
- **Valves & SPECTRAL:**
  - per-valve read-back, who commanded each valve, and revert countdowns;
  - the local authority and Mode 5 envelope switches;
  - a labelled **demo stand-in for SPECTRAL** (heartbeat, Mode 4 / Mode 5 isolation of S-17, confirm, roll back, third-valve test). It uses the real `/api/spectral` endpoint, and the PLC's acks are shown as the audit trail.
- **PLC logic (live):** one wired function block diagram per program (treatment works, pump station, dosing and quality, network and SPECTRAL write path), drawn like the irrigation HMI: inputs → conditioning → timers → logic → supervision → outputs, with a scan strip and a "what the PLC is doing now" panel.
  Click any block for its live pins, what is inside it (timer, comparator, hysteresis, latch, gate, step chain), a timing chart and the real source: MATLAB, and the ST port where one exists. The source is cut from `plc-matlab/*.m` and `*.st` at build time by text anchors, so the panel always shows the code that runs.

- **DAF signals:** every point that goes to SPECTRAL's DAF, in one list:
  - the 78 signal-bus tags (UCUM unit, quality);
  - 57 status points (modes, duty, sequencer, authority, Mode 5 envelope, KPIs);
  - 59 alarm points.

  Search and filter by channel, type, area, or active / bad only, then tick any points.
  - **Charts:** one chart per unit (no dual axes), with states and alarms as lanes, a crosshair and tooltip.
  - **Tables:** current values with min / max / mean / changes over the range, or the sample history.
    CSV export, pause, ranges 15 min / 1 h / 6 h / all.

  Below that: active alarms with "active since", and the gateway event stream.
  The browser records the history (up to 4000 samples) from the moment the HMI opens, whatever tab is shown.

**Embed in SPECTRAL (iframe, read-only):** `http://localhost:5081/?embed=1` (schematic and alarms), `&view=logic`, `&view=network`.
Add `&theme=dark|light` so the view follows SPECTRAL's theme. Without it, the view uses the `spectral-theme` setting, then the OS.

**Theme:** `frontend/src/index.css` is SPECTRAL's own `IOR-SPECTRAL/src/frontend/src/index.css`, copied verbatim: the `--sp-*` light and dark tokens,
brand red #C20E1A and blue #0475BB. `frontend/src/ui/{Card,Badge,Button,Tabs}.tsx` are SPECTRAL's components, unchanged. Keep both in sync with SPECTRAL.

Checked live on 14 Dec 2026 (PLC, gateway and HMI together):
- A burst in S-17 raised `burst3`.
- With no heartbeat, the PLC refused the SPECTRAL write ("SPECTRAL link not alive").
- After the heartbeat started, Mode 5 closed V-ISO-17 and then V-ISO-18 (read-back 0 %, shown as pending with revert countdowns), and Confirm switched both to confirmed.
- A third valve was refused ("authority LOCAL").
- The HMI cannot send `remoteValve`, and SPECTRAL cannot send `setMode`.
- Treatment works (later the same day): an operator Backwash on F2 ran drain → air scour; a wash-pump fault injected
  during the wash aborted it (F2 ABORTED, `backwashFault`) while F1, F3 and F4 stayed in service. Clearing the fault
  and Reset alarms returned F2 to service.

## Not done yet

- **Phase 2 of the configurable network:** the Simulink model and the generated ST with fixed maximum
  sizes (8 DMAs, 24 valves, enable flags), then the equivalence tests on several topologies.

- An OpenPLC Modbus wrapper around the generated `PLC_Main`. (The Simulink model, both equivalence
  tests and the PLC Coder ST for all four programs are done: see `../plc-simulink/README.md`.)
  The `.st` file here is a hand port that has been reviewed but not machine-checked. The
  generated `../plc-simulink/generated_st/generic/WaterPLC_codegen.st` is the machine-checked one.
- DAF source adapter on the SPECTRAL side (it reads `signals`), and the SPECTRAL Safety Gateway sink that calls `/api/spectral`.
