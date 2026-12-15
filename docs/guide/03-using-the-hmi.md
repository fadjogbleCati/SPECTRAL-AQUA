# 3. Using the HMI

Open http://localhost:5174 once the twin runs (chapter 2). The header shows, from left to right:
- the five tabs;
- the process clock, the time scale (`×60`) and the PLC scan counter;
- **PLC ONLINE / OFFLINE**;
- the light / dark switch.

Every button sends a command to the PLC through the gateway. The PLC answers each one, and a
refused command shows its reason (for example "authority LOCAL" or "another valve is moving").
The HMI never changes the plant by itself.

| Tab | Use it to |
|---|---|
| [Operator](#31-operator) | run the plant: modes, alarms, pumps, dosing, faults, trends, events |
| [Valves & SPECTRAL](#32-valves--spectral) | move valves, give SPECTRAL authority, play SPECTRAL's part (Mode 4 / Mode 5) |
| [PLC logic (live)](#33-plc-logic-live) | see the PLC programs as live function-block diagrams, and drill into any block |
| [DAF signals](#34-daf-signals) | browse every signal sent to SPECTRAL, chart it, and control the Parquet recorder |
| [Network setup](#35-network-setup) | build the DMA network and load it into the PLC |

## 3.1 Operator

![Operator tab](images/hmi-operator.png)

**Top bar.** A mode switch for each area: treatment works, pump station and chlorine dosing.
- **AUTO:** the PLC program runs the area.
- **MANUAL:** you start and stop equipment yourself, and the interlocks still apply.
- **OFF:** the area stops.

The badge shows *Normal operation* or the most important condition. Next to it:
- **All OFF** stops all three areas;
- **Reset alarms** clears latched alarms whose cause has gone;
- **E-STOP** stops everything at once. The button then reads **Release E-stop**.

**Treatment works.** The schematic shows river, intake pumps IP-1 and IP-2, coagulant dosing,
clarifiers, filters F1–F4 and clear well R1. The card on the right lets you:
- choose the duty intake pump (*Make duty*) and enable or disable each pump;
- enable or disable a filter;
- start a filter **Backwash**. The PLC runs the 4-step sequence: drain, air scour, water wash,
  rinse. It washes one filter at a time and checks its permissives first.

**Distribution and alarms.** Clear well → pump station PS1 → elevated tank T1 → DMAs. Each DMA
box shows flow Q, pressure P and chlorine Cl. The valve symbols are coloured:
- green: open;
- red: closed;
- orange: moving;
- red with a fault mark: faulted.

Blue pipes are under SPECTRAL authority. *Active alarms* lists what the PLC has latched, with the
leak volume, the unserved volume and the spilled volume.

![Pump station, dosing and simulation panels](images/hmi-operator-panels.png)

**Pump station PS1.** Flow, discharge pressure and tank level, the two pumps (enable / disable),
and the interlocks: dry run, dead-head, mains failure, tank high-high, quality hold, E-stop.

**Chlorine dosing and quality.** The dose, the plant chlorine, the turbidity, the chlorine / NTU /
pH of each DMA, and the chlorine set point (0.6 / 0.8 / 1.0 mg/L).

**Simulation · fault injection.** These controls act on the **simulated plant**, not on PLC
commands. Use them to see how the PLC reacts, and to make training data.

| Control | What it simulates |
|---|---|
| segment + `none / leak / burst` | a background leak or a burst on the chosen pipe segment (S-17 by default) |
| PU-1 / PU-2 fault, IP-1 / IP-2 fault | a pump that stops giving run feedback |
| Raw-water event | river turbidity rises: the PLC stops the intake above 100 NTU |
| Mains failure, Discharge closed | power failure; a closed discharge valve (dead-head) |
| PT broken + DMA | a pressure transmitter fault in that DMA |
| stuck + valve | a valve that no longer moves |
| Plant Cl analyzer, Raw analyzer broken | analyzer faults |
| Coagulant pump, Air blower, Wash pump fault | treatment equipment faults |
| Clock `02:00 … 19:00` | jumps the process clock: 02:00 for night flow, 07:00 for the morning peak |
| Speed `×1 / ×60 / ×300` | process seconds per real second |

**Trends and event log.** Trends of DMA flows, tank and reservoir levels and DMA3 pressure over
the last 12 process hours. The event log lists every alarm, state change and command, newest
first.

### Example: watch the PLC find a burst

1. Click Clock **02:00**, so night flow is low and easy to read, and set Speed **×60**.
2. In *Simulation*, choose segment **S-17** and click **burst**.
3. DMA3's flow jumps. Within a few process minutes the PLC raises the **burst** alarm for DMA3.
4. Set it back to **none**, then click **Reset alarms**.

## 3.2 Valves & SPECTRAL

![Valves and SPECTRAL tab](images/hmi-valves-spectral.png)

**Valves · write path.** One row per valve.

| Column | Meaning |
|---|---|
| Position | read-back from the valve (0–100 %) |
| Commanded by | `normal`, `HMI`, `OperatorApproved` (Mode 4) or `ClosedLoop` (Mode 5) |
| Revert | countdown before a Mode 5 move goes back to normal, unless confirmed |
| SPECTRAL may write | authority: `LOCAL` or `REMOTE`. Only the operator changes this. |
| In Mode 5 envelope | whether SPECTRAL may move this valve **without** a person approving |
| Operator | Open / Close by hand. This always works under LOCAL authority. |

The footer shows:
- how many Mode 5 valves are away from normal (at most 2);
- the revert time (15 min);
- the SPECTRAL link state (heartbeat).

**SPECTRAL · Safety Gateway (demo stand-in).** In production SPECTRAL calls `/api/spectral`. Here
you play its part, through the same endpoint, and the PLC checks every request.

```mermaid
stateDiagram-v2
    [*] --> Normal
    Normal --> Mode4: remoteValve, mode OperatorApproved
    Normal --> Mode5: remoteValve, mode ClosedLoop
    Mode5 --> Confirmed: confirmRemote
    Mode5 --> Normal: revert after 15 min, or rollbackRemote
    Mode4 --> Normal: rollbackRemote
    Confirmed --> Normal: rollbackRemote
    Normal --> Refused: a PLC check fails
    Refused --> Normal: reason sent in the ack
```

The PLC checks, in this order: the valve is known, its authority is REMOTE, the SPECTRAL link is
alive (heartbeat), the mode is valid, the valve has no fault, and no other valve is moving. For
Mode 5 it also checks that the valve is in the envelope and that at most 2 valves are away from
normal.

### Example: isolate segment S-17 the Mode 4 way

1. In the valve table, switch **SPECTRAL may write** on for **V-ISO-17** and **V-ISO-18**.
2. Switch **Send SPECTRAL heartbeat** on. The footer changes from *NO HEARTBEAT* to alive.
3. Click **Mode 4 · isolate S-17 (operator approved)**. The demo closes V-ISO-17, waits until it
   has stroked, then closes V-ISO-18. Only one valve moves at a time.
4. *PLC acknowledgements to SPECTRAL* lists each accepted request with its request id.
5. Click **Roll back (reopen S-17)** to restore.

### Example: Mode 5, and what the PLC refuses

1. Do steps 1–2 above, then also switch **In Mode 5 envelope** on for V-ISO-17 and V-ISO-18.
2. Click **Mode 5 · isolate S-17 (closed loop)**. The *Revert* column starts counting down.
3. Click **Confirm Mode 5 action** to keep the isolation. Otherwise it reverts by itself.
4. Click **Mode 5 · open V-BYP-23 (limit test)**. The PLC refuses it, and the reason appears in
   the acknowledgements: *authority LOCAL* while the bypass valve is LOCAL. Give it REMOTE
   authority and you get *valve not in the Mode 5 envelope*. Put it in the envelope too and you
   get *Mode 5 limit reached*, because 2 valves are already away from normal.
5. Switch the heartbeat off and try again: *SPECTRAL link not alive*.

## 3.3 PLC logic (live)

![PLC logic tab](images/hmi-plc-logic.png)

The four PLC programs drawn as wired function-block diagrams:
- treatment works;
- pump station;
- dosing and quality;
- network and SPECTRAL.

Each diagram reads left to right: field inputs → signal conditioning → timers → logic →
supervision → field outputs. Values, timer bars and output states update live.

- **Click any block** to see its live pins, what is inside it (timer, comparator, hysteresis,
  latch, step chain), a timing chart and the real source code: MATLAB, and the Structured Text
  port where one exists.
- The top strip animates the scan cycle: *Read inputs → Execute logic → Write outputs → Publish
  to gateway*.
- *What the PLC is doing now* explains the current state in one or two sentences.

## 3.4 DAF signals

![DAF signals tab](images/hmi-daf-signals.png)

Everything the PLC hands to SPECTRAL's Data Acquisition Framework:
- the **signal bus** (78 tags with UCUM units and OPC UA-style quality);
- the **status points**;
- the **alarm points**.

How to use it:
- The tiles count each group, active alarms and bad-quality points.
- Filter by range (15 min, 1 h, 6 h, all), channel, type and area. Search a tag, tick it to chart
  it, or switch to **Table**.
- **Freeze view** stops the screen from updating. It does not stop the recorder.

The **Parquet recorder** tile controls recording; see [chapter 4](04-recording-data.md).

## 3.5 Network setup

![Network setup tab](images/hmi-network-setup.png)

Build the distribution network and load it into the PLC. No files and no MATLAB are needed.

1. **DMAs.** Click **Add DMA** for each area, up to 8. Give it a name, a base demand, an
   elevation, a water age, a background leak and a night-flow limit. Each new DMA gets an inlet
   valve from the trunk main.
2. **Valves.** Add inlet valves (trunk main → DMA), **Boundary** valves (DMA → DMA, normally
   closed: re-supply after an isolation) or **Connect two DMAs** from the preview. Up to 24 valves.
3. **Pipe segments.** Add a segment to a DMA, with its demand share and two isolation valves. A
   segment is where a leak can be isolated.
4. **Checks.** The panel applies the same rules as the PLC, while you type: unique ids, an inlet
   for every DMA, isolation valves for every segment, the limits.
5. **Apply to PLC.** This works only with the pump station **OFF** and no pump running. The page
   offers **Switch pump station OFF**. Write a change note: it is kept in the history.

![DMA, valve and segment tables](images/hmi-network-tables.png)

When a network loads:
- the network program restarts: valves go to their normal position, authority goes back to LOCAL,
  and the Mode 5 envelope is cleared;
- the recorder starts a new **run**, and the run manifest records the network and its fingerprint.

**History** lists every network loaded. **Load** puts an older version back into the editor, so
you can apply it again.

```mermaid
flowchart LR
    E[Edit on the page] --> C{Checks pass?}
    C -- no --> E
    C -- yes --> O{Pump station OFF?}
    O -- no --> S[Switch pump station OFF] --> O
    O -- yes --> A[Apply to PLC]
    A --> P{PLC accepts?}
    P -- "no: reason shown" --> E
    P -- yes --> R["Network program restarts<br/>new DAF run<br/>version saved in history"]
```

Next: [4. Recording data](04-recording-data.md).
