import type { CSSProperties, ReactNode } from 'react'
import { fmt, type PlcStatus, type Valve } from './plc'

/* Live P&ID-style schematic of the installation the soft-PLC controls.
   Every colour is a SPECTRAL token, so it follows light / dark mode. */

const C = {
  blue: '#0475BB', red: '#C20E1A', green: '#10B981', amber: '#F59E0B', err: '#EF4444',
  water: 'rgba(4,117,187,.55)',
}
const muted: CSSProperties = { fill: 'var(--sp-text-muted)' }
const text: CSSProperties = { fill: 'var(--sp-text-primary)' }

function Pipe({ d, flow }: { d: string; flow: boolean }) {
  return (
    <>
      <path d={d} fill="none" strokeWidth={7} strokeLinecap="round" strokeLinejoin="round"
        style={{ stroke: 'var(--sp-bg-tertiary)' }} />
      {flow && <path d={d} fill="none" strokeWidth={3} strokeLinecap="round" strokeLinejoin="round"
        className="sp-flow" style={{ stroke: C.blue }} />}
    </>
  )
}

const SRC_SHORT: Record<string, string> = {
  HMI: 'HMI', OperatorApproved: 'M4', ClosedLoop: 'M5', ClosedLoopConfirmed: 'M5✓',
  REVERTED: 'REV', ROLLBACK: 'RB', 'LOCAL-PROTECT': 'PROT',
}

function ValveSym({ v, x, y, vertical, label }: { v?: Valve; x: number; y: number; vertical?: boolean; label: string }) {
  if (!v) return null
  const fill = v.fault ? C.err : v.open ? C.green : v.closed ? C.red : C.amber
  const tag = SRC_SHORT[v.source]
  const remote = v.authority === 'REMOTE'
  return (
    <g transform={`translate(${x},${y}) rotate(${vertical ? 90 : 0})`}>
      <title>{`${v.id}: ${v.open ? 'open' : v.closed ? 'closed' : `${v.positionPct} %`} · ${v.source} · authority ${v.authority}`}</title>
      <path d="M-13,-9 L13,9 L13,-9 L-13,9 Z" stroke="var(--sp-card-bg)" strokeWidth={1.5}
        style={{ fill }} className={v.moving || v.fault ? 'sp-blink' : undefined} />
      <line x1={0} y1={0} x2={0} y2={-15} strokeWidth={2} style={{ stroke: 'var(--sp-text-muted)' }} />
      <rect x={-7} y={-21} width={14} height={7} rx={1.5} style={{ fill: remote ? C.blue : 'var(--sp-text-muted)' }} />
      <g transform={`rotate(${vertical ? -90 : 0})`}>
        <text x={vertical ? 26 : 0} y={vertical ? 4 : 24} fontSize={10.5} fontWeight={600}
          textAnchor={vertical ? 'start' : 'middle'} style={text}>{label}</text>
        {tag && <text x={vertical ? 26 : 0} y={vertical ? 17 : 36} fontSize={9.5} fontWeight={700}
          textAnchor={vertical ? 'start' : 'middle'} style={{ fill: tag.startsWith('M5') ? '#e11d48' : C.blue }}>{tag}</text>}
      </g>
    </g>
  )
}

function Vessel({ x, y, w, h, pct, label, sub, warn }: { x: number; y: number; w: number; h: number; pct: number; label: string; sub: string; warn?: boolean }) {
  const fh = Math.max(0, Math.min(100, pct)) / 100 * (h - 4)
  return (
    <g>
      <rect x={x} y={y} width={w} height={h} rx={6} strokeWidth={2}
        style={{ fill: 'var(--sp-bg-secondary)', stroke: warn ? C.err : 'var(--sp-text-muted)' }} />
      <rect x={x + 2} y={y + h - 2 - fh} width={w - 4} height={fh} rx={4} style={{ fill: warn ? 'rgba(239,68,68,.55)' : C.water }} />
      <text x={x + w / 2} y={y + h / 2 + 5} textAnchor="middle" fontSize={16} fontWeight={700} className="tabular" style={text}>{fmt(pct, 0)} %</text>
      <text x={x + w / 2} y={y - 18} textAnchor="middle" fontSize={12} fontWeight={700} style={text}>{label}</text>
      <text x={x + w / 2} y={y - 5} textAnchor="middle" fontSize={10} style={muted}>{sub}</text>
    </g>
  )
}

function PumpSym({ x, y, run, fault, cmd, label }: { x: number; y: number; run: boolean; fault: boolean; cmd: boolean; label: string }) {
  const col = fault ? C.err : run ? C.green : cmd ? C.amber : 'var(--sp-text-muted)'
  return (
    <g transform={`translate(${x},${y})`}>
      <circle r={19} strokeWidth={2.5} style={{ fill: 'var(--sp-card-bg)', stroke: col }} className={fault ? 'sp-blink' : undefined} />
      <g className={run ? 'sp-spin' : undefined}>
        <path d="M0,-12 L10,6 L-10,6 Z" style={{ fill: col }} transform="rotate(90)" />
      </g>
      <text x={0} y={34} textAnchor="middle" fontSize={11} fontWeight={600} style={text}>{label}</text>
    </g>
  )
}

function Dma({ x, y, i, s }: { x: number; y: number; i: number; s: PlcStatus }) {
  const n = s.network, q = s.quality
  const alarm = n.alarms.burst[i] || n.alarms.lowPressure[i]
  const warn = n.alarms.nightFlow[i] || q.alarms.chlorineLow[i] || q.alarms.turbidity[i] || q.alarms.ph[i]
  const border = alarm ? C.err : warn ? C.amber : n.supplied[i] ? C.blue : 'var(--sp-text-muted)'
  const rows: [string, ReactNode][] = [
    ['Q', <>{fmt(n.dmaFlowM3h[i], 1)} <tspan style={muted}>m³/h</tspan></>],
    ['P', <>{fmt(n.dmaPressureBar[i], 2)} <tspan style={muted}>bar</tspan></>],
    ['Cl', <>{fmt(q.clDmaMgL[i], 2)} <tspan style={muted}>mg/L</tspan></>],
  ]
  return (
    <g>
      <rect x={x} y={y} width={220} height={74} rx={10} strokeWidth={alarm ? 2.5 : 1.5}
        style={{ fill: 'var(--sp-card-bg)', stroke: border }} className={alarm ? 'sp-blink' : undefined} />
      <text x={x + 12} y={y + 20} fontSize={13} fontWeight={700} style={text}>DMA{i + 1}</text>
      <text x={x + 12} y={y + 36} fontSize={9.5} style={muted}>{n.supplied[i] ? 'in supply' : 'NOT SUPPLIED'}</text>
      {(alarm || warn) && <text x={x + 12} y={y + 62} fontSize={9.5} fontWeight={700} style={{ fill: alarm ? C.err : C.amber }}>
        {n.alarms.burst[i] ? 'BURST' : n.alarms.lowPressure[i] ? 'LOW P' : n.alarms.nightFlow[i] ? 'NIGHT FLOW' : 'QUALITY'}
      </text>}
      {rows.map(([k, v], r) => (
        <text key={k} x={x + 92} y={y + 22 + r * 20} fontSize={12.5} fontWeight={600} className="tabular" style={text}>
          <tspan style={muted} fontWeight={400}>{k} </tspan>{v}
        </text>
      ))}
    </g>
  )
}

export default function Schematic({ s }: { s: PlcStatus }) {
  const ps = s.pumpStation, n = s.network, V = (id: string) => n.valves.find(v => v.id === id)
  const pumping = ps.flowM3h > 1
  const q = n.dmaFlowM3h.map(f => f > 0.5)
  const segOn = n.segmentS17Supplied
  const leak = s.kpi.leakFlowM3h > 0.5
  const bypassOpen = !!V('V-BYP-23')?.open || (V('V-BYP-23')?.positionPct ?? 0) > 2

  return (
    <svg viewBox="0 0 1000 450" className="w-full h-auto select-none" role="img" aria-label="Water network schematic">
      {/* ---- pipes ---- */}
      <Pipe d="M140,335 H180 V300 H200" flow={ps.pumpRunning[0]} />
      <Pipe d="M180,335 V370 H200" flow={ps.pumpRunning[1]} />
      <Pipe d="M240,300 H262 V335" flow={ps.pumpRunning[0]} />
      <Pipe d="M240,370 H262 V335" flow={ps.pumpRunning[1]} />
      <Pipe d="M262,335 H300 V95 H330" flow={pumping} />
      <Pipe d="M420,95 H470 V360" flow={q.some(Boolean)} />
      <Pipe d="M470,80 H580" flow={q[0]} />
      <Pipe d="M470,200 H580" flow={q[1]} />
      <Pipe d="M470,320 H580" flow={q[2]} />
      <Pipe d="M800,200 H850 V320 H800" flow={bypassOpen && q[1]} />
      <Pipe d="M630,357 V412 H790 V357" flow={segOn && q[2]} />

      {/* ---- reservoir, dosing, tank ---- */}
      <Vessel x={40} y={280} w={100} h={110} pct={ps.reservoirLevelPct} label="R1 clear well" sub={s.treatment ? `from works ${fmt(s.treatment.prodFlowM3h, 0)} m³/h` : "clear water"} warn={ps.alarms.reservoirLow} />
      <PumpSym x={220} y={300} run={ps.pumpRunning[0]} cmd={ps.pumpCmd[0]} fault={ps.alarms.pumpFault[0]} label={`PU-1${ps.lead === 1 ? ' · lead' : ''}`} />
      <PumpSym x={220} y={370} run={ps.pumpRunning[1]} cmd={ps.pumpCmd[1]} fault={ps.alarms.pumpFault[1]} label={`PU-2${ps.lead === 2 ? ' · lead' : ''}`} />
      <text x={220} y={252} textAnchor="middle" fontSize={11} fontWeight={700} style={text}>PS1 pump station</text>
      <text x={220} y={266} textAnchor="middle" fontSize={10} className="tabular" style={muted}>{fmt(ps.flowM3h, 0)} m³/h · {fmt(ps.dischargeBar, 2)} bar</text>

      <g transform="translate(300,200)">
        <path d="M-9,-8 L0,6 L9,-8 Z" style={{ fill: s.quality.doseMgL > 0 ? '#7C3AED' : 'var(--sp-text-muted)' }} />
        <text x={-14} y={-2} textAnchor="end" fontSize={10.5} fontWeight={600} style={text}>DP-1 Cl dose {fmt(s.quality.doseMgL, 2)} mg/L</text>
        <text x={-14} y={12} textAnchor="end" fontSize={10} className="tabular" style={muted}>AIT Cl {fmt(s.quality.clPlantMgL, 2)} · {fmt(s.quality.turbPlantNtu, 2)} NTU</text>
      </g>

      <line x1={345} y1={140} x2={335} y2={235} strokeWidth={3} style={{ stroke: 'var(--sp-text-muted)' }} />
      <line x1={405} y1={140} x2={415} y2={235} strokeWidth={3} style={{ stroke: 'var(--sp-text-muted)' }} />
      <line x1={340} y1={190} x2={410} y2={190} strokeWidth={2} style={{ stroke: 'var(--sp-text-muted)' }} />
      <Vessel x={330} y={50} w={90} h={90} pct={ps.tankLevelPct} label="T1 elevated tank"
        sub={`fill ${ps.tankStart}→${ps.tankStop} %`} warn={ps.alarms.tankHighHigh || ps.tankLevelPct < 15} />

      {/* ---- distribution ---- */}
      <ValveSym v={V('V-DMA1')} x={525} y={80} label="V-DMA1" />
      <ValveSym v={V('V-DMA2')} x={525} y={200} label="V-DMA2" />
      <ValveSym v={V('V-DMA3')} x={525} y={320} label="V-DMA3" />
      <Dma x={580} y={43} i={0} s={s} />
      <Dma x={580} y={163} i={1} s={s} />
      <Dma x={580} y={283} i={2} s={s} />
      <ValveSym v={V('V-BYP-23')} x={850} y={260} vertical label="V-BYP-23" />
      <ValveSym v={V('V-ISO-17')} x={665} y={412} label="V-ISO-17" />
      <ValveSym v={V('V-ISO-18')} x={760} y={412} label="V-ISO-18" />
      <text x={712} y={404} textAnchor="middle" fontSize={10.5} fontWeight={700} style={segOn ? text : muted}>S-17</text>
      {!segOn && <text x={712} y={440} textAnchor="middle" fontSize={10} fontWeight={700} style={{ fill: C.amber }}>isolated</text>}
      {leak && (
        <g transform="translate(712,425)" className="sp-blink">
          <path d="M0,-9 C5,-2 7,2 7,5 A7,7 0 0 1 -7,5 C-7,2 -5,-2 0,-9 Z" style={{ fill: C.err }} />
          <text x={12} y={9} fontSize={10.5} fontWeight={700} style={{ fill: C.err }}>leak {fmt(s.kpi.leakFlowM3h, 0)} m³/h</text>
        </g>
      )}

      {/* ---- legend ---- */}
      <g transform="translate(880,40)" fontSize={10}>
        {[[C.green, 'open'], [C.red, 'closed'], [C.amber, 'moving'], [C.err, 'fault']].map(([c, l], k) => (
          <g key={l} transform={`translate(0,${k * 16})`}>
            <path d="M0,-5 L12,3 L12,-5 L0,3 Z" style={{ fill: c }} /><text x={18} y={2} style={muted}>{l}</text>
          </g>
        ))}
        <g transform="translate(0,70)"><rect width={12} height={6} y={-4} rx={1.5} style={{ fill: C.blue }} /><text x={18} y={2} style={muted}>SPECTRAL</text></g>
        <g transform="translate(0,86)"><rect width={12} height={6} y={-4} rx={1.5} style={{ fill: 'var(--sp-text-muted)' }} /><text x={18} y={2} style={muted}>local only</text></g>
      </g>
    </svg>
  )
}
