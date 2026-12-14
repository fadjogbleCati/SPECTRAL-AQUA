import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from 'react'
import { X } from 'lucide-react'
import type { PlcStatus } from './plc'
import { excerpt, type SrcRef } from './source'
import { drillNav, fmtNum } from './DrillViews'
import { defOf, type Def } from './drillDefs'

/* =========================================================================
   Drill-down: click any block of the live diagrams to open its detail —
   live pins, what is inside the block (gate / timer / hysteresis / latch /
   sequencer), a timing diagram of its signals over the last scans, and the
   real MATLAB (and IEC 61131-3 ST) source that implements it. Links inside
   the panel drill further (breadcrumb). Esc closes.
   ========================================================================= */

type S = PlcStatus
type Val = boolean | number | string | null | undefined
export interface Pin { name: string; dir: 'in' | 'out' | 'par' | 'state'; v: Val; unit?: string; ref?: string }
export interface Trace { name: string; v: boolean | number; unit?: string }

interface Ctx { open: (id: string, push?: boolean) => void; current: string | null }
const DrillCtx = createContext<Ctx | null>(null)
export const useDrill = () => useContext(DrillCtx)

const HIST = 400

export function DrillProvider({ status, children }: { status: S | null; children: ReactNode }) {
  const [stack, setStack] = useState<string[]>([])
  const hist = useRef<S[]>([])
  const [, force] = useState(0)
  useEffect(() => {
    if (!status) return
    const h = hist.current, last = h[h.length - 1]
    if (last && status.processTime < last.processTime) hist.current = []      // PLC restarted
    if (!last || status.scan !== last.scan) hist.current = hist.current.concat(status).slice(-HIST)
    force(x => x + 1)
  }, [status])
  const open = useCallback((id: string, push = false) => setStack(st => (push ? [...st, id] : [id])), [])
  const close = useCallback(() => setStack([]), [])
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') close() }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [close])
  const current = stack[stack.length - 1] ?? null
  const ctx = useMemo(() => ({ open, current }), [open, current])
  return (
    <DrillCtx.Provider value={ctx}>
      {children}
      {current && status && (
        <DrillPanel id={current} s={status} hist={hist.current} stack={stack}
          onCrumb={i => setStack(st => st.slice(0, i + 1))} onClose={close} open={id => open(id, true)} />
      )}
    </DrillCtx.Provider>
  )
}

/** Props that make an SVG group a drill target. */
export function useDrillTarget(id?: string) {
  const d = useDrill()
  if (!id || !d || !defOf(id)) return { cls: '', props: {} }
  return {
    cls: `drillable ${d.current === id ? 'selected' : ''}`,
    props: {
      onClick: (e: { stopPropagation: () => void }) => { e.stopPropagation(); d.open(id) },
      role: 'button', tabIndex: 0,
      onKeyDown: (e: { key: string }) => { if (e.key === 'Enter') d.open(id) },
    },
  }
}

function DrillPanel({ id, s, hist, stack, onCrumb, onClose, open }:
  { id: string; s: S; hist: S[]; stack: string[]; onCrumb: (i: number) => void; onClose: () => void; open: (id: string) => void }) {
  const d = defOf(id)
  const [tab, setTab] = useState<'m' | 'st'>('m')
  drillNav.open = open
  if (!d) return null
  const pins = d.pins(s)
  const src = tab === 'st' && d.st ? d.st : d.m
  return (
    <aside className="drill" aria-label={`Block detail: ${d.title}`}>
      <svg width={0} height={0} style={{ position: 'absolute' }} aria-hidden>
        <defs>
          <marker id="arr-d" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">
            <path d="M0,0 L10,5 L0,10 z" fill="context-stroke" />
          </marker>
        </defs>
      </svg>
      <div className="drill-head">
        <div className="crumbs">
          {stack.map((c, i) => (
            <span key={i}>
              {i > 0 && <i> › </i>}
              <button className="link" disabled={i === stack.length - 1} onClick={() => onCrumb(i)}>{defOf(c)?.title ?? c}</button>
            </span>
          ))}
        </div>
        <button className="drill-x" onClick={onClose} title="Close (Esc)"><X className="h-4 w-4" /></button>
      </div>
      <div className="drill-body">
        <div className="drill-title">
          <h2>{d.title}</h2>
          <span className="drill-type">{d.type}</span>
        </div>
        <p className="drill-what">{d.what}</p>
        <h4>Live pins · scan #{s.scan}</h4>
        <table className="pins">
          <tbody>
            {pins.map((p, i) => (
              <tr key={i} className={p.dir}>
                <td className="pdir">{p.dir === 'par' ? 'PARAM' : p.dir.toUpperCase()}</td>
                <td>{p.ref && defOf(p.ref) ? <button className="link" onClick={() => open(p.ref!)}>{p.name} ›</button> : p.name}</td>
                <td className="pval"><PinVal v={p.v} unit={p.unit} /></td>
              </tr>
            ))}
          </tbody>
        </table>
        {d.view && <><h4>Inside the block</h4><div className="drill-view">{d.view(s)}</div></>}
        <h4>Timing — last {span(hist)} of process time</h4>
        <TimingChart hist={hist} trace={t => traceOf(d, t)} />
        {d.links && d.links.length > 0 && (
          <div className="drill-links">
            <span className="muted">Drill deeper:</span>
            {d.links.filter(l => defOf(l.id)).map(l => <button key={l.id} className="chiplink" onClick={() => open(l.id)}>{l.label} ›</button>)}
          </div>
        )}
        <div className="srctabs">
          <button className={tab === 'm' ? 'active' : ''} onClick={() => setTab('m')}>MATLAB (runs now)</button>
          {d.st && <button className={tab === 'st' ? 'active' : ''} onClick={() => setTab('st')}>IEC 61131-3 ST (PLC port)</button>}
          {!d.st && <span className="muted small">ST: generated by Simulink PLC Coder (next step)</span>}
        </div>
        {src.map((r, i) => <Code key={`${tab}${i}`} r={r} />)}
      </div>
    </aside>
  )
}

function span(hist: S[]) {
  if (hist.length < 2) return '—'
  const sec = hist[hist.length - 1].processTime - hist[0].processTime
  return sec >= 120 ? `${(sec / 60).toFixed(0)} min` : `${sec.toFixed(0)} s`
}

function traceOf(d: Def, s: S): Trace[] {
  if (d.trace) return d.trace(s)
  return d.pins(s).filter(p => p.dir !== 'par' && (typeof p.v === 'boolean' || (typeof p.v === 'number' && Number.isFinite(p.v))))
    .slice(0, 6).map(p => ({ name: p.name, v: p.v as boolean | number, unit: p.unit }))
}

function PinVal({ v, unit }: { v: Val; unit?: string }) {
  if (typeof v === 'boolean') return <span className={`pv ${v ? 'on' : 'off'}`}>{v ? 'TRUE' : 'FALSE'}</span>
  if (typeof v === 'number') return <span className="pv num">{fmtNum(v)}{unit ? ` ${unit}` : ''}</span>
  if (v == null) return <span className="pv off">—</span>
  return <span className="pv str">{v}</span>
}

/* ----------------------------- source code ------------------------------ */

const KW_M = 'if|elseif|else|end|for|while|function|return|switch|case|otherwise|classdef|properties|methods|true|false|break|continue'
const KW_ST = 'IF|THEN|ELSIF|ELSE|END_IF|FOR|TO|BY|DO|END_FOR|AND|OR|NOT|CASE|OF|END_CASE|TRUE|FALSE|FUNCTION_BLOCK|END_FUNCTION_BLOCK|VAR|VAR_INPUT|VAR_OUTPUT|END_VAR|MIN|MAX'
const RX_M = new RegExp(`(%.*$)|('[^'\\n]*'|"[^"\\n]*")|\\b(\\d+(?:\\.\\d+)?(?:e-?\\d+)?)\\b|\\b(${KW_M})\\b`, 'g')
const RX_ST = new RegExp(`(\\(\\*.*?\\*\\))|('[^']*')|\\b(T#\\w+|\\d+(?:\\.\\d+)?)\\b|\\b(${KW_ST})\\b`, 'g')

function hl(line: string, st: boolean): ReactNode[] {
  const rx = st ? RX_ST : RX_M
  const out: ReactNode[] = []
  let last = 0
  rx.lastIndex = 0
  for (let m = rx.exec(line); m; m = rx.exec(line)) {
    if (m.index > last) out.push(line.slice(last, m.index))
    const cls = m[1] ? 'c' : m[2] ? 's' : m[3] ? 'n' : 'k'
    out.push(<span key={m.index} className={`hl-${cls}`}>{m[0]}</span>)
    last = m.index + m[0].length
    if (m[0].length === 0) rx.lastIndex++
  }
  if (last < line.length) out.push(line.slice(last))
  return out
}

function Code({ r }: { r: SrcRef }) {
  const x = excerpt(r)
  const st = r.file.endsWith('.st')
  return (
    <div className="code">
      <div className="code-head"><b>{x.file}</b>{x.start > 0 && <span> : {x.start}–{x.start + x.lines.length - 1}</span>}{x.note && <em> · {x.note}</em>}</div>
      {x.missing ? <div className="code-miss">{x.missing}</div> : (
        <pre>{x.lines.map((l, i) => (
          <div key={i}><span className="ln">{x.start + i}</span>{hl(l, st)}</div>
        ))}</pre>
      )}
    </div>
  )
}

/* ---------------------------- timing diagram ---------------------------- */

function TimingChart({ hist, trace }: { hist: S[]; trace: (s: S) => Trace[] }) {
  if (hist.length < 2) return <p className="muted small">Collecting samples…</p>
  const rows = hist.map(trace)
  const names = rows[rows.length - 1].map(t => t.name)
  const t0 = hist[0].processTime, t1 = hist[hist.length - 1].processTime
  const W = 560, X0 = 140, XW = W - X0 - 8
  const x = (t: number) => X0 + (t1 > t0 ? (t - t0) / (t1 - t0) : 1) * XW
  let y = 4
  const lanes = names.map((n, j) => {
    const vals = rows.map(r => r[j]?.v)
    const isBool = typeof vals[vals.length - 1] === 'boolean'
    const h = isBool ? 28 : 44
    const top = y
    y += h + 6
    let d = ''
    let label = ''
    if (isBool) {
      const yy = (v: unknown) => top + (v ? 3 : h - 3)
      vals.forEach((v, i) => {
        const xi = x(hist[i].processTime)
        d += i === 0 ? `M${xi},${yy(v)}` : ` H${xi} V${yy(v)}`
      })
      label = vals[vals.length - 1] ? 'TRUE' : 'FALSE'
    } else {
      const nums = vals.map(v => (typeof v === 'number' && Number.isFinite(v) ? v : NaN))
      const fin = nums.filter(Number.isFinite)
      const lo = Math.min(...fin), hi = Math.max(...fin)
      const pad = hi - lo < 1e-9 ? 1 : 0
      const yy = (v: number) => top + 3 + (1 - (v - lo + pad / 2) / (hi - lo + pad)) * (h - 6)
      let pen = false
      nums.forEach((v, i) => {
        if (!Number.isFinite(v)) { pen = false; return }
        d += `${pen ? ' L' : ' M'}${x(hist[i].processTime)},${yy(v)}`
        pen = true
      })
      const unit = rows[rows.length - 1][j]?.unit
      label = fin.length ? `${fmtNum(lo)}…${fmtNum(hi)}${unit ? ' ' + unit : ''}` : '—'
    }
    return (
      <g key={n}>
        <rect x={X0} y={top} width={XW} height={h} className="lane" />
        <text x={4} y={top + 13} className="lname">{n.length > 22 ? n.slice(0, 21) + '…' : n}</text>
        <text x={4} y={top + 25} className="lrange">{label}</text>
        <path d={d} className={isBool ? 'tb' : 'ta'} />
      </g>
    )
  })
  return (
    <svg className="timing" viewBox={`0 0 ${W} ${y + 14}`}>
      {lanes}
      <text x={X0} y={y + 10} className="lrange">−{span(hist)}</text>
      <text x={X0 + XW} y={y + 10} className="lrange" textAnchor="end">now</text>
    </svg>
  )
}
