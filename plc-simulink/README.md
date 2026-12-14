# Water soft-PLC in Simulink, with generated Structured Text

The four MATLAB programs in `../plc-matlab` (treatment works, chlorine / quality, pump station,
network with the SPECTRAL write path) are redrawn here as **PLC block diagrams**. Each program is one
function block (`FB_Treatment`, `FB_Quality`, `FB_PumpStation`, `FB_Network`), and inside each
block the sections are drawn from PLC primitives: compare, logic, TON timer, set-dominant latch,
hysteresis and unit delay. The pattern is the same as the irrigation project
(`C:\Projects\lyfs.ai\MatLab\01Project-Test\plc-simulink`).

Simulink PLC Coder then turns the model into IEC 61131-3 Structured Text. That ST runs on any
IEC runtime (CODESYS, OpenPLC, ...) without MathWorks tools on site.

Two tests check the result scan by scan against the MATLAB classes:
- the model: `test_water_simulink_equivalence`;
- the generated ST: `test_water_generated_st`.

## Files

| File | What it is |
|---|---|
| `water_io.m` | The I/O image, in model port order:<br>• 58 inputs (111 values): field signals, held HMI configuration, one-scan command pulses<br>• 58 outputs (123 values) |
| `build_water_plc_model.m` | Generates `WaterPLC.slx` from code: `build_water_plc_model(Ts)` |
| `mf_filter_sequencer.m` | MATLAB Function body for the 4-filter backwash sequencer:<br>• request TONs<br>• permissives<br>• dirtiest-filter-first choice<br>• drain / air scour / water wash / rinse<br>• blower and wash-pump supervision |
| `mf_valve_mailbox.m` | MATLAB Function body for the valve command mailbox:<br>• HMI `setValve`<br>• SPECTRAL Mode 4 / Mode 5 `remoteValve`, confirm, rollback<br>• the 15 min revert<br>• burst auto-isolation<br>• travel supervision |
| `water_pack_inputs.m`, `water_pack_outputs.m`, `water_command.m`, `water_no_pulse.m` | Map the MATLAB `WaterPlc` state and commands to the model's ports. The rule is that a command which the runtime applies between scans becomes a held input or a one-scan pulse. |
| `record_water_scenario.m` | Closed-loop reference with `WaterNetworkPlant`: a 14 h scripted night with 113 events (see "Scenarios" below) |
| `record_water_fuzz.m` | Open-loop randomized reference. Every input crosses every threshold; feedbacks follow the commands, with fault and stuck periods; the clock runs at 12×; valid and invalid commands arrive every ~45 s. |
| `test_water_simulink_equivalence.m` | Runs both scenarios through `WaterPLC.slx` and compares every output on every scan. Logic outputs must match exactly; analog outputs within 1e-9. |
| `generate_water_st.m` | PLC Coder step. It copies the model to `WaterPLC_codegen.slx` and wraps the FBs into `PLC_Main`, which gets one FUNCTION_BLOCK per program and ports named after the I/O image. It then writes `generated_st/<target>/WaterPLC_codegen.st` and `io.json`. |
| `st_check.py` | A small IEC 61131-3 ST interpreter, adapted from the irrigation project. It reads the port layout from `io.json`, maps ports that PLC Coder renamed (`Reset` → `b_Reset`) and accepts array initialiser lists. |
| `test_water_generated_st.m` | Generates the ST at the shipping 100 ms scan, records both scenarios at 100 ms and runs the ST in `st_check.py` against them |
| `open_water_model.m` | Opens the model with the 14 h night loaded as its input. Press Run, then use Data Inspector; double-click a block to drill in. |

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
- `MbValve` (1..6, 0 = unknown);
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
  night  50400 scans x 123 outputs identical
  fuzz   43200 scans x 123 outputs identical
  outputs exercised: FB_Treatment 46/46, FB_Quality 22/22, FB_PumpStation 10/10, FB_Network 45/45

test_water_generated_st              (100 ms scans, PLC Coder ST in st_check.py vs MATLAB classes)
  fuzz   18000 scans x 123 outputs identical   (30 min, seed 2)
  night  18000 scans x 123 outputs identical   (first 30 min of the scripted night)
```

"Exercised" means that the output changed at least once in one of the two scenarios, so a stuck
or mis-wired output would show as a mismatch.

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
- model build: about 50 s;
- 14 h night through Simulink: about 28 s;
- the ST test: about 4 min in total.

## Run it

```matlab
cd plc-simulink
test_water_simulink_equivalence      % builds WaterPLC.slx (1 s), both scenarios, coverage table
test_water_generated_st              % PLC Coder ST at 100 ms, run in st_check.py (needs Python 3)
generate_water_st(0.1, 'plcopen')    % PLCopen XML for CODESYS / OpenPLC Editor import
open_water_model                     % explore the block diagrams
```

Licences: Simulink, Stateflow (MATLAB Function blocks) and Simulink PLC Coder, all at
engineering time only.

## Not done yet

- **Configurable network (phase 2).** The MATLAB soft-PLC runs any topology loaded from the HMI
  (2 to 8 DMAs). This model and its ST still have the default three-DMA layout. Phase 2 sizes them
  for a fixed maximum (8 DMAs, 24 valves) with enable flags, so loading a topology sets parameters
  instead of changing code. The equivalence tests are then rerun on several topologies.
  The default network was rechecked after the change: 50 400 + 43 200 scans, all outputs identical.

- **An OpenPLC / Modbus wrapper program around `PLC_Main`**, like `openplc/irrigation_main.st` in the irrigation
  project: a register map, comms watchdog and reset handshake for the 5021 JSON link's
  field-side equivalent.
- **The hand-written `../plc-matlab/WaterNetwork.st`** has been reviewed but is not machine-checked. The generated
  `WaterPLC_codegen.st` is the checked one.
