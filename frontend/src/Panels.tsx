import { useState } from 'react'
import { AlertTriangle, Bell, Droplets, FlaskConical, Gauge, OctagonX, Power, RotateCcw, Siren, Zap } from 'lucide-react'
import { Card } from './ui/Card'
import { Badge } from './ui/Badge'
import { Button } from './ui/Button'
import { fmt, hhmm, type PlcEvent, type PlcStatus, type TrendPoint } from './plc'

export type Cmd = (c: Record<string, unknown>) => void

const MODES = ['AUTO', 'MANUAL', 'OFF'] as const

export function Seg<T extends string>({ value, options, onPick, disabled }: { value: T; options: readonly T[]; onPick: (v: T) => void; disabled?: boolean }) {
  return (
    <div className="inline-flex rounded-lg border border-[var(--sp-border)] overflow-hidden bg-[var(--sp-bg-secondary)]">
      {options.map(o => (
        <button key={o} disabled={disabled || o === value} onClick={() => onPick(o)}
          className={`px-3 py-1.5 text-xs font-semibold transition-colors ${o === value
            ? 'bg-brand-blue text-white' : 'text-[var(--sp-text-secondary)] hover:bg-[var(--sp-bg-tertiary)]'}`}>
          {o}
        </button>
      ))}
    </div>
  )
}

export function Toggle({ on, onChange, label, disabled }: { on: boolean; onChange: (v: boolean) => void; label: string; disabled?: boolean }) {
  return (
    <label className={`flex items-center gap-2 text-xs ${disabled ? 'opacity-50' : 'cursor-pointer'}`}>
      <button type="button" role="switch" aria-checked={on} disabled={disabled} onClick={() => onChange(!on)}
        className={`relative w-8 h-[18px] rounded-full transition-colors shrink-0 ${on ? 'bg-brand-blue' : 'bg-[var(--sp-bg-tertiary)]'}`}>
        <span className={`absolute top-[2px] h-[14px] w-[14px] rounded-full bg-white shadow transition-all ${on ? 'left-[16px]' : 'left-[2px]'}`} />
      </button>
      <span className="text-[var(--sp-text-secondary)]">{label}</span>
    </label>
  )
}

export function Lamp({ on, alarm, label }: { on: boolean; alarm?: boolean; label: string }) {
  const cls = on ? (alarm ? 'bg-sms-error shadow-[0_0_8px_#EF4444] sp-blink' : 'bg-sms-success shadow-[0_0_6px_#10B981]') : 'bg-[var(--sp-bg-tertiary)]'
  return (
    <div className="flex items-center gap-2 text-xs py-0.5">
      <span className={`h-2.5 w-2.5 rounded-full shrink-0 ${cls}`} />
      <span className={on && alarm ? 'text-sms-error font-semibold' : 'text-[var(--sp-text-secondary)]'}>{label}</span>
    </div>
  )
}

export function Stat({ label, value, unit }: { label: string; value: string; unit?: string }) {
  return (
    <div className="rounded-lg bg-[var(--sp-bg-secondary)] px-3 py-2">
      <div className="text-[10px] uppercase tracking-wide text-[var(--sp-text-muted)]">{label}</div>
      <div className="text-lg font-bold tabular text-[var(--sp-text-primary)]">{value}<span className="text-xs font-normal text-[var(--sp-text-muted)]"> {unit}</span></div>
    </div>
  )
}

export function ControlBar({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const ps = s.pumpStation
  const headline = ps.alarms.eStop ? ['EMERGENCY STOP', 'error']
    : s.network.alarms.burst.some(Boolean) ? ['Burst suspected – see the network', 'error']
    : s.treatment?.alarms.rawHigh ? ['River event – intake stopped, clear well riding through', 'warning']
    : ps.alarms.qualityHold ? ['Quality hold – tank filling stopped', 'warning']
    : s.alarms.length ? [`${s.alarms.length} active alarm${s.alarms.length > 1 ? 's' : ''}`, 'warning']
    : ['Normal operation', 'success']
  return (
    <Card>
      <div className="flex flex-wrap items-center gap-x-6 gap-y-3">
        {s.treatment && <div className="flex items-center gap-2"><span className="text-xs text-[var(--sp-text-muted)]">Treatment works</span>
          <Seg value={s.treatment.mode} options={MODES} onPick={m => cmd({ cmd: 'setTreatmentMode', value: m })} /></div>}
        <div className="flex items-center gap-2"><span className="text-xs text-[var(--sp-text-muted)]">Pump station</span>
          <Seg value={ps.mode} options={MODES} onPick={m => cmd({ cmd: 'setMode', value: m })} /></div>
        <div className="flex items-center gap-2"><span className="text-xs text-[var(--sp-text-muted)]">Chlorine dosing</span>
          <Seg value={s.quality.mode} options={MODES} onPick={m => cmd({ cmd: 'setDosingMode', value: m })} /></div>
        <Badge variant={headline[1] as 'error' | 'warning' | 'success'} className="text-xs! px-3! py-1!">{headline[0]}</Badge>
        <div className="ml-auto flex items-center gap-2">
          <Button variant="ghost" size="sm" title="Treatment works, pump station and dosing to OFF (intake, pumps and dosing stop)"
            onClick={() => { cmd({ cmd: 'setTreatmentMode', value: 'OFF' }); cmd({ cmd: 'setMode', value: 'OFF' }); cmd({ cmd: 'setDosingMode', value: 'OFF' }) }}>
            <Power className="h-3.5 w-3.5" />All OFF</Button>
          <Button variant="ghost" size="sm" onClick={() => cmd({ cmd: 'resetAlarms' })}><RotateCcw className="h-3.5 w-3.5" />Reset alarms</Button>
          <Button variant="danger" size="sm" className={ps.alarms.eStop ? 'sp-blink' : ''}
            onClick={() => cmd({ cmd: 'setEStop', value: !s.sim.eStop })}>
            <OctagonX className="h-4 w-4" />{s.sim.eStop ? 'Release E-stop' : 'E-STOP'}
          </Button>
        </div>
      </div>
    </Card>
  )
}

export function PumpStationCard({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const ps = s.pumpStation, manual = ps.mode === 'MANUAL'
  return (
    <Card title="Pump station PS1" subtitle={`duty PU-${ps.duty} · lead PU-${ps.lead} · fill band ${ps.tankStart}–${ps.tankStop} %`} borderColor="blue">
      <div className="grid grid-cols-3 gap-2 mb-3">
        <Stat label="Flow" value={fmt(ps.flowM3h, 0)} unit="m³/h" />
        <Stat label="Discharge" value={fmt(ps.dischargeBar, 2)} unit="bar" />
        <Stat label="Tank T1" value={fmt(ps.tankLevelPct, 0)} unit="%" />
      </div>
      {[0, 1].map(i => (
        <div key={i} className="flex items-center justify-between py-1.5 border-t border-[var(--sp-card-border)]">
          <div className="flex items-center gap-2">
            <Zap className={`h-4 w-4 ${ps.pumpRunning[i] ? 'text-sms-success' : 'text-[var(--sp-text-muted)]'}`} />
            <span className="text-sm font-semibold">PU-{i + 1}</span>
            {ps.alarms.pumpFault[i] ? <Badge variant="error">FAULT</Badge>
              : ps.pumpRunning[i] ? <Badge variant="success">RUNNING</Badge>
              : ps.pumpCmd[i] ? <Badge variant="warning">STARTING</Badge> : <Badge>STOPPED</Badge>}
          </div>
          <div className="flex items-center gap-3">
            <Toggle on={ps.pumpEnabled[i]} label="enabled" onChange={v => cmd({ cmd: 'setPumpEnabled', pump: i + 1, value: v })} />
            {manual && <Button size="sm" variant={ps.pumpCmd[i] ? 'secondary' : 'ghost'}
              onClick={() => cmd({ cmd: 'setPump', pump: i + 1, value: !ps.pumpCmd[i] })}>{ps.pumpCmd[i] ? 'Stop' : 'Start'}</Button>}
          </div>
        </div>
      ))}
      <div className="grid grid-cols-2 gap-x-4 mt-2">
        <Lamp on={ps.alarms.reservoirLow} alarm label="Reservoir low (dry run)" />
        <Lamp on={ps.alarms.tankHighHigh} alarm label="Tank high-high" />
        <Lamp on={ps.alarms.deadHead} alarm label="Dead-head trip" />
        <Lamp on={ps.alarms.qualityHold} alarm label="Quality hold" />
        <Lamp on={ps.alarms.powerFail} alarm label="Mains failure" />
        <Lamp on={ps.alarms.eStop} alarm label="E-stop" />
      </div>
    </Card>
  )
}

export function QualityCard({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const q = s.quality
  return (
    <Card title="Chlorine dosing & quality" subtitle={`set point ${fmt(q.clSetMgL, 2)} mg/L · flow ${q.flowProven ? 'proven' : 'NOT proven'}`} borderColor="purple"
      action={<FlaskConical className="h-4 w-4 text-purple-500" />}>
      <div className="grid grid-cols-3 gap-2 mb-3">
        <Stat label="Dose" value={fmt(q.doseMgL, 2)} unit="mg/L" />
        <Stat label="Plant Cl" value={fmt(q.clPlantMgL, 2)} unit="mg/L" />
        <Stat label="Turbidity" value={fmt(q.turbPlantNtu, 2)} unit="NTU" />
      </div>
      <table className="w-full text-xs tabular">
        <thead><tr className="text-[var(--sp-text-muted)]"><th className="text-left font-medium">DMA</th><th className="text-right font-medium">Cl mg/L</th><th className="text-right font-medium">NTU</th><th className="text-right font-medium">pH</th></tr></thead>
        <tbody>{s.network.dmaIds.map((id, i) => (
          <tr key={id} className="border-t border-[var(--sp-card-border)]">
            <td className="py-1 font-semibold">{id}</td>
            <td className={`text-right ${q.alarms.chlorineLow[i] || q.alarms.chlorineHigh[i] ? 'text-sms-error font-bold' : ''}`}>{fmt(q.clDmaMgL[i], 2)}</td>
            <td className={`text-right ${q.alarms.turbidity[i] ? 'text-sms-error font-bold' : ''}`}>{fmt(q.turbDmaNtu[i], 2)}</td>
            <td className={`text-right ${q.alarms.ph[i] ? 'text-sms-error font-bold' : ''}`}>{fmt(q.phDma[i], 2)}</td>
          </tr>))}
        </tbody>
      </table>
      <div className="flex items-center gap-2 mt-3">
        <span className="text-xs text-[var(--sp-text-muted)]">Set point</span>
        {[0.6, 0.8, 1.0].map(v => (
          <Button key={v} size="sm" variant={Math.abs(q.clSetMgL - v) < 1e-6 ? 'secondary' : 'ghost'}
            onClick={() => cmd({ cmd: 'setChlorineSetpoint', value: v })}>{v.toFixed(1)}</Button>
        ))}
        {q.alarms.overdose && <Badge variant="error">OVERDOSE</Badge>}
        {q.alarms.analyzer[0] && <Badge variant="error">ANALYZER</Badge>}
      </div>
    </Card>
  )
}

export function AlarmsCard({ s }: { s: PlcStatus }) {
  return (
    <Card title="Active alarms" action={<Siren className={`h-4 w-4 ${s.alarms.length ? 'text-sms-error sp-blink' : 'text-[var(--sp-text-muted)]'}`} />} borderColor={s.alarms.length ? 'red' : 'green'}>
      {s.alarms.length === 0
        ? <div className="text-xs text-[var(--sp-text-muted)]">No active alarms.</div>
        : <div className="flex flex-wrap gap-1.5">{s.alarms.map(a => <Badge key={a} variant={/nightFlow|chlorine|turbidity|^ph/.test(a) ? 'warning' : 'error'}>{a}</Badge>)}</div>}
      <div className="grid grid-cols-3 gap-2 mt-3">
        <Stat label="Leak volume" value={fmt(s.kpi.leakM3, 0)} unit="m³" />
        <Stat label="Unserved" value={fmt(s.kpi.unservedM3, 0)} unit="m³" />
        <Stat label="Spilled" value={fmt(s.kpi.spilledM3, 0)} unit="m³" />
      </div>
    </Card>
  )
}

export function EventsCard({ events }: { events: PlcEvent[] }) {
  const icon = (sev: string) => sev === 'alarm' ? <AlertTriangle className="h-3.5 w-3.5 text-sms-error shrink-0" />
    : sev === 'warning' ? <AlertTriangle className="h-3.5 w-3.5 text-sms-warning shrink-0" /> : <Bell className="h-3.5 w-3.5 text-brand-blue shrink-0" />
  return (
    <Card title="Event log" subtitle="gateway · newest first">
      <div className="max-h-72 overflow-y-auto -mx-1 px-1 space-y-1">
        {events.length === 0 && <div className="text-xs text-[var(--sp-text-muted)]">No events yet.</div>}
        {events.map((e, i) => (
          <div key={i} className="flex gap-2 items-start text-xs">
            {icon(e.severity)}
            <span className="text-[var(--sp-text-muted)] tabular shrink-0">{new Date(e.time).toLocaleTimeString()}</span>
            <span className="text-[var(--sp-text-secondary)]">{e.message}</span>
          </div>
        ))}
      </div>
    </Card>
  )
}

/** Small SVG line chart in the SPECTRAL chart palette. */
export function Chart({ data, series, yMax, unit, height = 150 }: {
  data: TrendPoint[]; series: { label: string; color: string; get: (p: TrendPoint) => number; dash?: boolean }[]
  yMax: number; unit: string; height?: number
}) {
  const W = 560, H = height, L = 34, B = 18
  if (data.length < 2) return <div className="text-xs text-[var(--sp-text-muted)] py-8 text-center">collecting trend…</div>
  const t0 = data[0].h, t1 = data[data.length - 1].h
  const x = (h: number) => L + (h - t0) / Math.max(t1 - t0, 1e-6) * (W - L - 6)
  const y = (v: number) => 6 + (1 - Math.min(Math.max(v, 0), yMax) / yMax) * (H - B - 6)
  const ticks = [0, 0.5, 1].map(f => f * yMax)
  return (
    <svg viewBox={`0 0 ${W} ${H}`} className="w-full h-auto">
      {ticks.map(v => <g key={v}>
        <line x1={L} x2={W - 6} y1={y(v)} y2={y(v)} stroke="#94a3b8" strokeOpacity={0.2} strokeDasharray="3 3" />
        <text x={L - 4} y={y(v) + 3} fontSize={10} textAnchor="end" fill="#64748b">{v.toFixed(0)}</text>
      </g>)}
      <text x={L} y={H - 3} fontSize={10} fill="#64748b">{hhmm(data[0].hour)}</text>
      <text x={W - 6} y={H - 3} fontSize={10} textAnchor="end" fill="#64748b">{hhmm(data[data.length - 1].hour)}</text>
      <text x={W / 2} y={H - 3} fontSize={10} textAnchor="middle" fill="#64748b">{unit}</text>
      {series.map(sr => (
        <polyline key={sr.label} fill="none" stroke={sr.color} strokeWidth={1.8} strokeDasharray={sr.dash ? '4 3' : undefined}
          points={data.filter(p => Number.isFinite(sr.get(p))).map(p => `${x(p.h).toFixed(1)},${y(sr.get(p)).toFixed(1)}`).join(' ')} />
      ))}
    </svg>
  )
}

const SERIES = ['#C20E1A', '#0475BB', '#059669', '#D97706', '#7C3AED']

export function TrendCard({ trend, dmaIds }: { trend: TrendPoint[]; dmaIds: string[] }) {
  // up to four DMAs in the fixed series colours; more go to the DAF signals page
  const shown = dmaIds.slice(0, 4)
  const col = (i: number) => [SERIES[1], SERIES[2], SERIES[3], SERIES[4]][i]
  const lastP = dmaIds.length - 1
  const legend = (items: [string, string][]) => (
    <div className="flex flex-wrap gap-3 text-[11px] text-[var(--sp-text-muted)]">
      {items.map(([l, c]) => <span key={l} className="inline-flex items-center gap-1"><span className="h-2 w-2 rounded-full" style={{ background: c }} />{l}</span>)}
    </div>
  )
  return (
    <Card title="Trends" subtitle="process time · last 12 h" action={<Gauge className="h-4 w-4 text-[var(--sp-text-muted)]" />}>
      <div className="grid md:grid-cols-2 gap-4">
        <div>
          {legend([...shown.map((d, i): [string, string] => [d, col(i)]), ['leak', SERIES[0]]])}
          <Chart data={trend} yMax={160} unit="flow m³/h" series={[
            ...shown.map((d, i) => ({ label: d, color: col(i), get: (p: TrendPoint) => p.flow[i] ?? NaN })),
            { label: 'leak', color: SERIES[0], get: p => p.leak, dash: true }]} />
        </div>
        <div>
          {legend([['tank T1', SERIES[1]], ['reservoir R1', SERIES[4]], [`P ${dmaIds[lastP] ?? ''} ×20`, SERIES[3]]])}
          <Chart data={trend} yMax={100} unit="level % · pressure" series={[
            { label: 'tank', color: SERIES[1], get: p => p.tank }, { label: 'res', color: SERIES[4], get: p => p.res },
            { label: 'p', color: SERIES[3], get: p => (p.press[lastP] ?? NaN) * 20, dash: true }]} />
        </div>
      </div>
    </Card>
  )
}

export function SimCard({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const sim = s.sim, t = s.network.topology
  const sites = [...t.segments.map(x => x.id), ...t.dmas.map(d => d.id)]
  const [pt, setPt] = useState(t.dmas[t.dmas.length - 1]?.id ?? 'DMA1')
  const [vs, setVs] = useState(t.valves.find(v => v.kind === 'isolation')?.id ?? t.valves[0]?.id)
  const ptI = Math.max(0, s.network.dmaIds.indexOf(pt)), vsI = Math.max(0, s.network.valves.findIndex(v => v.id === vs))
  const pick = 'text-xs rounded-md border border-[var(--sp-card-border)] bg-[var(--sp-bg-secondary)] px-1 py-0.5'
  return (
    <Card title="Simulation · fault injection" subtitle="plant side of the soft-PLC (not field commands)" borderColor="amber"
      action={<Droplets className="h-4 w-4 text-sms-warning" />}>
      <div className="flex items-center gap-2 mb-3">
        <select className={pick} value={sim.leakAt} title="Where the leak is"
          onChange={e => cmd({ cmd: 'injectLeak', value: sim.leak, at: e.target.value })}>
          {sites.map(x => <option key={x} value={x}>{x}</option>)}
        </select>
        <Seg value={sim.leak} options={['none', 'leak', 'burst'] as const} onPick={v => cmd({ cmd: 'injectLeak', value: v, at: sim.leakAt })} />
      </div>
      <div className="grid grid-cols-2 gap-x-4 gap-y-1.5">
        <Toggle on={sim.pumpFault[0]} label="PU-1 fault" onChange={v => cmd({ cmd: 'injectPumpFault', pump: 1, value: v })} />
        <Toggle on={sim.pumpFault[1]} label="PU-2 fault" onChange={v => cmd({ cmd: 'injectPumpFault', pump: 2, value: v })} />
        <Toggle on={sim.contamination} label="Raw-water event" onChange={v => cmd({ cmd: 'injectContamination', value: v })} />
        <Toggle on={sim.powerFail} label="Mains failure" onChange={v => cmd({ cmd: 'setPowerFail', value: v })} />
        <Toggle on={sim.dischargeClosed} label="Discharge closed" onChange={v => cmd({ cmd: 'closeDischarge', value: v })} />
        <span className="inline-flex items-center gap-1">
          <Toggle on={!!sim.pressureSensorFault[ptI]} label="PT broken" onChange={v => cmd({ cmd: 'injectPressureSensorFault', dma: ptI + 1, value: v })} />
          <select className={pick} value={pt} onChange={e => setPt(e.target.value)}>{s.network.dmaIds.map(d => <option key={d}>{d}</option>)}</select>
        </span>
        <span className="inline-flex items-center gap-1">
          <Toggle on={!!sim.valveStuck[vsI]} label="stuck" onChange={v => cmd({ cmd: 'injectValveStuck', valve: vs, value: v })} />
          <select className={pick} value={vs} onChange={e => setVs(e.target.value)}>{s.network.valves.map(v => <option key={v.id}>{v.id}</option>)}</select>
        </span>
        <Toggle on={sim.analyzerFault[0]} label="Plant Cl analyzer" onChange={v => cmd({ cmd: 'injectAnalyzerFault', index: 1, value: v })} />
      </div>
      {sim.intakeFault && (
        <>
          <div className="text-[10px] uppercase tracking-wide text-[var(--sp-text-muted)] mt-3 mb-1">Treatment works</div>
          <div className="grid grid-cols-2 gap-x-4 gap-y-1.5">
            <Toggle on={sim.intakeFault[0]} label="IP-1 fault" onChange={v => cmd({ cmd: 'injectIntakeFault', pump: 1, value: v })} />
            <Toggle on={sim.intakeFault[1]} label="IP-2 fault" onChange={v => cmd({ cmd: 'injectIntakeFault', pump: 2, value: v })} />
            <Toggle on={sim.coagPumpFault} label="Coagulant pump fault" onChange={v => cmd({ cmd: 'injectCoagPumpFault', value: v })} />
            <Toggle on={sim.rawAnalyzerFault} label="Raw analyzer broken" onChange={v => cmd({ cmd: 'injectRawAnalyzerFault', value: v })} />
            <Toggle on={sim.blowerFault} label="Air blower fault" onChange={v => cmd({ cmd: 'injectBlowerFault', value: v })} />
            <Toggle on={sim.bwPumpFault} label="Wash pump fault" onChange={v => cmd({ cmd: 'injectBwPumpFault', value: v })} />
          </div>
        </>
      )}
      <div className="flex items-center gap-2 mt-3 flex-wrap">
        <span className="text-xs text-[var(--sp-text-muted)]">Clock</span>
        {[2, 7, 12, 19].map(h => <Button key={h} size="sm" variant="ghost" onClick={() => cmd({ cmd: 'setTimeOfDay', value: h })}>{hhmm(h)}</Button>)}
        <span className="text-xs text-[var(--sp-text-muted)] ml-2">Speed</span>
        {[1, 60, 300].map(v => <Button key={v} size="sm" variant={s.timeScale === v ? 'secondary' : 'ghost'}
          onClick={() => cmd({ cmd: 'setTimeScale', value: v })}>×{v}</Button>)}
      </div>
    </Card>
  )
}
