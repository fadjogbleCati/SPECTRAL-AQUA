import type { CSSProperties } from 'react'
import { Factory } from 'lucide-react'
import { Card } from './ui/Card'
import { Badge } from './ui/Badge'
import { Button } from './ui/Button'
import { Lamp, Seg, Stat, Toggle, type Cmd } from './Panels'
import { fmt, type PlcStatus } from './plc'

/* Treatment works: operator card (TreatmentPlantController.m commands)
   and a live process schematic river → intake → coagulation →
   clarifiers → filters → clear well. SPECTRAL tokens only.            */

const MODES = ['AUTO', 'MANUAL', 'OFF'] as const
const C = { blue: '#0475BB', green: '#10B981', amber: '#F59E0B', err: '#EF4444', purple: '#7C3AED', sludge: 'rgba(146,64,14,.55)', water: 'rgba(4,117,187,.55)' }
const muted: CSSProperties = { fill: 'var(--sp-text-muted)' }
const text: CSSProperties = { fill: 'var(--sp-text-primary)' }

const stepBadge = (st: number, name: string) =>
  st === 0 ? <Badge variant="success">SERVICE</Badge>
    : st === 5 ? <Badge>DISABLED</Badge>
    : st === 6 ? <Badge variant="error">ABORTED</Badge>
    : <Badge variant="warning">{name}</Badge>

export function TreatmentCard({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const t = s.treatment, a = t.alarms, f = t.filters, manual = t.mode === 'MANUAL'
  return (
    <Card title="Treatment works" subtitle={`duty IP-${t.duty} · clear well ${t.cwStart}–${t.cwStop} % · ${t.bwCount} backwashes`} borderColor="green"
      action={<Factory className="h-4 w-4 text-sms-success" />}>
      <div className="flex items-center gap-2 mb-3">
        <span className="text-xs text-[var(--sp-text-muted)]">Mode</span>
        <Seg value={t.mode} options={MODES} onPick={m => cmd({ cmd: 'setTreatmentMode', value: m })} />
      </div>
      <div className="grid grid-cols-4 gap-2 mb-3">
        <Stat label="Raw flow" value={fmt(t.rawFlowM3h, 0)} unit="m³/h" />
        <Stat label="Raw" value={a.rawAnalyzer ? '—' : fmt(t.rawTurbNtu, 0)} unit="NTU" />
        <Stat label="Settled" value={fmt(t.settledTurbNtu, 2)} unit="NTU" />
        <Stat label="Coagulant" value={fmt(t.coagDoseMgL, 1)} unit="mg/L" />
      </div>
      {[0, 1].map(i => (
        <div key={i} className="flex items-center justify-between py-1.5 border-t border-[var(--sp-card-border)]">
          <div className="flex items-center gap-2">
            <span className="text-sm font-semibold">IP-{i + 1}</span>
            {a.intakeFault[i] ? <Badge variant="error">FAULT</Badge>
              : t.intakeRunning[i] ? <Badge variant="success">RUNNING</Badge>
              : t.intakeCmd[i] ? <Badge variant="warning">STARTING</Badge> : <Badge>STOPPED</Badge>}
            {t.duty === i + 1 && <span className="text-[10px] text-[var(--sp-text-muted)]">duty</span>}
          </div>
          <div className="flex items-center gap-3">
            <Toggle on={t.intakeEnabled[i]} label="enabled" onChange={v => cmd({ cmd: 'setIntakeEnabled', pump: i + 1, value: v })} />
            {t.duty !== i + 1 && <Button size="sm" variant="ghost" onClick={() => cmd({ cmd: 'setIntakeDuty', value: i + 1 })}>Make duty</Button>}
            {manual && <Button size="sm" variant={t.intakeCmd[i] ? 'secondary' : 'ghost'}
              onClick={() => cmd({ cmd: 'setIntake', pump: i + 1, value: !t.intakeCmd[i] })}>{t.intakeCmd[i] ? 'Stop' : 'Start'}</Button>}
          </div>
        </div>
      ))}
      {manual && (
        <div className="flex items-center gap-2 py-1.5 border-t border-[var(--sp-card-border)]">
          <span className="text-xs text-[var(--sp-text-muted)]">Coagulant dose</span>
          {[10, 15, 25, 40].map(v => <Button key={v} size="sm" variant={Math.abs(t.manualCoagDose - v) < 1e-6 ? 'secondary' : 'ghost'}
            onClick={() => cmd({ cmd: 'setCoagDose', value: v })}>{v}</Button>)}
          <span className="text-xs text-[var(--sp-text-muted)]">mg/L</span>
        </div>
      )}
      <table className="w-full text-xs tabular mt-2">
        <thead><tr className="text-[var(--sp-text-muted)]">
          <th className="text-left font-medium">Filter</th><th className="text-left font-medium">State</th>
          <th className="text-right font-medium">HL m</th><th className="text-right font-medium">NTU</th><th className="text-right font-medium">run h</th><th /><th />
        </tr></thead>
        <tbody>{f.step.map((st, i) => (
          <tr key={i} className="border-t border-[var(--sp-card-border)]">
            <td className="py-1 font-semibold">F{i + 1}</td>
            <td>{stepBadge(st, f.stepName[i])}{f.request[i] && st === 0 && <span className="ml-1 text-[10px] text-sms-warning font-semibold">wash due</span>}</td>
            <td className={`text-right ${a.filterHeadLoss[i] ? 'text-sms-error font-bold' : ''}`}>{fmt(f.headLossM[i], 2)}</td>
            <td className="text-right">{fmt(f.turbNtu[i], 2)}</td>
            <td className="text-right">{fmt(f.runTimeS[i] / 3600, 1)}</td>
            <td className="pl-3"><Toggle on={f.enabled[i]} label="" disabled={st >= 1 && st <= 4}
              onChange={v => cmd({ cmd: 'setFilterEnabled', filter: i + 1, value: v })} /></td>
            <td className="text-right"><Button size="sm" variant="ghost" disabled={st !== 0}
              onClick={() => cmd({ cmd: 'startBackwash', filter: i + 1 })}>Backwash</Button></td>
          </tr>))}
        </tbody>
      </table>
      <div className="grid grid-cols-2 gap-x-4 mt-2">
        <Lamp on={a.rawHigh} alarm label="River event – intake stopped" />
        <Lamp on={a.rawAnalyzer} alarm label="Raw analyzer fault" />
        <Lamp on={a.coagFault} alarm label="Coagulant pump fault" />
        <Lamp on={a.settledHigh} alarm label="Settled water high" />
        <Lamp on={a.sludgeHigh.some(Boolean)} alarm label="Sludge blanket high" />
        <Lamp on={a.backwashFault} alarm label="Backwash aborted" />
        <Lamp on={a.noFilter} alarm label="No filter in service" />
        <Lamp on={t.bwBlocked} label="Backwash waiting (permissive)" />
      </div>
    </Card>
  )
}

/* ------------------------------ schematic ------------------------------ */

function Pipe({ d, flow, color = C.blue }: { d: string; flow: boolean; color?: string }) {
  return (
    <>
      <path d={d} fill="none" strokeWidth={7} strokeLinecap="round" strokeLinejoin="round" style={{ stroke: 'var(--sp-bg-tertiary)' }} />
      {flow && <path d={d} fill="none" strokeWidth={3} strokeLinecap="round" strokeLinejoin="round" className="sp-flow" style={{ stroke: color }} />}
    </>
  )
}

function Pump({ x, y, run, cmd, fault, label }: { x: number; y: number; run: boolean; cmd: boolean; fault: boolean; label: string }) {
  const col = fault ? C.err : run ? C.green : cmd ? C.amber : 'var(--sp-text-muted)'
  return (
    <g transform={`translate(${x},${y})`}>
      <circle r={16} strokeWidth={2.5} style={{ fill: 'var(--sp-card-bg)', stroke: col }} className={fault ? 'sp-blink' : undefined} />
      <g className={run ? 'sp-spin' : undefined}><path d="M0,-10 L8,5 L-8,5 Z" style={{ fill: col }} transform="rotate(90)" /></g>
      <text y={30} textAnchor="middle" fontSize={10.5} fontWeight={600} style={text}>{label}</text>
    </g>
  )
}

export function TreatmentSchematic({ s }: { s: PlcStatus }) {
  const t = s.treatment, f = t.filters
  const intake = t.rawFlowM3h > 1
  const prod = t.prodFlowM3h > 1
  const rawCol = t.alarms.rawHigh ? C.err : t.rawTurbNtu > 50 ? C.amber : C.blue
  const FX = (i: number) => 520 + i * 78
  return (
    <svg viewBox="0 0 1000 250" className="w-full h-auto select-none" role="img" aria-label="Treatment works schematic">
      {/* pipes */}
      <Pipe d="M75,85 H124" flow={t.intakeRunning[0]} />
      <Pipe d="M75,165 H124" flow={t.intakeRunning[1]} />
      <Pipe d="M156,85 H180 V125 H222" flow={t.intakeRunning[0]} />
      <Pipe d="M156,165 H180 V125" flow={t.intakeRunning[1]} />
      <Pipe d="M258,125 H285 V70 H310 M285,125 V180 H310" flow={intake} />
      <Pipe d="M420,70 H470 V125 M420,180 H470 V125 H500 V40 H860" flow={intake} />
      {f.step.map((_, i) => <Pipe key={i} d={`M${FX(i) + 30},40 V58`} flow={f.inlet[i] && intake} />)}
      <Pipe d={`M${FX(0) + 30},200 V215 H880 V180`} flow={prod} />
      {f.step.map((_, i) => <Pipe key={`o${i}`} d={`M${FX(i) + 30},178 V215`} flow={f.outlet[i] && f.flowM3h[i] > 0.5} />)}
      <Pipe d="M500,232 H820" flow={t.bwPump} color={C.purple} />

      {/* river */}
      <path d="M10,60 Q25,52 40,60 T70,60 V190 H10 Z" style={{ fill: C.water, stroke: rawCol }} strokeWidth={2} />
      <text x={40} y={40} textAnchor="middle" fontSize={11.5} fontWeight={700} style={text}>River</text>
      <text x={40} y={210} textAnchor="middle" fontSize={10.5} fontWeight={700} className="tabular" style={{ fill: rawCol }}>
        {t.alarms.rawAnalyzer ? 'AIT fault' : `${fmt(t.rawTurbNtu, 0)} NTU`}</text>
      {t.alarms.rawHigh && <text x={40} y={224} textAnchor="middle" fontSize={9.5} fontWeight={700} className="sp-blink" style={{ fill: C.err }}>INTAKE STOP</text>}

      <Pump x={140} y={85} run={t.intakeRunning[0]} cmd={t.intakeCmd[0]} fault={t.alarms.intakeFault[0]} label={`IP-1${t.lead === 1 ? ' · lead' : ''}`} />
      <Pump x={140} y={165} run={t.intakeRunning[1]} cmd={t.intakeCmd[1]} fault={t.alarms.intakeFault[1]} label={`IP-2${t.lead === 2 ? ' · lead' : ''}`} />
      <text x={140} y={40} textAnchor="middle" fontSize={10} className="tabular" style={muted}>{fmt(t.rawFlowM3h, 0)} m³/h</text>

      {/* flash mixer + coagulant */}
      <circle cx={240} cy={125} r={18} strokeWidth={2} style={{ fill: 'var(--sp-bg-secondary)', stroke: 'var(--sp-text-muted)' }} />
      <path d="M232,125 h16 M240,117 v16" strokeWidth={2} style={{ stroke: 'var(--sp-text-muted)' }} className={intake ? 'sp-spin' : undefined} />
      <path d="M231,84 L240,98 L249,84 Z" style={{ fill: t.alarms.coagFault ? C.err : t.coagDoseMgL > 0 ? C.purple : 'var(--sp-text-muted)' }} />
      <text x={240} y={66} textAnchor="middle" fontSize={10.5} fontWeight={600} style={text}>DP-2 coagulant</text>
      <text x={240} y={78} textAnchor="middle" fontSize={10} className="tabular" style={muted}>{fmt(t.coagDoseMgL, 1)} mg/L</text>
      <text x={240} y={160} textAnchor="middle" fontSize={10} style={muted}>flash mix</text>

      {/* clarifiers */}
      {[0, 1].map(i => {
        const y = i === 0 ? 40 : 150, sl = Math.max(0, Math.min(100, t.sludgePct[i]))
        const hi = t.alarms.sludgeHigh[i]
        return (
          <g key={i}>
            <path d={`M310,${y} H420 V${y + 45} L380,${y + 60} H350 L310,${y + 45} Z`} strokeWidth={2}
              style={{ fill: 'var(--sp-bg-secondary)', stroke: hi ? C.err : 'var(--sp-text-muted)' }} />
            <rect x={312} y={y + 2} width={106} height={43} style={{ fill: C.water }} opacity={0.6} />
            <rect x={312} y={y + 45 - sl * 0.43} width={106} height={sl * 0.43} style={{ fill: C.sludge }} />
            <text x={365} y={y + 22} textAnchor="middle" fontSize={11} fontWeight={700} style={text}>CL-{i + 1}</text>
            <text x={365} y={y + 36} textAnchor="middle" fontSize={9.5} className="tabular" style={text}>sludge {fmt(sl, 0)} %</text>
            <circle cx={365} cy={y + 68} r={5} style={{ fill: t.blowDown[i] ? C.amber : 'var(--sp-text-muted)' }} className={t.blowDown[i] ? 'sp-blink' : undefined} />
            <text x={375} y={y + 72} fontSize={9.5} style={muted}>BD-{i + 1}{t.blowDown[i] ? ' open' : ''}</text>
          </g>
        )
      })}
      <text x={445} y={115} textAnchor="middle" fontSize={10} className="tabular" style={muted}>{fmt(t.settledTurbNtu, 2)}</text>
      <text x={445} y={127} textAnchor="middle" fontSize={9} style={muted}>NTU</text>

      {/* filters */}
      {f.step.map((st, i) => {
        const x = FX(i), hl = Math.min(1, f.headLossM[i] / Math.max(t.hlHigh, 0.1))
        const col = st === 6 ? C.err : st === 5 ? 'var(--sp-text-muted)' : st > 0 ? C.amber : C.green
        return (
          <g key={i}>
            <rect x={x} y={58} width={60} height={120} rx={5} strokeWidth={2} style={{ fill: 'var(--sp-bg-secondary)', stroke: col }}
              className={st >= 1 && st <= 4 ? 'sp-blink' : undefined} />
            <rect x={x + 3} y={60} width={54} height={38} style={{ fill: C.water }} opacity={st === 1 ? 0.15 : 0.6} />
            <rect x={x + 3} y={98} width={54} height={50} style={{ fill: '#D6C08F' }} opacity={0.85} />
            <rect x={x + 3} y={148} width={54} height={28} style={{ fill: 'var(--sp-bg-tertiary)' }} />
            <text x={x + 30} y={76} textAnchor="middle" fontSize={11} fontWeight={700} style={text}>F{i + 1}</text>
            <text x={x + 30} y={90} textAnchor="middle" fontSize={8.5} fontWeight={700} style={{ fill: col }}>{f.stepName[i]}</text>
            <rect x={x + 6} y={156} width={48} height={6} rx={3} style={{ fill: 'var(--sp-card-bg)' }} />
            <rect x={x + 6} y={156} width={48 * hl} height={6} rx={3} style={{ fill: f.headLossM[i] >= t.hlBackwash ? C.amber : C.green }} />
            <text x={x + 30} y={173} textAnchor="middle" fontSize={8.5} className="tabular" style={text}>{fmt(f.headLossM[i], 2)} m</text>
          </g>
        )
      })}
      <text x={FX(0)} y={30} fontSize={10.5} fontWeight={700} style={text}>Rapid sand filters</text>
      <text x={FX(3) + 60} y={30} textAnchor="end" fontSize={10} style={muted}>{t.bwActive ? `backwash F${t.bwActive}` : `${t.bwCount} washes`}</text>
      <g transform="translate(500,232)">
        <circle r={7} style={{ fill: t.blowerRunning ? C.green : 'var(--sp-text-muted)' }} className={t.blowerRunning ? 'sp-blink' : undefined} />
        <text x={12} y={4} fontSize={9.5} style={muted}>AB-1 air</text>
        <circle cx={70} r={7} style={{ fill: t.bwPumpRunning ? C.purple : 'var(--sp-text-muted)' }} className={t.bwPumpRunning ? 'sp-blink' : undefined} />
        <text x={82} y={4} fontSize={9.5} style={muted}>BWP-1 wash water ← clear well</text>
      </g>

      {/* clear well */}
      <rect x={860} y={80} width={110} height={100} rx={6} strokeWidth={2} style={{ fill: 'var(--sp-bg-secondary)', stroke: 'var(--sp-text-muted)' }} />
      <rect x={862} y={178 - t.clearWellPct * 0.96} width={106} height={t.clearWellPct * 0.96} rx={4} style={{ fill: C.water }} />
      <text x={915} y={136} textAnchor="middle" fontSize={16} fontWeight={700} className="tabular" style={text}>{fmt(t.clearWellPct, 0)} %</text>
      <text x={915} y={62} textAnchor="middle" fontSize={11.5} fontWeight={700} style={text}>R1 clear well</text>
      <text x={915} y={74} textAnchor="middle" fontSize={10} style={muted}>start {t.cwStart} · stop {t.cwStop} %</text>
      <text x={915} y={200} textAnchor="middle" fontSize={10} className="tabular" style={muted}>in {fmt(t.prodFlowM3h, 0)} m³/h → PS1</text>
    </svg>
  )
}
