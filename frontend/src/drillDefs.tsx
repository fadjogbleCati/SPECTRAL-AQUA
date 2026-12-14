import type { ReactNode } from 'react'
import type { PlcStatus, Timer } from './plc'
import type { SrcRef } from './source'
import type { Pin, Trace } from './Drill'
import { LIMITS, type Topology, type ValveDef } from './topology'
import {
  B, CmpView, GateView, HystView, SeqView, SetResetView, SrView, Table, TonView, fmtNum, type Term,
} from './DrillViews'

/* =========================================================================
   Drill-down registry: one entry per block of the live PLC diagrams.
   Source anchors point into the real files under ../plc-matlab, so the
   panel shows the code that runs (and says so if an anchor goes stale).
   ========================================================================= */

type S = PlcStatus
export interface Def {
  title: string
  type: string
  what: string
  pins: (s: S) => Pin[]
  trace?: (s: S) => Trace[]
  view?: (s: S) => ReactNode
  m: SrcRef[]
  st?: SrcRef[]
  links?: { id: string; label: string }[]
}

const TP = 'TreatmentPlantController.m', PS = 'PumpStationController.m', QC = 'QualityController.m'
const NC = 'NetworkController.m', PL = 'WaterNetworkPlant.m', WP = 'WaterPlc.m', ST = 'WaterNetwork.st'
const TON_SRC: SrcRef = { file: 'Ton.m', from: 'function q = update', n: 9, note: 'the timer function block itself' }

const T = (s: S) => s.treatment
const P = (s: S) => s.pumpStation
const Q = (s: S) => s.quality
const N = (s: S) => s.network
const L = (s: S) => s.logic
const q = (t?: Timer) => !!t?.q
const tpins = (name: string, t: Timer | undefined, inp: boolean, inLabel = 'IN'): Pin[] => [
  { name: `${inLabel}`, dir: 'in', v: inp }, { name: 'PT', dir: 'par', v: t?.pt ?? NaN, unit: 's' },
  { name: 'ET', dir: 'state', v: t?.et ?? NaN, unit: 's' }, { name: `Q (${name})`, dir: 'out', v: q(t) }]
const tonView = (t: Timer | undefined, inp: boolean, note?: string) =>
  <TonView inp={inp} et={t?.et ?? 0} pt={t?.pt ?? 0} q={q(t)} note={note} />

/* ============================ TREATMENT WORKS ============================ */

const intakeDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  return {
    [`t.ip${n}`]: {
      title: `Intake pump IP-${n} — anti-cycling + feedback`, type: 'TON ×3 + SR — motor supervision',
      what: `Request from the duty/assist selector, gated by min-off (a stopped pump may only restart after MinOffTime) and held by min-run (a started pump keeps running for MinRunTime). If the command is ON but no running feedback arrives within FbTimeout the fault latches and the standby pump takes over.`,
      pins: s => [
        { name: 'request', dir: 'in', v: T(s).logic.req[i], ref: 't.duty' },
        { name: 'available (enabled ∧ ¬fault)', dir: 'in', v: T(s).logic.avail[i] },
        { name: 'min-off elapsed', dir: 'state', v: q(T(s).timers.minOff[i]) },
        { name: 'min-run done', dir: 'state', v: q(T(s).timers.minRun[i]) },
        { name: 'running feedback', dir: 'in', v: T(s).intakeRunning[i] },
        { name: 'feedback TON ET', dir: 'state', v: T(s).timers.feedback[i].et, unit: 's' },
        { name: 'FAULT (latched)', dir: 'out', v: T(s).alarms.intakeFault[i] },
        { name: `IP-${n} RUN`, dir: 'out', v: T(s).intakeCmd[i], ref: `t.ip${n}.do` }],
      view: s => tonView(T(s).timers.feedback[i], T(s).logic.fbIn[i], 'Feedback TON: IN = RUN command ∧ ¬running feedback; Q latches the pump fault.'),
      m: [{ file: TP, from: 'pump = [false false];', n: 9, note: 'anti-cycling' }, { file: TP, from: 'obj.FbTimer(i).PT = obj.FbTimeout;', n: 7, note: 'feedback supervision' },
        { file: TP, from: 'obj.RunTimer(i).PT = obj.MinRunTime;', n: 2 }, TON_SRC],
      links: [{ id: 't.duty', label: 'Duty / assist' }, { id: 't.permit', label: 'AND intake permit' }],
    },
    [`t.ip${n}.do`]: {
      title: `Intake pump IP-${n}`, type: 'DO — motor contactor',
      what: `River intake pump IP-${n}, ${65} m³/h at the works inlet. The run command is the last thing the program writes each scan.`,
      pins: s => [{ name: 'RUN command', dir: 'out', v: T(s).intakeCmd[i] }, { name: 'running feedback', dir: 'in', v: T(s).intakeRunning[i] },
        { name: 'enabled (HMI)', dir: 'par', v: T(s).intakeEnabled[i] }, { name: 'raw flow FT-RAW', dir: 'state', v: T(s).rawFlowM3h, unit: 'm³/h' },
        { name: 'fault injected (sim)', dir: 'state', v: !!s.sim.intakeFault?.[i] }],
      m: [{ file: TP, from: 'obj.Intake = pump;', n: 1 }, { file: PL, from: 'obj.IntakeRunning = logical(out.IntakePump)', n: 2, note: 'plant: what the contactor does' }],
      links: [{ id: `t.ip${n}`, label: 'Motor supervision' }],
    },
  }
}

const clarDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  return {
    [`t.sl${n}`]: {
      title: `Sludge blanket CL-${n}`, type: 'AI — sludge blanket detector LT-SB',
      what: 'Ultrasonic sludge-blanket level in the clarifier hopper, 0-100 %. It rises with the solids removed from the raw water and falls while the blow-down valve is open.',
      pins: s => [{ name: 'blanket', dir: 'out', v: T(s).sludgePct[i], unit: '%' }],
      m: [{ file: PL, from: 'ld = qraw / 2', n: 2, note: 'plant model: blanket balance' }],
      links: [{ id: `t.hySl${n}`, label: 'HYST extra blow-down' }],
    },
    [`t.hySl${n}`]: {
      title: `CL-${n} extra blow-down — HYST`, type: 'HYST — two-point switch',
      what: `A thick blanket carries flocs over into the filters. Above ${'SludgeBlowOn'} the valve stays open until the blanket is back below SludgeBlowOff. A separate TON raises the high-high alarm if it stays above SludgeHigh.`,
      pins: s => [{ name: 'blanket', dir: 'in', v: T(s).sludgePct[i], unit: '%', ref: `t.sl${n}` },
        { name: 'on > / off <', dir: 'par', v: `${T(s).sludgeBlowOn} / ${T(s).sludgeBlowOff} %` },
        { name: 'extra blow-down', dir: 'out', v: T(s).sludgeExtra[i], ref: `t.blow${n}` },
        { name: 'HIGH-HIGH alarm', dir: 'out', v: T(s).alarms.sludgeHigh[i] }],
      view: s => <HystView x={T(s).sludgePct[i]} lo={T(s).sludgeBlowOff} hi={T(s).sludgeBlowOn} out={T(s).sludgeExtra[i]} trueBelow={false} names={['closed', 'BLOW']} />,
      m: [{ file: TP, from: 's = in.SludgeLevel(i);', n: 9 }],
    },
    [`t.blow${n}`]: {
      title: `CL-${n} blow-down — OR + TON`, type: 'OR + TON — timed valve',
      what: `The valve opens for BlowTime when the alternating pulse selects this clarifier (only if the blanket is thick enough to be worth the water) or continuously while the HYST asks for extra blow-down. E-stop, mains failure and mode OFF close it.`,
      pins: s => [{ name: 'timed blow active', dir: 'in', v: T(s).blowActive[i], ref: 't.alt' }, { name: 'extra (HYST)', dir: 'in', v: T(s).sludgeExtra[i], ref: `t.hySl${n}` },
        ...tpins('blow done', T(s).timers.blow[i], T(s).blowActive[i], 'IN = timed blow'), { name: `BD-${n} open`, dir: 'out', v: T(s).blowDown[i], ref: `t.bd${n}` }],
      view: s => <GateView op="OR" out={T(s).blowDown[i]} terms={[
        { label: `timed blow (alternating pulse), ${T(s).timers.blow[i].et.toFixed(0)}/${T(s).timers.blow[i].pt} s`, v: T(s).blowActive[i], ref: 't.alt' },
        { label: 'extra blow-down (blanket high)', v: T(s).sludgeExtra[i], ref: `t.hySl${n}` }]}
        note="Then AND ¬E-stop ∧ ¬mains failure ∧ mode ≠ OFF." />,
      m: [{ file: TP, from: 'obj.BlowTimer(i).PT = obj.BlowTime;', n: 2 }, { file: TP, from: 'obj.BlowDown = (obj.BlowActive', n: 2 }, TON_SRC],
    },
    [`t.bd${n}`]: {
      title: `Blow-down valve BD-${n}`, type: 'DO — sludge valve',
      what: `Opens the clarifier hopper to the sludge line (${30} m³/h of water lost while open).`,
      pins: s => [{ name: 'open', dir: 'out', v: T(s).blowDown[i] }, { name: 'blanket', dir: 'state', v: T(s).sludgePct[i], unit: '%' }],
      m: [{ file: TP, from: 'obj.BlowDown = (obj.BlowActive', n: 2 }, { file: PL, from: 'blow = logical(out.BlowDown) & ok;', n: 5, note: 'plant model' }],
    },
  }
}

const filterDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  const F = (s: S) => T(s).filters
  return {
    [`t.f${n}`]: {
      title: `Filter F${n} head loss`, type: 'AI — differential pressure PDT',
      what: 'Head loss across the sand bed. It grows as the bed captures solids (faster when settled water is dirtier) and drops back to clean-bed value after a backwash.',
      pins: s => [{ name: 'head loss', dir: 'out', v: F(s).headLossM[i], unit: 'm' }, { name: 'filtrate turbidity', dir: 'out', v: F(s).turbNtu[i], unit: 'NTU' },
        { name: 'filter flow', dir: 'state', v: F(s).flowM3h[i], unit: 'm³/h' }, { name: 'run time', dir: 'state', v: F(s).runTimeS[i] / 3600, unit: 'h' }],
      m: [{ file: PL, from: '% filters', to: 'pm = path & outl;', note: 'plant model: head loss + breakthrough' }],
      links: [{ id: `t.hl${n}`, label: 'CMP + TON head loss' }, { id: `t.req${n}`, label: 'OR backwash request' }],
    },
    [`t.hl${n}`]: {
      title: `F${n} head loss — CMP + TON`, type: 'CMP + TON — filtered comparator',
      what: 'Head loss above HlBackwash, continuously for HlDelay while the filter is in service, asks for a backwash. The delay rides through pressure spikes.',
      pins: s => [{ name: 'head loss', dir: 'in', v: F(s).headLossM[i], unit: 'm', ref: `t.f${n}` }, { name: 'limit', dir: 'par', v: T(s).hlBackwash, unit: 'm' },
        ...tpins('head loss high', T(s).timers.headLoss[i], F(s).step[i] === 0 && F(s).headLossM[i] > T(s).hlBackwash, 'IN = in service ∧ HL > limit')],
      view: s => <>
        <CmpView value={F(s).headLossM[i]} th={T(s).hlBackwash} op=">" unit="m" min={0} max={3} out={F(s).headLossM[i] > T(s).hlBackwash} />
        {tonView(T(s).timers.headLoss[i], F(s).step[i] === 0 && F(s).headLossM[i] > T(s).hlBackwash)}</>,
      m: [{ file: TP, from: 'hlQ = obj.HlTimer(i).update', n: 2 }, TON_SRC],
    },
    [`t.req${n}`]: {
      title: `F${n} backwash request — OR`, type: 'OR — 4 causes',
      what: 'A filter in service asks for a wash on high head loss, on filtrate turbidity (breakthrough), on run time, or when the operator presses “Backwash” on the HMI. The sequencer serves one filter at a time, dirtiest first.',
      pins: s => [{ name: 'head loss TON', dir: 'in', v: q(T(s).timers.headLoss[i]), ref: `t.hl${n}` },
        { name: 'turbidity TON', dir: 'in', v: q(T(s).timers.filterTurb[i]) },
        { name: 'run time ≥ max', dir: 'in', v: F(s).runTimeS[i] >= T(s).filterRunMaxS },
        { name: 'operator request', dir: 'in', v: F(s).manualRequest[i] }, { name: 'REQUEST', dir: 'out', v: F(s).request[i], ref: 't.seq' }],
      view: s => <GateView op="OR" out={F(s).request[i]} terms={[
        { label: `head loss > ${T(s).hlBackwash} m for ${T(s).timers.headLoss[i].pt} s`, v: q(T(s).timers.headLoss[i]), ref: `t.hl${n}` },
        { label: `filtrate > ${T(s).filterTurbBw} NTU for ${T(s).timers.filterTurb[i].pt} s (${fmtNum(F(s).turbNtu[i])})`, v: q(T(s).timers.filterTurb[i]) },
        { label: `run time ${fmtNum(F(s).runTimeS[i] / 3600)} h ≥ ${T(s).filterRunMaxS / 3600} h`, v: F(s).runTimeS[i] >= T(s).filterRunMaxS },
        { label: 'operator “Backwash” (HMI)', v: F(s).manualRequest[i] }]}
        note="ANDed with “in service” (step 0): a filter being washed or disabled cannot request." />,
      m: [{ file: TP, from: 'obj.BwRequest(i) = svc(i)', n: 2 }, { file: TP, from: 'case "startBackwash"', n: 4, note: 'operator request' }],
      links: [{ id: 't.seq', label: 'Backwash sequencer' }],
    },
    [`t.f${n}.do`]: {
      title: `Filter F${n} valves`, type: 'DO ×4 — inlet, outlet, filter-to-waste, backwash',
      what: 'Written from the step number every scan: in service = inlet + outlet; drain = outlet only; air scour and water wash = backwash (underdrain) valve; rinse = inlet + filter-to-waste; disabled / aborted = all closed.',
      pins: s => [{ name: 'step', dir: 'state', v: `${F(s).step[i]} ${F(s).stepName[i]}` }, { name: 'inlet', dir: 'out', v: F(s).inlet[i] },
        { name: 'outlet', dir: 'out', v: F(s).outlet[i] }, { name: 'filter-to-waste', dir: 'out', v: F(s).waste[i] }, { name: 'backwash valve', dir: 'out', v: F(s).wash[i] }],
      view: s => <Table head={['step', 'inlet', 'outlet', 'waste', 'wash']} pick={[0, 1, 2, 3, 4].indexOf(F(s).step[i])} rows={[
        ['0 service', <B v />, <B v />, <B v={false} />, <B v={false} />], ['1 drain', <B v={false} />, <B v />, <B v={false} />, <B v={false} />],
        ['2 air scour', <B v={false} />, <B v={false} />, <B v={false} />, <B v />], ['3 water wash', <B v={false} />, <B v={false} />, <B v={false} />, <B v />],
        ['4 rinse', <B v />, <B v={false} />, <B v />, <B v={false} />]]} />,
      m: [{ file: TP, from: '% ---- 8. Write outputs', to: 'obj.AlarmNoFilter' }],
      links: [{ id: 't.seq', label: 'Sequencer' }],
    },
  }
}

const bwTerms = (s: S): Term[] => {
  const t = T(s), svc = t.filters.step.filter(x => x === 0).length
  return [
    { label: 'no other backwash running', v: t.bwActive === 0 },
    { label: '¬ E-stop', v: !t.alarms.eStop }, { label: '¬ mains failure', v: !t.alarms.powerFail },
    { label: '¬ backwash fault (reset needed)', v: !t.alarms.backwashFault },
    { label: `clear well ${fmtNum(t.clearWellPct)} % > ${t.cwMinBackwash} % (wash water)`, v: t.clearWellPct > t.cwMinBackwash, ref: 't.cw' },
    { label: `${svc - 1} other filters stay in service ≥ ${t.minInService}`, v: svc - 1 >= t.minInService },
    { label: 'mode ≠ OFF', v: t.mode !== 'OFF' }]
}
const intakeTerms = (s: S): Term[] => {
  const t = T(s)
  return [
    { label: 'mode ≠ OFF', v: t.mode !== 'OFF' }, { label: '¬ E-stop', v: !t.alarms.eStop }, { label: '¬ mains failure', v: !t.alarms.powerFail },
    { label: '¬ raw water turbidity high', v: !t.alarms.rawHigh, ref: 't.rawHigh' },
    { label: '≥ 1 filter in service (a path for the water)', v: !t.alarms.noFilter, ref: 't.seq' }]
}

const treatmentDefs: Record<string, Def> = {
  ...intakeDefs(0), ...intakeDefs(1), ...clarDefs(0), ...clarDefs(1),
  ...filterDefs(0), ...filterDefs(1), ...filterDefs(2), ...filterDefs(3),
  't.cw': {
    title: 'Clear well level LT-CW', type: 'AI — level transmitter (= reservoir R1)',
    what: 'Treated-water storage between the works and the pump station. The treatment program fills it with the intake pumps; the pump station draws from it. It is also the wash-water source for the filters.',
    pins: s => [{ name: 'level', dir: 'out', v: T(s).clearWellPct, unit: '%' }, { name: 'production in', dir: 'state', v: T(s).prodFlowM3h, unit: 'm³/h' },
      { name: 'pump station out', dir: 'state', v: P(s).flowM3h, unit: 'm³/h' }],
    m: [{ file: PL, from: 'rv = obj.ResLevel / 100', n: 2, note: 'plant: clear-well balance (production − pump station − wash water)' }],
    links: [{ id: 't.hyLead', label: 'HYST lead demand' }, { id: 't.hyAssist', label: 'HYST assist demand' }],
  },
  't.hyLead': {
    title: 'Lead intake demand — HYST', type: 'HYST — two-point switch',
    what: 'The lead (duty) intake pump is wanted below CwStart and released at CwStop. The gap stops the pump cycling on small level changes.',
    pins: s => [{ name: 'clear well', dir: 'in', v: T(s).clearWellPct, unit: '%', ref: 't.cw' }, { name: 'on < / off ≥', dir: 'par', v: `${T(s).cwStart} / ${T(s).cwStop} %` },
      { name: 'demand', dir: 'out', v: T(s).logic.demand, ref: 't.duty' }],
    view: s => <HystView x={T(s).clearWellPct} lo={T(s).cwStart} hi={T(s).cwStop} out={T(s).logic.demand} trueBelow names={['no demand', 'DEMAND']} />,
    m: [{ file: TP, from: 'if cw < obj.CwStart', n: 4 }, { file: TP, from: 'case "setClearWellBand"', n: 4, note: 'HMI setpoint' }],
  },
  't.hyAssist': {
    title: 'Assist intake demand — HYST', type: 'HYST — two-point switch',
    what: 'When the clear well keeps falling with one pump, the assist pump joins below CwAssistStart (after the stagger delay) and leaves at CwAssistStop.',
    pins: s => [{ name: 'clear well', dir: 'in', v: T(s).clearWellPct, unit: '%', ref: 't.cw' }, { name: 'on < / off ≥', dir: 'par', v: `${T(s).cwAssistStart} / ${T(s).cwAssistStop} %` },
      { name: 'assist demand', dir: 'out', v: T(s).logic.assistDemand, ref: 't.duty' }],
    view: s => <HystView x={T(s).clearWellPct} lo={T(s).cwAssistStart} hi={T(s).cwAssistStop} out={T(s).logic.assistDemand} trueBelow names={['no assist', 'ASSIST']} />,
    m: [{ file: TP, from: 'if cw < obj.CwAssistStart', n: 2 }],
  },
  't.raw': {
    title: 'Raw water turbidity AIT-RAW', type: 'AI — turbidimeter at the intake',
    what: 'River turbidity. It drives the coagulant dose (feed-forward) and protects the works: a river event above RawTurbStop stops the intake. Out of range = analyzer fault (latched).',
    pins: s => [{ name: 'turbidity', dir: 'out', v: T(s).rawTurbNtu, unit: 'NTU' }, { name: 'analyzer fault', dir: 'state', v: T(s).alarms.rawAnalyzer },
      { name: 'river event (sim)', dir: 'state', v: s.sim.contamination }],
    m: [{ file: TP, from: 'obj.AlarmRawAnalyzer = obj.AlarmRawAnalyzer', n: 2, note: 'plausibility 0…1000 NTU' }, { file: PL, from: 'tgt = obj.RawTurbBase', n: 6, note: 'plant: river model' }],
    links: [{ id: 't.rawHigh', label: 'RAW HIGH latch' }, { id: 't.ff', label: 'Jar-test dose curve' }],
  },
  't.rawHigh': {
    title: 'RAW HIGH — stop / resume', type: 'TON + TON + SR — self-clearing trip',
    what: 'Stop the intake when the river stays above RawTurbStop for RawStopDelay; resume automatically once it stays below RawTurbResume for RawResumeDelay. Between the two limits the state holds. The clear well rides through, so the town keeps clean water.',
    pins: s => [{ name: 'raw turbidity', dir: 'in', v: T(s).rawTurbNtu, unit: 'NTU', ref: 't.raw' },
      { name: 'stop > / resume <', dir: 'par', v: `${T(s).rawStop} / ${T(s).rawResume} NTU` },
      { name: 'stop TON', dir: 'state', v: `${T(s).timers.rawHigh.et.toFixed(0)}/${T(s).timers.rawHigh.pt} s` },
      { name: 'resume TON', dir: 'state', v: `${T(s).timers.rawClear.et.toFixed(0)}/${T(s).timers.rawClear.pt} s` },
      { name: 'RAW HIGH', dir: 'out', v: T(s).alarms.rawHigh, ref: 't.permit' }],
    trace: s => [{ name: 'raw turbidity', v: T(s).rawTurbNtu, unit: 'NTU' }, { name: 'RAW HIGH', v: T(s).alarms.rawHigh }, { name: 'intake running', v: T(s).intakeRunning.some(Boolean) }],
    view: s => <SetResetView setCond={T(s).rawTurbNtu > T(s).rawStop} setT={T(s).timers.rawHigh} resetCond={T(s).rawTurbNtu < T(s).rawResume}
      resetT={T(s).timers.rawClear} q={T(s).alarms.rawHigh} setLabel={`raw > ${T(s).rawStop} NTU`} resetLabel={`raw < ${T(s).rawResume} NTU`} />,
    m: [{ file: TP, from: 'hiQ = obj.RawHighTimer.update', n: 3 }, TON_SRC],
  },
  't.permit': {
    title: 'AND intake permit', type: 'AND — 5 interlocks',
    what: 'The intake may only run while all of these hold. Any one missing stops both pumps at once, in every mode.',
    pins: s => intakeTerms(s).map((t): Pin => ({ name: t.label, dir: 'in', v: t.v, ref: t.ref })).concat([{ name: 'permit (= ¬inhibit)', dir: 'out', v: !T(s).logic.inhibit }]),
    view: s => <GateView op="AND" terms={intakeTerms(s)} out={!T(s).logic.inhibit} />,
    m: [{ file: TP, from: 'inhibit = obj.EStop', n: 2 }],
  },
  't.duty': {
    title: 'Duty / assist selector', type: 'SEQUENCER — duty rotation + failover',
    what: 'The duty pump runs on demand; the other joins on assist demand after the stagger delay. Duty rotates on every new fill cycle when both pumps are available, so wear is shared. If the lead is not available the other takes over (failover). MANUAL: operator commands; OFF: nothing.',
    pins: s => [{ name: 'mode', dir: 'in', v: T(s).mode }, { name: 'demand', dir: 'in', v: T(s).logic.demand, ref: 't.hyLead' },
      { name: 'assist demand', dir: 'in', v: T(s).logic.assistDemand, ref: 't.hyAssist' }, { name: 'stagger TON', dir: 'in', v: q(T(s).timers.stagger), ref: 't.stagger' },
      { name: 'duty', dir: 'state', v: `IP-${T(s).duty}` }, { name: 'lead after failover', dir: 'state', v: `IP-${T(s).lead}` },
      { name: 'request IP-1', dir: 'out', v: T(s).logic.req[0], ref: 't.ip1' }, { name: 'request IP-2', dir: 'out', v: T(s).logic.req[1], ref: 't.ip2' }],
    view: s => <Table head={['pump', 'enabled', 'fault', 'available', 'role', 'request', 'running']} rows={[0, 1].map(i => [
      `IP-${i + 1}`, <B v={T(s).intakeEnabled[i]} />, <B v={T(s).alarms.intakeFault[i]} />, <B v={T(s).logic.avail[i]} />,
      T(s).lead === i + 1 ? 'lead' : 'assist', <B v={T(s).logic.req[i]} />, <B v={T(s).intakeRunning[i]} />])} />,
    m: [{ file: TP, from: 'avail = obj.IntakeEnabled', to: 'inhibit = obj.EStop' }, { file: TP, from: 'req = [false false];', n: 10 }],
    links: [{ id: 't.ip1', label: 'IP-1' }, { id: 't.ip2', label: 'IP-2' }, { id: 't.permit', label: 'Intake permit' }],
  },
  't.stagger': {
    title: 'Assist stagger — TON', type: 'TON — on-delay timer',
    what: 'The assist pump starts only after the lead has run with assist demand for StaggerDelay — two motors never start in the same second (inrush current, water hammer).',
    pins: s => tpins('stagger done', T(s).timers.stagger, T(s).logic.assistDemand && T(s).intakeCmd.some(Boolean), 'IN = lead running ∧ assist demand'),
    view: s => tonView(T(s).timers.stagger, T(s).logic.assistDemand && T(s).intakeCmd.some(Boolean)),
    m: [{ file: TP, from: 'stagger = obj.StaggerTimer.update', n: 2 }, TON_SRC],
  },
  't.rawFlow': {
    title: 'Raw water flow FT-RAW', type: 'AI — magnetic flow meter',
    what: 'Flow through the works inlet. Proves there is water to dose into (no coagulant into a dead pipe).',
    pins: s => [{ name: 'flow', dir: 'out', v: T(s).rawFlowM3h, unit: 'm³/h' }],
    m: [{ file: PL, from: "'RawFlow', max(0, obj.RawFlow", n: 1, note: 'what the PLC reads' }],
    links: [{ id: 't.prove', label: 'Flow proving TON' }],
  },
  't.prove': {
    title: 'Raw flow proven — CMP + TON', type: 'CMP + TON',
    what: 'Coagulant is dosed only once the raw flow has been above FlowMin for FlowProveDelay.',
    pins: s => tpins('flow proven', T(s).timers.flowProve, T(s).rawFlowM3h > 10, 'IN = raw flow > 10 m³/h'),
    view: s => tonView(T(s).timers.flowProve, T(s).rawFlowM3h > 10),
    m: [{ file: TP, from: 'obj.FlowProven = obj.FlowTimer.update', n: 1 }, TON_SRC],
  },
  't.ff': {
    title: 'Coagulant dose — jar-test curve', type: 'ARITHMETIC — MUL / ADD / MIN',
    what: 'Flow-paced feed-forward: dose = CoagA + CoagB × raw turbidity, capped at CoagMax. The pump scales the dose by flow. If the raw analyzer fails, the last good dose is held (fail-safe: keep coagulating).',
    pins: s => [{ name: 'raw turbidity', dir: 'in', v: T(s).rawTurbNtu, unit: 'NTU', ref: 't.raw' }, { name: 'A / B', dir: 'par', v: `${T(s).coagA} + ${T(s).coagB}·raw` },
      { name: 'max', dir: 'par', v: T(s).coagMax, unit: 'mg/L' }, { name: 'analyzer fault → hold', dir: 'in', v: T(s).alarms.rawAnalyzer },
      { name: 'curve dose', dir: 'out', v: Math.min(T(s).coagA + T(s).coagB * T(s).rawTurbNtu, T(s).coagMax), unit: 'mg/L', ref: 't.dose' }],
    m: [{ file: TP, from: 'case "AUTO"', n: 5 }],
  },
  't.dose': {
    title: 'Dose select + interlocks', type: 'SWITCH + AND — dose output',
    what: 'AUTO: jar-test curve. MANUAL: operator dose. OFF: 0. Then forced to 0 unless the raw flow is proven and there is no E-stop.',
    pins: s => [{ name: 'mode', dir: 'in', v: T(s).mode }, { name: 'curve dose', dir: 'in', v: Math.min(T(s).coagA + T(s).coagB * T(s).rawTurbNtu, T(s).coagMax), unit: 'mg/L', ref: 't.ff' },
      { name: 'manual dose', dir: 'par', v: T(s).manualCoagDose, unit: 'mg/L' }, { name: 'flow proven', dir: 'in', v: T(s).flowProven, ref: 't.prove' },
      { name: '¬ E-stop', dir: 'in', v: !T(s).alarms.eStop }, { name: 'DP-2 set point', dir: 'out', v: T(s).coagDoseMgL, unit: 'mg/L', ref: 't.coag.do' }],
    view: s => <GateView op="AND" out={T(s).coagDoseMgL > 0} terms={[
      { label: `mode ${T(s).mode} → ${T(s).mode === 'AUTO' ? 'curve' : T(s).mode === 'MANUAL' ? 'manual' : '0'}`, v: T(s).mode !== 'OFF' },
      { label: 'raw flow proven', v: T(s).flowProven, ref: 't.prove' }, { label: '¬ E-stop', v: !T(s).alarms.eStop }]} />,
    m: [{ file: TP, from: 'switch obj.Mode', n: 10 }],
  },
  't.coagFb': {
    title: 'Coagulant pump feedback — TON', type: 'TON + SR — supervision',
    what: 'Dose commanded but no running feedback from the dosing pump for CoagFbTimeout → coagulant pump fault (latched). Without coagulant the clarifiers stop settling and the filters load up fast.',
    pins: s => [...tpins('fault', T(s).timers.coagFb, T(s).coagDoseMgL > 0 && !T(s).coagRunning, 'IN = dose > 0 ∧ ¬running'), { name: 'FAULT (latched)', dir: 'out', v: T(s).alarms.coagFault }],
    view: s => tonView(T(s).timers.coagFb, T(s).coagDoseMgL > 0 && !T(s).coagRunning),
    m: [{ file: TP, from: 'obj.CoagFbTimer.PT', n: 4 }, TON_SRC],
  },
  't.coag.do': {
    title: 'Coagulant dosing pump DP-2', type: 'AO — dose set point (4-20 mA)',
    what: 'Aluminium sulphate dosing pump at the flash mixer, flow-paced: the set point is in mg/L.',
    pins: s => [{ name: 'set point', dir: 'out', v: T(s).coagDoseMgL, unit: 'mg/L' }, { name: 'running feedback', dir: 'in', v: T(s).coagRunning },
      { name: 'settled turbidity', dir: 'state', v: T(s).settledTurbNtu, unit: 'NTU' }],
    m: [{ file: PL, from: 'obj.CoagRunning = out.CoagDoseMgL > 0', to: 'carry = ', note: 'plant: coagulation efficiency' }],
    links: [{ id: 't.coagFb', label: 'Feedback TON' }],
  },
  't.settled': {
    title: 'Settled water turbidity — alarm', type: 'AI + CMP + TON — operator alarm',
    what: 'Turbidity leaving the clarifiers. Above SettledHigh for SettledDelay: settled-water-high warning (bad coagulation or sludge carry-over). Clears below 70 % of the limit.',
    pins: s => [{ name: 'settled turbidity', dir: 'in', v: T(s).settledTurbNtu, unit: 'NTU' }, ...tpins('alarm', T(s).timers.settled, T(s).settledTurbNtu > 3, 'IN = settled > 3 NTU'),
      { name: 'SETTLED HIGH', dir: 'out', v: T(s).alarms.settledHigh }],
    view: s => tonView(T(s).timers.settled, T(s).settledTurbNtu > 3),
    m: [{ file: TP, from: 'obj.SettledTimer.PT', n: 6 }],
  },
  't.blowCycle': {
    title: 'Blow-down cycle — TON pulse', type: 'TON — free-running pulse generator',
    what: 'A TON whose IN is its own inverted Q: one-scan pulse every BlowInterval. Each pulse starts one timed blow-down, alternating clarifiers.',
    pins: s => tpins('pulse', T(s).timers.blowCycle, !q(T(s).timers.blowCycle), 'IN = ¬Q'),
    view: s => tonView(T(s).timers.blowCycle, true, 'IN = NOT Q (previous scan): Q is TRUE for exactly one scan, then the timer restarts.'),
    m: [{ file: TP, from: 'pulse = obj.BlowCycle.update', n: 1 }, TON_SRC],
    links: [{ id: 't.alt', label: 'Alternate' }],
  },
  't.alt': {
    title: 'Alternate clarifier', type: 'TOGGLE + AND',
    what: 'On each pulse the next clarifier gets a timed blow-down — but only if its blanket is at least SludgeMinBlow (a thin blanket would only waste water). Then the pointer toggles to the other clarifier.',
    pins: s => [{ name: 'pulse', dir: 'in', v: q(T(s).timers.blowCycle), ref: 't.blowCycle' }, { name: 'next', dir: 'state', v: `CL-${T(s).blowNext}` },
      { name: 'min blanket', dir: 'par', v: T(s).sludgeMinBlow, unit: '%' },
      { name: 'timed blow CL-1', dir: 'out', v: T(s).blowActive[0], ref: 't.blow1' }, { name: 'timed blow CL-2', dir: 'out', v: T(s).blowActive[1], ref: 't.blow2' }],
    m: [{ file: TP, from: 'if pulse && obj.Mode ~= "OFF"', n: 4 }],
  },
  't.seq': {
    title: 'Backwash sequencer', type: 'SEQUENCER — step chain (SFC-style)',
    what: 'Serves one filter at a time, dirtiest requesting filter first, when the wash permissives hold. Steps: 1 DRAIN → 2 AIR SCOUR (blower) → 3 WATER WASH (backwash pump) → 4 RINSE TO WASTE → back in service; each step is timed by one TON. Missing blower / pump feedback, E-stop or mains failure abort: the filter is held out of service (step 6) until “Reset alarms”.',
    pins: s => [{ name: 'requests F1..F4', dir: 'in', v: T(s).filters.request.map(b => (b ? '1' : '0')).join(' '), ref: 't.req1' },
      { name: 'permit', dir: 'in', v: bwTerms(s).every(t => t.v), ref: 't.bwPermit' },
      { name: 'active filter', dir: 'state', v: T(s).bwActive ? `F${T(s).bwActive}` : '—' },
      { name: 'step', dir: 'state', v: T(s).bwActive ? `${T(s).filters.step[T(s).bwActive - 1]} ${T(s).filters.stepName[T(s).bwActive - 1]}` : '—' },
      { name: 'step TON', dir: 'state', v: `${T(s).timers.step.et.toFixed(0)} / ${T(s).timers.step.pt} s` },
      { name: 'blocked by a permissive', dir: 'out', v: T(s).bwBlocked }, { name: 'washes done', dir: 'state', v: String(T(s).bwCount) },
      { name: 'air blower AB-1', dir: 'out', v: T(s).airBlower, ref: 't.ab' }, { name: 'backwash pump BWP-1', dir: 'out', v: T(s).bwPump, ref: 't.bwp' }],
    trace: s => [{ name: 'active filter', v: T(s).bwActive }, { name: 'step', v: T(s).bwActive ? T(s).filters.step[T(s).bwActive - 1] : 0 },
      { name: 'air blower', v: T(s).airBlower }, { name: 'backwash pump', v: T(s).bwPump }],
    view: s => {
      const k = T(s).bwActive, st = k ? T(s).filters.step[k - 1] : 0
      return <>
        <SeqView steps={['DRAIN', 'AIR SCOUR', 'WATER WASH', 'RINSE']} active={st >= 1 && st <= 4 ? st : 0} et={T(s).timers.step.et} pt={T(s).timers.step.pt} />
        <Table head={['filter', 'step', 'head loss', 'filtrate', 'run h', 'request']} pick={k ? k - 1 : undefined}
          rows={T(s).filters.step.map((x, i) => [`F${i + 1}`, `${x} ${T(s).filters.stepName[i]}`, `${fmtNum(T(s).filters.headLossM[i])} m`,
            `${fmtNum(T(s).filters.turbNtu[i])} NTU`, fmtNum(T(s).filters.runTimeS[i] / 3600), <B v={T(s).filters.request[i]} />])} />
      </>
    },
    m: [{ file: TP, from: '% ---- 6. Filters: start one backwash', to: '% ---- 8. Write outputs' }, TON_SRC],
    links: [{ id: 't.bwPermit', label: 'Wash permissives' }, { id: 't.auxFb', label: 'Blower / pump feedback' }, { id: 't.req1', label: 'F1 request' }],
  },
  't.bwPermit': {
    title: 'AND backwash permissives', type: 'AND — 7 inputs',
    what: 'A backwash only starts when it cannot hurt: enough wash water in the clear well, enough filters left to carry the flow, nothing else washing, no abort pending.',
    pins: s => bwTerms(s).map((t): Pin => ({ name: t.label, dir: 'in', v: t.v, ref: t.ref })),
    view: s => <GateView op="AND" terms={bwTerms(s)} out={bwTerms(s).every(t => t.v)} />,
    m: [{ file: TP, from: 'permit = obj.BwActive == 0', n: 3 }],
  },
  't.auxFb': {
    title: 'Blower / wash pump feedback — TON', type: 'TON — sequence supervision',
    what: 'In AIR SCOUR the blower, in WATER WASH the backwash pump must report running within AuxFbTimeout. Otherwise the wash is aborted and the filter held out of service.',
    pins: s => [...tpins('abort', T(s).timers.auxFb, T(s).timers.auxFb.et > 0), { name: 'blower running', dir: 'in', v: T(s).blowerRunning },
      { name: 'wash pump running', dir: 'in', v: T(s).bwPumpRunning }, { name: 'BACKWASH FAULT', dir: 'out', v: T(s).alarms.backwashFault }],
    view: s => tonView(T(s).timers.auxFb, T(s).timers.auxFb.et > 0),
    m: [{ file: TP, from: 'auxBad = (s == 2', n: 6 }],
  },
  't.ab': {
    title: 'Air blower AB-1', type: 'DO — motor contactor',
    what: 'Air scour: loosens the sand bed before the water wash.',
    pins: s => [{ name: 'run', dir: 'out', v: T(s).airBlower }, { name: 'running feedback', dir: 'in', v: T(s).blowerRunning }, { name: 'fault injected (sim)', dir: 'state', v: s.sim.blowerFault }],
    m: [{ file: TP, from: 'obj.AirBlower = run', n: 1 }],
  },
  't.bwp': {
    title: 'Backwash pump BWP-1', type: 'DO — motor contactor',
    what: 'Pumps clear-well water up through the filter (300 m³/h) to wash the captured solids to the wash-water trough.',
    pins: s => [{ name: 'run', dir: 'out', v: T(s).bwPump }, { name: 'running feedback', dir: 'in', v: T(s).bwPumpRunning }, { name: 'fault injected (sim)', dir: 'state', v: s.sim.bwPumpFault }],
    m: [{ file: TP, from: 'obj.BwPump = run', n: 1 }, { file: PL, from: 'if obj.BwPumpRunning', n: 3, note: 'plant: the wash' }],
  },
}

/* ============================== PUMP STATION ============================== */

const stationTerms = (s: S): Term[] => {
  const a = P(s).alarms
  return [
    { label: '¬ E-stop', v: !a.eStop }, { label: '¬ mains failure', v: !a.powerFail },
    { label: '¬ reservoir low (dry run)', v: !a.reservoirLow, ref: 'p.hyRes' },
    { label: '¬ tank high-high (overflow)', v: !a.tankHighHigh, ref: 'p.hyHH' },
    { label: '¬ dead-head trip', v: !a.deadHead, ref: 'p.dead' },
    { label: 'QualityOK (from dosing program)', v: P(s).qualityOK, ref: 'q.turb' },
    { label: 'mode ≠ OFF', v: P(s).mode !== 'OFF' }]
}

const puDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  return {
    [`p.pu${n}`]: {
      title: `Pump PU-${n} — anti-cycling + feedback`, type: 'TON ×3 + SR — motor supervision',
      what: `In AUTO a stopped pump may only start once MinOffTime has elapsed and, once started, keeps running for MinRunTime (no motor cycling). Missing running feedback for FbTimeout latches a pump fault and the standby pump takes over.`,
      pins: s => [{ name: 'request', dir: 'in', v: L(s).pumpReq[i], ref: 'p.duty' }, { name: 'available', dir: 'in', v: L(s).pumpAvail[i] },
        { name: 'min-off elapsed', dir: 'state', v: q(P(s).timers.minOff[i]) }, { name: 'min-run done', dir: 'state', v: q(P(s).timers.minRun[i]) },
        { name: 'running feedback', dir: 'in', v: P(s).pumpRunning[i] }, { name: 'FAULT (latched)', dir: 'out', v: P(s).alarms.pumpFault[i] },
        { name: `PU-${n} RUN`, dir: 'out', v: P(s).pumpCmd[i], ref: `p.pu${n}.do` }],
      view: s => tonView(P(s).timers.feedback[i], L(s).fbIn[i], 'Feedback TON: IN = RUN ∧ ¬running feedback; Q latches PUMP FAULT.'),
      m: [{ file: PS, from: '% ---- 4. Anti-cycling', to: '% ---- 5. Feedback' }, { file: PS, from: 'obj.FbTimer(i).PT = obj.FbTimeout;', n: 7 }, TON_SRC],
      st: [{ file: ST, from: '(* ---- 4. Anti-cycling', to: '(* ---- 5. Feedback' }, { file: ST, from: 'tonFb[i](IN', n: 2 }],
    },
    [`p.pu${n}.do`]: {
      title: `Transfer pump PU-${n}`, type: 'DO — motor contactor',
      what: 'Transfer pump from the clear well R1 to the elevated tank T1 (parallel pair).',
      pins: s => [{ name: 'RUN', dir: 'out', v: P(s).pumpCmd[i] }, { name: 'running feedback', dir: 'in', v: P(s).pumpRunning[i] },
        { name: 'station flow', dir: 'state', v: P(s).flowM3h, unit: 'm³/h' }, { name: 'fault injected (sim)', dir: 'state', v: !!s.sim.pumpFault[i] }],
      m: [{ file: PS, from: 'obj.Pump = pump;', n: 1 }],
      st: [{ file: ST, from: '(* ---- 6. Min run', to: 'END_FUNCTION_BLOCK' }],
    },
  }
}

const stationDefs: Record<string, Def> = {
  ...puDefs(0), ...puDefs(1),
  'p.tank': {
    title: 'Tank T1 level', type: 'AI — level transmitter',
    what: 'Elevated tank feeding the three DMAs by gravity. The pump station keeps it between TankStart and TankStop.',
    pins: s => [{ name: 'level', dir: 'out', v: P(s).tankLevelPct, unit: '%' }],
    m: [{ file: PL, from: 'vol = obj.TankLevel / 100', n: 6, note: 'plant: tank balance' }],
    links: [{ id: 'p.hyDuty', label: 'HYST demand' }, { id: 'p.hyHH', label: 'HYST high-high' }],
  },
  'p.res': {
    title: 'Clear well R1 level', type: 'AI — level transmitter',
    what: 'Suction side of the pump station (same tank as the treatment works’ clear well).',
    pins: s => [{ name: 'level', dir: 'out', v: P(s).reservoirLevelPct, unit: '%' }],
    m: [{ file: PL, from: 'rv = obj.ResLevel / 100', n: 2 }],
    links: [{ id: 'p.hyRes', label: 'HYST dry-run' }],
  },
  'p.hyDuty': {
    title: 'Fill demand — HYST', type: 'HYST — two-point switch',
    what: 'Fill the tank below TankStart, stop at TankStop.',
    pins: s => [{ name: 'tank', dir: 'in', v: P(s).tankLevelPct, unit: '%', ref: 'p.tank' }, { name: 'on < / off ≥', dir: 'par', v: `${P(s).tankStart} / ${P(s).tankStop} %` },
      { name: 'demand', dir: 'out', v: L(s).pumpDemand, ref: 'p.duty' }],
    view: s => <HystView x={P(s).tankLevelPct} lo={P(s).tankStart} hi={P(s).tankStop} out={L(s).pumpDemand} trueBelow names={['no demand', 'FILL']} />,
    m: [{ file: PS, from: 'if lvl < obj.TankStart', n: 2 }],
    st: [{ file: ST, from: '(* ---- 1. Input conditioning / alarms', to: '(* ---- 2. Duty' }],
  },
  'p.hyAssist': {
    title: 'Assist demand — HYST', type: 'HYST — two-point switch',
    what: 'Second pump joins below AssistStart, leaves at AssistStop.',
    pins: s => [{ name: 'tank', dir: 'in', v: P(s).tankLevelPct, unit: '%', ref: 'p.tank' }, { name: 'on < / off ≥', dir: 'par', v: `${P(s).assistStart} / ${P(s).assistStop} %` },
      { name: 'assist demand', dir: 'out', v: L(s).assistDemand, ref: 'p.duty' }],
    view: s => <HystView x={P(s).tankLevelPct} lo={P(s).assistStart} hi={P(s).assistStop} out={L(s).assistDemand} trueBelow names={['no assist', 'ASSIST']} />,
    m: [{ file: PS, from: 'if lvl < obj.AssistStart', n: 2 }],
  },
  'p.hyRes': {
    title: 'Dry-run protection — HYST', type: 'HYST — trip / reset',
    what: 'Trip below ResLowTrip (pumps would cavitate), reset only above ResLowReset.',
    pins: s => [{ name: 'clear well', dir: 'in', v: P(s).reservoirLevelPct, unit: '%', ref: 'p.res' }, { name: 'trip < / reset >', dir: 'par', v: '15 / 30 %' },
      { name: 'RESERVOIR LOW', dir: 'out', v: P(s).alarms.reservoirLow, ref: 'p.permit' }],
    view: s => <HystView x={P(s).reservoirLevelPct} lo={15} hi={30} out={P(s).alarms.reservoirLow} trueBelow names={['ok', 'TRIP']} />,
    m: [{ file: PS, from: 'if in.ResLevel < obj.ResLowTrip', n: 5 }],
  },
  'p.hyHH': {
    title: 'Overflow protection — HYST', type: 'HYST — trip / reset',
    what: 'Trip at TankHighHigh, reset below TankStop: a failed level switch must never overflow the tank.',
    pins: s => [{ name: 'tank', dir: 'in', v: P(s).tankLevelPct, unit: '%', ref: 'p.tank' }, { name: 'trip ≥ / reset <', dir: 'par', v: `97 / ${P(s).tankStop} %` },
      { name: 'TANK HH', dir: 'out', v: P(s).alarms.tankHighHigh, ref: 'p.permit' }],
    view: s => <HystView x={P(s).tankLevelPct} lo={P(s).tankStop} hi={97} out={P(s).alarms.tankHighHigh} trueBelow={false} names={['ok', 'TRIP']} />,
    m: [{ file: PS, from: 'if lvl >= obj.TankHighHigh', n: 5 }],
  },
  'p.permit': {
    title: 'AND pumping permitted', type: 'AND — 7 interlocks',
    what: 'Any interlock missing stops both pumps at once, in every mode. QualityOK comes from the dosing program in the same scan: dirty water is not pumped into the tank.',
    pins: s => stationTerms(s).map((t): Pin => ({ name: t.label, dir: 'in', v: t.v, ref: t.ref })).concat([{ name: 'permit (= ¬inhibit)', dir: 'out', v: !L(s).pumpInhibit }]),
    view: s => <GateView op="AND" terms={stationTerms(s)} out={!L(s).pumpInhibit} />,
    m: [{ file: PS, from: 'inhibit = obj.EStop', n: 2 }, { file: WP, from: 'in.QualityOK = obj.Quality.QualityOK;', n: 1, note: 'QualityOK passed within the scan' }],
    st: [{ file: ST, from: '(* ---- 1. Input conditioning / alarms', to: '(* ---- 2. Duty' }],
  },
  'p.duty': {
    title: 'Duty / assist selector', type: 'SEQUENCER — duty rotation + failover',
    what: 'Duty pump fills on demand; the assist pump joins after the stagger delay. Duty rotates on every new fill cycle; an unavailable lead fails over to the other pump.',
    pins: s => [{ name: 'mode', dir: 'in', v: P(s).mode }, { name: 'demand', dir: 'in', v: L(s).pumpDemand, ref: 'p.hyDuty' },
      { name: 'assist demand', dir: 'in', v: L(s).assistDemand, ref: 'p.hyAssist' }, { name: 'stagger', dir: 'in', v: q(P(s).timers.stagger), ref: 'p.stagger' },
      { name: 'duty / lead', dir: 'state', v: `PU-${P(s).duty} / PU-${P(s).lead}` },
      { name: 'request PU-1', dir: 'out', v: L(s).pumpReq[0], ref: 'p.pu1' }, { name: 'request PU-2', dir: 'out', v: L(s).pumpReq[1], ref: 'p.pu2' }],
    view: s => <Table head={['pump', 'enabled', 'fault', 'available', 'role', 'request', 'running']} rows={[0, 1].map(i => [
      `PU-${i + 1}`, <B v={P(s).pumpEnabled[i]} />, <B v={P(s).alarms.pumpFault[i]} />, <B v={L(s).pumpAvail[i]} />,
      P(s).lead === i + 1 ? 'lead' : 'assist', <B v={L(s).pumpReq[i]} />, <B v={P(s).pumpRunning[i]} />])} />,
    m: [{ file: PS, from: '% ---- 2. Duty / standby selection', to: '% ---- 4. Anti-cycling' }],
    st: [{ file: ST, from: '(* ---- 2. Duty / standby', to: '(* ---- 4. Anti-cycling' }],
  },
  'p.stagger': {
    title: 'Assist stagger — TON', type: 'TON — on-delay timer',
    what: 'The assist pump starts StaggerDelay after the lead, never in the same scan.',
    pins: s => tpins('stagger', P(s).timers.stagger, L(s).assistDemand && P(s).pumpCmd.some(Boolean), 'IN = lead running ∧ assist demand'),
    view: s => tonView(P(s).timers.stagger, L(s).assistDemand && P(s).pumpCmd.some(Boolean)),
    m: [{ file: PS, from: 'stagger = obj.StaggerTimer.update', n: 2 }, TON_SRC],
    st: [{ file: ST, from: 'tonStagger(IN := Pump[lead]', n: 2 }],
  },
  'p.dis': {
    title: 'Discharge pressure PT-PS', type: 'AI — pressure transmitter',
    what: 'Pump station discharge pressure. A closed discharge valve makes the pumps run against shut-off head (dead-head) and overheat.',
    pins: s => [{ name: 'pressure', dir: 'out', v: P(s).dischargeBar, unit: 'bar' }, { name: 'discharge closed (sim)', dir: 'state', v: s.sim.dischargeClosed }],
    m: [{ file: PL, from: 'Qp = 0; Hd = obj.H0;', n: 1, note: 'plant: dead-head' }],
    links: [{ id: 'p.dead', label: 'Dead-head trip' }],
  },
  'p.dead': {
    title: 'Dead-head — CMP + TON + SR', type: 'CMP + TON + SR — latched trip',
    what: 'Any pump running with discharge above DeadHeadBar for DeadHeadDelay trips both pumps; latched until reset.',
    pins: s => [{ name: 'discharge', dir: 'in', v: P(s).dischargeBar, unit: 'bar', ref: 'p.dis' },
      ...tpins('trip', P(s).timers.deadHead, L(s).deadHeadCond, 'IN = running ∧ P > 5.5 bar'), { name: 'DEAD-HEAD (latched)', dir: 'out', v: P(s).alarms.deadHead }],
    view: s => <>{tonView(P(s).timers.deadHead, L(s).deadHeadCond)}<SrView set={q(P(s).timers.deadHead)} q={P(s).alarms.deadHead} setLabel="TON Q" /></>,
    m: [{ file: PS, from: 'obj.DiagDeadHeadCond', n: 6 }, TON_SRC],
    st: [{ file: ST, from: 'tonDeadHead(IN', n: 2 }],
  },
}

/* =========================== DOSING AND QUALITY ========================== */

const holdTerms = (s: S): Term[] => [
  { label: 'plant analyzer fault', v: Q(s).alarms.analyzer[0], ref: 'q.range' },
  { label: '¬ flow proven', v: !Q(s).flowProven, ref: 'q.prove' },
  { label: 'mode ≠ AUTO', v: Q(s).mode !== 'AUTO' }]

const dmaQualDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  return {
    [`q.dma${n}`]: {
      get title() { return `${dmaName(i)} quality alarms` }, type: 'CMP ×4 + TON ×4 — delayed, self-clearing',
      what: 'Chlorine low / high, turbidity high and pH out of range at the DMA analyzer, each confirmed for DmaAlarmDelay and cleared by its own hysteresis. Warnings for the operator and for SPECTRAL’s water-quality agent.',
      pins: s => [{ name: 'chlorine', dir: 'in', v: Q(s).clDmaMgL[i], unit: 'mg/L' }, { name: 'turbidity', dir: 'in', v: Q(s).turbDmaNtu[i], unit: 'NTU' },
        { name: 'pH', dir: 'in', v: Q(s).phDma[i] }, { name: 'Cl LOW', dir: 'out', v: Q(s).alarms.chlorineLow[i] }, { name: 'Cl HIGH', dir: 'out', v: Q(s).alarms.chlorineHigh[i] },
        { name: 'TURBIDITY', dir: 'out', v: Q(s).alarms.turbidity[i] }, { name: 'pH', dir: 'out', v: Q(s).alarms.ph[i] }],
      view: s => <Table head={['check', 'value', 'limit', 'alarm']} rows={[
        ['chlorine low', fmtNum(Q(s).clDmaMgL[i]), '< 0.2 mg/L', <B v={Q(s).alarms.chlorineLow[i]} />],
        ['chlorine high', fmtNum(Q(s).clDmaMgL[i]), '> 2.0 mg/L', <B v={Q(s).alarms.chlorineHigh[i]} />],
        ['turbidity', fmtNum(Q(s).turbDmaNtu[i]), '> 1.0 NTU', <B v={Q(s).alarms.turbidity[i]} />],
        ['pH', fmtNum(Q(s).phDma[i]), '6.5 … 8.5', <B v={Q(s).alarms.ph[i]} />]]} />,
      m: [{ file: QC, from: '% ---- 5. DMA quality alarms', to: 'function resetAlarms' }, { file: QC, from: 'function a = latchDelay', n: 4 }],
      st: [{ file: ST, from: '(* ---- 5. DMA alarms', to: 'END_FUNCTION_BLOCK' }],
    },
  }
}

const qualityDefs: Record<string, Def> = {
  ...Object.assign({}, ...Array.from({ length: LIMITS.maxDmas }, (_, i) => dmaQualDefs(i))),
  'q.flow': {
    title: 'Pump station flow FT-PS', type: 'AI — flow meter',
    what: 'Water leaving the pump station: the dose is flow-paced and only allowed while flow is proven.',
    pins: s => [{ name: 'flow', dir: 'out', v: P(s).flowM3h, unit: 'm³/h' }],
    m: [{ file: PL, from: "'PumpFlow', max(0, obj.PumpFlow", n: 1 }],
    links: [{ id: 'q.prove', label: 'Flow proving' }],
  },
  'q.prove': {
    title: 'Flow proven — CMP + TON', type: 'CMP + TON',
    what: 'Flow above FlowMin for FlowProveDelay. No chlorine into a dead pipe.',
    pins: s => tpins('flow proven', L(s).timers.flowProve, P(s).flowM3h > 5, 'IN = flow > 5 m³/h'),
    view: s => tonView(L(s).timers.flowProve, P(s).flowM3h > 5),
    m: [{ file: QC, from: '% ---- 2. Flow proving', to: '% ---- 3.' }, TON_SRC],
    st: [{ file: ST, from: '(* ---- 2. Flow proving', n: 3 }],
  },
  'q.cl': {
    title: 'Chlorine residual AIT-CL-PS', type: 'AI — chlorine analyzer',
    what: 'Free chlorine leaving the pump station, the measured value of the PI loop. Out of 0…5 mg/L = analyzer fault.',
    pins: s => [{ name: 'chlorine', dir: 'out', v: Q(s).clPlantMgL, unit: 'mg/L' }, { name: 'set point', dir: 'par', v: Q(s).clSetMgL, unit: 'mg/L' }],
    m: [{ file: PL, from: 'clp = max(0, obj.ClPlantMeas', n: 2 }],
    links: [{ id: 'q.range', label: 'Plausibility' }, { id: 'q.pi', label: 'PI trim' }],
  },
  'q.range': {
    title: 'Analyzer plausibility — RANGE + SR', type: 'RANGE + SR — latched fault',
    what: 'A 4-20 mA wire break reads outside 0…5 mg/L. The fault latches and holds the PI (dose = feed-forward + last trim: keep disinfecting).',
    pins: s => [{ name: 'chlorine', dir: 'in', v: Q(s).clPlantMgL, unit: 'mg/L', ref: 'q.cl' }, { name: 'ANALYZER FAULT', dir: 'out', v: Q(s).alarms.analyzer[0] }],
    view: s => <CmpView value={Q(s).clPlantMgL} th={5} op=">" min={-1} max={6} unit="mg/L" out={Q(s).alarms.analyzer[0]} label="valid band 0…5 mg/L — outside → fault (latched)" />,
    m: [{ file: QC, from: '% ---- 1. Input conditioning / analyzer', to: '% ---- 2.' }],
    st: [{ file: ST, from: '(* ---- 1. Analyzer plausibility', to: '(* ---- 2.' }],
  },
  'q.hold': {
    title: 'PI hold — OR', type: 'OR — 3 inputs',
    what: 'The integrator freezes (bumpless) while any of these is true.',
    pins: s => holdTerms(s).map((t): Pin => ({ name: t.label, dir: 'in', v: t.v, ref: t.ref })).concat([{ name: 'HOLD', dir: 'out', v: L(s).doseHold, ref: 'q.pi' }]),
    view: s => <GateView op="OR" terms={holdTerms(s)} out={L(s).doseHold} />,
    m: [{ file: QC, from: 'obj.DiagHold = ', n: 1 }],
  },
  'q.pi': {
    title: 'PI trim (Kp 0.6, Ti 300 s)', type: 'PI — with anti-windup clamp',
    what: 'Trims the flow-paced feed-forward dose so the residual meets the set point. The integral and the trim are clamped to ±TrimMax (anti-windup); the integral holds while HOLD is true.',
    pins: s => [{ name: 'set point', dir: 'par', v: Q(s).clSetMgL, unit: 'mg/L' }, { name: 'measured', dir: 'in', v: Q(s).clPlantMgL, unit: 'mg/L', ref: 'q.cl' },
      { name: 'error', dir: 'state', v: L(s).clError, unit: 'mg/L' }, { name: 'integral', dir: 'state', v: L(s).integral, unit: 'mg/L' },
      { name: 'HOLD', dir: 'in', v: L(s).doseHold, ref: 'q.hold' }, { name: 'trim', dir: 'out', v: Q(s).trimMgL, unit: 'mg/L', ref: 'q.sum' }],
    trace: s => [{ name: 'chlorine', v: Q(s).clPlantMgL, unit: 'mg/L' }, { name: 'trim', v: Q(s).trimMgL, unit: 'mg/L' }, { name: 'dose', v: Q(s).doseMgL, unit: 'mg/L' }, { name: 'hold', v: L(s).doseHold }],
    m: [{ file: QC, from: 'obj.DiagError = ', n: 6 }],
    st: [{ file: ST, from: '(* ---- 3. PI with', to: 'tonOverdose(IN' }],
  },
  'q.sum': {
    title: 'Dose = FF + trim → select → limit', type: 'ADD + SWITCH + LIMIT + AND',
    what: 'AUTO: feed-forward 0.9 mg/L + PI trim. MANUAL: operator dose. OFF: 0. Forced to 0 without proven flow, on overdose or E-stop; limited to 0…DoseMax.',
    pins: s => [{ name: 'mode', dir: 'in', v: Q(s).mode }, { name: 'trim', dir: 'in', v: Q(s).trimMgL, unit: 'mg/L', ref: 'q.pi' },
      { name: 'flow proven', dir: 'in', v: Q(s).flowProven, ref: 'q.prove' }, { name: '¬ overdose', dir: 'in', v: !Q(s).alarms.overdose, ref: 'q.od' },
      { name: 'DP-1 set point', dir: 'out', v: Q(s).doseMgL, unit: 'mg/L', ref: 'q.dp1' }],
    view: s => <GateView op="AND" out={Q(s).doseMgL > 0} terms={[
      { label: `mode ${Q(s).mode}`, v: Q(s).mode !== 'OFF' }, { label: 'flow proven', v: Q(s).flowProven, ref: 'q.prove' },
      { label: '¬ overdose', v: !Q(s).alarms.overdose, ref: 'q.od' }, { label: '¬ E-stop', v: !P(s).alarms.eStop }]} />,
    m: [{ file: QC, from: 'switch obj.Mode', n: 5 }, { file: QC, from: 'if ~obj.FlowProven || obj.AlarmOverdose', n: 4 }],
  },
  'q.dp1': {
    title: 'Hypochlorite dosing pump DP-1', type: 'AO — dose set point',
    what: 'Sodium hypochlorite at the pump station outlet, flow-paced in mg/L.',
    pins: s => [{ name: 'set point', dir: 'out', v: Q(s).doseMgL, unit: 'mg/L' }],
    m: [{ file: QC, from: 'obj.DoseMgL = min(max(dose, 0), obj.DoseMax);', n: 1 }, { file: PL, from: 'obj.ClPump = max(0, out.DoseMgL - demandCl);', n: 1, note: 'plant: chlorine demand' }],
  },
  'q.od': {
    title: 'Overdose — CMP + TON + SR', type: 'CMP + TON + SR — latched trip',
    what: 'Residual above ClHighHigh for 60 s stops dosing until the operator resets (not while the analyzer is faulty).',
    pins: s => [...tpins('overdose', L(s).timers.overdose, Q(s).clPlantMgL > 2.5 && !Q(s).alarms.analyzer[0], 'IN = Cl > 2.5 ∧ analyzer ok'), { name: 'OVERDOSE (latched)', dir: 'out', v: Q(s).alarms.overdose }],
    view: s => <>{tonView(L(s).timers.overdose, Q(s).clPlantMgL > 2.5 && !Q(s).alarms.analyzer[0])}<SrView set={q(L(s).timers.overdose)} q={Q(s).alarms.overdose} setLabel="TON Q" /></>,
    m: [{ file: QC, from: 'if ~obj.AlarmAnalyzer(1)', n: 7 }],
    st: [{ file: ST, from: 'tonOverdose(IN', n: 2 }],
  },
  'q.turbAI': {
    title: 'Filtered water turbidity AIT-TU-PS', type: 'AI — turbidimeter',
    what: 'Turbidity of the water leaving the treatment works (flow-weighted filtrate of the filters in service).',
    pins: s => [{ name: 'turbidity', dir: 'out', v: Q(s).turbPlantNtu, unit: 'NTU' }],
    m: [{ file: PL, from: 'tf = sum(qf(pm)', n: 2, note: 'plant: filtrate mix' }],
    links: [{ id: 'q.turb', label: 'QualityOK permit' }],
  },
  'q.turb': {
    title: 'QualityOK permit — set / reset', type: 'TON + TON + SR — self-clearing',
    what: 'Turbidity above 1 NTU for 60 s withdraws QualityOK: the pump station stops filling the tank. Clears after 120 s below 0.7 NTU (automatic resume).',
    pins: s => [{ name: 'turbidity', dir: 'in', v: Q(s).turbPlantNtu, unit: 'NTU', ref: 'q.turbAI' }, { name: 'PLANT TURBIDITY', dir: 'state', v: Q(s).alarms.plantTurbidity },
      { name: 'QualityOK', dir: 'out', v: Q(s).qualityOK, ref: 'p.permit' }],
    view: s => <SetResetView setCond={Q(s).turbPlantNtu > 1} setT={L(s).timers.turb} resetCond={Q(s).turbPlantNtu < 0.7} resetT={L(s).timers.turbClear}
      q={Q(s).alarms.plantTurbidity} setLabel="turbidity > 1 NTU" resetLabel="turbidity < 0.7 NTU" />,
    m: [{ file: QC, from: '% ---- 4. Quality permit', to: '% ---- 5.' }],
    st: [{ file: ST, from: '(* ---- 4. Quality permit', to: '(* ---- 5.' }],
  },
}

/* ============================ NETWORK + SPECTRAL ========================== */

/* The network part follows the topology loaded on the PLC (setDrillNetwork, called by the logic
   view): drill ids stay positional (n.q1 = first DMA, n.v4 = fourth valve), titles use the real ids. */
const DEFAULT_VALVES: ValveDef[] = [
  { id: 'V-DMA1', kind: 'inlet', from: 'TRUNK', to: 'DMA1', normalOpen: true }, { id: 'V-DMA2', kind: 'inlet', from: 'TRUNK', to: 'DMA2', normalOpen: true },
  { id: 'V-DMA3', kind: 'inlet', from: 'TRUNK', to: 'DMA3', normalOpen: true }, { id: 'V-ISO-17', kind: 'isolation', from: 'DMA3', to: 'S-17', normalOpen: true },
  { id: 'V-ISO-18', kind: 'isolation', from: 'DMA3', to: 'S-17', normalOpen: true }, { id: 'V-BYP-23', kind: 'boundary', from: 'DMA2', to: 'DMA3', normalOpen: false }]
let NET: { dmas: string[]; valves: ValveDef[] } = { dmas: ['DMA1', 'DMA2', 'DMA3'], valves: DEFAULT_VALVES }
export function setDrillNetwork(t?: Topology) { if (t) NET = { dmas: t.dmas.map(d => d.id), valves: t.valves } }
const dmaName = (i: number) => NET.dmas[i] ?? `DMA #${i + 1}`
/** Valve the SPECTRAL write-path demo uses: the first segment isolation valve (V-ISO-17 by default). */
export const demoValve = () => Math.max(0, NET.valves.findIndex(v => v.kind === 'isolation'))
const valveRole = (v?: ValveDef) => !v ? 'Motorised valve'
  : v.kind === 'inlet' ? `Inlet valve of ${v.to} (from the trunk main)`
  : v.kind === 'boundary' ? `Boundary valve ${v.from} → ${v.to}, normally ${v.normalOpen ? 'open' : 'closed'} (re-supply of ${v.to})`
  : `Isolation valve of segment ${v.to} in ${v.from}`

const dmaDefs = (i: number): Record<string, Def> => {
  const n = i + 1
  const base = (s: S) => N(s).baselineM3h[i]
  const thr = (s: S) => (base(s) == null ? NaN : 1.3 * (base(s) as number) + 20)
  return {
    [`n.q${n}`]: {
      get title() { return `${dmaName(i)} inlet flow FT-${dmaName(i)}` }, type: 'AI — flow meter',
      what: 'District inlet flow. Compared with its own moving baseline (burst) and averaged over the night window (minimum night flow = leakage).',
      pins: s => [{ name: 'flow', dir: 'out', v: N(s).dmaFlowM3h[i], unit: 'm³/h' }, { name: 'baseline', dir: 'state', v: base(s) ?? NaN, unit: 'm³/h' }],
      m: [{ file: PL, from: 'q = max(0, obj.DmaFlow', n: 1 }],
      links: [{ id: `n.base${n}`, label: 'Baseline' }, { id: `n.burst${n}`, label: 'Burst' }, { id: `n.mnf${n}`, label: 'Night flow' }],
    },
    [`n.p${n}`]: {
      get title() { return `${dmaName(i)} critical-node pressure` }, type: 'AI — pressure transmitter',
      what: 'Pressure at the worst-served node of the district. −2.5 bar = 0 mA wire break.',
      pins: s => [{ name: 'pressure', dir: 'out', v: N(s).dmaPressureBar[i], unit: 'bar' }, { name: 'sensor fault (latched)', dir: 'state', v: N(s).alarms.pressureSensor[i] }],
      m: [{ file: NC, from: 'obj.AlarmPressureSensor = ', n: 2, note: 'plausibility −0.5 … 10.5 bar' }],
      st: [{ file: ST, from: 'tonLow[i](IN', n: 3 }],
      links: [{ id: `n.low${n}`, label: 'Low pressure' }],
    },
    [`n.low${n}`]: {
      get title() { return `${dmaName(i)} low pressure — CMP + TON` }, type: 'CMP + TON — delayed, hysteresis clear',
      what: 'Below LowPressBar for 60 s (sensor healthy) → LOW PRESSURE. Clears above LowPressBar + 0.3 bar.',
      pins: s => [{ name: 'pressure', dir: 'in', v: N(s).dmaPressureBar[i], unit: 'bar', ref: `n.p${n}` },
        ...tpins('low pressure', L(s).timers.lowPress[i], L(s).lowPressCond[i], 'IN = PT ok ∧ P < limit'), { name: 'LOW PRESSURE', dir: 'out', v: N(s).alarms.lowPressure[i] }],
      view: s => <><CmpView value={N(s).dmaPressureBar[i]} th={1.5} op="<" unit="bar" min={0} max={6} out={L(s).lowPressCond[i]} />{tonView(L(s).timers.lowPress[i], L(s).lowPressCond[i])}</>,
      m: [{ file: NC, from: 'obj.DiagLowCond(i) = ', n: 6 }, TON_SRC],
      st: [{ file: ST, from: 'tonLow[i](IN', n: 3 }],
    },
    [`n.base${n}`]: {
      get title() { return `${dmaName(i)} flow baseline — EWMA` }, type: 'FILTER — exponential moving average',
      what: 'Baseline = 15-min moving average of the inlet flow (τ = 60 s while arming after start-up). Frozen while a burst is being confirmed so the burst cannot hide itself; tracks again once latched.',
      pins: s => [{ name: 'flow', dir: 'in', v: N(s).dmaFlowM3h[i], unit: 'm³/h', ref: `n.q${n}` }, { name: 'armed', dir: 'in', v: L(s).armed, ref: 'n.arm' },
        { name: 'frozen (confirming)', dir: 'in', v: L(s).burstCond[i] && !N(s).alarms.burst[i] }, { name: 'baseline', dir: 'out', v: base(s) ?? NaN, unit: 'm³/h', ref: `n.burst${n}` }],
      trace: s => [{ name: 'flow', v: N(s).dmaFlowM3h[i], unit: 'm³/h' }, { name: 'baseline', v: base(s) ?? NaN, unit: 'm³/h' }, { name: 'burst threshold', v: thr(s), unit: 'm³/h' }],
      m: [{ file: NC, from: 'if isnan(obj.Baseline(i))', n: 7 }],
      st: [{ file: ST, from: 'IF NOT baseInit[i]', n: 4 }],
    },
    [`n.burst${n}`]: {
      get title() { return `${dmaName(i)} burst — CMP + TON + SR` }, type: 'CMP + TON + SR — latched alarm',
      what: 'Flow above 1.3 × baseline + 20 m³/h for 30 s (once armed) latches BURST. Optional local auto-isolation of the DMA inlet is off by default — SPECTRAL proposes the isolation (Mode 4) or executes it inside the signed envelope (Mode 5).',
      pins: s => [{ name: 'flow', dir: 'in', v: N(s).dmaFlowM3h[i], unit: 'm³/h', ref: `n.q${n}` }, { name: 'threshold', dir: 'state', v: thr(s), unit: 'm³/h', ref: `n.base${n}` },
        ...tpins('burst', L(s).timers.burst[i], L(s).burstCond[i], 'IN = armed ∧ Q > threshold'), { name: 'BURST (latched)', dir: 'out', v: N(s).alarms.burst[i] }],
      view: s => <><CmpView value={N(s).dmaFlowM3h[i]} th={Number.isFinite(thr(s)) ? thr(s) : 0} op=">" unit="m³/h" min={0} max={150} out={L(s).burstCond[i]} />
        {tonView(L(s).timers.burst[i], L(s).burstCond[i])}<SrView set={q(L(s).timers.burst[i])} q={N(s).alarms.burst[i]} setLabel="TON Q" /></>,
      m: [{ file: NC, from: 'obj.DiagBurstCond(i) = armed', n: 2 }, { file: NC, from: 'obj.BurstTimer(i).PT', n: 8 }],
      st: [{ file: ST, from: 'tonBurst[i](IN', n: 2 }],
    },
    [`n.mnf${n}`]: {
      get title() { return `${dmaName(i)} minimum night flow` }, type: 'INTEGRATOR — window average',
      what: 'Average inlet flow 02:00–04:00, when almost nobody uses water: what is left is mostly leakage. Above MnfLimit at 04:00 → night-flow warning (small leaks the burst logic cannot see).',
      pins: s => [{ name: 'window open', dir: 'in', v: L(s).mnfWindow }, { name: 'last average', dir: 'out', v: N(s).mnfM3h[i] ?? NaN, unit: 'm³/h' },
        { name: 'limit', dir: 'par', v: N(s).mnfLimitM3h[i], unit: 'm³/h' }, { name: 'NIGHT FLOW', dir: 'out', v: N(s).alarms.nightFlow[i] }],
      m: [{ file: NC, from: '% minimum night flow', to: '% ---- 4. Valve travel' }],
      st: [{ file: ST, from: 'FOR i := 1 TO 3 DO mnfAcc[i]', n: 9 }],
    },
  }
}

export const mailboxTerms = (s: S, k: number): Term[] => {
  const v = N(s).valves[k]
  const away = !(NET.valves[k]?.normalOpen ?? true)
  return [
    { label: 'valve known', v: true },
    { label: 'authority REMOTE (granted on the HMI)', v: v.authority === 'REMOTE' },
    { label: 'SPECTRAL heartbeat alive', v: N(s).linkAlive, ref: 'n.link' },
    { label: 'mode OperatorApproved (4) or ClosedLoop (5)', v: true },
    { label: 'valve healthy (no travel fault)', v: !v.fault, ref: `n.v${k + 1}` },
    { label: 'no valve moving, gap elapsed', v: !L(s).busy, ref: 'n.gap' },
    { label: 'Mode 5: inside the signed envelope', v: v.closedLoopAllowed },
    { label: `Mode 5: active ${N(s).closedLoopActive} < ${N(s).maxClosedLoopActive}`, v: N(s).closedLoopActive < N(s).maxClosedLoopActive || !away }]
}

const valveDefs = (k: number): Record<string, Def> => {
  const n = k + 1
  const id = () => NET.valves[k]?.id ?? `valve #${n}`
  const V = (s: S) => N(s).valves[k]
  return {
    [`n.v${n}`]: {
      get title() { return `${id()} — command, revert, travel` }, type: 'LATCH + TON ×2 — valve function block',
      what: `Commanded position written by the operator (HMI), by SPECTRAL (Mode 4 OperatorApproved / Mode 5 ClosedLoop, through the mailbox checks) or by the PLC itself. A Mode 5 action reverts after RevertTimeout unless confirmed. The travel TON raises a valve fault if the limit switch does not confirm within TravelTimeout.`,
      pins: s => [{ name: 'authority', dir: 'par', v: V(s).authority }, { name: 'in Mode 5 envelope', dir: 'par', v: V(s).closedLoopAllowed },
        { name: 'command source', dir: 'state', v: V(s).source }, { name: 'request id', dir: 'state', v: V(s).requestId || '—' },
        { name: 'revert pending', dir: 'state', v: V(s).revertPending }, { name: 'revert in', dir: 'state', v: V(s).revertRemainingS, unit: 's' },
        { name: 'moving', dir: 'state', v: V(s).moving }, { name: 'travel TON ET', dir: 'state', v: L(s).timers.travel[k].et, unit: 's' },
        { name: 'VALVE FAULT (latched)', dir: 'out', v: V(s).fault }, { name: 'open command', dir: 'out', v: V(s).cmdOpen, ref: `n.v${n}.do` }],
      view: s => <>{tonView(L(s).timers.revert[k], V(s).revertPending, 'Revert TON: IN = revert pending (Mode 5 not yet confirmed); Q → command back to the previous state, source REVERTED.')}
        {tonView(L(s).timers.travel[k], V(s).moving && !V(s).fault, 'Travel TON: IN = not at the commanded limit; Q → valve fault.')}</>,
      m: [{ file: NC, from: '% ---- 2. ClosedLoop revert timers', to: '% ---- 3. DMA supervision' }, { file: NC, from: '% ---- 4. Valve travel supervision', to: '% ---- 5. Write outputs' }],
      st: [{ file: ST, from: '(* ---- 2. Mode 5 revert', to: '(* ---- 3.' }, { file: ST, from: '(* ---- 4. Valve travel', to: '(* ---- 5.' }],
      links: [{ id: 'n.mailbox', label: 'SPECTRAL mailbox checks' }],
    },
    [`n.v${n}.do`]: {
      get title() { return id() }, type: 'DO — motorised valve (open command, ZSO / ZSC limit switches)',
      get what() { return `${valveRole(NET.valves[k])}. 30 s full stroke.` },
      pins: s => [{ name: 'open command', dir: 'out', v: V(s).cmdOpen }, { name: 'position', dir: 'in', v: V(s).positionPct, unit: '%' },
        { name: 'ZSO open limit', dir: 'in', v: V(s).open }, { name: 'ZSC closed limit', dir: 'in', v: V(s).closed }, { name: 'stuck (sim)', dir: 'state', v: !!s.sim.valveStuck[k] }],
      m: [{ file: NC, from: '% ---- 5. Write outputs', n: 4 }, { file: PL, from: '% ---- valve actuators', n: 5, note: 'plant: actuator' }],
      links: [{ id: `n.v${n}`, label: 'Valve function block' }],
    },
  }
}

const networkDefs: Record<string, Def> = {
  ...Object.assign({}, ...Array.from({ length: LIMITS.maxDmas }, (_, i) => dmaDefs(i))),
  ...Object.assign({}, ...Array.from({ length: LIMITS.maxValves }, (_, k) => valveDefs(k))),
  'n.arm': {
    title: 'Burst detection armed — TON', type: 'TON — start-up arming',
    what: 'After a PLC restart the baselines settle first (τ 60 s); burst detection is armed only after ArmTime. Prevents false bursts at start-up.',
    pins: s => tpins('armed', L(s).timers.arm, true, 'IN = TRUE'),
    view: s => tonView(L(s).timers.arm, true),
    m: [{ file: NC, from: 'armed = obj.ArmTimer.update', n: 2 }],
    st: [{ file: ST, from: 'tonArm(IN', n: 2 }],
  },
  'n.link': {
    title: 'SPECTRAL link supervision', type: 'CMP — heartbeat watchdog',
    what: 'SPECTRAL’s Safety Gateway sends a heartbeat at least every 5 s. Older than LinkTimeout → link dead: every remote write is refused, and if any valve is in REMOTE authority the link-lost alarm is raised. Local control is never affected.',
    pins: s => [{ name: 'link alive', dir: 'out', v: N(s).linkAlive }, { name: 'any valve REMOTE', dir: 'in', v: N(s).valves.some(v => v.authority === 'REMOTE') },
      { name: 'LINK LOST', dir: 'out', v: N(s).alarms.linkLost }],
    m: [{ file: NC, from: '% ---- 1. Link supervision', to: '% ---- 2.' }],
    st: [{ file: ST, from: '(* ---- 1. Link supervision', to: '(* ---- 2.' }],
  },
  'n.gap': {
    title: 'One valve at a time — busy', type: 'OR + TON — water-hammer guard',
    what: 'Busy while any healthy valve is travelling, a move was just commanded, or less than MoveGap seconds have passed since the last valve reached its limit. Remote (and HMI) moves are refused while busy.',
    pins: s => [{ name: 'any valve moving', dir: 'in', v: L(s).moving.some(Boolean) }, ...tpins('gap elapsed', L(s).timers.gap, !L(s).moving.some(Boolean), 'IN = nothing moving'),
      { name: 'BUSY', dir: 'out', v: L(s).busy, ref: 'n.mailbox' }],
    view: s => tonView(L(s).timers.gap, !L(s).moving.some(Boolean)),
    m: [{ file: NC, from: 'obj.GapTimer.PT = obj.MoveGap;', n: 4 }, { file: NC, from: 'function b = busy', n: 3 }],
    st: [{ file: ST, from: 'busy := anyMoving OR NOT tonGap.Q;', n: 1 }],
  },
  'n.mailbox': {
    title: 'SPECTRAL write path — remoteValve checks', type: 'AND (ordered) — the PLC is the final enforcer',
    get what() { return `Every remoteValve request from SPECTRAL is checked in this order; the first failing check is returned as the refusal reason in the ack. Shown for ${NET.valves[demoValve()]?.id ?? 'the first valve'} in Mode 5 (the demo action). Authority and the Mode 5 envelope can only be changed on the local HMI.` },
    pins: s => mailboxTerms(s, demoValve()).map((t): Pin => ({ name: t.label, dir: 'in', v: t.v, ref: t.ref }))
      .concat([{ name: 'Mode 5 active / max', dir: 'state', v: `${N(s).closedLoopActive} / ${N(s).maxClosedLoopActive}` }, { name: 'last refusal', dir: 'out', v: N(s).lastReject || '—' }]),
    view: s => <>{NET.valves.map((v, k) => ({ v, k })).filter(({ v }) => v.kind !== 'inlet').slice(0, 4).map(({ v, k }) => <div key={k}><p className="note"><b>{v.id}</b> — Mode 5 {v.normalOpen ? 'close' : 'open'}</p>
      <GateView op="AND" ordered terms={mailboxTerms(s, k)} out={mailboxTerms(s, k).every(t => t.v)} /></div>)}</>,
    m: [{ file: NC, from: 'case "remoteValve"', to: 'case "confirmRemote"' }, { file: WP, from: 'if src == "SPECTRAL" && ~ismember(name, obj.RemoteCmds)', n: 2, note: 'routing: SPECTRAL may only send remote commands' }],
    st: [{ file: ST, from: '(* ---- 6. SPECTRAL mailbox', to: 'RemoteOk :=' }],
    get links() { return [{ id: 'n.link', label: 'Link' }, { id: 'n.gap', label: 'Busy' }, { id: `n.v${demoValve() + 1}`, label: NET.valves[demoValve()]?.id ?? 'valve' }] },
  },
}

const REG: Record<string, Def> = { ...treatmentDefs, ...stationDefs, ...qualityDefs, ...networkDefs }
export function defOf(id: string): Def | undefined { return REG[id] }
export const drillIds = () => Object.keys(REG)
export const allSourceRefs = () => Object.values(REG).flatMap(d => [...d.m, ...(d.st ?? [])])
