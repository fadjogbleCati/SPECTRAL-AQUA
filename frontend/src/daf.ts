import { useEffect } from 'react'
import type { PlcStatus, ValveSource } from './plc'

/* =========================================================================
   DAF point catalog + recorder.
   Everything the soft-PLC publishes that SPECTRAL's Data Acquisition
   Framework (DAF) will ingest, as one flat list of points:
     bus    - the field signal bus (`signals` in every status line:
              tag, value, UCUM unit, quality) -> DAF source adapter 1:1
     status - program states read from the same status line (modes, duty,
              sequencer, authority, Mode 5, KPIs)
     alarm  - every PLC alarm as a boolean point (active list in `alarms`)
   The recorder keeps a rolling history of every point in the browser so the
   DAF page can chart or tabulate any selection.
   ========================================================================= */

export type Area = 'Treatment' | 'Pump station' | 'Quality' | 'Network' | 'Valves' | 'SPECTRAL' | 'System'
export const AREAS: Area[] = ['Treatment', 'Pump station', 'Quality', 'Network', 'Valves', 'SPECTRAL', 'System']
export type Kind = 'measurement' | 'command' | 'state' | 'alarm' | 'kpi'
export const KINDS: Kind[] = ['measurement', 'command', 'state', 'alarm', 'kpi']
export type Channel = 'bus' | 'status' | 'alarm'

export interface DafPoint {
  tag: string; label: string; area: Area; kind: Kind; unit: string; channel: Channel
  bool?: boolean; enumLabels?: string[]; severity?: 'critical' | 'warning'
}
interface Getter { p: DafPoint; get: (s: PlcStatus) => { v: number | null; bad?: boolean } }

/* ------------------------------ descriptions ----------------------------- */

const UNIT_LABEL: Record<string, string> = { 'm3/h': 'm³/h', '[NTU]': 'NTU', '[pH]': 'pH', '1': '', 'm3': 'm³' }
export const unitText = (u: string) => UNIT_LABEL[u] ?? u

const SUFFIX: [RegExp, string][] = [
  [/FT01\.RawFlow$/, 'raw water flow'], [/AIT01\.RawTurb$/, 'raw water turbidity'], [/AIT02\.SetTurb$/, 'settled water turbidity'],
  [/DP02\.DoseSP$/, 'coagulant dose set point'], [/DP01\.DoseSP$/, 'hypochlorite dose set point'],
  [/\.RunCmd$/, 'run command'], [/\.Running$/, 'running feedback'], [/\.Fault$/, 'fault (latched)'],
  [/LT01\.Sludge$/, 'sludge blanket level'], [/BD\.OpenCmd$/, 'blow-down valve open command'],
  [/PDT01\.HeadLoss$/, 'filter head loss'], [/F\d\.AIT01\.Turb$/, 'filtrate turbidity'], [/\.Step$/, 'backwash step'],
  [/T1\.LT01\.Level$/, 'elevated tank level'], [/R1\.LT01\.Level$/, 'clear well level'],
  [/PS1\.FT01\.Flow$/, 'pump station flow'], [/PS1\.PT01\.Pressure$/, 'discharge pressure'],
  [/PS1\.AIT01\.Cl$/, 'free chlorine leaving the works'], [/PS1\.AIT02\.Turb$/, 'filtered water turbidity'],
  [/FT01\.Flow$/, 'inlet flow'], [/PT01\.Pressure$/, 'critical-node pressure'], [/AIT01\.Cl$/, 'free chlorine'],
  [/AIT02\.Turb$/, 'turbidity'], [/AIT03\.pH$/, 'pH'],
  [/^S-[^.]+\.Supplied$/, 'segment in supply (isolation valves open)'],
  [/\.OpenCmd$/, 'open command'], [/\.Position$/, 'position'], [/\.ZSO$/, 'open limit switch'], [/\.ZSC$/, 'closed limit switch'],
]
const describe = (tag: string) => {
  const who = tag.replace(/^WTP\./, '').split('.')[0]
  const what = SUFFIX.find(([rx]) => rx.test(tag))?.[1] ?? tag.split('.').slice(1).join(' ')
  const name: Record<string, string> = { AB1: 'Air blower AB-1', BWP1: 'Backwash pump BWP-1', T1: 'T1', R1: 'R1', PS1: 'PS1' }
  const pre = name[who] ?? who.replace(/^IP(\d)$/, 'Intake IP-$1').replace(/^CL(\d)$/, 'Clarifier CL-$1').replace(/^F(\d)$/, 'Filter F$1')
    .replace(/^PU(\d)$/, 'Pump PU-$1')
  return `${pre} — ${what}`
}
const areaOf = (tag: string): Area =>
  tag.startsWith('WTP.') ? 'Treatment'
    : /^PS1\.(DP01|AIT)/.test(tag) || /^DMA\d\.AIT/.test(tag) ? 'Quality'
    : /^(T1|R1|PS1)\./.test(tag) ? 'Pump station'
    : tag.startsWith('DMA') || tag.startsWith('S-') ? 'Network'
    : tag.startsWith('V-') ? 'Valves' : 'System'
const kindOf = (tag: string): Kind =>
  /(RunCmd|OpenCmd|DoseSP)$/.test(tag) ? 'command'
    : /(Running|Fault|ZSO|ZSC|\.Step)$/.test(tag) ? 'state' : 'measurement'

const STEP = ['SERVICE', 'DRAIN', 'AIR SCOUR', 'WATER WASH', 'RINSE', 'DISABLED', 'ABORTED']
const MODE = ['AUTO', 'MANUAL', 'OFF']
const SOURCES: ValveSource[] = ['NORMAL', 'HMI', 'OperatorApproved', 'ClosedLoop', 'ClosedLoopConfirmed', 'REVERTED', 'ROLLBACK', 'LOCAL-PROTECT']
const DEFAULT_DMAS = [1, 2, 3]
const DEFAULT_VALVES = ['V-DMA1', 'V-DMA2', 'V-DMA3', 'V-ISO-17', 'V-ISO-18', 'V-BYP-23']
/** DMA numbers (DMA3 -> 3) and valve ids of the network the PLC runs. */
const netOf = (s?: PlcStatus | null) => ({
  dmas: s?.network.dmaIds?.map(id => Number(id.replace(/^DMA/, ''))) ?? DEFAULT_DMAS,
  valves: s?.network.valves.map(v => v.id) ?? DEFAULT_VALVES,
})

/* --------------------------------- alarms -------------------------------- */

type AlarmDef = [string, string, Area, 'critical' | 'warning']
const alarmDefs = ({ dmas, valves }: ReturnType<typeof netOf>): AlarmDef[] => [
  ['intakeFault1', 'Intake pump IP-1 fault', 'Treatment', 'critical'], ['intakeFault2', 'Intake pump IP-2 fault', 'Treatment', 'critical'],
  ['rawTurbidityHigh', 'River event — intake stopped', 'Treatment', 'warning'], ['analyzerRaw', 'Raw water analyzer fault', 'Treatment', 'critical'],
  ['coagulantPumpFault', 'Coagulant pump fault', 'Treatment', 'critical'], ['settledTurbidityHigh', 'Settled water turbidity high', 'Treatment', 'warning'],
  ['sludgeHigh1', 'CL-1 sludge blanket high', 'Treatment', 'warning'], ['sludgeHigh2', 'CL-2 sludge blanket high', 'Treatment', 'warning'],
  ...[1, 2, 3, 4].map(i => [`filterHeadLoss${i}`, `Filter F${i} head loss high`, 'Treatment', 'warning'] as [string, string, Area, 'warning']),
  ['backwashFault', 'Backwash aborted', 'Treatment', 'critical'], ['noFilterInService', 'No filter in service', 'Treatment', 'critical'],
  ['pumpFault1', 'Pump PU-1 fault', 'Pump station', 'critical'], ['pumpFault2', 'Pump PU-2 fault', 'Pump station', 'critical'],
  ['reservoirLow', 'Clear well low — dry-run protection', 'Pump station', 'critical'], ['tankHighHigh', 'Tank T1 high-high', 'Pump station', 'critical'],
  ['deadHead', 'Dead-head trip', 'Pump station', 'critical'], ['qualityHold', 'Quality hold — tank filling stopped', 'Pump station', 'warning'],
  ['powerFail', 'Mains failure', 'System', 'critical'], ['eStop', 'Emergency stop', 'System', 'critical'],
  ...dmas.flatMap(i => [
    [`lowPressure${i}`, `DMA${i} low pressure`, 'Network', 'critical'], [`burst${i}`, `DMA${i} burst suspected`, 'Network', 'critical'],
    [`nightFlow${i}`, `DMA${i} night flow high`, 'Network', 'warning'], [`pressureSensor${i}`, `DMA${i} pressure transmitter fault`, 'Network', 'critical'],
  ] as [string, string, Area, 'critical' | 'warning'][]),
  ...valves.map(v => [`valveFault:${v}`, `${v} travel fault`, 'Valves', 'critical'] as [string, string, Area, 'critical']),
  ['spectralLinkLost', 'SPECTRAL link lost (remote authority)', 'SPECTRAL', 'critical'],
  ['analyzerPlant', 'Plant chlorine analyzer fault', 'Quality', 'critical'],
  ...dmas.map(i => [`analyzerDma${i}`, `DMA${i} chlorine analyzer fault`, 'Quality', 'warning'] as [string, string, Area, 'warning']),
  ['overdose', 'Chlorine overdose — dosing stopped', 'Quality', 'critical'], ['plantTurbidity', 'Filtered water turbidity high', 'Quality', 'critical'],
  ...dmas.flatMap(i => [
    [`chlorineLow${i}`, `DMA${i} chlorine low`, 'Quality', 'warning'], [`chlorineHigh${i}`, `DMA${i} chlorine high`, 'Quality', 'warning'],
    [`turbidity${i}`, `DMA${i} turbidity high`, 'Quality', 'warning'], [`ph${i}`, `DMA${i} pH out of range`, 'Quality', 'warning'],
  ] as [string, string, Area, 'warning'][]),
]
let ALARMS = alarmDefs(netOf(null))       // follows the loaded network (buildCatalog)
export const alarmText = (id: string) => ALARMS.find(a => a[0] === id)?.[1] ?? id

/* ---------------------------- status points ---------------------------- */

const b = (x: boolean | undefined) => ({ v: x == null ? null : x ? 1 : 0 })
const n = (x: number | null | undefined) => ({ v: x == null || !Number.isFinite(x) ? null : x })
const e = (labels: string[], x: string) => ({ v: Math.max(0, labels.indexOf(x)) })

function statusGetters(net: PlcStatus['network'] | undefined): Getter[] {
  const g: Getter[] = []
  const add = (tag: string, label: string, area: Area, kind: Kind, unit: string, get: Getter['get'], extra: Partial<DafPoint> = {}) =>
    g.push({ p: { tag, label, area, kind, unit, channel: 'status', ...extra }, get })
  add('WTP.Mode', 'Treatment works — mode', 'Treatment', 'state', '1', s => e(MODE, s.treatment.mode), { enumLabels: MODE })
  add('WTP.Duty', 'Treatment works — duty intake pump', 'Treatment', 'state', '1', s => n(s.treatment.duty))
  add('WTP.ProdFlow', 'Treatment works — production to the clear well', 'Treatment', 'measurement', 'm3/h', s => n(s.treatment.prodFlowM3h))
  add('WTP.FlowProven', 'Coagulation — raw flow proven', 'Treatment', 'state', '1', s => b(s.treatment.flowProven), { bool: true })
  add('WTP.BwActive', 'Backwash — active filter (0 = none)', 'Treatment', 'state', '1', s => n(s.treatment.bwActive))
  add('WTP.BwBlocked', 'Backwash — request blocked by a permissive', 'Treatment', 'state', '1', s => b(s.treatment.bwBlocked), { bool: true })
  add('WTP.BwCount', 'Backwash — washes completed', 'Treatment', 'kpi', '1', s => n(s.treatment.bwCount))
  add('WTP.WasteM3', 'Treatment works — water to waste', 'Treatment', 'kpi', 'm3', s => n(s.treatment.wasteM3))
  add('PS1.Mode', 'Pump station — mode', 'Pump station', 'state', '1', s => e(MODE, s.pumpStation.mode), { enumLabels: MODE })
  add('PS1.Duty', 'Pump station — duty pump', 'Pump station', 'state', '1', s => n(s.pumpStation.duty))
  add('PS1.QualityOK', 'Pump station — QualityOK permit (from dosing)', 'Pump station', 'state', '1', s => b(s.pumpStation.qualityOK), { bool: true })
  add('DOS.Mode', 'Chlorine dosing — mode', 'Quality', 'state', '1', s => e(MODE, s.quality.mode), { enumLabels: MODE })
  add('DOS.ClSetpoint', 'Chlorine dosing — residual set point', 'Quality', 'command', 'mg/L', s => n(s.quality.clSetMgL))
  add('DOS.Trim', 'Chlorine dosing — PI trim', 'Quality', 'measurement', 'mg/L', s => n(s.quality.trimMgL))
  add('DOS.FlowProven', 'Chlorine dosing — flow proven', 'Quality', 'state', '1', s => b(s.quality.flowProven), { bool: true })
  ;(net?.dmaIds ?? []).forEach((d, i) => {
    add(`${d}.Baseline`, `${d} — flow baseline (burst reference)`, 'Network', 'measurement', 'm3/h', s => n(s.network.baselineM3h[i]))
    add(`${d}.MNF`, `${d} — minimum night flow 02–04 h`, 'Network', 'measurement', 'm3/h', s => n(s.network.mnfM3h[i]))
    add(`${d}.Supplied`, `${d} — in supply`, 'Network', 'state', '1', s => b(s.network.supplied[i]), { bool: true })
  })
  add('NET.Version', 'Network topology — version loaded on the PLC', 'Network', 'state', '1', s => n(s.network.topology?.version))
  ;(net?.valves.map(v => v.id) ?? []).forEach((v, k) => {
    add(`${v}.Authority`, `${v} — authority (LOCAL / REMOTE)`, 'Valves', 'state', '1', s => e(['LOCAL', 'REMOTE'], s.network.valves[k]?.authority ?? 'LOCAL'), { enumLabels: ['LOCAL', 'REMOTE'] })
    add(`${v}.Mode5Allowed`, `${v} — inside the Mode 5 envelope`, 'Valves', 'state', '1', s => b(s.network.valves[k]?.closedLoopAllowed), { bool: true })
    add(`${v}.Source`, `${v} — who commanded it`, 'Valves', 'state', '1', s => e(SOURCES, s.network.valves[k]?.source ?? 'NORMAL'), { enumLabels: SOURCES })
    add(`${v}.RevertPending`, `${v} — Mode 5 revert pending`, 'Valves', 'state', '1', s => b(s.network.valves[k]?.revertPending), { bool: true })
  })
  add('NET.LinkAlive', 'SPECTRAL link — heartbeat alive', 'SPECTRAL', 'state', '1', s => b(s.network.linkAlive), { bool: true })
  add('NET.Mode5Active', 'SPECTRAL — valves away from normal by Mode 5', 'SPECTRAL', 'state', '1', s => n(s.network.closedLoopActive))
  add('NET.RevertCount', 'SPECTRAL — Mode 5 reverts', 'SPECTRAL', 'kpi', '1', s => n(s.network.revertCount))
  add('KPI.LeakFlow', 'Network — leak / burst flow (plant model)', 'System', 'kpi', 'm3/h', s => n(s.kpi.leakFlowM3h))
  add('KPI.LeakM3', 'Network — water lost', 'System', 'kpi', 'm3', s => n(s.kpi.leakM3))
  add('KPI.UnservedM3', 'Network — demand not served', 'System', 'kpi', 'm3', s => n(s.kpi.unservedM3))
  add('KPI.SpilledM3', 'Tank — water spilled', 'System', 'kpi', 'm3', s => n(s.kpi.spilledM3))
  add('SYS.Hour', 'Process clock — hour of day', 'System', 'measurement', 'h', s => n(s.hour))
  return g
}

/* -------------------------------- catalog -------------------------------- */

export interface Catalog { points: DafPoint[]; index: Map<string, number>; getters: Getter[]; key: string }

export function buildCatalog(s: PlcStatus): Catalog {
  const bus: Getter[] = s.signals.map(sig => {
    const tag = sig.tag, kind = kindOf(tag), step = /\.Step$/.test(tag)
    const bool = sig.unit === '1' && !step && kind !== 'measurement'
    return {
      p: { tag, label: describe(tag), area: areaOf(tag), kind, unit: sig.unit, channel: 'bus', bool, enumLabels: step ? STEP : undefined },
      get: (st: PlcStatus) => {
        const x = st.signals.find(y => y.tag === tag)
        return x ? { v: Number.isFinite(x.value) ? x.value : null, bad: x.quality === 'bad' } : { v: null, bad: true }
      },
    }
  })
  // fast path: bus signals keep their order, so read them by position
  bus.forEach((g, i) => {
    const tag = g.p.tag
    g.get = st => {
      const x = st.signals[i]?.tag === tag ? st.signals[i] : st.signals.find(y => y.tag === tag)
      return x ? { v: Number.isFinite(x.value) ? x.value : null, bad: x.quality === 'bad' } : { v: null, bad: true }
    }
  })
  ALARMS = alarmDefs(netOf(s))
  const alarms: Getter[] = ALARMS.map(([id, text, area, sev]) => ({
    p: { tag: `ALM.${id}`, label: text, area, kind: 'alarm', unit: '1', channel: 'alarm', bool: true, severity: sev },
    get: (st: PlcStatus) => ({ v: st.alarms.includes(id) ? 1 : 0 }),
  }))
  const getters = [...bus, ...statusGetters(s.network), ...alarms]
  const points = getters.map(g => g.p)
  return { points, getters, index: new Map(points.map((p, i) => [p.tag, i])), key: s.signals.map(x => x.tag).join('|') }
}

export const fmtPoint = (p: DafPoint, v: number | null | undefined) => {
  if (v == null || !Number.isFinite(v)) return '—'
  if (p.enumLabels) return p.enumLabels[Math.round(v)] ?? String(v)
  if (p.bool) return p.kind === 'alarm' ? (v ? 'ACTIVE' : 'normal') : v ? 'TRUE' : 'FALSE'
  const a = Math.abs(v)
  return a >= 100 ? v.toFixed(0) : a >= 10 ? v.toFixed(1) : a >= 1 ? v.toFixed(2) : v.toFixed(3)
}

/* -------------------------------- recorder ------------------------------- */

export interface Sample { t: number; hour: number; scan: number; v: Float64Array; bad: Uint8Array }
const MAX = 4000

class Recorder {
  cat: Catalog | null = null
  samples: Sample[] = []
  version = 0
  latest: PlcStatus | null = null
  push(s: PlcStatus) {
    if (!s.signals?.length || !s.treatment) return
    this.latest = s
    const key = s.signals.map(x => x.tag).join('|')
    if (!this.cat || this.cat.key !== key) { this.cat = buildCatalog(s); this.samples = [] }
    const last = this.samples[this.samples.length - 1]
    if (last && s.processTime < last.t) this.samples = []               // PLC restarted
    else if (last && (s.scan === last.scan || s.processTime - last.t < 1)) return
    const g = this.cat.getters, v = new Float64Array(g.length), bad = new Uint8Array(g.length)
    g.forEach((x, i) => { const r = x.get(s); v[i] = r.v ?? NaN; bad[i] = r.bad ? 1 : 0 })
    this.samples.push({ t: s.processTime, hour: s.hour, scan: s.scan, v, bad })
    if (this.samples.length > MAX) this.samples.splice(0, this.samples.length - MAX)
    this.version++
  }
}
export const recorder = new Recorder()

/** Call once at the app root so history accumulates whatever page is open. */
export function useDafRecorder(s: PlcStatus | null) {
  useEffect(() => { if (s) recorder.push(s) }, [s])
}
