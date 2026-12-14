import { memo, useEffect, useMemo, useRef, useState, type ReactNode } from 'react'
import { Activity, Bell, Database, Download, Pause, Play, Search, Table2, LineChart, X, AlertTriangle, CheckSquare, Square } from 'lucide-react'
import { Badge } from './ui/Badge'
import { hhmm, type PlcEvent } from './plc'
import { AREAS, KINDS, alarmText, fmtPoint, recorder, unitText, type Area, type Channel, type DafPoint, type Kind, type Sample } from './daf'

/* =========================================================================
   DAF signal explorer — every point the soft-PLC hands to SPECTRAL's Data
   Acquisition Framework: the field signal bus, program status and alarms.
   Browse / filter / select any of them and look at them as charts (one
   axis per unit, states and alarms as lanes) or as tables (current values
   with statistics, or the sample history, exportable as CSV).
   ========================================================================= */

const SLOTS = 8
const RANGES: [string, number][] = [['15 min', 900], ['1 h', 3600], ['6 h', 21600], ['All', 0]]
const DEFAULT_SEL = ['R1.LT01.Level', 'T1.LT01.Level', 'WTP.FT01.RawFlow', 'PS1.FT01.Flow', 'DMA3.FT01.Flow',
  'WTP.AIT01.RawTurb', 'WTP.Mode', 'PS1.PU1.Running', 'WTP.F2.Step', 'ALM.burst3']
const KIND_LABEL: Record<Kind, string> = { measurement: 'Measurement', command: 'Command', state: 'State', alarm: 'Alarm', kpi: 'KPI' }
const CH_LABEL: Record<Channel, string> = { bus: 'signal bus', status: 'status', alarm: 'alarm' }

const isLane = (p: DafPoint) => !!(p.bool || p.enumLabels)
const groupKey = (p: DafPoint) => (isLane(p) ? '~states' : p.unit)
const fmtT = (s: Sample) => {
  const sec = Math.floor((((s.hour % 24) + 24) % 24) * 3600)
  const p2 = (x: number) => String(x).padStart(2, '0')
  return `${p2(Math.floor(sec / 3600))}:${p2(Math.floor(sec / 60) % 60)}:${p2(sec % 60)}`
}

function useTick(ms: number, paused: boolean) {
  const [, set] = useState(0)
  useEffect(() => {
    if (paused) return
    const iv = setInterval(() => set(x => x + 1), ms)
    return () => clearInterval(iv)
  }, [ms, paused])
}

/* ------------------------------------------------------------------------ */

function DafView({ events }: { events: PlcEvent[] }) {
  const [paused, setPaused] = useState(false)
  useTick(1000, paused)
  const cat = recorder.cat
  const all = recorder.samples
  const frozen = useRef<Sample[] | null>(null)
  if (!paused) frozen.current = null
  else if (!frozen.current) frozen.current = all.slice()
  const samples = frozen.current ?? all

  const [q, setQ] = useState('')
  const [area, setArea] = useState<Area | 'all'>('all')
  const [kind, setKind] = useState<Kind | 'all'>('all')
  const [channel, setChannel] = useState<Channel | 'all'>('all')
  const [onlyActive, setOnlyActive] = useState(false)
  const [range, setRange] = useState(3600)
  const [view, setView] = useState<'charts' | 'table'>('charts')
  const [tableMode, setTableMode] = useState<'current' | 'history'>('current')
  const [tableRows, setTableRows] = useState<'selected' | 'filtered'>('selected')
  const [sel, setSel] = useState<string[]>(() => {
    try { const j = JSON.parse(localStorage.getItem('daf-sel') ?? 'null'); if (Array.isArray(j)) return j } catch { /* ignore */ }
    return DEFAULT_SEL
  })
  const [slots, setSlots] = useState<Record<string, number>>({})
  useEffect(() => { try { localStorage.setItem('daf-sel', JSON.stringify(sel)) } catch { /* ignore */ } }, [sel])

  // colour slots: fixed per point, lowest free slot inside its chart group, never repainted
  useEffect(() => {
    if (!cat) return
    setSlots(prev => {
      const next: Record<string, number> = {}
      for (const t of sel) if (prev[t] != null) next[t] = prev[t]
      for (const t of sel) {
        if (next[t] != null) continue
        const i = cat.index.get(t); if (i == null) continue
        const gk = groupKey(cat.points[i])
        const used = new Set(sel.filter(o => next[o] != null && cat.index.has(o) && groupKey(cat.points[cat.index.get(o)!]) === gk).map(o => next[o]))
        let s = 0; while (used.has(s)) s++
        next[t] = s
      }
      return next
    })
  }, [sel, cat])

  if (!cat || !samples.length) {
    return <div className="fbd-card text-sm">Waiting for the first status lines from the PLC…</div>
  }
  const last = samples[samples.length - 1]
  const latest = recorder.latest
  const t0 = range ? last.t - range : -Infinity
  const win = samples.filter(s => s.t >= t0)

  const ql = q.trim().toLowerCase()
  const filtered = cat.points.map((p, i) => ({ p, i })).filter(({ p, i }) =>
    (area === 'all' || p.area === area) && (kind === 'all' || p.kind === kind) && (channel === 'all' || p.channel === channel)
    && (!onlyActive || (p.kind === 'alarm' ? last.v[i] === 1 : last.bad[i] === 1))
    && (!ql || p.tag.toLowerCase().includes(ql) || p.label.toLowerCase().includes(ql)))

  const selSet = new Set(sel)
  const toggle = (tag: string) => setSel(s => (s.includes(tag) ? s.filter(x => x !== tag) : [...s, tag]))
  const setMany = (tags: string[], on: boolean) => setSel(s => (on ? [...s, ...tags.filter(t => !s.includes(t))] : s.filter(t => !tags.includes(t))))
  const counts = {
    bus: cat.points.filter(p => p.channel === 'bus').length, status: cat.points.filter(p => p.channel === 'status').length,
    alarm: cat.points.filter(p => p.channel === 'alarm').length,
    active: latest?.alarms.length ?? 0, bad: Array.from(last.bad).filter(Boolean).length,
  }
  const selected = sel.map(t => cat.index.get(t)).filter((i): i is number => i != null)

  return (
    <div className="viz-root flex flex-col gap-3">
      {/* -------- header -------- */}
      <div className="fbd-card">
        <div className="flex flex-wrap items-start gap-4 justify-between">
          <div className="min-w-[280px]">
            <div className="flex items-center gap-2 text-sm font-bold text-[var(--sp-text-primary)]"><Database className="h-4 w-4 text-brand-blue" />DAF signal explorer</div>
            <p className="text-xs text-[var(--sp-text-muted)] mt-1 max-w-xl">
              Everything the water soft-PLC hands to SPECTRAL's Data Acquisition Framework. Source <b>water-plc</b>: one JSON status line per 100 ms scan → gateway (TCP 5021) →
              DAF source adapter. Signal-bus points carry UCUM units and OPC UA-style quality; status and alarm points are read from the same line.
            </p>
          </div>
          <div className="grid grid-cols-3 sm:grid-cols-6 gap-2">
            <Tile label="Signal bus" value={counts.bus} />
            <Tile label="Status points" value={counts.status} />
            <Tile label="Alarm points" value={counts.alarm} />
            <Tile label="Active alarms" value={counts.active} tone={counts.active ? 'alarm' : undefined} />
            <Tile label="Bad quality" value={counts.bad} tone={counts.bad ? 'alarm' : undefined} />
            <Tile label="History" value={`${Math.round((last.t - samples[0].t) / 60)} min`} sub={`${samples.length} samples`} />
            <RecorderTile />
          </div>
        </div>
      </div>

      {/* -------- filters: one row above everything they scope -------- */}
      <div className="fbd-card flex flex-wrap items-center gap-x-4 gap-y-2 py-2!">
        <Seg2 label="Range" value={range} options={RANGES.map(([l, v]) => [l, v] as [string, number])} onPick={setRange} />
        <Seg2 label="Channel" value={channel} options={[['All', 'all'], ['Signal bus', 'bus'], ['Status', 'status'], ['Alarms', 'alarm']]} onPick={v => setChannel(v as Channel | 'all')} />
        <label className="flex items-center gap-2 text-xs text-[var(--sp-text-muted)]">Type
          <select value={kind} onChange={e => setKind(e.target.value as Kind | 'all')} className="daf-select">
            <option value="all">all</option>{KINDS.map(k => <option key={k} value={k}>{KIND_LABEL[k]}</option>)}
          </select>
        </label>
        <label className="flex items-center gap-2 text-xs text-[var(--sp-text-muted)]">Area
          <select value={area} onChange={e => setArea(e.target.value as Area | 'all')} className="daf-select">
            <option value="all">all</option>{AREAS.map(a => <option key={a} value={a}>{a}</option>)}
          </select>
        </label>
        <label className="flex items-center gap-1.5 text-xs text-[var(--sp-text-secondary)] cursor-pointer">
          <input type="checkbox" checked={onlyActive} onChange={e => setOnlyActive(e.target.checked)} />active alarms / bad quality only
        </label>
        <div className="ml-auto flex items-center gap-2">
          <button className={`daf-btn ${paused ? 'on' : ''}`} onClick={() => setPaused(p => !p)} title={paused ? 'Resume the live view' : 'Freeze the view (the recorder keeps recording)'}>
            {paused ? <Play className="h-3.5 w-3.5" /> : <Pause className="h-3.5 w-3.5" />}{paused ? 'Live' : 'Freeze view'}
          </button>
          <div className="daf-tabs">
            <button className={view === 'charts' ? 'active' : ''} onClick={() => setView('charts')}><LineChart className="h-3.5 w-3.5" />Charts</button>
            <button className={view === 'table' ? 'active' : ''} onClick={() => setView('table')}><Table2 className="h-3.5 w-3.5" />Table</button>
          </div>
        </div>
      </div>

      <div className="daf-grid">
        {/* -------- point browser -------- */}
        <div className="fbd-card daf-browser">
          <div className="flex items-center gap-2 mb-2">
            <div className="relative flex-1">
              <Search className="h-3.5 w-3.5 absolute left-2 top-2 text-[var(--sp-text-muted)]" />
              <input value={q} onChange={e => setQ(e.target.value)} placeholder="Search tag or description" className="daf-search" />
            </div>
            <span className="text-[11px] text-[var(--sp-text-muted)] whitespace-nowrap">{filtered.length} / {cat.points.length}</span>
          </div>
          <div className="flex items-center justify-between text-[11px] text-[var(--sp-text-muted)] mb-1">
            <span>{sel.length} selected</span>
            <span className="flex gap-2">
              <button className="daf-link" onClick={() => setMany(filtered.map(f => f.p.tag), true)}>select all shown</button>
              <button className="daf-link" onClick={() => setSel([])}>clear</button>
              <button className="daf-link" onClick={() => setSel(DEFAULT_SEL)}>default</button>
            </span>
          </div>
          <div className="daf-list">
            {AREAS.map(a => {
              const rows = filtered.filter(f => f.p.area === a)
              if (!rows.length) return null
              const allOn = rows.every(r => selSet.has(r.p.tag))
              return (
                <div key={a}>
                  <div className="daf-group">
                    <button onClick={() => setMany(rows.map(r => r.p.tag), !allOn)} className="flex items-center gap-1.5">
                      {allOn ? <CheckSquare className="h-3.5 w-3.5" /> : <Square className="h-3.5 w-3.5" />}{a}
                    </button>
                    <span>{rows.length}</span>
                  </div>
                  {rows.map(({ p, i }) => (
                    <PointRow key={p.tag} p={p} v={last.v[i]} bad={!!last.bad[i]} on={selSet.has(p.tag)}
                      color={selSet.has(p.tag) && !isLane(p) && (slots[p.tag] ?? 99) < SLOTS ? `var(--series-${slots[p.tag] + 1})` : undefined}
                      spark={isLane(p) ? null : win.slice(-120).map(s => s.v[i])} onToggle={() => toggle(p.tag)} />
                  ))}
                </div>
              )
            })}
            {!filtered.length && <div className="text-xs text-[var(--sp-text-muted)] p-3">No point matches the filters.</div>}
          </div>
        </div>

        {/* -------- charts / tables -------- */}
        <div className={`flex flex-col gap-3 min-w-0 ${paused ? '' : ''}`}>
          {view === 'charts'
            ? <Charts sel={selected} cat={cat.points} win={win} slots={slots} onRemove={toggle} />
            : <div className="fbd-card min-w-0">
                <div className="flex flex-wrap items-center gap-3 mb-2">
                  <div className="daf-tabs">
                    <button className={tableMode === 'current' ? 'active' : ''} onClick={() => setTableMode('current')}>Current values</button>
                    <button className={tableMode === 'history' ? 'active' : ''} onClick={() => setTableMode('history')}>History</button>
                  </div>
                  {tableMode === 'current' && <Seg2 label="Rows" value={tableRows} options={[['Selected', 'selected'], ['All filtered', 'filtered']]} onPick={setTableRows} />}
                  <button className="daf-btn ml-auto" onClick={() => exportCsv(cat.points, tableMode === 'current' && tableRows === 'filtered' ? filtered.map(f => f.i) : selected, win)}>
                    <Download className="h-3.5 w-3.5" />CSV ({win.length} samples)
                  </button>
                </div>
                {tableMode === 'current'
                  ? <CurrentTable rows={tableRows === 'selected' ? selected : filtered.map(f => f.i)} points={cat.points} win={win} sel={selSet} onToggle={toggle} />
                  : <HistoryTable cols={selected} points={cat.points} win={win} />}
              </div>}
        </div>
      </div>

      {/* -------- alarm and event streams -------- */}
      <div className="grid xl:grid-cols-2 gap-3">
        <ActiveAlarms samples={samples} cat={cat.points} index={cat.index} active={latest?.alarms ?? []} onShow={tag => { if (!selSet.has(tag)) toggle(tag); setView('charts') }} />
        <div className="fbd-card">
          <h3 className="daf-h"><Bell className="h-4 w-4" />Event stream <span>gateway events → DAF event channel · newest first</span></h3>
          <div className="max-h-72 overflow-y-auto">
            <table className="daf-table">
              <thead><tr><th>Time</th><th>Severity</th><th>Message</th></tr></thead>
              <tbody>
                {events.slice(0, 120).map((e, k) => (
                  <tr key={k}><td className="tabular whitespace-nowrap">{new Date(e.time).toLocaleTimeString()}</td>
                    <td><Badge variant={e.severity === 'alarm' ? 'error' : e.severity === 'warning' ? 'warning' : 'default'}>{e.severity}</Badge></td>
                    <td>{e.message}</td></tr>
                ))}
                {!events.length && <tr><td colSpan={3} className="text-[var(--sp-text-muted)]">No events yet.</td></tr>}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}
export default memo(DafView)

/* ------------------------------- pieces ------------------------------- */

interface RecorderInfo {
  enabled: boolean; mode: 'recording' | 'paused' | 'stopped' | 'off'; sinceUtc: string; root: string; runId: string
  rowsWritten: number; filesWritten: number; dropped: number; samplesSkipped: number; lastError: string | null
}

const REC_LABEL = { recording: 'Recording', paused: 'Paused', stopped: 'Stopped', off: 'Off' } as const

/** Gateway DAF Parquet recorder (training data for the SPECTRAL sidecar models), with the operator's
 *  Start / Pause / Resume / Stop. Pause keeps the run (the gap is recorded); Stop ends it. */
function RecorderTile() {
  const [info, setInfo] = useState<RecorderInfo | null>(null)
  const [busy, setBusy] = useState(false)
  const [msg, setMsg] = useState<string | null>(null)
  const poll = () => fetch('/api/daf/recorder').then(r => r.ok ? r.json() : null).then(d => setInfo(d)).catch(() => setInfo(null))
  useEffect(() => {
    let live = true
    const p = () => fetch('/api/daf/recorder').then(r => r.ok ? r.json() : null).then(d => live && setInfo(d)).catch(() => live && setInfo(null))
    p()
    const id = setInterval(p, 5000)
    return () => { live = false; clearInterval(id) }
  }, [])
  const act = async (action: 'start' | 'pause' | 'resume' | 'stop' | 'rotate') => {
    setBusy(true); setMsg(null)
    try {
      const r = await fetch(`/api/daf/recorder/${action}`, { method: 'POST' })
      const j = await r.json().catch(() => ({}))
      if (!r.ok) setMsg(r.status === 404 ? 'This gateway is an older build — restart it (stop.bat, then start.bat).' : (j.reason ?? r.statusText))
      if (j.recorder) setInfo(j.recorder)
      else setTimeout(poll, 1200)
    } catch { setMsg('gateway not reachable') }
    setBusy(false)
  }
  const mode = info ? (info.enabled ? info.mode ?? 'recording' : 'off') : null
  const err = !!info?.lastError
  const since = info?.sinceUtc ? new Date(info.sinceUtc).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : ''
  const dot = mode === 'recording' && !err ? 'bg-[var(--fbd-on)]' : mode === 'paused' ? 'bg-[var(--fbd-amber)]' : 'bg-[var(--sp-text-muted)]'
  const btn = (action: 'start' | 'pause' | 'resume' | 'stop', label: string, icon: ReactNode, title: string) => (
    <button type="button" className="daf-btn py-0.5! px-2!" disabled={busy} onClick={() => act(action)} title={title}>{icon}{label}</button>
  )
  return (
    <div className="rounded-lg bg-[var(--sp-bg-secondary)] px-3 py-2 col-span-3 sm:col-span-2 min-w-[150px]"
      title={info ? `Parquet lake: ${info.root}\nrun ${info.runId || '—'}${info.lastError ? `\nlast error: ${info.lastError}` : ''}` : 'Recorder status not available'}>
      <div className="text-[10px] uppercase tracking-wide text-[var(--sp-text-muted)]">Parquet recorder</div>
      <div className={`text-lg font-bold tabular flex items-center gap-1.5 ${err ? 'text-[var(--fbd-alarm)]' : 'text-[var(--sp-text-primary)]'}`}>
        <span aria-hidden className={`inline-block w-2 h-2 rounded-full ${dot}`} />
        {!mode ? '—' : err && mode === 'recording' ? 'Error' : REC_LABEL[mode]}
        {mode && mode !== 'recording' && mode !== 'off' && since &&
          <span className="text-[10px] font-normal text-[var(--sp-text-muted)]">since {since}</span>}
      </div>
      <div className="text-[10px] text-[var(--sp-text-muted)] tabular">
        {!info ? 'training data for sidecar models'
          : mode === 'off' ? 'turned off in the gateway configuration'
          : <>{info.rowsWritten.toLocaleString()} rows · {info.filesWritten} files{info.samplesSkipped > 0 && <> · {info.samplesSkipped.toLocaleString()} not recorded</>}</>}
      </div>
      {mode && mode !== 'off' && (
        <div className="flex flex-wrap items-center gap-1.5 mt-1.5">
          {mode === 'recording' && btn('pause', 'Pause recording', <Pause className="h-3 w-3" />,
            'Stop writing data for now. The run stays open; Resume continues it and the gap is recorded.')}
          {mode === 'paused' && btn('resume', 'Resume', <Play className="h-3 w-3" />, 'Continue the same run (the gap is recorded in the run manifest)')}
          {mode === 'stopped' && btn('start', 'Start recording', <Play className="h-3 w-3" />, 'Start a new data run')}
          {mode !== 'stopped' && btn('stop', 'Stop', <Square className="h-3 w-3" />, 'End the data run. Start begins a new one.')}
          {mode === 'recording' && <button type="button" onClick={() => act('rotate')} disabled={busy}
            className="text-[10px] text-[var(--sp-text-muted)] underline decoration-dotted hover:text-[var(--sp-text-primary)] disabled:opacity-50"
            title="Close the open Parquet file now (recording goes on in a new file)">close file</button>}
        </div>
      )}
      {msg && <div className="text-[10px] text-[var(--fbd-alarm)] mt-1">{msg}</div>}
    </div>
  )
}

function Tile({ label, value, sub, tone }: { label: string; value: ReactNode; sub?: string; tone?: 'alarm' }) {
  return (
    <div className="rounded-lg bg-[var(--sp-bg-secondary)] px-3 py-2 min-w-[92px]">
      <div className="text-[10px] uppercase tracking-wide text-[var(--sp-text-muted)]">{label}</div>
      <div className={`text-lg font-bold tabular ${tone === 'alarm' ? 'text-[var(--fbd-alarm)]' : 'text-[var(--sp-text-primary)]'}`}>{value}</div>
      {sub && <div className="text-[10px] text-[var(--sp-text-muted)] tabular">{sub}</div>}
    </div>
  )
}

function Seg2<T extends string | number>({ label, value, options, onPick }: { label: string; value: T; options: [string, T][]; onPick: (v: T) => void }) {
  return (
    <div className="flex items-center gap-2 text-xs text-[var(--sp-text-muted)]">{label}
      <div className="daf-tabs">
        {options.map(([l, v]) => <button key={String(v)} className={v === value ? 'active' : ''} onClick={() => onPick(v)}>{l}</button>)}
      </div>
    </div>
  )
}

function Spark({ vals }: { vals: number[] }) {
  const fin = vals.filter(Number.isFinite)
  if (fin.length < 2) return <svg className="daf-spark" />
  const lo = Math.min(...fin), hi = Math.max(...fin), span = hi - lo || 1
  let d = '', pen = false
  vals.forEach((v, i) => {
    if (!Number.isFinite(v)) { pen = false; return }
    d += `${pen ? 'L' : 'M'}${(i / (vals.length - 1)) * 58 + 1},${15 - ((v - lo) / span) * 12}`
    pen = true
  })
  return <svg className="daf-spark" viewBox="0 0 60 18"><path d={d} /></svg>
}

function PointRow({ p, v, bad, on, color, spark, onToggle }:
  { p: DafPoint; v: number; bad: boolean; on: boolean; color?: string; spark: number[] | null; onToggle: () => void }) {
  const active = p.kind === 'alarm' && v === 1
  return (
    <label className={`daf-row ${on ? 'on' : ''}`}>
      <input type="checkbox" checked={on} onChange={onToggle} style={color ? { accentColor: color } : undefined} />
      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-1.5">
          <span className="daf-tag">{p.tag}</span>
          {p.channel !== 'bus' && <span className={`daf-ch ${p.channel}`}>{CH_LABEL[p.channel]}</span>}
        </div>
        <div className="daf-desc">{p.label}</div>
      </div>
      {spark ? <Spark vals={spark} /> : <span className="daf-spark" />}
      <div className={`daf-val ${active ? 'alarm' : bad ? 'bad' : ''}`}>
        {fmtPoint(p, v)}<small>{p.bool || p.enumLabels ? '' : ` ${unitText(p.unit)}`}</small>
        {bad && <span className="daf-q" title="quality: bad">BAD</span>}
      </div>
    </label>
  )
}

/* ------------------------------- charts ------------------------------- */

function Charts({ sel, cat, win, slots, onRemove }: { sel: number[]; cat: DafPoint[]; win: Sample[]; slots: Record<string, number>; onRemove: (t: string) => void }) {
  if (!sel.length) return <div className="fbd-card text-sm text-[var(--sp-text-muted)]">Select points on the left to chart them.</div>
  if (win.length < 2) return <div className="fbd-card text-sm text-[var(--sp-text-muted)]">Collecting samples…</div>
  const groups = new Map<string, number[]>()
  for (const i of sel) {
    const k = groupKey(cat[i])
    groups.set(k, [...(groups.get(k) ?? []), i])
  }
  const keys = [...groups.keys()].sort((a, b) => (a === '~states' ? 1 : b === '~states' ? -1 : a.localeCompare(b)))
  return (
    <>
      {keys.map(k => {
        const idx = groups.get(k)!
        if (k === '~states') return <LaneChart key={k} idx={idx} cat={cat} win={win} onRemove={onRemove} />
        const shown = idx.filter(i => (slots[cat[i].tag] ?? 99) < SLOTS)
        return <TimeChart key={k} unit={k} idx={shown} hidden={idx.length - shown.length} cat={cat} win={win} slots={slots} onRemove={onRemove} />
      })}
    </>
  )
}

const niceStep = (span: number, n: number) => {
  const raw = span / n, p = 10 ** Math.floor(Math.log10(raw)), f = raw / p
  return (f <= 1 ? 1 : f <= 2 ? 2 : f <= 5 ? 5 : 10) * p
}
const decimate = (n: number, max: number) => {
  if (n <= max) return Array.from({ length: n }, (_, i) => i)
  const step = n / max, out: number[] = []
  for (let k = 0; k < max; k++) out.push(Math.floor(k * step))
  out.push(n - 1)
  return out
}
const UNIT_TITLE: Record<string, string> = { '%': 'Level / position', 'm3/h': 'Flow', '[NTU]': 'Turbidity', 'mg/L': 'Concentration', bar: 'Pressure', m: 'Head loss', '[pH]': 'pH', m3: 'Volume', '1': 'Count', h: 'Clock' }

function useHover() {
  const [hx, setHx] = useState<number | null>(null)
  const ref = useRef<SVGSVGElement>(null)
  const onMove = (e: React.PointerEvent, W: number) => {
    const r = ref.current?.getBoundingClientRect(); if (!r) return
    setHx(((e.clientX - r.left) / r.width) * W)
  }
  return { hx, ref, onMove, onLeave: () => setHx(null) }
}

function TimeChart({ unit, idx, hidden, cat, win, slots, onRemove }:
  { unit: string; idx: number[]; hidden: number; cat: DafPoint[]; win: Sample[]; slots: Record<string, number>; onRemove: (t: string) => void }) {
  const W = 760, H = 190, L = 48, R = 118, T = 10, B = 24
  const { hx, ref, onMove, onLeave } = useHover()
  const ix = decimate(win.length, 600)
  const ta = win[0].t, tb = win[win.length - 1].t
  const x = (t: number) => L + ((t - ta) / Math.max(tb - ta, 1e-6)) * (W - L - R)
  let lo = Infinity, hi = -Infinity
  for (const i of idx) for (const k of ix) { const v = win[k].v[i]; if (Number.isFinite(v)) { lo = Math.min(lo, v); hi = Math.max(hi, v) } }
  if (!Number.isFinite(lo)) { lo = 0; hi = 1 }
  if (hi - lo < 1e-9) { lo -= 1; hi += 1 }
  const step = niceStep(hi - lo, 4)
  const y0 = Math.floor(lo / step) * step, y1 = Math.ceil(hi / step) * step
  const y = (v: number) => T + (1 - (v - y0) / (y1 - y0)) * (H - T - B)
  const ticks: number[] = []; for (let v = y0; v <= y1 + step / 2; v += step) ticks.push(v)
  const xt = [0, 0.25, 0.5, 0.75, 1].map(f => win[Math.min(win.length - 1, Math.round(f * (win.length - 1)))])
  // hover: snap to nearest sample
  let hk: number | null = null
  if (hx != null && hx >= L && hx <= W - R) {
    const tt = ta + ((hx - L) / (W - L - R)) * (tb - ta)
    let best = 0
    for (let k = 0; k < win.length; k++) if (Math.abs(win[k].t - tt) < Math.abs(win[best].t - tt)) best = k
    hk = best
  }
  const color = (i: number) => `var(--series-${(slots[cat[i].tag] ?? 0) + 1})`
  const ends = idx.map(i => {
    let k = win.length - 1; while (k > 0 && !Number.isFinite(win[k].v[i])) k--
    return { i, yy: Number.isFinite(win[k].v[i]) ? y(win[k].v[i]) : NaN }
  }).sort((a, b) => a.yy - b.yy)
  for (let j = 1; j < ends.length; j++) if (ends[j].yy - ends[j - 1].yy < 12) ends[j].yy = ends[j - 1].yy + 12   // de-collide end labels
  const ut = unitText(unit)
  return (
    <div className="fbd-card min-w-0">
      <h3 className="daf-h"><Activity className="h-4 w-4" />{UNIT_TITLE[unit] ?? 'Value'}{ut && <span>{ut}</span>}
        {hidden > 0 && <em>{hidden} more in this unit — see the table view (max {SLOTS} per chart)</em>}</h3>
      {idx.length >= 2 && (
        <div className="daf-legend">
          {idx.map(i => (
            <span key={i}><i style={{ background: color(i) }} />{cat[i].tag}
              <button onClick={() => onRemove(cat[i].tag)} title="Remove from selection"><X className="h-3 w-3" /></button></span>
          ))}
        </div>
      )}
      {idx.length === 1 && <div className="daf-legend"><span>{cat[idx[0]].label}<button onClick={() => onRemove(cat[idx[0]].tag)} title="Remove"><X className="h-3 w-3" /></button></span></div>}
      <div className="relative">
        <svg ref={ref} viewBox={`0 0 ${W} ${H}`} className="daf-chart" onPointerMove={e => onMove(e, W)} onPointerLeave={onLeave} role="img"
          aria-label={`${UNIT_TITLE[unit] ?? 'Value'} chart: ${idx.map(i => cat[i].tag).join(', ')}`}>
          {ticks.map(v => <g key={v}><line x1={L} x2={W - R} y1={y(v)} y2={y(v)} className="grid" />
            <text x={L - 6} y={y(v) + 3.5} textAnchor="end" className="ax">{+v.toFixed(6)}</text></g>)}
          {xt.map((s, j) => <text key={j} x={x(s.t)} y={H - 6} textAnchor={j === 0 ? 'start' : j === 4 ? 'end' : 'middle'} className="ax">{hhmm(s.hour)}</text>)}
          {idx.map(i => {
            let d = '', pen = false
            for (const k of ix) {
              const v = win[k].v[i]
              if (!Number.isFinite(v)) { pen = false; continue }
              d += `${pen ? 'L' : 'M'}${x(win[k].t).toFixed(1)},${y(v).toFixed(1)}`; pen = true
            }
            return <path key={i} d={d} className="ln" style={{ stroke: color(i) }} />
          })}
          {idx.length <= 4 && ends.map(({ i, yy }) => Number.isFinite(yy) &&
            <text key={i} x={W - R + 6} y={yy + 3.5} className="endl">{cat[i].tag.replace(/^WTP\./, '')}</text>)}
          {hk != null && <>
            <line x1={x(win[hk].t)} x2={x(win[hk].t)} y1={T} y2={H - B} className="xh" />
            {idx.map(i => Number.isFinite(win[hk!].v[i]) && <circle key={i} cx={x(win[hk!].t)} cy={y(win[hk!].v[i])} r={4} className="dotp" style={{ fill: color(i) }} />)}
          </>}
        </svg>
        {hk != null && (
          <div className="daf-tip" style={{ left: `${(x(win[hk].t) / W) * 100}%`, transform: x(win[hk].t) > W * 0.6 ? 'translateX(calc(-100% - 12px))' : 'translateX(12px)' }}>
            <div className="tt">{fmtT(win[hk])}</div>
            {idx.map(i => (
              <div key={i} className="tr"><i style={{ background: color(i) }} /><b>{fmtPoint(cat[i], win[hk!].v[i])}</b><span>{cat[i].tag}</span></div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

function LaneChart({ idx, cat, win, onRemove }: { idx: number[]; cat: DafPoint[]; win: Sample[]; onRemove: (t: string) => void }) {
  const W = 760, L = 170, R = 92, LH = 24, T = 4
  const H = T + idx.length * LH + 22
  const { hx, ref, onMove, onLeave } = useHover()
  const ta = win[0].t, tb = win[win.length - 1].t
  const x = (t: number) => L + ((t - ta) / Math.max(tb - ta, 1e-6)) * (W - L - R)
  let hk: number | null = null
  if (hx != null && hx >= L && hx <= W - R) {
    const tt = ta + ((hx - L) / (W - L - R)) * (tb - ta)
    let best = 0
    for (let k = 0; k < win.length; k++) if (Math.abs(win[k].t - tt) < Math.abs(win[best].t - tt)) best = k
    hk = best
  }
  const xt = [0, 0.5, 1].map(f => win[Math.min(win.length - 1, Math.round(f * (win.length - 1)))])
  return (
    <div className="fbd-card min-w-0">
      <h3 className="daf-h"><Activity className="h-4 w-4" />States and alarms<span>one lane per point</span></h3>
      <div className="relative">
        <svg ref={ref} viewBox={`0 0 ${W} ${H}`} className="daf-chart" onPointerMove={e => onMove(e, W)} onPointerLeave={onLeave} role="img" aria-label="States and alarms lanes">
          {idx.map((i, j) => {
            const p = cat[i], y0 = T + j * LH
            // run-length segments
            const segs: { a: number; b: number; v: number }[] = []
            for (let k = 0; k < win.length; k++) {
              const v = win[k].v[i]
              const lastSeg = segs[segs.length - 1]
              if (lastSeg && (lastSeg.v === v || (Number.isNaN(v) && Number.isNaN(lastSeg.v)))) lastSeg.b = k
              else segs.push({ a: k, b: k, v })
            }
            return (
              <g key={i}>
                <rect x={L} y={y0 + 3} width={W - L - R} height={LH - 6} className="lane" />
                <text x={4} y={y0 + LH / 2 + 4} className="lname">{p.tag.length > 26 ? p.tag.slice(0, 25) + '…' : p.tag}</text>
                {segs.map((sg, k) => {
                  const xa = x(win[sg.a].t), xb = x(win[Math.min(sg.b + 1, win.length - 1)].t)
                  if (!Number.isFinite(sg.v)) return null
                  if (p.bool) {
                    if (!sg.v) return null
                    return <rect key={k} x={xa} y={y0 + 4} width={Math.max(xb - xa, 1.5)} height={LH - 8} rx={2} className={p.kind === 'alarm' ? 'lon alarm' : 'lon'} />
                  }
                  const lab = fmtPoint(p, sg.v)
                  return (
                    <g key={k}>
                      <rect x={xa} y={y0 + 4} width={Math.max(xb - xa - 1, 1)} height={LH - 8} rx={2} className={`lenum e${Math.round(sg.v) % 4}`} />
                      {xb - xa > lab.length * 6 + 6 && <text x={xa + 4} y={y0 + LH / 2 + 3.5} className="ltxt">{lab}</text>}
                    </g>
                  )
                })}
                <text x={W - R + 6} y={y0 + LH / 2 + 4} className={`endl ${p.kind === 'alarm' && win[win.length - 1].v[i] === 1 ? 'alarm' : ''}`}>{fmtPoint(p, win[win.length - 1].v[i])}</text>
              </g>
            )
          })}
          {xt.map((s, j) => <text key={j} x={x(s.t)} y={H - 6} textAnchor={j === 0 ? 'start' : j === 2 ? 'end' : 'middle'} className="ax">{hhmm(s.hour)}</text>)}
          {hk != null && <line x1={x(win[hk].t)} x2={x(win[hk].t)} y1={T} y2={H - 20} className="xh" />}
        </svg>
        {hk != null && (
          <div className="daf-tip" style={{ left: `${(x(win[hk].t) / W) * 100}%`, transform: x(win[hk].t) > W * 0.6 ? 'translateX(calc(-100% - 12px))' : 'translateX(12px)' }}>
            <div className="tt">{fmtT(win[hk])}</div>
            {idx.map(i => <div key={i} className="tr"><b>{fmtPoint(cat[i], win[hk!].v[i])}</b><span>{cat[i].tag}</span></div>)}
          </div>
        )}
      </div>
      <div className="daf-legend mt-1">
        {idx.map(i => <span key={i}>{cat[i].tag}<button onClick={() => onRemove(cat[i].tag)} title="Remove"><X className="h-3 w-3" /></button></span>)}
      </div>
    </div>
  )
}

/* -------------------------------- tables -------------------------------- */

function stats(win: Sample[], i: number) {
  let lo = Infinity, hi = -Infinity, sum = 0, n = 0, changes = 0, prev = NaN, lastChange: Sample | null = null
  for (const s of win) {
    const v = s.v[i]
    if (!Number.isFinite(v)) continue
    lo = Math.min(lo, v); hi = Math.max(hi, v); sum += v; n++
    if (Number.isFinite(prev) && v !== prev) { changes++; lastChange = s }
    prev = v
  }
  return { lo, hi, mean: n ? sum / n : NaN, n, changes, lastChange }
}

function CurrentTable({ rows, points, win, sel, onToggle }: { rows: number[]; points: DafPoint[]; win: Sample[]; sel: Set<string>; onToggle: (t: string) => void }) {
  const last = win[win.length - 1]
  if (!rows.length) return <div className="text-sm text-[var(--sp-text-muted)]">Select points on the left, or show all filtered points.</div>
  return (
    <div className="overflow-x-auto max-h-[640px] overflow-y-auto">
      <table className="daf-table">
        <thead><tr>
          <th /><th>Tag</th><th>Description</th><th>Channel</th><th>Type</th><th className="r">Value</th><th>Unit</th><th>Quality</th>
          <th className="r">Min</th><th className="r">Max</th><th className="r">Mean</th><th className="r" title="State and alarm points: transitions in the range">Changes</th><th>Last change</th>
        </tr></thead>
        <tbody>
          {rows.map(i => {
            const p = points[i], st = stats(win, i), lane = isLane(p)
            const active = p.kind === 'alarm' && last.v[i] === 1
            return (
              <tr key={p.tag} className={active ? 'alarm' : ''}>
                <td><input type="checkbox" checked={sel.has(p.tag)} onChange={() => onToggle(p.tag)} /></td>
                <td className="mono">{p.tag}</td><td>{p.label}</td><td>{CH_LABEL[p.channel]}</td><td>{KIND_LABEL[p.kind]}</td>
                <td className="r tabular font-semibold">{fmtPoint(p, last.v[i])}</td><td>{lane ? '' : unitText(p.unit)}</td>
                <td>{last.bad[i] ? <Badge variant="error">bad</Badge> : <span className="text-[var(--sp-text-muted)]">good</span>}</td>
                <td className="r tabular">{lane ? '' : fmtPoint(p, st.lo)}</td><td className="r tabular">{lane ? '' : fmtPoint(p, st.hi)}</td>
                <td className="r tabular">{lane ? '' : fmtPoint(p, st.mean)}</td><td className="r tabular">{lane ? st.changes : ''}</td>
                <td className="tabular whitespace-nowrap">{lane ? (st.lastChange ? hhmm(st.lastChange.hour) : '—') : ''}</td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </div>
  )
}

function HistoryTable({ cols, points, win }: { cols: number[]; points: DafPoint[]; win: Sample[] }) {
  const MAXC = 12, MAXR = 400
  const c = cols.slice(0, MAXC)
  if (!c.length) return <div className="text-sm text-[var(--sp-text-muted)]">Select points on the left.</div>
  const rows = win.slice(-MAXR).reverse()
  return (
    <>
      {(cols.length > MAXC || win.length > MAXR) && <p className="text-[11px] text-[var(--sp-text-muted)] mb-1">
        Showing {c.length} of {cols.length} points and the newest {Math.min(MAXR, win.length)} of {win.length} samples — the CSV has everything.</p>}
      <div className="overflow-auto max-h-[640px]">
        <table className="daf-table">
          <thead><tr><th>Time</th><th className="r">Scan</th>{c.map(i => <th key={i} className="r mono" title={points[i].label}>{points[i].tag}{isLane(points[i]) ? '' : <small> {unitText(points[i].unit)}</small>}</th>)}</tr></thead>
          <tbody>
            {rows.map(s => (
              <tr key={s.scan}><td className="tabular whitespace-nowrap">{fmtT(s)}</td><td className="r tabular">{s.scan}</td>
                {c.map(i => <td key={i} className={`r tabular ${s.bad[i] ? 'bad' : ''} ${points[i].kind === 'alarm' && s.v[i] === 1 ? 'alarmc' : ''}`}>{fmtPoint(points[i], s.v[i])}</td>)}</tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}

function exportCsv(points: DafPoint[], cols: number[], win: Sample[]) {
  if (!cols.length) return
  const esc = (x: string) => (/[",\n]/.test(x) ? `"${x.replace(/"/g, '""')}"` : x)
  const head = ['process_time_s', 'hour', 'scan', ...cols.flatMap(i => [`${points[i].tag} [${points[i].unit}]`, `${points[i].tag} quality`])]
  const lines = [head.map(esc).join(',')]
  for (const s of win) {
    lines.push([s.t.toFixed(1), s.hour.toFixed(4), String(s.scan),
      ...cols.flatMap(i => [Number.isFinite(s.v[i]) ? String(s.v[i]) : '', s.bad[i] ? 'bad' : 'good'])].join(','))
  }
  const blob = new Blob([lines.join('\n')], { type: 'text/csv' })
  const a = document.createElement('a')
  a.href = URL.createObjectURL(blob)
  a.download = `daf-water-plc-${new Date().toISOString().slice(0, 19).replace(/[:T]/g, '')}.csv`
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 2000)
}

/* ------------------------------ alarm stream ----------------------------- */

function ActiveAlarms({ samples, cat, index, active, onShow }:
  { samples: Sample[]; cat: DafPoint[]; index: Map<string, number>; active: string[]; onShow: (tag: string) => void }) {
  return (
    <div className="fbd-card">
      <h3 className="daf-h"><AlertTriangle className="h-4 w-4" />Active alarms <span>alarm channel · {active.length} active of {cat.filter(p => p.kind === 'alarm').length}</span></h3>
      <div className="max-h-72 overflow-y-auto">
        <table className="daf-table">
          <thead><tr><th>Point</th><th>Alarm</th><th>Area</th><th>Severity</th><th>Active since</th><th /></tr></thead>
          <tbody>
            {active.map(id => {
              const tag = `ALM.${id}`, i = index.get(tag)
              let since: Sample | null = null
              if (i != null) for (let k = samples.length - 1; k >= 0 && samples[k].v[i] === 1; k--) since = samples[k]
              const p = i != null ? cat[i] : null
              return (
                <tr key={id} className="alarm">
                  <td className="mono">{tag}</td><td>{alarmText(id)}</td><td>{p?.area ?? '—'}</td>
                  <td><Badge variant={p?.severity === 'warning' ? 'warning' : 'error'}>{p?.severity ?? 'critical'}</Badge></td>
                  <td className="tabular whitespace-nowrap">{since ? (since === samples[0] ? `before ${hhmm(since.hour)}` : hhmm(since.hour)) : '—'}</td>
                  <td>{i != null && <button className="daf-link" onClick={() => onShow(tag)}>chart</button>}</td>
                </tr>
              )
            })}
            {!active.length && <tr><td colSpan={6} className="text-[var(--sp-text-muted)]">No active alarms.</td></tr>}
          </tbody>
        </table>
      </div>
    </div>
  )
}
