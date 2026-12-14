# Adaptive Water Digital Twin on SPECTRAL: mapping and implementation plan (v1, DRAFT)

14 Dec 2026. Planning only; nothing is built. Source brief: `Global Water Hackathon 2026 (3).pdf` ("Adaptive Digital
Twin with a Conversational Decision Layer"). SPECTRAL references: `spectral-platform-restructure/PLATFORM-RESTRUCTURE-PLAN-v1.md`,
`SPECTRAL-SAFE-AGRI-MOVE/docs/ARCHITECTURE-AND-SYNC-PLAN-v5.10.md`, and the deployment package
`spectral-packages/SPECTRAL-DAF-Deployment-2026-11-19` (INSTALL, security checklist).

**Owner decision, 14 Dec 2026:** implemented fully from scratch in SPECTRAL, with the models in sidecars. The water
pack (.NET) holds the network-flow engine, detectors, isolation/reroute planner and agent tools; Python sidecars hold
WNTR hydraulics and quality, the GNN surrogate, and the estimator (EKF/EnKF + leak particle filter). This settles Q1
and Q2 in section 7; the standalone hackathon shortcut in section 4 is withdrawn. Architecture deck:
`docs/SPECTRAL-Water-Architecture-v2.pptx` (sources and figures: `docs/deck-src/`).

**Owner decision, 14 Dec 2026: the demo shows Mode 5 (`ClosedLoop`) as well as Mode 4.** Mode 5 runs on the DAF
simulator only, inside an envelope signed per valve by a named Engineer (at most 2 valves, WNTR-verified minimum
pressure at every live node, leak probability ≥ 0.6), with rollback, operator override, DAF read-back, clock within
2 s and full audit. SPECTRAL's security checklist says `ClosedLoop` is not implemented for the platform's own
controllers today, so the water pack builds the Mode 5 executor with a safety case (new phase W4b, about one week), or
requests it from core (open question). This replaces Q5 in section 7.

## 0. Summary

1. **The brief is a SPECTRAL domain pack: `SPECTRAL-Water`.** Almost every requirement in the brief already has a
   domain-neutral home in SPECTRAL core: signal ingestion (DAF), model registry with honesty labels, shadow mode and
   drift, the uncertainty quantifier, operating modes with the Safety Gateway and approval queue, the AI gateway with
   cited retrieval, map/2D viewers. What is genuinely new is the **water network itself**: a continuous-flow
   (network) execution engine, a hydraulic + quality model, and an online state estimator.
2. **"Alive twin" = shadow mode + state estimation.** SPECTRAL's shadow mode already compares predictions with
   readings. The water pack adds the step that closes the loop: residuals feed a Kalman/particle filter that updates
   roughness, demand multipliers and leak probabilities, with a covariance that becomes the confidence interval.
3. **"Redirect or stop the flow, depending on autonomy granted" = the operating-mode ladder.** Valve and pump
   writes are Mode 4 (`OperatorApproved`) actions through the Safety Gateway, per-unit, default `Shadow`. The
   conversational layer never writes; it proposes, explains and hands the proposal to the approval queue.
4. **Stack split forced by the brief.** WNTR/EPANET and GNN training are Python. Following SPECTRAL's sidecar
   pattern, the hydraulic engine, GNN surrogate and filter run as Python HTTP sidecars; the pack, host, gateway,
   UI and DAF integration are SPECTRAL's .NET/React stack. This needs an owner decision (section 7, Q1) because the
   6 Dec directive for SAFE-AGRI asked for "all in .NET" where possible.
5. **Two deliveries.** A **hackathon slice (H0-H4, ~4-5 weeks for 3-4 people)** that demos the full story on
   BattLeDIM data, and a **pack track (P1-P4)** that turns it into a conformant SPECTRAL pack after `Core.Abstractions 0.1`.

## 1. The brief, decomposed

| # | Brief requirement | Hard part | Measurable proof |
|---|---|---|---|
| I | Hybrid physics-ML twin, synchronised in real time | observability: ~900 pipes, ~36 sensors; the solver is too slow to run inside a filter | pressure RMSE at held-out sensors falls after calibration and stays low as conditions drift |
| — | Recalibrate roughness, nodal demand, leak probability (EKF / Bayesian) | Jacobians; non-Gaussian leak hypothesis | parameter trace converges; NIS (normalised innovation squared) inside its chi-square band |
| — | Monitor water quality, not only hydraulics | no public dataset joins leaks and quality | quality anomaly flagged when an intrusion is injected at a leak |
| — | Confidence intervals on predictions and decisions | calibration of the interval itself | coverage: ~90 % of readings inside the 90 % band |
| II | Alert on leaks and quality anomalies | false alarms | BattLeDIM score: detections, false positives, time to detection, localisation distance |
| III | Redirect / stop flow, per granted autonomy | safety; authority | no write outside an allowed mode; every write audited |
| IV | Dashboard: network, leak location, quality spikes | live updates on a large graph | map renders L-Town live at 5-min steps |
| V | Suggest redirection route with rationale | hydraulic feasibility of a reroute | every suggestion is validated by a full WNTR run before it is shown |
| — | Conversational decision layer | grounding; no hallucinated numbers | every number in an answer comes from a tool call and is cited |

## 2. Mapping to SPECTRAL

### 2.1 Core services reused as they are (neutral already, per restructure plan section 1 and v5.10 section 3)

| SPECTRAL core concept | Use in the water twin | Brief item |
|---|---|---|
| **DAF** (sources → normalised signal bus → sinks; signal map generated from unit declarations) | BattLeDIM SCADA via the **Parquet replay source**; a **water simulator pack** for DAF generating WNTR scenarios (leaks, valve misoperation, contamination) as live streams | I, data |
| **Signal declarations with UCUM units** | pressure `kPa`/`m` head, flow `m3/h`, tank level `m`, chlorine `mg/L`, turbidity `[NTU]`, pH, conductivity `uS/cm`, temperature `Cel` | I |
| **State record** (`EntityState`, typed quantities, units, **provenance**) | each node/pipe state carries provenance: `measured`, `estimated` (filter), `defaulted` (EPANET file). The UI never shows an estimate as a reading | I, IV |
| **Model registry + honesty labels** (`ModelClass {Physics, Empirical, Heuristic, DataDriven}`, `InputBasis`, `MayDefault`, citation) | WNTR hydraulics = Physics; Hazen-Williams/chlorine decay = Empirical; GNN surrogate = DataDriven; potability classifier = DataDriven with `InputBasis=Representative` | I |
| **Shadow mode and drift** | the twin predicts every sensor one step ahead; residuals are logged; drift = persistent residual bias. This is the "knows when it's wrong" signal | I, narrative |
| **Uncertainty quantifier** (`IUncertaintyQuantifier`) | wraps filter covariance + GNN ensemble spread into bands on every prediction and every recommendation | CI |
| **Operating modes 1-5 + Safety Gateway** (default `Shadow`; Mode 4 `OperatorApproved` needed to submit a write; `ClosedLoop` only for approve/modify, not for platform controllers) | per valve/pump instance: the utility chooses the autonomy. Hackathon demo: isolation valves in `OperatorApproved`, everything else `Shadow` | III |
| **Approval queue, ACL write authorizer (default-deny per instance × variable), audit log** | a valve close is a proposal → Engineer/Operator approves → executor re-checks mode → write → audit | III |
| **Advisory recommendations** | leak alerts, quality alerts and reroute suggestions are advisory records with rationale and uncertainty | II, V |
| **Optimization services (sidecar)** | valve-isolation and reroute optimisation (section 3.5) | V |
| **AI gateway with cited retrieval + agent tools** | the conversational decision layer; tools call the twin, retrieval cites network docs and SOPs | V, conversational |
| **Map, 2D viewers; React 19 + SignalR front end** | network map (MapLibre, or schematic coordinates from the `.inp`), live colouring by pressure, leak probability heat, quality | IV |
| **Economics and footprint ledger** | non-revenue water (m3, cost), pump energy (kWh, CO2e) avoided: the Prosperity + Planet pillars | pitch |
| **Energy pack** (shared, proposed) | pumps are energy consumers; pump schedules can register there later | Planet |

### 2.2 What the water pack adds (pack-owned)

| Pack component | Notes |
|---|---|
| Category keys `water.junction`, `water.pipe`, `water.valve`, `water.pump`, `water.tank`, `water.reservoir`, `water.sensor`, `water.dma` | namespaced, as requested in fit check C8 |
| **Network-flow execution engine** (`IExecutionEngine`, time-stepped) | first instance of the "continuous flow" engine in the restructure plan; v5.10 says network-flow engines live in the pack, core only owns the run shape (C2) |
| Hydraulic + quality model (WNTR sidecar) | EPANET solver, chlorine decay, water age, source trace, contaminant injection |
| GNN surrogate (sidecar) | fast, differentiable pressure/flow prediction; gives Jacobians to the filter |
| State estimator (sidecar) | EKF/EnKF for continuous parameters; particle/Bayesian layer for leak hypotheses |
| Detectors | residual CUSUM for leaks; quality rule + model detector |
| Isolation and reroute planner | valve-isolation sets from the network graph; reroute scoring |
| Agent tools | section 3.6 |
| Pages | Network live view, Leak board, Quality board, Twin health (calibration, NIS, coverage), Decisions/approvals |
| Profile section `water:` | network file, sensor map, DMAs, valve modes, thresholds (WHO/national limits) |

### 2.3 Requests to SPECTRAL core (through the coordinator, not edits)

1. Run shape must allow a **graph of entities with per-step state** (not only a heat through units): same need as C2.
2. `EntityState` provenance must distinguish **estimated with covariance** from measured (adds a variance field or a
   reference to an uncertainty record).
3. Optional geo position + CRS on entities (C4); L-Town has local coordinates, so a "schematic" CRS must be allowed.
4. The uncertainty quantifier must accept **interval inputs from a sidecar** (mean, variance, method label).
5. Agent tools from packs must be able to **create advisory recommendations and approval-queue proposals**, never
   writes directly.

## 3. Technical design

### 3.1 Data

| Source | Role | Honesty label |
|---|---|---|
| **BattLeDIM 2020 (L-Town)**: EPANET model; 2018 SCADA (training, leaks labelled) and 2019 (evaluation); ~33 pressure sensors, 3 flow, 1 tank level, 82 AMR meters in area C; check exact counts on download | main hydraulic and leak benchmark | real-style, simulated by organisers |
| **LeakDB** (Hanoi, Net1; many scenarios) | GNN training diversity; detector tuning | simulated |
| **WNTR-generated quality** on L-Town: chlorine decay, water age, and **contaminant intrusion at leak nodes when pressure drops below a threshold** | the leak ↔ quality correlation the brief asks for, produced by physics rather than asserted | Physics + Representative |
| Public potability dataset (e.g. Kaggle `water_potability`: pH, hardness, solids, chloramines, sulfate, conductivity, organic carbon, THMs, turbidity) | potability classifier for the quality score only; it has no location or time, so it **cannot** show leak correlation | DataDriven, Representative |

Rule: the pitch claims leak ↔ quality correlation only from the WNTR intrusion scenarios, and says so.

### 3.2 Hydraulic + quality engine (Physics)

- WNTR `EpanetSimulator` (fast, C library) for full runs; 5-min hydraulic step to match BattLeDIM.
- Quality: chlorine with bulk/wall decay; source tracing for "where did this water come from" (pollution source
  identification, brief V).
- Leaks as emitters (`Q = C_e · p^0.5`) on candidate nodes.

### 3.3 GNN surrogate (DataDriven)

- Input graph from the `.inp`: nodes (elevation, base demand, type), edges (length, diameter, roughness, status).
- Inputs per step: reservoir heads, tank level, pump/valve status, demand multipliers, roughness group values, leak
  emitter coefficients. Outputs: head at all nodes, flow at all links, optionally chlorine.
- Architecture: message-passing GNN (PyTorch Geometric; e.g. GraphSAGE/GAT stack, 8-12 layers to span the graph
  diameter, or a physics-informed variant with a mass-balance loss).
- Training data: 50-200k WNTR runs with sampled parameters (Latin hypercube over roughness groups, demand multipliers,
  0-3 random leaks). Training on GPU, hours not days.
- **Differentiable**: `torch.autograd.functional.jacobian` gives ∂(sensor pressures)/∂(parameters) for the EKF.
- Uncertainty: deep ensemble of 5 models; spread added to the filter's measurement noise.
- Guard: every N steps (and before any recommendation) a full WNTR run checks the surrogate; disagreement beyond a
  threshold switches the filter to WNTR finite-difference Jacobians and flags the surrogate "out of envelope".

### 3.4 State estimation (the "alive" part)

State vector (kept observable on purpose):
- `log(C_HW)` per **roughness group** (pipes clustered by material/age/diameter, 10-30 groups), random walk.
- demand multiplier per **DMA/area** (calibrated against AMR in area C), random walk with daily pattern.
- leak state: handled separately (below).

Filter: **EKF** with GNN Jacobians as the baseline; **EnKF (ensemble 50-100, GNN forward passes)** as the robust
alternative if linearisation fails. Measurement model: pressures, flows, tank level. Output: posterior mean and
covariance → **confidence intervals** for every node pressure (propagate covariance through the Jacobian).

Leaks: **Bayesian leak layer.**
1. Detection: CUSUM/GLR on the filter innovations per sensor (a leak shows as a persistent negative pressure residual
   the roughness/demand states cannot absorb because their random walk is slow).
2. Localisation: a **particle filter / hypothesis bank** over candidate nodes (prior from pipe age/length), each
   particle = (node, emitter size); likelihood from the GNN prediction vs readings. Output = **leak probability per
   node** + estimated flow with interval.
3. Confirmed leak → emitter added to the twin's state; the twin "fixes itself".

Twin health (shown on the dashboard): NIS chi-square test, rolling RMSE at held-out sensors, interval coverage.
When NIS leaves its band without a leak explanation → "twin is uncertain" banner, auto widening of process noise.

### 3.5 Detection, isolation and reroute (brief II, III, V)

- Quality alerts: thresholds from profile (e.g. free chlorine < 0.2 mg/L, turbidity > 1 NTU at network points,
  pH outside 6.5-8.5) + potability classifier score + residual vs WNTR-predicted chlorine. Source trace gives the
  upstream candidate set.
- **Isolation set**: valves that isolate the suspected pipe/area, from the network graph (segment finding: nodes
  between valves). Ranked by customers cut off, demand lost.
- **Reroute**: for each candidate valve action, run the GNN for screening, then **WNTR for the shortlist**; check
  minimum pressure at all nodes, tank levels over 24 h, velocities, water age/chlorine at the affected area. Score:
  unserved demand, pressure deficit, energy, quality risk. Output: top-3 options with **rationale** (what changes,
  which constraints bind) and **uncertainty** (ensemble of filter states → probability each option keeps min pressure).
- Decision → advisory record → if the valve is in `OperatorApproved`, a write proposal in the approval queue.
  `Shadow` units only show "what we would do".

### 3.6 Conversational decision layer (AI gateway)

- Lives on SPECTRAL's AI gateway; the model gets **tools only, no direct data dumps**:
  `get_network_status`, `get_alerts`, `explain_alert(id)`, `get_leak_posterior(area)`, `get_quality_trace(node)`,
  `what_if(actions)` (GNN screen + WNTR check), `propose_isolation(alert_id)`, `propose_reroute(alert_id)`,
  `submit_for_approval(recommendation_id)` (creates a proposal only), `get_twin_health()`.
- Retrieval with citations over: network description, valve register, SOPs, water-quality limits.
- Rules: every number in an answer comes from a tool result and carries its interval and model label; the assistant
  says "the twin is uncertain" when twin health says so; it can never change a mode or approve.
- Example: "Why is pressure low in area C?" → alert, leak posterior map, top hypothesis with probability, proposed
  isolation with customers affected, button "send to approval".

### 3.7 Dashboard (brief IV)

React 19 + Vite + MapLibre/deck.gl (or SVG schematic for L-Town coordinates), SignalR live at each step:
network coloured by pressure or by leak probability; sensor sparklines with prediction band; quality layer
(chlorine, age); alert list; recommendation cards with rationale and interval; approval panel; twin health panel;
chat side panel.

## 4. Architecture

```
 BattLeDIM / LeakDB / WNTR scenario generator
            │ (DAF: Parquet replay source, water simulator pack)
            ▼
   DAF signal bus (instance, tag, value, ts, quality; UCUM)
            │
            ▼
 ┌──────────── SPECTRAL host (.NET, ASP.NET Core, SignalR) ─────────────┐
 │ Water pack: network-flow engine · detectors · planner · agent tools  │
 │ Core: EntityState · model registry/labels · shadow+drift · UQ        │
 │       modes + Safety Gateway · approvals · audit · AI gateway        │
 └───────┬──────────────────────┬──────────────────────┬────────────────┘
         │ HTTP (sidecar kit)   │                      │
   ┌─────▼──────┐        ┌──────▼───────┐       ┌──────▼──────┐
   │ wntr-svc   │        │ gnn-svc      │       │ estimator   │
   │ EPANET +   │        │ surrogate,   │       │ EKF/EnKF +  │
   │ quality    │        │ Jacobians    │       │ leak PF     │
   └────────────┘        └──────────────┘       └─────────────┘
         ▼ TimescaleDB (signals, states, covariance, alerts, approvals, audit)
         ▼ React dashboard + chat
```

Hackathon shortcut (if the SPECTRAL host is not available to the team): the same boundaries in one Python
FastAPI service + React UI, with mirror types named like the core contracts (as SAFE-AGRI did with
`Sam.Core.Abstractions.Mirror`), so it ports to the pack later. Owner decision Q2.

## 5. Implementation plan

### 5.1 Hackathon slice (demo-ready, ~4-5 weeks, 3-4 people)

| Phase | Content | Done when | Size |
|---|---|---|---|
| **H0 Data + baseline** | download BattLeDIM + LeakDB; load L-Town in WNTR; replay 2018 SCADA; group pipes into roughness groups; define sensor map and UCUM signals; quality scenarios (chlorine, intrusion at leaks) | WNTR run matches SCADA pressures within a stated RMSE on leak-free days; replay streams at 5-min steps | 1 wk |
| **H1 GNN surrogate** | scenario generator; train GNN + 5-model ensemble; Jacobian endpoint; WNTR guard | surrogate error at sensors < ~0.5 m head on held-out runs; ≥100× faster than WNTR per step | 1-1.5 wk (parallel with H2 start) |
| **H2 Estimator** | EKF on roughness groups + demand multipliers (WNTR finite differences first, then GNN Jacobians); NIS, coverage; CUSUM detector; leak particle filter | on 2018 data: parameters converge; ≥ half of labelled leaks detected with localisation distance reported; coverage near nominal | 1.5 wk |
| **H3 Decisions** | quality alerts; segment/valve isolation; reroute scoring with WNTR verification; operating modes per valve (stand-in or SPECTRAL); approval + audit | an injected leak produces alert → isolation options → approved close → twin state updated | 1 wk |
| **H4 Dashboard + conversation + story** | live map, bands, health, approvals; AI gateway tools + cited retrieval; scripted demo on 2019 data; metrics slide | 5-minute demo end-to-end, live, no hand-edited numbers | 1 wk |

Team split: (A) hydraulics/data/quality, (B) ML surrogate + estimator, (C) backend/modes/approvals/agent tools,
(D) front end + pitch. With 3 people, C and D merge.

**Demo script (5 min).** 1) Twin starts from the raw EPANET file, out of sync (bands wide). 2) Minutes of replay:
calibration converges, bands narrow, health green: "it fixes itself". 3) A 2019 leak begins: residuals drift, leak
probability concentrates on a few pipes, alert. 4) Intrusion scenario: chlorine dips downstream, quality alert,
source trace. 5) Chat: "what should we do?" → isolation + reroute with rationale and probability of keeping min
pressure → operator approves (valve in `OperatorApproved`); a `Shadow` valve only shows advice. 6) Savings slide: m3
lost avoided, kWh, CO2e.

### 5.2 Pack track (after the hackathon; aligned with the SPECTRAL restructure)

| Phase | Content | Depends on |
|---|---|---|
| P1 | Repo `SPECTRAL-Water`; mirror types for `IDomainPack`, `EntityState`, `ModelLabel`, `IExecutionEngine`, run records; pack manifest | owner go; R0b drafts |
| P2 | Port host-side logic to .NET pack assemblies; sidecars on the SPECTRAL sidecar kit (health, labels on every response, invocation log); DAF water simulator pack + signal declarations | DAF session go |
| P3 | Swap mirrors for `Core.Abstractions 0.1`; Timescale schema `water.*`; OIDC/Keycloak; pages on the R5 shell | 0.1 (Feb 2027 earliest) |
| P4 | Conformance kit green; pilot with a utility (real SCADA through DAF OPC-UA); per-valve mode commissioning by a named Engineer | R4/R5; utility partner |

## 6. Risks

| Risk | Mitigation |
|---|---|
| Parameters not observable with ~36 sensors | roughness groups, DMA demand multipliers, AMR in area C; report what cannot be identified |
| GNN out of envelope (valve states never trained) | WNTR guard; train with random valve/pump states; fall back to WNTR Jacobians |
| False leak alarms from demand anomalies | demand state absorbs smooth changes; leak layer needs persistence; tune on 2018, score on 2019 |
| Overclaiming quality correlation | correlation only from physics-generated intrusion; potability set labelled Representative |
| Conversational layer inventing numbers | tools-only answers, citations, model labels and intervals in every answer |
| Autonomy misunderstood as autopilot | modes default `Shadow`; Mode 4 needs approval; `ClosedLoop` not used, as in SPECTRAL's security checklist |
| Python vs SPECTRAL .NET directive | sidecar pattern; owner decision Q1 |

## 7. Questions for the owner

1. **Stack**: accept Python sidecars for WNTR, GNN and estimator (the brief names WNTR/EPANET; there is no .NET
   equivalent except P/Invoke on `epanet2`), with the pack itself in .NET?
2. **Hackathon build**: on the SPECTRAL host (needs core access for the team) or standalone Python + React with
   mirror types?
3. **Repository**: create `SPECTRAL-Water` now, or keep this folder as the hackathon workspace until after judging?
4. **Hackathon dates and team size**, to fix the H0-H4 calendar.
5. **Autonomy shown in the demo**: Mode 4 with approval only (recommended), or also show a simulated `ClosedLoop`
   on the DAF simulator, clearly labelled?
