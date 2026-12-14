import type { ReactNode } from 'react'
import { useDrillTarget } from './Drill'

/* =========================================================================
   Function-block-diagram (FBD) primitives for the live PLC logic views.
   Same vocabulary as the irrigation soft-PLC HMI, drawn in SPECTRAL tokens:
     green = signal TRUE   grey = FALSE   blue = analog   red = alarm / trip
   Energised wires animate. Every element with an `id` is a drill target.
   ========================================================================= */

export type Kind = 'on' | 'off' | 'alarm' | 'analog'
export const k = (on: boolean, alarm = false): Kind => (on ? (alarm ? 'alarm' : 'on') : 'off')

export function ArrowDefs() {
  return (
    <defs>
      <marker id="fbd-arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">
        <path d="M0,0 L10,5 L0,10 z" fill="context-stroke" />
      </marker>
    </defs>
  )
}

export function Wire({ pts, kind, label, arrow = true }: { pts: [number, number][]; kind: Kind; label?: string; arrow?: boolean }) {
  const d = pts.map((p, i) => `${i ? 'L' : 'M'}${p[0]},${p[1]}`).join(' ')
  return (
    <g>
      <path d={d} className={`w ${kind}`} markerEnd={arrow ? 'url(#fbd-arr)' : undefined} />
      {label && <text x={pts[0][0] + 8} y={pts[0][1] - 5} className="wlabel">{label}</text>}
    </g>
  )
}

export function Block({ x, y, w, h, title, sub, kind, children, id }:
  { x: number; y: number; w: number; h: number; title: string; sub?: string; kind: Kind; children?: ReactNode; id?: string }) {
  const t = useDrillTarget(id)
  return (
    <g className={`blk ${kind} ${t.cls}`} {...t.props}>
      {id && <title>Click to drill down</title>}
      <rect x={x} y={y} width={w} height={h} rx={6} />
      <text x={x + 8} y={y + 15} className="btitle">{title}</text>
      {sub && <text x={x + w - 8} y={y + h - 8} className="bsub" textAnchor="end">{sub}</text>}
      {children}
    </g>
  )
}

export function Tag({ x, y, w, io, label, value, kind, id }:
  { x: number; y: number; w: number; io: string; label: string; value: string; kind: Kind; id?: string }) {
  const t = useDrillTarget(id)
  return (
    <g className={`tag ${kind} ${t.cls}`} {...t.props}>
      {id && <title>Click to drill down</title>}
      <rect x={x} y={y} width={w} height={34} rx={17} />
      <text x={x + 14} y={y + 14} className="io">{io}</text>
      <text x={x + 14} y={y + 27} className="tlabel">{label}</text>
      <text x={x + w - 12} y={y + 22} className="tval" textAnchor="end">{value}</text>
    </g>
  )
}

/** Cross-reference connector (FBD jump label). `good`: TRUE is normal (green); else TRUE is an alarm (red). */
export function Xref({ x, y, name, on, w = 70, good, state, id }:
  { x: number; y: number; name: string; on: boolean; w?: number; good?: boolean; state?: Kind; id?: string }) {
  const t = useDrillTarget(id)
  return (
    <g className={`xref ${state ?? (on ? (good ? 'on' : 'alarm') : 'off')} ${t.cls}`} {...t.props}>
      {id && <title>Go to source block</title>}
      <rect x={x} y={y - 10} width={w} height={20} rx={4} />
      <text x={x + w / 2} y={y + 4} textAnchor="middle">{name}</text>
    </g>
  )
}

/** Chips: permissive style (FALSE = red) or, with `idle`, OR-cause style (FALSE = grey). */
export function Chips({ x, y, items, idle }: { x: number; y: number; items: { t: string; ok: boolean }[]; idle?: boolean }) {
  let cx = x
  return (
    <g>
      {items.map(it => {
        const w = it.t.length * 6.6 + 12
        const el = (
          <g key={it.t} className={`chip ${it.ok ? 'on' : idle ? 'idle' : 'off'}`}>
            <rect x={cx} y={y - 11} width={w} height={15} rx={4} />
            <text x={cx + w / 2} y={y} textAnchor="middle">{it.t}</text>
          </g>
        )
        cx += w + 4
        return el
      })}
    </g>
  )
}

export function Bar({ x, y, w, frac, text, alarm }: { x: number; y: number; w: number; frac: number; text: string; alarm?: boolean }) {
  const f = Math.max(0, Math.min(1, Number.isFinite(frac) ? frac : 0))
  return (
    <g>
      <rect x={x} y={y - 10} width={w} height={7} rx={3.5} className="barbg" />
      <rect x={x} y={y - 10} width={w * f} height={7} rx={3.5} className={`barfg ${alarm && f > 0 ? 'alarm' : ''}`} />
      <text x={x} y={y + 9} className="bsub">{text}</text>
    </g>
  )
}

/** Permissive list inside an AND block: one dot + label per term. */
export function Dots({ x, y, terms, step = 22 }: { x: number; y: number; terms: { label: string; ok: boolean }[]; step?: number }) {
  return (
    <g>
      {terms.map((p, j) => (
        <g key={p.label}>
          <circle cx={x + 6} cy={y + j * step} r={5.5} className={`dot ${p.ok ? 'on' : 'alarm'}`} />
          <text x={x + 18} y={y + 4 + j * step} className="btxt">{p.label}</text>
        </g>
      ))}
    </g>
  )
}

export function Section({ y, title, w }: { y: number; title: string; w: number }) {
  return (
    <g>
      {y > 30 && <line x1={10} x2={w - 10} y1={y - 16} y2={y - 16} className="sep" />}
      <text x={20} y={y} className="sec">{title}</text>
    </g>
  )
}

export function Legend({ extra }: { extra?: ReactNode }) {
  return (
    <div className="fbd-legend">
      <span><i className="lg on" />TRUE (energised)</span>
      <span><i className="lg off" />FALSE</span>
      <span><i className="lg analog" />analog value</span>
      <span><i className="lg alarm" />alarm / trip</span>
      <span><b>Click any block to drill down</b> · AI/DI inputs · DO/AO outputs · HMI operator · dashed tags = cross-references</span>
      {extra}
    </div>
  )
}

export const mmss = (sec: number) => {
  if (!Number.isFinite(sec)) return '—'
  const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = Math.floor(sec % 60)
  return h ? `${h}h${String(m).padStart(2, '0')}m` : `${m}m${String(s).padStart(2, '0')}s`
}
export const tfrac = (t?: { et: number; pt: number }) => (t && t.pt > 0 ? t.et / t.pt : 0)
export const ttxt = (t?: { et: number; pt: number }) => (t ? `${t.et >= 120 ? mmss(t.et) : t.et.toFixed(0) + ' s'} / ${t.pt >= 120 ? mmss(t.pt) : t.pt.toFixed(0) + ' s'}` : '—')
