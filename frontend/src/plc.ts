import { useEffect, useRef, useState } from 'react'
import * as signalR from '@microsoft/signalr'
import type { Topology } from './topology'

/* Types mirror snapshot() in plc-matlab/water_plc_main.m exactly.
   MATLAB NaN / Inf arrive as JSON null.                                   */

export interface Timer { et: number; pt: number; q: boolean }

export type Mode = 'AUTO' | 'MANUAL' | 'OFF'

export interface Filters {
  step: number[]; stepName: string[]; enabled: boolean[]; headLossM: number[]; turbNtu: number[]
  flowM3h: number[]; runTimeS: number[]; request: boolean[]; manualRequest: boolean[]
  inlet: boolean[]; outlet: boolean[]; waste: boolean[]; wash: boolean[]
}

export interface Treatment {
  mode: Mode; duty: number; lead: number
  intakeCmd: boolean[]; intakeRunning: boolean[]; intakeEnabled: boolean[]
  rawFlowM3h: number; rawTurbNtu: number; settledTurbNtu: number; sludgePct: number[]
  clearWellPct: number; prodFlowM3h: number
  cwStart: number; cwStop: number; cwAssistStart: number; cwAssistStop: number; rawStop: number; rawResume: number
  coagDoseMgL: number; coagRunning: boolean; flowProven: boolean; coagA: number; coagB: number; coagMax: number
  manualCoagDose: number
  blowDown: boolean[]; blowActive: boolean[]; sludgeExtra: boolean[]; blowNext: number
  sludgeBlowOn: number; sludgeBlowOff: number; sludgeMinBlow: number; sludgeHigh: number
  filters: Filters
  hlBackwash: number; hlHigh: number; filterTurbBw: number; filterRunMaxS: number; stepTimeS: number[]
  cwMinBackwash: number; minInService: number
  bwActive: number; bwBlocked: boolean; bwCount: number
  airBlower: boolean; blowerRunning: boolean; bwPump: boolean; bwPumpRunning: boolean; wasteM3: number
  alarms: { intakeFault: boolean[]; rawHigh: boolean; rawAnalyzer: boolean; coagFault: boolean; settledHigh: boolean
            sludgeHigh: boolean[]; filterHeadLoss: boolean[]; backwashFault: boolean; noFilter: boolean
            powerFail: boolean; eStop: boolean }
  logic: { avail: boolean[]; req: boolean[]; inhibit: boolean; demand: boolean; assistDemand: boolean; fbIn: boolean[] }
  timers: { stagger: Timer; feedback: Timer[]; minRun: Timer[]; minOff: Timer[]; rawHigh: Timer; rawClear: Timer
            flowProve: Timer; coagFb: Timer; settled: Timer; blowCycle: Timer; blow: Timer[]; sludge: Timer[]
            headLoss: Timer[]; filterTurb: Timer[]; step: Timer; auxFb: Timer }
}

export interface PumpStation {
  mode: 'AUTO' | 'MANUAL' | 'OFF'
  duty: number; lead: number
  pumpCmd: boolean[]; pumpRunning: boolean[]; pumpEnabled: boolean[]
  flowM3h: number; dischargeBar: number
  tankLevelPct: number; reservoirLevelPct: number
  tankStart: number; tankStop: number; assistStart: number; assistStop: number
  qualityOK: boolean
  alarms: { pumpFault: boolean[]; reservoirLow: boolean; tankHighHigh: boolean; deadHead: boolean
            powerFail: boolean; qualityHold: boolean; eStop: boolean }
  timers: { stagger: Timer; deadHead: Timer; feedback: Timer[]; minRun: Timer[]; minOff: Timer[] }
}

export type ValveSource = 'NORMAL' | 'HMI' | 'OperatorApproved' | 'ClosedLoop' | 'ClosedLoopConfirmed'
  | 'REVERTED' | 'ROLLBACK' | 'LOCAL-PROTECT'

export interface Valve {
  id: string; cmdOpen: boolean; positionPct: number; open: boolean; closed: boolean
  moving: boolean; fault: boolean; authority: 'LOCAL' | 'REMOTE'; closedLoopAllowed: boolean
  source: ValveSource; requestId: string; revertPending: boolean; revertRemainingS: number
}

export interface Network {
  valves: Valve[]
  linkAlive: boolean; closedLoopActive: number; maxClosedLoopActive: number
  revertTimeoutS: number; revertCount: number; lastReject: string
  dmaFlowM3h: number[]; dmaPressureBar: number[]; baselineM3h: (number | null)[]
  mnfM3h: (number | null)[]; mnfLimitM3h: number[]
  supplied: boolean[]; segmentSupplied: boolean[]
  dmaIds: string[]; topology: Topology
  alarms: { lowPressure: boolean[]; burst: boolean[]; nightFlow: boolean[]; pressureSensor: boolean[]; linkLost: boolean }
}

export interface Quality {
  mode: 'AUTO' | 'MANUAL' | 'OFF'
  clSetMgL: number; doseMgL: number; trimMgL: number; flowProven: boolean; qualityOK: boolean
  clPlantMgL: number; turbPlantNtu: number; clDmaMgL: number[]; turbDmaNtu: number[]; phDma: number[]
  alarms: { analyzer: boolean[]; overdose: boolean; plantTurbidity: boolean
            chlorineLow: boolean[]; chlorineHigh: boolean[]; turbidity: boolean[]; ph: boolean[] }
}

export interface Logic {
  pumpAvail: boolean[]; pumpReq: boolean[]; pumpInhibit: boolean
  pumpDemand: boolean; assistDemand: boolean; fbIn: boolean[]; deadHeadCond: boolean
  lowPressCond: boolean[]; burstCond: boolean[]; mnfWindow: boolean
  doseHold: boolean; clError: number; integral: number
  armed: boolean; busy: boolean; moving: boolean[]
  timers: { arm: Timer; gap: Timer; lowPress: Timer[]; burst: Timer[]; revert: Timer[]; travel: Timer[]
            flowProve: Timer; overdose: Timer; turb: Timer; turbClear: Timer }
}

export interface Signal { tag: string; value: number; unit: string; quality: 'good' | 'bad' }

export interface PlcStatus {
  type: 'status'; scan: number; processTime: number; hour: number; timeScale: number
  alarms: string[]
  treatment: Treatment; pumpStation: PumpStation; network: Network; quality: Quality; logic: Logic
  kpi: { leakM3: number; unservedM3: number; spilledM3: number; leakFlowM3h: number }
  sim: { eStop: boolean; powerFail: boolean; pumpFault: boolean[]; dischargeClosed: boolean
         leak: 'none' | 'leak' | 'burst'; leakAt: string; contamination: boolean; valveStuck: boolean[]
         pressureSensorFault: boolean[]; analyzerFault: boolean[]; intakeFault: boolean[]
         coagPumpFault: boolean; blowerFault: boolean; bwPumpFault: boolean; rawAnalyzerFault: boolean }
  signals: Signal[]
}

export interface PlcEvent { time: string; severity: 'info' | 'warning' | 'alarm'; message: string }
export interface Ack { type: 'ack'; cmd: string; source: string; ok: boolean; reason: string; requestId: string; at?: number }
export interface TrendPoint { h: number; hour: number; tank: number; res: number; flow: number[]; press: number[]; leak: number }

const TREND_LEN = 720   // one point per process-minute: 12 h

/** HMI MATLAB arrays of length 1 arrive as scalars; normalise the ones we index. */
function norm(s: PlcStatus): PlcStatus {
  const arr = <T,>(v: T | T[]): T[] => (Array.isArray(v) ? v : [v])
  s.alarms = arr(s.alarms ?? []) as string[]
  s.network.valves = arr(s.network.valves)
  s.signals = arr(s.signals ?? [])
  // a PLC from before the configurable network reports no topology: it runs the default one
  if (!s.network.topology) {
    const old = s.network as Network & { segmentS17Supplied?: boolean }
    s.network.topology = DEFAULT_TOPOLOGY
    s.network.dmaIds = DEFAULT_TOPOLOGY.dmas.map(d => d.id)
    s.network.segmentSupplied = [old.segmentS17Supplied ?? true]
    if (s.sim && !s.sim.leakAt) s.sim.leakAt = 'S-17'
  }
  return s
}

/** Same as plc-matlab/water_default_topology.m (fingerprint as the PLC computes it). */
const DEFAULT_TOPOLOGY: Topology = {
  schema: 'water-network/1', version: 1, name: 'Default network (3 DMAs)', hash: '01cc99ac',
  dmas: [
    { id: 'DMA1', name: 'North', baseDemand: 50, elevation: 2, travelH: 1, bgLeak: 0.3, mnfLimit: 20 },
    { id: 'DMA2', name: 'Centre', baseDemand: 40, elevation: 5, travelH: 2, bgLeak: 0.25, mnfLimit: 16 },
    { id: 'DMA3', name: 'South', baseDemand: 60, elevation: 0, travelH: 3, bgLeak: 0.35, mnfLimit: 24 }],
  valves: [
    { id: 'V-DMA1', kind: 'inlet', from: 'TRUNK', to: 'DMA1', normalOpen: true },
    { id: 'V-DMA2', kind: 'inlet', from: 'TRUNK', to: 'DMA2', normalOpen: true },
    { id: 'V-DMA3', kind: 'inlet', from: 'TRUNK', to: 'DMA3', normalOpen: true },
    { id: 'V-ISO-17', kind: 'isolation', from: 'DMA3', to: 'S-17', normalOpen: true },
    { id: 'V-ISO-18', kind: 'isolation', from: 'DMA3', to: 'S-17', normalOpen: true },
    { id: 'V-BYP-23', kind: 'boundary', from: 'DMA2', to: 'DMA3', normalOpen: false }],
  segments: [{ id: 'S-17', dma: 'DMA3', share: 0.15 }],
}

export function usePlc() {
  const [status, setStatus] = useState<PlcStatus | null>(null)
  const [online, setOnline] = useState(false)
  const [hubUp, setHubUp] = useState(false)
  const [events, setEvents] = useState<PlcEvent[]>([])
  const [acks, setAcks] = useState<Ack[]>([])
  const [trend, setTrend] = useState<TrendPoint[]>([])
  const trendRef = useRef<TrendPoint[]>([])

  useEffect(() => {
    fetch('/api/plc/events').then(r => r.json()).then(setEvents).catch(() => {})
    fetch('/api/plc/status').then(r => r.json()).then(s => {
      setOnline(s.online)
      if (s.status) setStatus(norm(s.status))
    }).catch(() => {})

    const conn = new signalR.HubConnectionBuilder()
      .withUrl('/hubs/plc')
      .withAutomaticReconnect({ nextRetryDelayInMilliseconds: () => 2000 })
      .build()

    conn.on('status', (raw: PlcStatus) => {
      const s = norm(raw)
      setStatus(s)
      setOnline(true)
      const arr = trendRef.current, last = arr[arr.length - 1]
      // process time is monotonic; hour wraps at midnight
      const h = s.processTime / 3600
      if (last && (h < last.h || last.flow.length !== s.network.dmaFlowM3h.length)) trendRef.current = []   // PLC restart or other network
      if (!last || h - last.h >= 1 / 60) {
        const next = trendRef.current.concat({
          h, hour: s.hour, tank: s.pumpStation.tankLevelPct, res: s.pumpStation.reservoirLevelPct,
          flow: s.network.dmaFlowM3h, press: s.network.dmaPressureBar, leak: s.kpi.leakFlowM3h,
        })
        trendRef.current = next.length > TREND_LEN ? next.slice(-TREND_LEN) : next
      }
    })
    conn.on('connection', (c: { online: boolean }) => setOnline(c.online))
    conn.on('event', (e: PlcEvent) => setEvents(ev => [e, ...ev].slice(0, 200)))
    conn.on('ack', (a: Ack) => setAcks(x => [{ ...a, at: Date.now() }, ...x].slice(0, 50)))
    let stopped = false   // StrictMode mounts twice in dev; ignore the disposed connection
    conn.onreconnecting(() => { if (!stopped) setHubUp(false) })
    conn.onreconnected(() => { if (!stopped) setHubUp(true) })
    conn.onclose(() => { if (!stopped) setHubUp(false) })
    const start = () => conn.start().then(() => { if (!stopped) setHubUp(true) })
      .catch(() => { if (!stopped) setTimeout(start, 2000) })
    start()

    const iv = setInterval(() => setTrend(trendRef.current), 500)
    return () => { stopped = true; clearInterval(iv); conn.stop() }
  }, [])

  return { status, online: online && hubUp, hubUp, events, acks, trend }
}

export interface CommandResult { ok: boolean; message: string; reason?: string; requestId?: string }

async function post(url: string, body?: unknown): Promise<CommandResult> {
  try {
    const r = await fetch(url, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    })
    const j = await r.json().catch(() => ({}))
    return { ok: r.ok && j.ok !== false, message: j.message ?? `HTTP ${r.status}`, reason: j.reason, requestId: j.requestId }
  } catch (e) {
    return { ok: false, message: String(e) }
  }
}

/** Operator (local HMI) command. The gateway stamps source = HMI. */
export const sendCommand = (cmd: Record<string, unknown>) => post('/api/plc/command', cmd)

/** SPECTRAL Safety Gateway sink (in production SPECTRAL calls this, not the HMI). */
export const sendSpectral = (cmd: Record<string, unknown>) => post('/api/spectral/command', cmd)
export const spectralHeartbeat = () => post('/api/spectral/heartbeat')

export const hhmm = (h: number) => {
  const m = Math.floor(((h % 24) + 24) % 24 * 60)
  return `${String(Math.floor(m / 60)).padStart(2, '0')}:${String(m % 60).padStart(2, '0')}`
}
export const fmt = (v: number | null | undefined, d = 1) => (v == null || !isFinite(v) ? '—' : v.toFixed(d))
