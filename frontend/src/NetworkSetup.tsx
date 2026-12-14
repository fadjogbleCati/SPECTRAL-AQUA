import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { AlertTriangle, ArrowDown, ArrowUp, CheckCircle2, History, Link2, Plus, Power, RotateCcw, Trash2, Upload, XCircle } from 'lucide-react'
import { Card } from './ui/Card'
import { Badge } from './ui/Badge'
import { Button } from './ui/Button'
import type { Cmd } from './Panels'
import type { PlcStatus } from './plc'
import { Legend, NetworkPart } from './Schematic'
import {
  GEO, KIND_LABEL, LIMITS, RANGES, TRUNK, addBoundary, addDma, addSegment, clone, layoutNetwork, moveDma, removeDma,
  removeSegment, renameSegment, sameNetwork, uniqueId, validate, type Topology, type ValveDef, type ValveKind,
} from './topology'

/* Network setup: the engineer builds the distribution network (DMAs, how they connect, pipe
   segments) on this page and loads it into the PLC. No files, no command line: the gateway keeps
   every applied version, and the PLC keeps the running one in its retentive memory.            */

interface VersionInfo {
  version: number; name: string; appliedUtc: string; source: string; comment: string | null
  hash: string | null; dmas: number; valves: number; segments: number
}

const inp = 'w-full rounded-md border border-[var(--sp-card-border)] bg-[var(--sp-bg-secondary)] px-2 py-1 text-xs text-[var(--sp-text-primary)] focus:outline-none focus:ring-2 focus:ring-brand-blue/30'
const num = `${inp} text-right tabular`
const th = 'text-left font-medium text-[var(--sp-text-muted)] px-1.5 py-1 whitespace-nowrap'
const td = 'px-1.5 py-1 align-middle'

function NumCell({ value, onChange, lo, hi, step = 1, scale = 1 }: {
  value: number; onChange: (v: number) => void; lo: number; hi: number; step?: number; scale?: number
}) {
  // local text so a half-typed number does not jump; the topology gets the parsed value
  const [txt, setTxt] = useState(String(+(value * scale).toFixed(3)))
  const last = useRef(value)
  useEffect(() => { if (value !== last.current) { last.current = value; setTxt(String(+(value * scale).toFixed(3))) } }, [value, scale])
  const bad = !(value >= lo && value <= hi)
  return (
    <input type="number" step={step} value={txt} title={`${lo * scale} … ${hi * scale}`}
      className={`${num} ${bad ? 'border-sms-error! text-sms-error' : ''}`} style={{ minWidth: 64 }}
      onChange={e => { setTxt(e.target.value); const v = parseFloat(e.target.value) / scale; last.current = v; onChange(Number.isFinite(v) ? v : NaN) }} />
  )
}

export default function NetworkSetup({ s, cmd }: { s: PlcStatus; cmd: Cmd }) {
  const live = s.network.topology
  const [draft, setDraft] = useState<Topology>(() => clone(live))
  const [base, setBase] = useState<Topology>(() => clone(live))           // what the draft started from
  const [connectFrom, setConnectFrom] = useState<string | null>(null)
  const [connecting, setConnecting] = useState(false)
  const [comment, setComment] = useState('')
  const [busy, setBusy] = useState(false)
  const [result, setResult] = useState<{ ok: boolean; text: string; version?: number } | null>(null)
  const [history, setHistory] = useState<VersionInfo[]>([])

  const loadHistory = useCallback(() => {
    fetch('/api/network/history').then(r => (r.ok ? r.json() : [])).then(setHistory).catch(() => setHistory([]))
  }, [])
  useEffect(loadHistory, [loadHistory])

  // the PLC loaded another network (here or elsewhere): follow it unless there are unsaved edits
  useEffect(() => {
    if (live.version === base.version && sameNetwork(live, base)) return
    setDraft(d => (sameNetwork(d, base) && d.name === base.name ? clone(live) : d))
    setBase(clone(live))
    setResult(r => (r?.version !== undefined && r.version !== live.version ? null : r))   // outdated by another load
    loadHistory()
  }, [live, base, loadHistory])

  const issues = useMemo(() => validate(draft), [draft])
  const errors = issues.filter(i => i.level === 'error')
  const changed = !sameNetwork(draft, live) || draft.name !== live.name
  const stationOff = s.pumpStation.mode === 'OFF' && !s.pumpStation.pumpRunning.some(Boolean)
  const geo = useMemo(() => layoutNetwork(draft, 300), [draft])

  const edit = (f: (t: Topology) => void) => setDraft(d => { const c = clone(d); f(c); return c })
  const setValve = (k: number, patch: Partial<ValveDef>) => edit(t => {
    const v = { ...t.valves[k], ...patch }
    if (patch.kind === 'inlet') { v.from = TRUNK; if (!t.dmas.some(d => d.id === v.to)) v.to = t.dmas[0]?.id ?? '' }
    if (patch.kind === 'boundary') {
      if (!t.dmas.some(d => d.id === v.from)) v.from = t.dmas[0]?.id ?? ''
      if (!t.dmas.some(d => d.id === v.to) || v.to === v.from) v.to = t.dmas.find(d => d.id !== v.from)?.id ?? ''
      v.normalOpen = false
    }
    if (patch.kind === 'isolation') {
      const seg = t.segments[0]
      v.from = seg?.dma ?? ''; v.to = seg?.id ?? ''
    }
    t.valves[k] = v
  })

  const onDmaClick = (id: string) => {
    if (!connecting) { document.getElementById(`dma-row-${id}`)?.scrollIntoView({ behavior: 'smooth', block: 'center' }); return }
    if (!connectFrom) { setConnectFrom(id); return }
    if (connectFrom !== id) setDraft(d => addBoundary(d, connectFrom, id))
    setConnectFrom(null); setConnecting(false)
  }

  const apply = async () => {
    setBusy(true); setResult(null)
    try {
      const r = await fetch('/api/network/apply', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ topology: draft, comment: comment.trim() || null }),
      })
      const j = await r.json().catch(() => ({}))
      if (r.ok && j.ok) { setResult({ ok: true, text: `Version ${j.version} is now running on the PLC.`, version: j.version }); setComment('') }
      else if (r.status === 404) setResult({ ok: false, text: 'This gateway is an older build without network setup — restart it (stop.bat, then start.bat).' })
      else setResult({ ok: false, text: `Refused: ${j.reason ?? r.statusText}` })
    } catch (e) {
      setResult({ ok: false, text: `Gateway not reachable (${(e as Error).message})` })
    } finally { setBusy(false); loadHistory() }
  }

  const restore = async (v: VersionInfo) => {
    const r = await fetch(`/api/network/history/${v.version}`)
    if (!r.ok) { setResult({ ok: false, text: `Version ${v.version} not found` }); return }
    const t = await r.json() as Topology
    setDraft({ ...t, schema: 'water-network/1' })
    setResult({ ok: true, text: `Version ${v.version} loaded into the editor — check it, then apply it to the PLC.` })
  }

  const dmaOpts = draft.dmas.map(d => <option key={d.id} value={d.id}>{d.id}{d.name ? ` · ${d.name}` : ''}</option>)

  return (
    <div className="space-y-4">
      {/* ---- header: name, state, apply -------------------------------------------------- */}
      <Card title="Network setup" subtitle="Build the distribution network here and load it into the PLC — DMAs, how they connect, pipe segments"
        borderColor="red">
        <div className="grid lg:grid-cols-[1fr_auto] gap-4 items-start">
          <div className="space-y-2">
            <div className="flex flex-wrap items-center gap-2">
              <label className="text-xs text-[var(--sp-text-muted)] w-24">Network name</label>
              <input className={`${inp} max-w-sm`} value={draft.name} onChange={e => edit(t => { t.name = e.target.value })} />
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <label className="text-xs text-[var(--sp-text-muted)] w-24">Change note</label>
              <input className={`${inp} max-w-xl`} value={comment} placeholder="why this change (kept in the history)"
                onChange={e => setComment(e.target.value)} />
            </div>
            <div className="flex flex-wrap items-center gap-2 text-xs">
              <span className="text-[var(--sp-text-muted)] w-24">Running on PLC</span>
              <Badge variant="info">{live.name} · v{live.version}</Badge>
              <span className="text-[var(--sp-text-muted)]">{live.dmas.length} DMAs · {live.valves.length} valves · {live.segments.length} segments · fingerprint {live.hash}</span>
              {changed ? <Badge variant="warning">draft has changes</Badge> : <Badge variant="success">draft = running</Badge>}
            </div>
          </div>
          <div className="flex flex-col items-stretch gap-2 min-w-[260px]">
            <div className={`flex items-center gap-2 text-xs rounded-lg px-3 py-2 ${stationOff ? 'bg-sms-success/10 text-sms-success' : 'bg-sms-warning/10 text-sms-warning'}`}>
              <Power className="h-4 w-4 shrink-0" />
              {stationOff ? 'Pump station OFF — a network can be loaded'
                : <span>Pump station {s.pumpStation.mode}{s.pumpStation.pumpRunning.some(Boolean) ? ', pumps running' : ''} — the PLC loads a network only when it is OFF</span>}
            </div>
            {!stationOff && s.pumpStation.mode !== 'OFF' && (
              <Button variant="ghost" size="sm" onClick={() => cmd({ cmd: 'setMode', value: 'OFF' })}><Power className="h-3.5 w-3.5" />Switch pump station OFF</Button>
            )}
            <Button variant="primary" size="md" disabled={!changed || errors.length > 0 || !stationOff || busy} loading={busy} onClick={apply}>
              <Upload className="h-4 w-4" />Apply to PLC
            </Button>
            <Button variant="ghost" size="sm" disabled={!changed} onClick={() => { setDraft(clone(live)); setResult(null) }}>
              <RotateCcw className="h-3.5 w-3.5" />Discard changes
            </Button>
          </div>
        </div>
        {result && (
          <div className={`mt-3 flex items-center gap-2 text-xs rounded-lg px-3 py-2 ${result.ok ? 'bg-sms-success/10 text-sms-success' : 'bg-sms-error/10 text-sms-error'}`}>
            {result.ok ? <CheckCircle2 className="h-4 w-4" /> : <XCircle className="h-4 w-4" />}<span>{result.text}</span>
          </div>
        )}
        <p className="mt-3 text-[11px] text-[var(--sp-text-muted)]">
          Loading a network restarts the network program: valves go to their normal position, authority returns to LOCAL, the Mode 5 envelope is cleared,
          and the DAF recorder starts a new data run. Models trained on another network must be checked again before SPECTRAL uses them.
        </p>
      </Card>

      {/* ---- preview, checks, history ------------------------------------------------------------ */}
      <div className="grid xl:grid-cols-[1fr_400px] gap-4">
        <Card title="Preview" subtitle="valves in their normal position · click a DMA to find it in the table"
          action={
            <Button size="sm" variant={connecting ? 'secondary' : 'ghost'} disabled={draft.dmas.length < 2 || draft.valves.length >= LIMITS.maxValves}
              onClick={() => { setConnecting(c => !c); setConnectFrom(null) }}>
              <Link2 className="h-3.5 w-3.5" />{connecting ? (connectFrom ? `${connectFrom} → pick the other DMA` : 'Pick the first DMA') : 'Connect two DMAs'}
            </Button>}>
          <svg viewBox={`400 20 ${geo.width - 400} ${geo.height}`} className="w-full h-auto select-none" role="img" aria-label="Network preview">
            <rect x={405} y={70} width={30} height={50} rx={5} style={{ fill: 'var(--sp-bg-secondary)', stroke: 'var(--sp-text-muted)' }} strokeWidth={1.5} />
            <text x={420} y={62} textAnchor="middle" fontSize={11} fontWeight={700} style={{ fill: 'var(--sp-text-primary)' }}>T1</text>
            <text x={GEO.trunkX - 8} y={geo.trunkBottom - 6} textAnchor="end" fontSize={10} style={{ fill: 'var(--sp-text-muted)' }}>trunk main</text>
            <NetworkPart t={draft} geo={geo} onDmaClick={onDmaClick} picked={connectFrom} />
            <Legend x={geo.width - 110} y={40} />
          </svg>
          {connecting && <p className="text-xs text-brand-blue mt-1">Click two DMAs: a normally closed boundary valve is added between them (the first feeds the second).</p>}
        </Card>

        <div className="space-y-4">
          <Card title="Checks" subtitle="the same rules the PLC applies before it accepts a network">
            {issues.length === 0
              ? <div className="flex items-center gap-2 text-xs text-sms-success"><CheckCircle2 className="h-4 w-4" />No problems found — ready to apply.</div>
              : <ul className="space-y-1">{issues.map((i, k) => (
                  <li key={k} className={`flex gap-2 text-xs ${i.level === 'error' ? 'text-sms-error' : 'text-sms-warning'}`}>
                    {i.level === 'error' ? <XCircle className="h-3.5 w-3.5 shrink-0 mt-0.5" /> : <AlertTriangle className="h-3.5 w-3.5 shrink-0 mt-0.5" />}{i.text}
                  </li>))}
                </ul>}
          </Card>
          <Card title="History" subtitle="every network loaded into the PLC" action={<History className="h-4 w-4 text-[var(--sp-text-muted)]" />}>
            {history.length === 0 ? <div className="text-xs text-[var(--sp-text-muted)]">No versions yet (the gateway records them once the PLC is online).</div> : (
              <div className="max-h-72 overflow-auto -mx-1">
                {history.map(v => (
                  <div key={v.version} className="flex items-start gap-2 px-1 py-1.5 border-t border-[var(--sp-card-border)] first:border-t-0">
                    <Badge variant={v.version === live.version ? 'success' : 'default'}>v{v.version}</Badge>
                    <div className="text-xs leading-tight flex-1 min-w-0">
                      <div className="font-semibold truncate">{v.name}</div>
                      <div className="text-[var(--sp-text-muted)]">{new Date(v.appliedUtc).toLocaleString()} · {v.source}</div>
                      <div className="text-[var(--sp-text-muted)]">{v.dmas} DMAs · {v.valves} valves · {v.segments} segments{v.comment ? ` · “${v.comment}”` : ''}</div>
                    </div>
                    <Button size="sm" variant="ghost" onClick={() => restore(v)} title="Load this version into the editor">Load</Button>
                  </div>
                ))}
              </div>
            )}
          </Card>
        </div>
      </div>

      {/* ---- DMAs -------------------------------------------------------------------------------- */}
      <Card title={`District metered areas (${draft.dmas.length} of max ${LIMITS.maxDmas})`}
        subtitle="each DMA gets a metered inlet valve from the trunk main · ids are fixed, names are free"
        action={<Button size="sm" variant="secondary" disabled={draft.dmas.length >= LIMITS.maxDmas} onClick={() => setDraft(addDma)}><Plus className="h-3.5 w-3.5" />Add DMA</Button>}>
        <div className="overflow-x-auto">
          <table className="w-full text-xs">
            <thead><tr>
              <th className={th}></th><th className={th}>Id</th><th className={th}>Name</th>
              {Object.entries(RANGES).map(([k, [, , u, label]]) => <th key={k} className={`${th} text-right`}>{label}{u ? ` ${u}` : ''}</th>)}
              <th className={th}>Segments</th><th className={th}></th>
            </tr></thead>
            <tbody>
              {draft.dmas.map((d, i) => (
                <tr key={d.id} id={`dma-row-${d.id}`} className="border-t border-[var(--sp-card-border)]">
                  <td className={td}>
                    <div className="flex">
                      <button className="p-0.5 disabled:opacity-30" disabled={i === 0} title="Move up" onClick={() => setDraft(t => moveDma(t, d.id, -1))}><ArrowUp className="h-3.5 w-3.5" /></button>
                      <button className="p-0.5 disabled:opacity-30" disabled={i === draft.dmas.length - 1} title="Move down" onClick={() => setDraft(t => moveDma(t, d.id, 1))}><ArrowDown className="h-3.5 w-3.5" /></button>
                    </div>
                  </td>
                  <td className={`${td} font-semibold`}>{d.id}</td>
                  <td className={td}><input className={inp} style={{ minWidth: 110 }} value={d.name} onChange={e => edit(t => { t.dmas[i].name = e.target.value })} /></td>
                  {(Object.keys(RANGES) as (keyof typeof RANGES)[]).map(k => (
                    <td key={k} className={td}>
                      <NumCell value={d[k]} lo={RANGES[k][0]} hi={RANGES[k][1]} step={k === 'bgLeak' ? 0.05 : k === 'travelH' ? 0.5 : 1}
                        onChange={v => edit(t => { t.dmas[i][k] = v })} />
                    </td>
                  ))}
                  <td className={td}>
                    <div className="flex items-center gap-1 flex-wrap">
                      {draft.segments.filter(x => x.dma === d.id).map(x => <Badge key={x.id} variant="info">{x.id}</Badge>)}
                      <Button size="sm" variant="ghost" disabled={draft.segments.length >= LIMITS.maxSegments || draft.valves.length + 2 > LIMITS.maxValves}
                        onClick={() => setDraft(t => addSegment(t, d.id))} title="Add a pipe segment with two isolation valves"><Plus className="h-3 w-3" />segment</Button>
                    </div>
                  </td>
                  <td className={td}>
                    <button className="p-1 rounded hover:bg-sms-error/10 text-sms-error disabled:opacity-30" disabled={draft.dmas.length <= LIMITS.minDmas}
                      title={`Remove ${d.id} with its valves and segments`} onClick={() => setDraft(t => removeDma(t, d.id))}><Trash2 className="h-3.5 w-3.5" /></button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>

      {/* ---- valves (the connections) ------------------------------------------------------------- */}
      <div className="grid 2xl:grid-cols-[1fr_520px] gap-4">
        <Card title={`Valves — the connections (${draft.valves.length} of max ${LIMITS.maxValves})`}
          subtitle="inlet: trunk main → DMA · boundary: DMA → DMA, normally closed · isolation: cuts a segment off inside its DMA"
          action={<div className="flex gap-1">
            <Button size="sm" variant="ghost" disabled={draft.valves.length >= LIMITS.maxValves || !draft.dmas.length}
              onClick={() => edit(t => { const d = t.dmas[0].id; t.valves.push({ id: uniqueId(`V-IN-${d.replace('DMA', '')}`, t.valves.map(v => v.id)), kind: 'inlet', from: TRUNK, to: d, normalOpen: true }) })}>
              <Plus className="h-3.5 w-3.5" />Inlet</Button>
            <Button size="sm" variant="ghost" disabled={draft.valves.length >= LIMITS.maxValves || draft.dmas.length < 2}
              onClick={() => setDraft(t => addBoundary(t, t.dmas[0].id, t.dmas[1].id))}><Plus className="h-3.5 w-3.5" />Boundary</Button>
          </div>}>
          <div className="overflow-x-auto">
            <table className="w-full text-xs">
              <thead><tr><th className={th}>Id</th><th className={th}>Kind</th><th className={th}>From</th><th className={th}>To</th><th className={th}>Normally</th><th className={th}></th></tr></thead>
              <tbody>
                {draft.valves.map((v, k) => (
                  <tr key={k} className="border-t border-[var(--sp-card-border)]">
                    <td className={td}><input className={`${inp} font-mono`} style={{ minWidth: 100 }} value={v.id}
                      onChange={e => setValve(k, { id: e.target.value.toUpperCase().replace(/\s/g, '-') })} /></td>
                    <td className={td}>
                      <select className={inp} value={v.kind} onChange={e => setValve(k, { kind: e.target.value as ValveKind })}>
                        {(Object.keys(KIND_LABEL) as ValveKind[]).map(x => <option key={x} value={x} disabled={x === 'isolation' && !draft.segments.length}>{KIND_LABEL[x]}</option>)}
                      </select>
                    </td>
                    <td className={td}>
                      {v.kind === 'inlet' ? <span className="text-[var(--sp-text-muted)]">trunk main</span>
                        : <select className={inp} value={v.from} onChange={e => setValve(k, v.kind === 'isolation'
                            ? { from: e.target.value, to: draft.segments.find(x => x.dma === e.target.value)?.id ?? '' } : { from: e.target.value })}>
                            {v.kind === 'isolation' ? draft.dmas.filter(d => draft.segments.some(x => x.dma === d.id)).map(d => <option key={d.id} value={d.id}>{d.id}</option>) : dmaOpts}
                          </select>}
                    </td>
                    <td className={td}>
                      <select className={inp} value={v.to} onChange={e => setValve(k, { to: e.target.value })}>
                        {v.kind === 'isolation'
                          ? draft.segments.filter(x => x.dma === v.from).map(x => <option key={x.id} value={x.id}>{x.id}</option>)
                          : dmaOpts}
                      </select>
                    </td>
                    <td className={td}>
                      <select className={inp} value={v.normalOpen ? 'open' : 'closed'} onChange={e => setValve(k, { normalOpen: e.target.value === 'open' })}>
                        <option value="open">open</option><option value="closed">closed</option>
                      </select>
                    </td>
                    <td className={td}>
                      <button className="p-1 rounded hover:bg-sms-error/10 text-sms-error" title={`Remove ${v.id}`}
                        onClick={() => edit(t => { t.valves.splice(k, 1) })}><Trash2 className="h-3.5 w-3.5" /></button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Card>

        {/* ---- segments ------------------------------------------------------------------------- */}
        <Card title={`Pipe segments (${draft.segments.length} of max ${LIMITS.maxSegments})`}
          subtitle="a part of a DMA that isolation valves can cut off (where SPECTRAL isolates a leak)">
          {draft.segments.length === 0 ? <div className="text-xs text-[var(--sp-text-muted)]">No segments. Add one from the DMA table (“+ segment”).</div> : (
            <table className="w-full text-xs">
              <thead><tr><th className={th}>Id</th><th className={th}>In DMA</th><th className={`${th} text-right`}>Demand share %</th><th className={th}>Isolation valves</th><th className={th}></th></tr></thead>
              <tbody>
                {draft.segments.map((g, k) => (
                  <tr key={k} className="border-t border-[var(--sp-card-border)]">
                    <td className={td}><input className={`${inp} font-mono`} style={{ minWidth: 70 }} value={g.id}
                      onChange={e => setDraft(t => renameSegment(t, g.id, e.target.value.toUpperCase().replace(/\s/g, '-')))} /></td>
                    <td className={td}>
                      <select className={inp} value={g.dma} onChange={e => edit(t => {
                        t.segments[k].dma = e.target.value
                        t.valves.forEach(v => { if (v.kind === 'isolation' && v.to === g.id) v.from = e.target.value })
                      })}>{dmaOpts}</select>
                    </td>
                    <td className={td}><NumCell value={g.share} lo={0} hi={0.8} scale={100} step={1} onChange={v => edit(t => { t.segments[k].share = v })} /></td>
                    <td className={td}>
                      <div className="flex items-center gap-1 flex-wrap">
                        {draft.valves.filter(v => v.kind === 'isolation' && v.to === g.id).map(v => <span key={v.id} className="font-mono">{v.id}</span>)}
                        <Button size="sm" variant="ghost" disabled={draft.valves.length >= LIMITS.maxValves} title="Add an isolation valve"
                          onClick={() => edit(t => { t.valves.push({ id: uniqueId(`V-ISO-${g.id.replace(/^S-/, '')}`, t.valves.map(v => v.id)), kind: 'isolation', from: g.dma, to: g.id, normalOpen: true }) })}>
                          <Plus className="h-3 w-3" /></Button>
                      </div>
                    </td>
                    <td className={td}>
                      <button className="p-1 rounded hover:bg-sms-error/10 text-sms-error" title={`Remove ${g.id} and its isolation valves`}
                        onClick={() => setDraft(t => removeSegment(t, g.id))}><Trash2 className="h-3.5 w-3.5" /></button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </div>
    </div>
  )
}
