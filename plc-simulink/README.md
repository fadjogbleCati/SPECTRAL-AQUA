# Water soft-PLC in Simulink, with generated Structured Text

The four MATLAB programs in `../plc-matlab` (treatment works, chlorine / quality, pump station,
network with the SPECTRAL write path) are redrawn here as **PLC block diagrams**. Each program is one
function block (`FB_Treatment`, `FB_Quality`, `FB_PumpStation`, `FB_Network`), and inside each
block the sections are drawn from PLC primitives: compare, logic, TON timer, set-dominant latch,
hysteresis and unit delay. The pattern is the same as the irrigation project
(`C:\Projects\lyfs.ai\MatLab\01Project-Test\plc-simulink`).

Simulink PLC Coder then turns the model into IEC 61131-3 Structured Text. That ST runs on any
IEC runtime (CODESYS, OpenPLC, ...) without MathWorks tools on site.

The network is configurable (it is set up on the HMI's Network setup page): the model is sized
for the maximum of 8 DMAs and 24 valves, and the loaded network is an input (see *Configurable
network* below).

Two tests check the result scan by scan against the MATLAB classes:
- the model: `test_water_simulink_equivalence`;
- the generated ST: `test_water_generated_st`.

## Files

| File | What it is |
|---|---|
| `water_io.m` | The I/O image, in model port order:<br>• 63 inputs (283 values): field signals, held HMI configuration, the loaded network, one-scan command pulses<br>• 58 outputs (245 values)<br>Network arrays have fixed sizes: 8 DMA slots, 24 valve slots |
| `water_test_topologies.m` | The networks the tests run on: the default (3 DMAs, 6 valves), five DMAs (11 valves), the maximum (8 DMAs, 24 valves, 8 segments) and the minimum (2 DMAs, 2 valves, ids out of order) |
| `build_water_plc_model.m` | Generates `WaterPLC.slx` from code: `build_water_plc_model(Ts)` |
| `mf_filter_sequencer.m` | MATLAB Function body for the 4-filter backwash sequencer:<br>• request TONs<br>• permissives<br>• dirtiest-filter-first choice<br>• drain / air scour / water wash / rinse<br>• blower and wash-pump supervision |
| `mf_valve_mailbox.m` | MATLAB Function body for the valve command mailbox:<br>• HMI `setValve`<br>• SPECTRAL Mode 4 / Mode 5 `remoteValve`, confirm, rollback<br>• the 15 min revert<br>• burst auto-isolation<br>• travel supervision |
| `water_pack_inputs.m`, `water_pack_outputs.m`, `water_command.m`, `water_no_pulse.m` | Map the MATLAB `WaterPlc` state and commands to the model's ports. The rule is that a command which the runtime applies between scans becomes a held input or a one-scan pulse. |
| `record_water_scenario.m` | Closed-loop reference with `WaterNetworkPlant`: a 14 h scripted night with 113 events (see "Scenarios" below), on the default network or another one |
| `record_water_fuzz.m` | Open-loop randomized reference. Every input crosses every threshold; feedbacks follow the commands, with fault and stuck periods; the clock runs at 12×; valid and invalid commands arrive every ~45 s. Optionally loads a new network at a fixed period; unused DMA and valve slots get random values, which the PLC must ignore. |
| `test_water_simulink_equivalence.m` | Runs both scenarios through `WaterPLC.slx` and compares every output on every scan. Logic outputs must match exactly; analog outputs within 1e-9. |
| `generate_water_st.m` | PLC Coder step. It copies the model to `WaterPLC_codegen.slx` and wraps the FBs into `PLC_Main`, which gets one FUNCTION_BLOCK per program and ports named after the I/O image. It then writes `generated_st/<target>/WaterPLC_codegen.st` and `io.json`. |
| `st_check.py` | A small IEC 61131-3 ST interpreter, adapted from the irrigation project. It reads the port layout from `io.json`, maps ports that PLC Coder renamed (`Reset` → `b_Reset`), and accepts array initialiser lists, formal function calls (`f(u := x)`) and `VAR_IN_OUT` parameters. |
| `test_water_generated_st.m` | Generates the ST at the shipping 100 ms scan, records both scenarios at 100 ms and runs the ST in `st_check.py` against them |
| `open_water_model.m` | Opens the model with the 14 h night loaded as its input. Press Run, then use Data Inspector; double-click a block to drill in. |

## Configurable network

The network part has fixed sizes, like a real PLC: **8 DMA slots and 24 valve slots**. The loaded
network fills the first slots in topology order (`water_topology_parse` gives the order) and is
given to the model as held inputs. On a real PLC these are retained variables that the gateway writes
on `loadNetwork`:

| Input | Width | Meaning |
|---|---|---|
| `DmaEn` | 8 | DMA slot in use |
| `ValveEn` | 24 | valve slot in use |
| `NormalOpen` | 24 | normal position of each valve |
| `DmaInlet` | 8 | valve slot of each DMA's inlet (for burst auto-isolation), 0 = none |
| `NetLoad` | 1 | one-scan pulse: a new network was loaded |

- **Unused slots:** never alarm, never move and never accept a command ("unknown valve"). Their
  outputs stay 0 (`MnfLast` −1), whatever the field inputs on those slots read.
- **`NetLoad`** restarts the network program as `NetworkController.configure` does:
  - valves go back to their normal position and lose any SPECTRAL action;
  - DMA timers, latches, flow baselines and night-flow averages restart;
  - the burst detection is armed again after 10 min;
  - the DMA quality alarms in `FB_Quality` restart too.

  The revert counter is kept. The soft-PLC accepts `loadNetwork` only while the pump station is OFF.
- **Per-DMA and per-valve settings** (`MnfLimit`, `BurstAutoIsolate`, `AuthRemote`, `AllowCL`) and
  the field I/O follow the same slots.

## How the commands become inputs

The MATLAB runtime applies HMI / SPECTRAL commands between scans (`applyCommand`). A PLC block
diagram only has inputs, so each command is turned into one of two kinds of input.

**Held configuration.** These are read from the programs after the command, so they behave as
retained HMI values:
- modes (0 OFF, 1 AUTO, 2 MANUAL);
- enables;
- manual set points;
- bands;
- authority and closed-loop permission per valve;
- auto-isolate;
- low-pressure and night-flow limits.

**One-scan pulses:**
- `Reset`;
- `IntakeDutyCmd` and `PumpDutyCmd`;
- `BwCmd[4]`;
- the valve mailbox `MbCmd` (1 setValve, 2 remoteValve, 3 confirm, 4 rollback);
- `MbValve` (valve slot 1..24; 0 or an unused slot = unknown);
- `MbValue`;
- `MbMode` (4 OperatorApproved, 5 ClosedLoop, else invalid).

The mailbox is evaluated at the start of the scan against the previous scan's state. That is
exactly applyCommand-before-scan. Its verdict comes out as two outputs: `MbAck` and `MbReason`.

`MbReason` codes:

| Code | Meaning |
|---|---|
| 0 | ok |
| 1 | unknown valve |
| 2 | authority LOCAL |
| 3 | link not alive |
| 4 | bad mode |
| 5 | valve fault |
| 6 | another valve is moving |
| 7 | not in the Mode 5 envelope |
| 8 | Mode 5 limit |
| 9 | nothing to confirm / roll back |

`CmdSource` codes:

| Code | Meaning |
|---|---|
| 0 | NORMAL |
| 1 | HMI |
| 4 | OperatorApproved |
| 5 | ClosedLoop |
| 6 | ClosedLoopConfirmed |
| 7 | REVERTED |
| 8 | ROLLBACK |
| 9 | LOCAL-PROTECT |

`MnfLast` is −1 until the first night-flow window has closed (it is NaN in MATLAB).

## Results

```
test_water_simulink_equivalence      (1 s scans, WaterPLC.slx vs MATLAB classes)
  night                     50400 scans x 245 outputs identical   (default network)
  night, five DMAs          50400 scans x 245 outputs identical
  fuzz                      43200 scans x 245 outputs identical   (default network)
  fuzz, network loads       86400 scans x 245 outputs identical   (24 h, a new network every hour)
  outputs exercised: FB_Treatment 46/46, FB_Quality 47/47, FB_PumpStation 10/10, FB_Network 132/142

test_water_generated_st              (100 ms scans, PLC Coder ST in st_check.py vs MATLAB classes)
  fuzz   18000 scans x 245 outputs identical   (30 min, seed 2)
  night  18000 scans x 245 outputs identical   (first 30 min of the scripted night)
  loads  18000 scans x 245 outputs identical   (30 min, a new network every 8 min)
```

"Exercised" means that the output changed at least once in one of the scenarios, so a stuck
or mis-wired output would show as a mismatch.
- The "network loads" fuzz cycles through the maximum (8 DMAs, 24 valves), five DMAs, the maximum
  again, two DMAs, the maximum and the default.
- The 10 network outputs not exercised are single valve slots (13 to 24) on which the random
  commands never had a Mode 5 action accepted. The same loop code runs for every slot, and it is
  exercised on the other slots.

The 14 h night has 113 events:
- manual and automatic backwashes, including an abort for a blower fault in air scour and one for a wash-pump fault in water wash;
- filter disable;
- a river turbidity event;
- raw-water, coagulant and analyzer faults;
- intake and pump faults and failover;
- duty changes;
- MANUAL and OFF on each program;
- dead-head;
- overdose;
- a burst with local auto-isolation;
- the minimum night flow;
- the SPECTRAL write path:
  - refused while the link is dead;
  - a Mode 5 close;
  - "busy";
  - authority LOCAL;
  - not in the envelope;
  - the Mode 5 limit;
  - Mode 4;
  - rollback;
  - confirm;
  - the 15 min revert;
  - bad mode;
  - unknown valve;
- stuck valves and travel faults;
- link loss;
- mains failure;
- E-stop.

Run times:
- model build: about 15 s;
- the equivalence test and the ST test: most of their time goes into recording the MATLAB reference
  scenarios; Simulink runs each scenario in a few seconds.

## Run it

```matlab
cd plc-simulink
test_water_simulink_equivalence      % builds WaterPLC.slx (1 s), four scenarios on several networks, coverage table
test_water_generated_st              % PLC Coder ST at 100 ms, run in st_check.py (needs Python 3)
generate_water_st(0.1, 'plcopen')    % PLCopen XML for CODESYS / OpenPLC Editor import
open_water_model                     % explore the block diagrams
```

Licences: Simulink, Stateflow (MATLAB Function blocks) and Simulink PLC Coder, all at
engineering time only.

## Not done yet

- **The gateway side of `loadNetwork` for a real PLC:** writing `DmaEn`, `ValveEn`, `NormalOpen`,
  `DmaInlet` and the `NetLoad` pulse into a PLC running the generated ST. `water_pack_inputs.m`
  shows the mapping; the soft-PLC path does not need it.
- **An OpenPLC / Modbus wrapper program around `PLC_Main`**, like `openplc/irrigation_main.st` in the irrigation
  project: a register map, comms watchdog and reset handshake for the 5021 JSON link's
  field-side equivalent.
- **The hand-written `../plc-matlab/WaterNetwork.st`** has been reviewed but is not machine-checked, and it has
  the default three-DMA network only. The generated `WaterPLC_codegen.st` is the checked one.
