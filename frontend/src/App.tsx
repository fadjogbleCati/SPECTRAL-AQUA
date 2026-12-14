import { useEffect, useState } from 'react'
import { Activity, Cpu, Database, Moon, Network, Sun, Waves, Workflow } from 'lucide-react'
import { Badge } from './ui/Badge'
import { Tabs } from './ui/Tabs'
import { Card } from './ui/Card'
import { usePlc, sendCommand, hhmm, type PlcStatus } from './plc'
import Schematic from './Schematic'
import LogicView from './LogicView'
import DafView from './DafView'
import NetworkSetup from './NetworkSetup'
import { useDafRecorder } from './daf'
import { TreatmentCard, TreatmentSchematic } from './Treatment'
import { ValvesCard, SpectralDemoCard } from './Valves'
import { AlarmsCard, ControlBar, EventsCard, PumpStationCard, QualityCard, SimCard, TrendCard } from './Panels'

type View = 'hmi' | 'network' | 'logic' | 'daf' | 'setup'
const viewFromHash = (): View => {
  const h = window.location.hash
  return h === '#network' ? 'network' : h === '#logic' ? 'logic' : h === '#daf' ? 'daf' : h === '#setup' ? 'setup' : 'hmi'
}

// Embed in SPECTRAL (iframe), read-only and chrome-less:
//   ?embed=1                  -> live schematic + alarms
//   ?embed=1&view=logic       -> live PLC logic
//   ?embed=1&view=network     -> valves / write path (read-only)
//   &theme=dark|light         -> follow SPECTRAL's theme (default: spectral-theme setting / OS)
const QS = new URLSearchParams(window.location.search)
const EMBED = QS.has('embed')
const EMBED_VIEW = (['logic', 'network'].includes(QS.get('view') ?? '') ? QS.get('view') : 'schematic') as 'schematic' | 'logic' | 'network'

function useTheme() {
  const [dark, setDark] = useState(() => document.documentElement.classList.contains('dark'))
  useEffect(() => {
    document.documentElement.classList.toggle('dark', dark)
    if (!QS.has('theme')) try { localStorage.setItem('spectral-theme', dark ? 'dark' : 'light') } catch { /* ignore */ }
  }, [dark])
  return { dark, toggle: () => setDark(d => !d) }
}

function OnlineBadge({ online }: { online: boolean }) {
  return online ? <Badge variant="success" className="text-[11px]! px-3! py-1!">● PLC ONLINE</Badge>
    : <Badge variant="error" className="text-[11px]! px-3! py-1! sp-blink">● PLC OFFLINE</Badge>
}

function Waiting() {
  return (
    <div className="text-center py-24 text-[var(--sp-text-muted)]">
      <Waves className="h-10 w-10 mx-auto mb-3 text-brand-blue" />
      <h2 className="text-lg font-semibold text-[var(--sp-text-primary)]">Waiting for the PLC…</h2>
      <p className="text-sm mt-1">Start the gateway (<code>dotnet run</code>) and the MATLAB soft-PLC (<code>water_plc_main</code>), or run <code>start.bat</code>.</p>
    </div>
  )
}

export default function App() {
  const { status, online, events, acks, trend } = usePlc()
  const [error, setError] = useState<string | null>(null)
  const [view, setView] = useState<View>(viewFromHash)
  const theme = useTheme()
  useDafRecorder(status)

  useEffect(() => {
    const onHash = () => setView(viewFromHash())
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  const cmd = async (c: Record<string, unknown>) => {
    const r = await sendCommand(c)
    const msg = r.ok ? null : `${r.message}${r.reason ? ` – ${r.reason}` : ''}`
    setError(msg)
    if (msg) setTimeout(() => setError(null), 4000)
  }

  if (EMBED) {
    const title = EMBED_VIEW === 'logic' ? 'Water network PLC — live control logic'
      : EMBED_VIEW === 'network' ? 'Water network PLC — valves and write path' : 'Water network PLC — live process'
    return (
      <div className="p-3 min-h-screen bg-[var(--sp-bg-primary)]">
        <div className="flex items-center justify-between mb-3">
          <span className="text-sm font-semibold">{title}</span>
          <div className="flex items-center gap-2">{status && <span className="text-xs text-[var(--sp-text-muted)] tabular">{hhmm(status.hour)}</span>}<OnlineBadge online={online} /></div>
        </div>
        {!status ? <Waiting /> : (
          <div className={online ? '' : 'sp-stale'}>
            {EMBED_VIEW === 'logic' ? <LogicView s={status} />
              : EMBED_VIEW === 'network' ? <ValvesCard s={status} readOnly />
              : <div className="space-y-3"><Card><Schematic s={status} /></Card><AlarmsCard s={status} /></div>}
          </div>
        )}
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-[var(--sp-bg-primary)]">
      <header className="sticky top-0 z-10 flex items-center gap-6 px-6 h-14 border-b bg-[var(--sp-header-bg)] border-[var(--sp-header-border)]">
        <div className="flex items-center gap-2.5">
          <div className="h-8 w-8 rounded-lg bg-brand-red flex items-center justify-center"><Waves className="h-5 w-5 text-white" /></div>
          <div className="leading-tight">
            <div className="text-sm font-bold tracking-wide text-[var(--sp-sidebar-brand-text)]">SPECTRAL <span className="font-normal text-[var(--sp-text-muted)]">· Water network PLC</span></div>
            <div className="text-[10px] text-[var(--sp-header-text)]">MATLAB soft-PLC · .NET gateway · field controls</div>
          </div>
        </div>
        <Tabs value={view} onChange={v => { window.location.hash = v }} tabs={[
          { id: 'hmi', label: 'Operator', icon: <Activity className="h-3.5 w-3.5" /> },
          { id: 'network', label: 'Valves & SPECTRAL', icon: <Network className="h-3.5 w-3.5" /> },
          { id: 'logic', label: 'PLC logic (live)', icon: <Cpu className="h-3.5 w-3.5" /> },
          { id: 'daf', label: 'DAF signals', icon: <Database className="h-3.5 w-3.5" /> },
          { id: 'setup', label: 'Network setup', icon: <Workflow className="h-3.5 w-3.5" /> },
        ]} />
        <div className="ml-auto flex items-center gap-4">
          {status && <span className="text-xs text-[var(--sp-header-text)] tabular">{hhmm(status.hour)} · ×{status.timeScale} · scan #{status.scan}</span>}
          <OnlineBadge online={online} />
          <button onClick={theme.toggle} title={theme.dark ? 'Light mode' : 'Dark mode'}
            className="p-1.5 rounded-lg hover:bg-[var(--sp-bg-secondary)]">
            {theme.dark ? <Sun className="h-4 w-4 text-amber-400" /> : <Moon className="h-4 w-4 text-slate-500" />}
          </button>
        </div>
      </header>

      {error && <div className="fixed top-16 left-1/2 -translate-x-1/2 z-20 rounded-lg bg-sms-error text-white text-sm px-4 py-2 shadow">{error}</div>}

      <main className={`p-6 space-y-4 ${status && !online ? 'sp-stale' : ''}`}>
        {!status ? <Waiting /> : view === 'network' ? <NetworkView s={status} cmd={cmd} acks={acks} />
          : view === 'logic' ? <LogicView s={status} />
          : view === 'daf' ? <DafView events={events} />
          : view === 'setup' ? <NetworkSetup s={status} cmd={cmd} />
          : <OperatorView s={status} cmd={cmd} events={events} trend={trend} />}
      </main>
    </div>
  )
}

type Cmd = (c: Record<string, unknown>) => void

function OperatorView({ s, cmd, events, trend }: { s: PlcStatus; cmd: Cmd; events: ReturnType<typeof usePlc>['events']; trend: ReturnType<typeof usePlc>['trend'] }) {
  return (
    <>
      <ControlBar s={s} cmd={cmd} />
      {s.treatment && (
        <div className="grid xl:grid-cols-[1fr_440px] gap-4">
          <Card title="Treatment works" subtitle="river → intake → coagulation → clarifiers → filters → clear well R1"><TreatmentSchematic s={s} /></Card>
          <TreatmentCard s={s} cmd={cmd} />
        </div>
      )}
      <div className="grid xl:grid-cols-[1fr_380px] gap-4">
        <Card title="Distribution" subtitle={`R1 → PS1 → T1 → ${s.network.dmaIds.join(', ')} · network ${s.network.topology.name} v${s.network.topology.version}`}><Schematic s={s} /></Card>
        <AlarmsCard s={s} />
      </div>
      <div className="grid lg:grid-cols-3 gap-4">
        <PumpStationCard s={s} cmd={cmd} />
        <QualityCard s={s} cmd={cmd} />
        <SimCard s={s} cmd={cmd} />
      </div>
      <div className="grid xl:grid-cols-[1fr_420px] gap-4">
        <TrendCard trend={trend} dmaIds={s.network.dmaIds} />
        <EventsCard events={events} />
      </div>
    </>
  )
}

function NetworkView({ s, cmd, acks }: { s: PlcStatus; cmd: Cmd; acks: ReturnType<typeof usePlc>['acks'] }) {
  return (
    <>
      <div className="grid xl:grid-cols-[1fr_440px] gap-4">
        <Card title="Process"><Schematic s={s} /></Card>
        <SpectralDemoCard s={s} acks={acks} />
      </div>
      <ValvesCard s={s} cmd={cmd} />
    </>
  )
}
