import { useEffect, useRef, useState } from 'react'
import { CheckCircle2, HeartPulse, ShieldCheck, Undo2, XCircle } from 'lucide-react'
import { Card } from './ui/Card'
import { Badge } from './ui/Badge'
import { Button } from './ui/Button'
import { Toggle, type Cmd } from './Panels'
import { sendSpectral, spectralHeartbeat, fmt, type Ack, type CommandResult, type PlcStatus, type Valve } from './plc'

const SOURCE_BADGE: Record<string, ['default' | 'mode4' | 'mode5' | 'warning' | 'info' | 'error', string]> = {
  NORMAL: ['default', 'normal'], HMI: ['info', 'operator'], OperatorApproved: ['mode4', 'Mode 4'],
  ClosedLoop: ['mode5', 'Mode 5 · pending'], ClosedLoopConfirmed: ['mode5', 'Mode 5 · confirmed'],
  REVERTED: ['warning', 'reverted'], ROLLBACK: ['warning', 'rolled back'], 'LOCAL-PROTECT': ['error', 'local protect'],
}

function PosBar({ v }: { v: Valve }) {
  const col = v.fault ? 'bg-sms-error' : v.moving ? 'bg-sms-warning' : v.open ? 'bg-sms-success' : 'bg-brand-red'
  return (
    <div className="flex items-center gap-2">
      <div className="h-2 w-24 rounded-full bg-[var(--sp-bg-tertiary)] overflow-hidden">
        <div className={`h-full ${col} transition-all`} style={{ width: `${v.positionPct}%` }} />
      </div>
      <span className="text-xs tabular w-10 text-right">{fmt(v.positionPct, 0)} %</span>
    </div>
  )
}

export function ValvesCard({ s, cmd, readOnly }: { s: PlcStatus; cmd?: Cmd; readOnly?: boolean }) {
  const n = s.network
  return (
    <Card title="Valves · write path" subtitle="authority and the Mode 5 envelope are set here, locally, never by SPECTRAL"
      borderColor="red" action={<ShieldCheck className="h-4 w-4 text-brand-red" />}>
      <div className="overflow-x-auto">
        <table className="w-full text-xs">
          <thead>
            <tr className="text-[var(--sp-text-muted)] text-left">
              <th className="font-medium py-1">Valve</th><th className="font-medium">Position (read-back)</th>
              <th className="font-medium">Commanded by</th><th className="font-medium">Revert</th>
              {!readOnly && <><th className="font-medium">SPECTRAL may write</th><th className="font-medium">In Mode 5 envelope</th><th className="font-medium">Operator</th></>}
            </tr>
          </thead>
          <tbody>
            {n.valves.map(v => {
              const [variant, label] = SOURCE_BADGE[v.source] ?? ['default', v.source]
              return (
                <tr key={v.id} className="border-t border-[var(--sp-card-border)]">
                  <td className="py-2 font-semibold whitespace-nowrap">{v.id}{v.fault && <Badge variant="error" className="ml-1">FAULT</Badge>}</td>
                  <td><PosBar v={v} /></td>
                  <td><Badge variant={variant}>{label}</Badge>{v.requestId && <span className="ml-1 text-[10px] text-[var(--sp-text-muted)]">{v.requestId}</span>}</td>
                  <td className="tabular">{v.revertPending ? <span className="text-rose-500 font-semibold">{Math.ceil(v.revertRemainingS / 60)} min</span> : <span className="text-[var(--sp-text-muted)]">—</span>}</td>
                  {!readOnly && cmd && <>
                    <td><Toggle on={v.authority === 'REMOTE'} label={v.authority} onChange={on => cmd({ cmd: 'setAuthority', valve: v.id, value: on ? 'REMOTE' : 'LOCAL' })} /></td>
                    <td><Toggle on={v.closedLoopAllowed} label={v.closedLoopAllowed ? 'yes' : 'no'} onChange={on => cmd({ cmd: 'setClosedLoopAllowed', valve: v.id, value: on })} /></td>
                    <td className="whitespace-nowrap">
                      <Button size="sm" variant="ghost" disabled={v.cmdOpen} onClick={() => cmd({ cmd: 'setValve', valve: v.id, value: true })}>Open</Button>
                      <Button size="sm" variant="ghost" disabled={!v.cmdOpen} onClick={() => cmd({ cmd: 'setValve', valve: v.id, value: false })}>Close</Button>
                    </td>
                  </>}
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
      <div className="flex flex-wrap gap-4 mt-3 text-xs text-[var(--sp-text-secondary)]">
        <span>Mode 5 valves away from normal: <b className="tabular">{n.closedLoopActive} / {n.maxClosedLoopActive}</b></span>
        <span>Revert after <b>{Math.round(n.revertTimeoutS / 60)} min</b> unless confirmed · reverts so far <b>{n.revertCount}</b></span>
        <span className="inline-flex items-center gap-1">SPECTRAL link {n.linkAlive ? <Badge variant="success">ALIVE</Badge> : <Badge variant="error">NO HEARTBEAT</Badge>}</span>
      </div>
    </Card>
  )
}

/** Stand-in for SPECTRAL's Safety Gateway, for the demo. It uses the same endpoint SPECTRAL will use. */
export function SpectralDemoCard({ s, acks }: { s: PlcStatus; acks: Ack[] }) {
  const [beat, setBeat] = useState(false)
  const [last, setLast] = useState<CommandResult | null>(null)
  const seq = useRef(1)
  useEffect(() => {
    if (!beat) return
    spectralHeartbeat()
    const iv = setInterval(spectralHeartbeat, 3000)
    return () => clearInterval(iv)
  }, [beat])

  // the segment SPECTRAL isolates (S-17 in the default network) and its isolation valves
  const t = s.network.topology
  const [segPick, setSegPick] = useState<string | null>(null)
  const seg = t.segments.find(x => x.id === segPick)?.id ?? t.segments[0]?.id
  const isoValves = t.valves.filter(v => v.kind === 'isolation' && v.to === seg).map(v => v.id)
  const bnd = t.valves.find(v => v.kind === 'boundary')
  const gap = () => new Promise(res => setTimeout(res, (45 / Math.max(s.timeScale, 1)) * 1000 + 400))
  const rid = () => `ISO-${(seg ?? 'NET').replace(/-/g, '')}-${String(seq.current++).padStart(3, '0')}`
  const send = async (c: Record<string, unknown>) => setLast(await sendSpectral(c))
  const isolate = async (mode: 'OperatorApproved' | 'ClosedLoop') => {
    const id = rid()
    for (const [k, v] of isoValves.entries()) {
      // next valve after the previous one has stroked (30 s process time) + the 5 s move gap
      if (k > 0) await gap()
      const r = await sendSpectral({ cmd: 'remoteValve', valve: v, value: false, mode, requestId: id })
      setLast(r)
      if (!r.ok) return
    }
  }
  const restore = async () => {
    for (const v of isoValves) {
      const r = await sendSpectral({ cmd: 'rollbackRemote', valve: v })
      setLast(r)
      await gap()
    }
  }
  const spectralAcks = acks.filter(a => a.source === 'SPECTRAL').slice(0, 8)

  return (
    <Card title="SPECTRAL · Safety Gateway (demo stand-in)"
      subtitle="In production SPECTRAL calls /api/spectral; here you play its part. The PLC checks every request again."
      borderColor="purple" action={<Badge variant="mode5">DAF simulator only</Badge>}>
      <div className="flex flex-wrap items-center gap-3 mb-3">
        <Toggle on={beat} onChange={setBeat} label="Send SPECTRAL heartbeat (every 3 s)" />
        <HeartPulse className={`h-4 w-4 ${s.network.linkAlive ? 'text-sms-success sp-blink' : 'text-[var(--sp-text-muted)]'}`} />
      </div>
      {!seg ? <div className="text-xs text-[var(--sp-text-muted)]">This network has no pipe segment to isolate — add one on the Network setup page.</div> : (
      <>
      {t.segments.length > 1 && (
        <div className="flex items-center gap-2 mb-2 text-xs">
          <span className="text-[var(--sp-text-muted)]">Segment</span>
          <select value={seg} onChange={e => setSegPick(e.target.value)}
            className="rounded-md border border-[var(--sp-card-border)] bg-[var(--sp-bg-secondary)] px-1.5 py-0.5">
            {t.segments.map(x => <option key={x.id}>{x.id}</option>)}
          </select>
          <span className="text-[var(--sp-text-muted)]">{isoValves.join(' + ')}</span>
        </div>
      )}
      <div className="grid sm:grid-cols-2 gap-2">
        <Button variant="secondary" size="sm" onClick={() => isolate('OperatorApproved')}>Mode 4 · isolate {seg} (operator approved)</Button>
        <Button variant="primary" size="sm" onClick={() => isolate('ClosedLoop')}>Mode 5 · isolate {seg} (closed loop)</Button>
        <Button variant="ghost" size="sm" onClick={() => isoValves.forEach((v, k) => setTimeout(() => send({ cmd: 'confirmRemote', valve: v }), 150 * k))}>
          <CheckCircle2 className="h-3.5 w-3.5" />Confirm Mode 5 action</Button>
        <Button variant="ghost" size="sm" onClick={restore}><Undo2 className="h-3.5 w-3.5" />Roll back (reopen {seg})</Button>
        {bnd && <Button variant="ghost" size="sm" onClick={() => send({ cmd: 'remoteValve', valve: bnd.id, value: !bnd.normalOpen, mode: 'ClosedLoop', requestId: rid() })}>
          Mode 5 · {bnd.normalOpen ? 'close' : 'open'} {bnd.id} (limit test)</Button>}
      </div>
      </>
      )}
      {last && (
        <div className={`mt-3 flex items-center gap-2 text-xs rounded-lg px-3 py-2 ${last.ok ? 'bg-sms-success/10 text-sms-success' : 'bg-sms-error/10 text-sms-error'}`}>
          {last.ok ? <CheckCircle2 className="h-4 w-4" /> : <XCircle className="h-4 w-4" />}
          <span className="font-semibold">{last.ok ? 'Accepted by the PLC' : 'Refused'}</span>
          <span>{last.reason ?? (last.ok ? '' : last.message)}</span>
          {last.requestId && <span className="ml-auto opacity-70">{last.requestId}</span>}
        </div>
      )}
      <div className="mt-3">
        <div className="text-[10px] uppercase tracking-wide text-[var(--sp-text-muted)] mb-1">PLC acknowledgements to SPECTRAL (audit)</div>
        {spectralAcks.length === 0 ? <div className="text-xs text-[var(--sp-text-muted)]">none yet</div> :
          spectralAcks.map((a, i) => (
            <div key={i} className="flex gap-2 text-xs py-0.5">
              {a.ok ? <CheckCircle2 className="h-3.5 w-3.5 text-sms-success shrink-0" /> : <XCircle className="h-3.5 w-3.5 text-sms-error shrink-0" />}
              <span className="font-mono text-[var(--sp-text-secondary)]">{a.cmd}</span>
              <span className="text-[var(--sp-text-muted)]">{a.requestId}</span>
              {!a.ok && <span className="text-sms-error">{a.reason}</span>}
            </div>
          ))}
      </div>
    </Card>
  )
}
