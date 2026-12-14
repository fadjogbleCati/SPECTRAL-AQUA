import type { ReactNode } from 'react'

/* =========================================================================
   "Inside the block" views for the drill-down panel: what each PLC function
   block does, drawn live from its pins (TON, CMP, HYST, AND/OR, SR, PI ...).
   ========================================================================= */

/** Lets gate terms inside a view drill one level deeper (set by the panel). */
export const drillNav: { open?: (id: string) => void } = {}

export const fmtNum = (v: number) => (!Number.isFinite(v) ? '—' : Math.abs(v) >= 100 ? v.toFixed(0) : Math.abs(v) >= 10 ? v.toFixed(1) : v.toFixed(2))

export function Lamp2({ x, y, on, label, alarm }: { x: number; y: number; on: boolean; label: string; alarm?: boolean }) {
  return (
    <g>
      <circle cx={x + 6} cy={y} r={6} className={`dot ${on ? (alarm ? 'alarm' : 'on') : ''}`} />
      <text x={x + 18} y={y + 4} className="btxt">{label}</text>
    </g>
  )
}

export function TonView({ inp, et, pt, q, inLabel = 'IN', note }: { inp: boolean; et: number; pt: number; q: boolean; inLabel?: string; note?: string }) {
  const f = pt > 0 ? Math.min(1, et / pt) : 0
  return (
    <svg viewBox="0 0 540 124" className="inner">
      <Lamp2 x={10} y={30} on={inp} label={inLabel.length > 10 ? 'IN' : inLabel} />
      <path d="M90,30 H120" className={`iw ${inp ? 'on' : ''}`} />
      <rect x={120} y={8} width={170} height={60} rx={5} className={`ib ${inp ? 'on' : ''}`} />
      <text x={128} y={24} className="it">ACCUMULATE</text>
      <text x={128} y={40} className="is">ET := IN ? min(ET+dt, PT) : 0</text>
      <rect x={128} y={48} width={154} height={8} rx={3} className="barbg" />
      <rect x={128} y={48} width={154 * f} height={8} rx={3} className="barfg" />
      <text x={128} y={66} className="is">{et.toFixed(1)} / {pt.toFixed(1)} s</text>
      <path d="M290,38 H320" className={`iw ${f >= 1 ? 'on' : ''}`} />
      <rect x={320} y={18} width={80} height={40} rx={5} className={`ib ${f >= 1 ? 'on' : ''}`} />
      <text x={328} y={34} className="it">CMP</text>
      <text x={328} y={50} className="is">ET ≥ PT</text>
      <path d="M400,38 H420" className={`iw ${f >= 1 ? 'on' : ''}`} />
      <path d="M60,30 V96 H420" className={`iw ${inp ? 'on' : ''}`} />
      <rect x={420} y={22} width={50} height={84} rx={5} className={`ib ${q ? 'on' : ''}`} />
      <text x={428} y={40} className="it">AND</text>
      <path d="M470,64 H495" className={`iw ${q ? 'on' : ''}`} />
      <Lamp2 x={500} y={64} on={q} label="Q" />
      <text x={10} y={120} className="is">{note ?? 'IEC 61131-3 TON: Q rises PT after IN rises; IN falling resets ET at once (Ton.m).'}</text>
    </svg>
  )
}

export function CmpView({ value, th, op, unit = '', min = 0, max = 100, out, label }:
  { value: number; th: number; op: '<' | '≥' | '>'; unit?: string; min?: number; max?: number; out: boolean; label?: string }) {
  const W = 520, x0 = 20, xw = W - 40
  const v = Number.isFinite(value) ? value : th
  const lo = Math.min(min, v, th), hi = Math.max(max, v, th)
  const x = (q: number) => x0 + ((q - lo) / (hi - lo || 1)) * xw
  const trueFrom = op === '<' ? x0 : x(th), trueTo = op === '<' ? x(th) : x0 + xw
  return (
    <svg viewBox={`0 0 ${W} 76`} className="inner">
      {label && <text x={x0} y={12} className="is">{label}</text>}
      <rect x={x0} y={24} width={xw} height={14} rx={3} className="barbg" />
      <rect x={trueFrom} y={24} width={Math.max(0, trueTo - trueFrom)} height={14} rx={3} className="zone-true" />
      <line x1={x(th)} x2={x(th)} y1={18} y2={44} className="thr" />
      <text x={x(th)} y={56} className="is" textAnchor="middle">{op} {fmtNum(th)} {unit}</text>
      <path d={`M${x(v)},20 l-6,-8 h12 z`} className={`ptr ${out ? 'on' : ''}`} />
      <text x={x(v)} y={72} className="it" textAnchor="middle">{fmtNum(value)} {unit} → {out ? 'TRUE' : 'FALSE'}</text>
      <text x={x0} y={56} className="is">{fmtNum(lo)}</text>
      <text x={x0 + xw} y={56} className="is" textAnchor="end">{fmtNum(hi)}</text>
    </svg>
  )
}

/** Hysteresis transfer characteristic. trueBelow: TRUE once x < lo, FALSE once x ≥ hi (holds in between). */
export function HystView({ x: xv, lo, hi, out, trueBelow, unit = '%', min = 0, max = 100, names = ['FALSE', 'TRUE'] }:
  { x: number; lo: number; hi: number; out: boolean; trueBelow: boolean; unit?: string; min?: number; max?: number; names?: [string, string] }) {
  const W = 520, x0 = 80, xw = 410, yT = 22, yF = 92
  const X = (v: number) => x0 + ((Math.max(min, Math.min(max, v)) - min) / (max - min)) * xw
  const tPath = trueBelow ? `M${X(min)},${yT} H${X(hi)} V${yF}` : `M${X(max)},${yT} H${X(lo)} V${yF}`
  const fPath = trueBelow ? `M${X(max)},${yF} H${X(lo)} V${yT}` : `M${X(min)},${yF} H${X(hi)} V${yT}`
  const px = X(Number.isFinite(xv) ? xv : min)
  return (
    <svg viewBox={`0 0 ${W} 130`} className="inner">
      <text x={8} y={yT + 4} className="it">{names[1]}</text>
      <text x={8} y={yF + 4} className="it">{names[0]}</text>
      <path d={tPath} className="hy t" markerEnd="url(#arr-d)" />
      <path d={fPath} className="hy f" markerEnd="url(#arr-d)" />
      <rect x={X(lo)} y={yT - 8} width={X(hi) - X(lo)} height={yF - yT + 16} className="hold" />
      <text x={(X(lo) + X(hi)) / 2} y={(yT + yF) / 2 + 4} className="is" textAnchor="middle">holds last state</text>
      <line x1={X(lo)} x2={X(lo)} y1={yF + 6} y2={yF + 14} className="thr" />
      <line x1={X(hi)} x2={X(hi)} y1={yF + 6} y2={yF + 14} className="thr" />
      <text x={X(lo)} y={yF + 26} className="is" textAnchor="middle">{lo} {unit}</text>
      <text x={X(hi)} y={yF + 26} className="is" textAnchor="middle">{hi} {unit}</text>
      <circle cx={px} cy={out ? yT : yF} r={7} className={`op ${out ? 'on' : ''}`} />
      <text x={px} y={(out ? yT : yF) - 11} className="it" textAnchor="middle">{fmtNum(xv)} {unit}</text>
    </svg>
  )
}

export interface Term { label: string; v: boolean; ref?: string }
export function GateView({ op, terms, out, note, ordered }: { op: 'AND' | 'OR'; terms: Term[]; out: boolean; note?: string; ordered?: boolean }) {
  const H = 18 + terms.length * 24
  const open = drillNav.open
  return (
    <div className="gate">
      <svg viewBox={`0 0 520 ${H + 10}`} className="inner">
        {terms.map((t, i) => {
          const y = 18 + i * 24
          return (
            <g key={i} className={t.ref && open ? 'drillable' : ''} onClick={t.ref && open ? () => open(t.ref!) : undefined}>
              <circle cx={14} cy={y} r={6} className={`dot ${t.v ? 'on' : op === 'OR' ? '' : 'alarm'}`} />
              <text x={28} y={y + 4} className="btxt">{ordered ? `${i + 1}. ` : ''}{t.label}{t.ref && open ? '  ›' : ''}</text>
              <path d={`M320,${y} H360`} className={`iw ${t.v ? 'on' : ''}`} />
            </g>
          )
        })}
        <rect x={360} y={4} width={70} height={H} rx={6} className={`ib ${out ? 'on' : ''}`} />
        <text x={395} y={H / 2 + 8} className="it" textAnchor="middle">{op === 'AND' ? '&' : '≥1'}</text>
        <path d={`M430,${H / 2 + 4} H470`} className={`iw ${out ? 'on' : ''}`} />
        <text x={476} y={H / 2 + 8} className="it">{out ? 'TRUE' : 'FALSE'}</text>
      </svg>
      {note && <p className="note">{note}</p>}
    </div>
  )
}

export function SrView({ set, reset, q, setLabel, resetLabel = 'HMI “Reset alarms”', note }:
  { set: boolean; reset?: boolean; q: boolean; setLabel: string; resetLabel?: string; note?: string }) {
  return (
    <svg viewBox="0 0 520 98" className="inner">
      <Lamp2 x={10} y={26} on={set} label={`S  ${setLabel}`} />
      <Lamp2 x={10} y={62} on={!!reset} label={`R  ${resetLabel}`} />
      <rect x={320} y={8} width={110} height={72} rx={6} className={`ib ${q ? 'alarmb' : ''}`} />
      <text x={330} y={26} className="it">SR latch</text>
      <text x={330} y={46} className="is">Q := S OR (Q AND NOT R)</text>
      <path d="M430,44 H455" className={`iw ${q ? 'alarm' : ''}`} />
      <Lamp2 x={460} y={44} on={q} label="Q" alarm />
      <text x={10} y={94} className="is">{note ?? 'Latched: stays TRUE after the cause disappears, until the operator resets it.'}</text>
    </svg>
  )
}

/** Set / reset with two delayed conditions (auto-clearing alarm, e.g. raw-water high). */
export function SetResetView({ setCond, setT, resetCond, resetT, q, setLabel, resetLabel }:
  { setCond: boolean; setT: { et: number; pt: number }; resetCond: boolean; resetT: { et: number; pt: number }; q: boolean; setLabel: string; resetLabel: string }) {
  const bar = (y: number, t: { et: number; pt: number }) => (
    <g>
      <rect x={250} y={y} width={120} height={8} rx={3} className="barbg" />
      <rect x={250} y={y} width={120 * Math.min(1, t.pt ? t.et / t.pt : 0)} height={8} rx={3} className="barfg" />
      <text x={376} y={y + 8} className="is">{t.et.toFixed(0)}/{t.pt.toFixed(0)} s</text>
    </g>
  )
  return (
    <svg viewBox="0 0 520 104" className="inner">
      <Lamp2 x={10} y={22} on={setCond} label={`S  ${setLabel}`} />
      {bar(16, setT)}
      <Lamp2 x={10} y={62} on={resetCond} label={`R  ${resetLabel}`} />
      {bar(56, resetT)}
      <rect x={440} y={18} width={70} height={52} rx={6} className={`ib ${q ? 'alarmb' : ''}`} />
      <text x={475} y={40} className="it" textAnchor="middle">SR</text>
      <text x={475} y={58} className="it" textAnchor="middle">{q ? 'SET' : 'clear'}</text>
      <text x={10} y={98} className="is">Each side is filtered by its own TON; the alarm clears itself (automatic resume).</text>
    </svg>
  )
}

export function SeqView({ steps, active, et, pt, note }: { steps: string[]; active: number; et: number; pt: number; note?: string }) {
  const w = 500 / steps.length
  return (
    <svg viewBox="0 0 520 96" className="inner">
      {steps.map((s, i) => {
        const on = i + 1 === active
        const done = active > 0 && i + 1 < active
        return (
          <g key={s}>
            <rect x={10 + i * w} y={14} width={w - 14} height={40} rx={6} className={`ib ${on ? 'on' : done ? 'done' : ''}`} />
            <text x={10 + i * w + (w - 14) / 2} y={32} className="it" textAnchor="middle">{i + 1}</text>
            <text x={10 + i * w + (w - 14) / 2} y={47} className="is" textAnchor="middle">{s}</text>
            {i < steps.length - 1 && <path d={`M${10 + i * w + w - 14},34 H${10 + (i + 1) * w}`} className={`iw ${done || on ? 'on' : ''}`} />}
          </g>
        )
      })}
      {active > 0 && (
        <g>
          <rect x={10} y={64} width={500} height={8} rx={3} className="barbg" />
          <rect x={10} y={64} width={500 * Math.min(1, pt ? et / pt : 0)} height={8} rx={3} className="barfg" />
        </g>
      )}
      <text x={10} y={90} className="is">{note ?? (active > 0 ? `step ${active}: ${et.toFixed(0)} / ${pt.toFixed(0)} s (TON step timer, transition when Q)` : 'idle — no filter in backwash')}</text>
    </svg>
  )
}

export function Table({ head, rows, pick }: { head: string[]; rows: ReactNode[][]; pick?: number }) {
  return (
    <table className="seltab">
      <thead><tr>{head.map(h => <th key={h}>{h}</th>)}</tr></thead>
      <tbody>{rows.map((r, i) => <tr key={i} className={pick === i ? 'pick' : ''}>{r.map((c, j) => <td key={j}>{c}</td>)}</tr>)}</tbody>
    </table>
  )
}
export const B = ({ v }: { v: boolean }) => <span className={`pv ${v ? 'on' : 'off'}`}>{v ? '1' : '0'}</span>
