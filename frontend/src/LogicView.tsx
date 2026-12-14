import { useState, type ReactNode } from 'react'
import { Factory, Gauge, FlaskConical, Network as NetIcon } from 'lucide-react'
import type { PlcStatus, Timer } from './plc'
import { DrillProvider } from './Drill'
import { demoValve, mailboxTerms, setDrillNetwork } from './drillDefs'
import { ArrowDefs, Bar, Block, Chips, Dots, Legend, Section, Tag, Wire, Xref, k, mmss, tfrac, ttxt, type Kind } from './Fbd'

/* =========================================================================
   Live PLC logic — one function block diagram per soft-PLC program,
   drawn from the process image the MATLAB PLC publishes every 100 ms scan.
   Columns follow the scan: FIELD INPUTS → SIGNAL CONDITIONING → TIMERS →
   LOGIC → SUPERVISION → FIELD OUTPUTS. Click any block to drill into it
   (live pins, what is inside, timing, and the MATLAB / ST source).
   ========================================================================= */

type S = PlcStatus
type P = [number, number]
const W = 1460
const X = { in: 20, cond: 230, tin: 440, logic: 660, tout: 920, out: 1240 }
const TW = 190                                 // tag / block width
const n1 = (v: number, d = 1) => (Number.isFinite(v) ? v.toFixed(d) : '—')

/** Elbow wire a → b, vertical leg at mx (default halfway). */
const el = (a: P, b: P, mx?: number): P[] => {
  if (a[1] === b[1]) return [a, b]
  const m = mx ?? (a[0] + b[0]) / 2
  return [a, [m, a[1]], [m, b[1]], b]
}
const kv = (v: boolean, alarm = false): Kind => k(v, alarm)

function TonB({ x, y, w = TW, id, t, title, sub, alarm, h = 54 }:
  { x: number; y: number; w?: number; id: string; t: Timer; title: string; sub?: string; alarm?: boolean; h?: number }) {
  return (
    <Block x={x} y={y} w={w} h={h} title={title} sub={sub} kind={t.q ? (alarm ? 'alarm' : 'on') : 'off'} id={id}>
      <Bar x={x + 10} y={y + 34} w={w - 20} frac={tfrac(t)} text={ttxt(t)} alarm={alarm} />
    </Block>
  )
}

function Txt({ x, y, children, c }: { x: number; y: number; children: ReactNode; c?: Kind | '' }) {
  return <text x={x} y={y} className={`btxt ${c ?? ''}`}>{children}</text>
}

/* ------------------------------------------------------------------------ */

type Prog = 'treat' | 'station' | 'quality' | 'network'
const count = (o: Record<string, unknown>) =>
  Object.values(o).reduce<number>((a, v) => a + (Array.isArray(v) ? v.filter(Boolean).length : v === true ? 1 : 0), 0)

export default function LogicView({ s }: { s: S }) {
  const [prog, setProg] = useState<Prog>(() => {
    try { return (localStorage.getItem('water-logic-prog') as Prog) || 'treat' } catch { return 'treat' }
  })
  const pick = (p: Prog) => { setProg(p); try { localStorage.setItem('water-logic-prog', p) } catch { /* ignore */ } }
  setDrillNetwork(s.network.topology)                          // drill-down titles follow the loaded network
  if (!s.treatment || !s.logic?.timers) {
    return <div className="fbd-card text-sm">This PLC build does not stream the treatment program or the timer image — restart <code>water_plc_main</code>.</div>
  }
  const tabs: { id: Prog; label: string; file: string; icon: ReactNode; n: number }[] = [
    { id: 'treat', label: 'Treatment works', file: 'TreatmentPlantController.m', icon: <Factory className="h-3.5 w-3.5" />, n: count(s.treatment.alarms) },
    { id: 'station', label: 'Pump station', file: 'PumpStationController.m', icon: <Gauge className="h-3.5 w-3.5" />, n: count(s.pumpStation.alarms) },
    { id: 'quality', label: 'Dosing & quality', file: 'QualityController.m', icon: <FlaskConical className="h-3.5 w-3.5" />, n: count(s.quality.alarms) },
    { id: 'network', label: 'Network & SPECTRAL', file: 'NetworkController.m', icon: <NetIcon className="h-3.5 w-3.5" />, n: count(s.network.alarms) },
  ]
  const cur = tabs.find(t => t.id === prog) ?? tabs[0]
  return (
    <DrillProvider status={s}>
      <div className="flex flex-col gap-3">
        <div className="fbd-card scanstrip">
          <div className="scan-id">
            <span key={s.scan} className="pulse" />
            <div>
              <b>MATLAB soft-PLC</b> · WaterPlc.m → {cur.file}
              <small>scan #{s.scan} · cycle 100 ms · process time {mmss(s.processTime)} (×{s.timeScale}) · scan order Treatment → Quality → Pump station → Network</small>
            </div>
          </div>
          <div className="phases">
            {['① Read inputs', '② Execute logic', '③ Write outputs', '④ Publish to gateway'].map((p, i) =>
              <span key={p} className="phase" style={{ animationDelay: `${i * 0.25}s` }}>{p}</span>)}
          </div>
        </div>
        <div className="prog-tabs" role="tablist">
          {tabs.map(t => (
            <button key={t.id} role="tab" aria-selected={cur.id === t.id} className={cur.id === t.id ? 'active' : ''} onClick={() => pick(t.id)}>
              {t.icon}{t.label}{t.n > 0 && <span className="cnt">{t.n}</span>}
            </button>
          ))}
        </div>
        <div className="logic-grid">
          <div className="fbd-card diagram">
            {cur.id === 'treat' && <TreatmentFbd s={s} />}
            {cur.id === 'station' && <StationFbd s={s} />}
            {cur.id === 'quality' && <QualityFbd s={s} />}
            {cur.id === 'network' && <NetworkFbd s={s} />}
            <Legend />
          </div>
          <Explain s={s} prog={cur.id} />
        </div>
      </div>
    </DrillProvider>
  )
}

function Cols({ labels }: { labels: string[] }) {
  const xs = [X.in, X.cond, X.tin, X.logic, X.tout, X.out]
  return <>{labels.map((l, i) => <text key={l} x={xs[i]} y={22} className="sec">{l}</text>)}</>
}

/* ============================ TREATMENT WORKS ============================ */

const STEPS = ['SVC', 'DRAIN', 'AIR', 'WASH', 'RINSE']

function TreatmentFbd({ s }: { s: S }) {
  const t = s.treatment, tm = t.timers, f = t.filters, lg = t.logic
  const permit = !lg.inhibit
  const H = 1250
  const curve = Math.min(t.coagA + t.coagB * Math.max(t.rawTurbNtu, 0), t.coagMax)
  const svc = f.step.filter(x => x === 0).length
  const bwPermit = t.bwActive === 0 && !t.alarms.eStop && !t.alarms.powerFail && !t.alarms.backwashFault
    && t.clearWellPct > t.cwMinBackwash && svc - 1 >= t.minInService && t.mode !== 'OFF'
  const FR = (i: number) => 806 + i * 66                     // filter row top
  return (
    <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-label="Treatment works function block diagram">
      <ArrowDefs />
      <Cols labels={['FIELD INPUTS', 'SIGNAL CONDITIONING', 'TIMERS', 'LOGIC', 'SUPERVISION', 'FIELD OUTPUTS']} />

      {/* ---------------- INTAKE ---------------- */}
      <Section y={46} w={W} title="① RAW WATER INTAKE — clear-well level control, river protection" />
      <Tag x={X.in} y={62} w={TW} io="AI · LT-CW" label="Clear well" value={`${n1(t.clearWellPct)} %`} kind="analog" id="t.cw" />
      <Wire pts={[[X.in + TW, 79], [X.cond, 79]]} kind="analog" />
      <Wire pts={[[X.in + TW + 14, 79], [X.in + TW + 14, 134], [X.cond, 134]]} kind="analog" />
      <Block x={X.cond} y={58} w={TW} h={44} title="HYST  LEAD" kind={kv(lg.demand)} id="t.hyLead">
        <Txt x={X.cond + 8} y={92}>on &lt; {t.cwStart} % · off ≥ {t.cwStop} %</Txt>
      </Block>
      <Block x={X.cond} y={112} w={TW} h={44} title="HYST  ASSIST" kind={kv(lg.assistDemand)} id="t.hyAssist">
        <Txt x={X.cond + 8} y={146}>on &lt; {t.cwAssistStart} % · off ≥ {t.cwAssistStop} %</Txt>
      </Block>
      <TonB x={X.tin} y={106} id="t.stagger" t={tm.stagger} title="TON  STAGGER" sub="assist" />
      <Wire pts={[[X.cond + TW, 134], [X.tin, 134]]} kind={kv(lg.assistDemand)} />
      <Wire pts={[[X.cond + TW, 80], [X.logic, 80]]} kind={kv(lg.demand)} label="DEMAND" />
      <Wire pts={el([X.tin + TW, 133], [X.logic, 112], X.logic - 20)} kind={kv(tm.stagger.q)} />
      <Block x={X.logic} y={58} w={220} h={76} title="DUTY / ASSIST" sub={t.mode} kind={kv(lg.req.some(Boolean))} id="t.duty">
        <Txt x={X.logic + 8} y={92}>duty IP-{t.duty} · lead IP-{t.lead}</Txt>
        <Txt x={X.logic + 8} y={112}>req IP-1 {lg.req[0] ? '■' : '□'}  IP-2 {lg.req[1] ? '■' : '□'}</Txt>
      </Block>

      <Tag x={X.in} y={196} w={TW} io="AI · AIT-RAW" label="Raw turbidity" value={t.alarms.rawAnalyzer ? 'FAULT' : `${n1(t.rawTurbNtu, 0)} NTU`}
        kind={t.alarms.rawAnalyzer ? 'alarm' : 'analog'} id="t.raw" />
      <Wire pts={[[X.in + TW, 213], [X.tin, 213]]} kind="analog" />
      <Block x={X.tin} y={180} w={TW} h={86} title="TON·TON·SR  RAW HIGH" kind={kv(t.alarms.rawHigh, true)} id="t.rawHigh">
        <Bar x={X.tin + 10} y={210} w={TW - 20} frac={tfrac(tm.rawHigh)} text={`stop > ${t.rawStop}: ${ttxt(tm.rawHigh)}`} alarm />
        <Bar x={X.tin + 10} y={244} w={TW - 20} frac={tfrac(tm.rawClear)} text={`resume < ${t.rawResume}: ${ttxt(tm.rawClear)}`} />
      </Block>
      <Wire pts={[[X.tin + TW, 223], [X.logic, 223]]} kind={t.alarms.rawHigh ? 'alarm' : 'off'} label="RAW HIGH" />
      <Block x={X.logic} y={150} w={220} h={128} title="AND  INTAKE PERMIT" kind={permit ? 'on' : 'alarm'} id="t.permit">
        <Dots x={X.logic + 10} y={176} step={21} terms={[
          { label: 'mode ≠ OFF', ok: t.mode !== 'OFF' }, { label: '¬ E-stop · ¬ mains fail', ok: !t.alarms.eStop && !t.alarms.powerFail },
          { label: '¬ RAW HIGH', ok: !t.alarms.rawHigh }, { label: '≥ 1 filter in service', ok: !t.alarms.noFilter },
          { label: `available ${lg.avail.map((a, i) => (a ? `IP-${i + 1}` : '')).filter(Boolean).join(' ') || 'none'}`, ok: lg.avail.some(Boolean) }]} />
      </Block>
      {[0, 1].map(i => {
        const y = 58 + i * 104
        return (
          <g key={i}>
            <Wire pts={el([X.logic + 220, 96], [X.tout, y + 30], X.tout - 26)} kind={kv(lg.req[i])} />
            <Wire pts={el([X.logic + 220, 214], [X.tout, y + 58], X.tout - 14)} kind={permit ? 'on' : 'alarm'} />
            <Block x={X.tout} y={y} w={250} h={88} title={`MOTOR  IP-${i + 1}`} sub={t.alarms.intakeFault[i] ? 'FAULT' : t.intakeEnabled[i] ? '' : 'disabled'}
              kind={t.alarms.intakeFault[i] ? 'alarm' : kv(t.intakeCmd[i])} id={`t.ip${i + 1}`}>
              <Bar x={X.tout + 10} y={y + 34} w={110} frac={tfrac(tm.minOff[i])} text={`min-off ${ttxt(tm.minOff[i])}`} />
              <Bar x={X.tout + 130} y={y + 34} w={110} frac={tfrac(tm.minRun[i])} text={`min-run ${ttxt(tm.minRun[i])}`} />
              <Bar x={X.tout + 10} y={y + 68} w={230} frac={tfrac(tm.feedback[i])} text={`feedback TON ${ttxt(tm.feedback[i])}`} alarm />
            </Block>
            <Wire pts={[[X.tout + 250, y + 30], [X.out, y + 30]]} kind={kv(t.intakeCmd[i])} />
            <Tag x={X.out} y={y + 13} w={200} io={`DO · IP-${i + 1}`} label="Intake pump" value={t.intakeRunning[i] ? 'RUN' : t.intakeCmd[i] ? 'START' : 'STOP'}
              kind={t.alarms.intakeFault[i] ? 'alarm' : kv(t.intakeCmd[i])} id={`t.ip${i + 1}.do`} />
          </g>
        )
      })}
      <text x={X.out} y={284} className="bsub">raw flow {n1(t.rawFlowM3h, 0)} m³/h → works</text>

      {/* ---------------- COAGULATION ---------------- */}
      <Section y={326} w={W} title="② COAGULATION — flow-paced jar-test dose" />
      <Tag x={X.in} y={344} w={TW} io="AI · FT-RAW" label="Raw flow" value={`${n1(t.rawFlowM3h, 0)} m³/h`} kind="analog" id="t.rawFlow" />
      <Wire pts={[[X.in + TW, 361], [X.tin, 361]]} kind="analog" />
      <TonB x={X.tin} y={344} id="t.prove" t={tm.flowProve} title="CMP+TON  FLOW PROVEN" sub="> 10" />
      <Xref x={X.in + 110} y={422} w={80} name="AIT-RAW" on state="analog" id="t.raw" />
      <Wire pts={[[X.in + TW, 422], [X.cond, 422]]} kind="analog" />
      <Block x={X.cond} y={400} w={TW} h={48} title="MUL·ADD·MIN  CURVE" kind="analog" id="t.ff">
        <Txt x={X.cond + 8} y={438}>{t.coagA} + {t.coagB}·raw = <tspan className="analog">{n1(curve)}</tspan></Txt>
      </Block>
      <Wire pts={el([X.cond + TW, 424], [X.logic, 424], X.logic - 34)} kind="analog" label="curve" />
      <Wire pts={el([X.tin + TW, 371], [X.logic, 380], X.logic - 20)} kind={kv(t.flowProven)} />
      <Block x={X.logic} y={344} w={220} h={108} title="SEL · AND  DOSE" sub={t.mode} kind={t.coagDoseMgL > 0 ? 'analog' : 'off'} id="t.dose">
        <Dots x={X.logic + 10} y={370} step={20} terms={[{ label: 'raw flow proven', ok: t.flowProven }, { label: '¬ E-stop', ok: !t.alarms.eStop }]} />
        <Txt x={X.logic + 10} y={418}>{t.mode === 'AUTO' ? (t.alarms.rawAnalyzer ? 'AUTO · held (analyzer)' : 'AUTO → curve') : t.mode === 'MANUAL' ? `MANUAL ${t.manualCoagDose} mg/L` : 'OFF → 0'}</Txt>
        <Txt x={X.logic + 10} y={438}>set point <tspan className="analog">{n1(t.coagDoseMgL)} mg/L</tspan></Txt>
      </Block>
      <Wire pts={[[X.logic + 220, 380], [X.tout, 380]]} kind={t.coagDoseMgL > 0 ? 'analog' : 'off'} />
      <TonB x={X.tout} y={356} w={250} id="t.coagFb" t={tm.coagFb} title="TON  COAGULANT FEEDBACK" sub={t.alarms.coagFault ? 'FAULT' : t.coagRunning ? 'running' : ''} alarm />
      <Wire pts={[[X.tout + 250, 380], [X.out, 380]]} kind={t.alarms.coagFault ? 'alarm' : t.coagDoseMgL > 0 ? 'analog' : 'off'} />
      <Tag x={X.out} y={363} w={200} io="AO · DP-2" label="Coagulant pump" value={`${n1(t.coagDoseMgL)} mg/L`} kind={t.alarms.coagFault ? 'alarm' : t.coagDoseMgL > 0 ? 'analog' : 'off'} id="t.coag.do" />
      <Tag x={X.in} y={466} w={TW} io="AI · AIT-SET" label="Settled water" value={`${n1(t.settledTurbNtu, 2)} NTU`} kind="analog" id="t.settled" />
      <Wire pts={[[X.in + TW, 483], [X.tout, 483]]} kind="analog" />
      <TonB x={X.tout} y={458} w={250} id="t.settled" t={tm.settled} title="CMP+TON  SETTLED HIGH" sub="> 3 NTU" alarm />
      <Wire pts={[[X.tout + 250, 483], [X.out, 483]]} kind={kv(t.alarms.settledHigh, true)} />
      <Xref x={X.out} y={483} w={200} name={t.alarms.settledHigh ? 'SETTLED HIGH — operator' : 'settled water OK'} on={t.alarms.settledHigh} id="t.settled" />

      {/* ---------------- CLARIFIERS ---------------- */}
      <Section y={546} w={W} title="③ CLARIFIERS — timed sludge blow-down, alternating" />
      <TonB x={X.cond} y={562} id="t.blowCycle" t={tm.blowCycle} title="TON  BLOW CYCLE" sub="IN = ¬Q" />
      <Wire pts={[[X.cond + TW, 589], [X.tin, 589]]} kind={kv(tm.blowCycle.q)} label="pulse" />
      <Block x={X.tin} y={562} w={TW} h={54} title="ALTERNATE" kind={kv(t.blowActive.some(Boolean))} id="t.alt">
        <Txt x={X.tin + 8} y={594}>next CL-{t.blowNext}</Txt>
        <Txt x={X.tin + 8} y={610}>skip if blanket &lt; {t.sludgeMinBlow} %</Txt>
      </Block>
      {[0, 1].map(i => {
        const y = 636 + i * 72
        const on = t.blowDown[i]
        return (
          <g key={i}>
            <Tag x={X.in} y={y + 8} w={TW} io={`AI · LT-SB${i + 1}`} label={`Sludge CL-${i + 1}`} value={`${n1(t.sludgePct[i], 0)} %`}
              kind={t.alarms.sludgeHigh[i] ? 'alarm' : 'analog'} id={`t.sl${i + 1}`} />
            <Wire pts={[[X.in + TW, y + 25], [X.cond, y + 25]]} kind="analog" />
            <Block x={X.cond} y={y + 3} w={TW} h={44} title={`HYST  EXTRA CL-${i + 1}`} kind={t.alarms.sludgeHigh[i] ? 'alarm' : kv(t.sludgeExtra[i])} id={`t.hySl${i + 1}`}>
              <Txt x={X.cond + 8} y={y + 37}>on &gt; {t.sludgeBlowOn} · off &lt; {t.sludgeBlowOff} %</Txt>
            </Block>
            <Wire pts={[[X.cond + TW, y + 36], [X.logic, y + 36]]} kind={kv(t.sludgeExtra[i])} />
            <Wire pts={el([X.tin + TW, 596 + i * 12], [X.logic, y + 16], X.logic - 34 + i * 14)} kind={kv(t.blowActive[i])} />
            <Block x={X.logic} y={y} w={220} h={54} title={`OR+TON  BLOW CL-${i + 1}`} kind={kv(on)} id={`t.blow${i + 1}`}>
              <Bar x={X.logic + 10} y={y + 34} w={200} frac={tfrac(tm.blow[i])} text={`timed ${ttxt(tm.blow[i])}${t.sludgeExtra[i] ? ' · EXTRA' : ''}`} />
            </Block>
            <Wire pts={[[X.logic + 220, y + 25], [X.out, y + 25]]} kind={kv(on)} />
            <Tag x={X.out} y={y + 8} w={200} io={`DO · BD-${i + 1}`} label="Blow-down valve" value={on ? 'OPEN' : 'CLOSED'} kind={kv(on)} id={`t.bd${i + 1}`} />
          </g>
        )
      })}

      {/* ---------------- FILTERS ---------------- */}
      <Section y={772} w={W} title="④ RAPID SAND FILTERS — backwash requests and sequencer (one filter at a time)" />
      <Block x={X.logic} y={FR(0) - 6} w={264} h={4 * 66 + 2} title="SEQUENCER  BACKWASH" sub={`${t.bwActive ? `F${t.bwActive} washing` : 'idle'} · ${t.bwCount} done`}
        kind={t.bwActive ? 'on' : t.alarms.backwashFault ? 'alarm' : 'off'} id="t.seq" />
      {f.step.map((st, i) => {
        const y = FR(i) + 12
        const hlCond = st === 0 && f.headLossM[i] > t.hlBackwash
        const abort = st === 6, dis = st === 5
        const valves = [f.inlet[i] && 'IN', f.outlet[i] && 'OUT', f.waste[i] && 'WASTE', f.wash[i] && 'BW'].filter(Boolean).join('·') || 'all closed'
        const okind: Kind = abort ? 'alarm' : st === 0 ? 'on' : st >= 1 && st <= 4 ? 'analog' : 'off'
        return (
          <g key={i}>
            <Tag x={X.in} y={y + 4} w={TW} io={`AI · PDT-F${i + 1}`} label={`F${i + 1} head loss`} value={`${n1(f.headLossM[i], 2)} m`}
              kind={t.alarms.filterHeadLoss[i] ? 'alarm' : 'analog'} id={`t.f${i + 1}`} />
            <Wire pts={[[X.in + TW, y + 21], [X.cond, y + 21]]} kind="analog" />
            <Block x={X.cond} y={y - 4} w={TW} h={52} title={`CMP+TON  HL > ${t.hlBackwash}`} kind={kv(tm.headLoss[i].q)} id={`t.hl${i + 1}`}>
              <Bar x={X.cond + 10} y={y + 29} w={TW - 20} frac={tfrac(tm.headLoss[i])}
                text={hlCond || tm.headLoss[i].q ? ttxt(tm.headLoss[i]) : `${n1(f.turbNtu[i], 2)} NTU · run ${n1(f.runTimeS[i] / 3600)} h`} />
            </Block>
            <Wire pts={[[X.cond + TW, y + 22], [X.tin, y + 22]]} kind={kv(tm.headLoss[i].q)} />
            <Block x={X.tin} y={y - 4} w={TW} h={52} title={`OR  REQUEST F${i + 1}`} kind={kv(f.request[i])} id={`t.req${i + 1}`}>
              <Chips idle x={X.tin + 8} y={y + 34} items={[
                { t: 'HL', ok: tm.headLoss[i].q }, { t: 'TURB', ok: tm.filterTurb[i].q },
                { t: 'RUN', ok: f.runTimeS[i] >= t.filterRunMaxS }, { t: 'OP', ok: f.manualRequest[i] }]} />
            </Block>
            <Wire pts={[[X.tin + TW, y + 22], [X.logic, y + 22]]} kind={kv(f.request[i])} />
            <g pointerEvents="none">
              <text x={X.logic + 8} y={y + 26} className="btxt">F{i + 1}</text>
              {STEPS.map((nm, j) => {
                const on = st === j && !dis && !abort
                return (
                  <g key={nm}>
                    <rect x={X.logic + 32 + j * 45} y={y + 13} width={42} height={18} rx={3} className={`stepbox ${on ? 'on' : abort ? 'alarm' : dis ? 'dis' : ''}`} />
                    <text x={X.logic + 53 + j * 45} y={y + 25.5} textAnchor="middle" className={`steptxt ${on || abort ? 'on' : ''}`}>{nm}</text>
                  </g>
                )
              })}
              <text x={X.logic + 32} y={y + 46} className="bsub">{dis ? 'DISABLED by operator' : abort ? 'ABORTED — reset alarms' : st > 0 ? `${f.stepName[i]} · ${ttxt(tm.step)}` : `in service · ${n1(f.flowM3h[i], 0)} m³/h`}</text>
            </g>
            <Wire pts={[[X.logic + 264, y + 21], [X.out, y + 21]]} kind={okind} />
            <Tag x={X.out} y={y + 4} w={200} io={`DO · F${i + 1} valves`} label={valves} value={f.stepName[i]} kind={okind} id={`t.f${i + 1}.do`} />
          </g>
        )
      })}

      <Block x={X.tin} y={1082} w={TW} h={160} title="AND  WASH PERMIT" kind={bwPermit ? 'on' : t.bwActive ? 'off' : 'alarm'} id="t.bwPermit">
        <Dots x={X.tin + 10} y={1106} step={19} terms={[
          { label: 'no wash running', ok: t.bwActive === 0 }, { label: '¬ E-stop · ¬ mains', ok: !t.alarms.eStop && !t.alarms.powerFail },
          { label: '¬ backwash fault', ok: !t.alarms.backwashFault }, { label: `clear well > ${t.cwMinBackwash} %`, ok: t.clearWellPct > t.cwMinBackwash },
          { label: `${svc - 1} others in svc ≥ ${t.minInService}`, ok: svc - 1 >= t.minInService }, { label: 'mode ≠ OFF', ok: t.mode !== 'OFF' },
          { label: t.bwBlocked ? 'request BLOCKED' : 'no blocked request', ok: !t.bwBlocked }]} />
      </Block>
      <Wire pts={el([X.tin + TW, 1160], [X.logic + 60, FR(3) + 62], X.logic + 60)} kind={bwPermit ? 'on' : 'off'} label="permit" />
      <TonB x={X.tout} y={1082} w={250} id="t.seq" t={tm.step} title="TON  STEP TIMER" sub={t.bwActive ? f.stepName[t.bwActive - 1] : 'idle'} />
      <TonB x={X.tout} y={1152} w={250} id="t.auxFb" t={tm.auxFb} title="TON  BLOWER / PUMP FEEDBACK" sub={t.alarms.backwashFault ? 'ABORT' : ''} alarm />
      <Wire pts={el([X.logic + 220, FR(3) + 62], [X.tout, 1109], X.logic + 220)} kind={t.bwActive ? 'on' : 'off'} label="step" />
      <Wire pts={[[X.tout + 250, 1109], [X.out, 1109]]} kind={kv(t.airBlower)} />
      <Wire pts={[[X.tout + 250, 1179], [X.out, 1179]]} kind={kv(t.bwPump)} />
      <Tag x={X.out} y={1092} w={200} io="DO · AB-1" label="Air scour blower" value={t.blowerRunning ? 'RUN' : t.airBlower ? 'START' : 'STOP'} kind={kv(t.airBlower)} id="t.ab" />
      <Tag x={X.out} y={1162} w={200} io="DO · BWP-1" label="Backwash pump" value={t.bwPumpRunning ? 'RUN' : t.bwPump ? 'START' : 'STOP'} kind={kv(t.bwPump)} id="t.bwp" />
      {t.alarms.noFilter && <Xref x={X.out} y={1226} w={200} name="NO FILTER IN SERVICE → intake stop" on id="t.seq" />}
    </svg>
  )
}

/* ============================== PUMP STATION ============================== */

function StationFbd({ s }: { s: S }) {
  const p = s.pumpStation, L = s.logic, tm = p.timers, a = p.alarms
  const permit = !L.pumpInhibit
  return (
    <svg viewBox={`0 0 ${W} 480`} role="img" aria-label="Pump station function block diagram">
      <ArrowDefs />
      <Cols labels={['FIELD INPUTS', 'SIGNAL CONDITIONING', 'TIMERS', 'LOGIC', 'MOTOR SUPERVISION', 'FIELD OUTPUTS']} />
      <Section y={46} w={W} title="TANK T1 FILL — duty / assist with anti-cycling, dry-run and overflow protection" />

      <Tag x={X.in} y={62} w={TW} io="AI · LT-T1" label="Tank T1" value={`${n1(p.tankLevelPct)} %`} kind="analog" id="p.tank" />
      <Wire pts={[[X.in + TW, 79], [X.cond, 79]]} kind="analog" />
      <Wire pts={[[X.in + TW + 14, 79], [X.in + TW + 14, 134], [X.cond, 134]]} kind="analog" />
      <Wire pts={[[X.in + TW + 14, 134], [X.in + TW + 14, 296], [X.cond, 296]]} kind="analog" />
      <Block x={X.cond} y={58} w={TW} h={44} title="HYST  FILL" kind={kv(L.pumpDemand)} id="p.hyDuty">
        <Txt x={X.cond + 8} y={92}>on &lt; {p.tankStart} % · off ≥ {p.tankStop} %</Txt>
      </Block>
      <Block x={X.cond} y={112} w={TW} h={44} title="HYST  ASSIST" kind={kv(L.assistDemand)} id="p.hyAssist">
        <Txt x={X.cond + 8} y={146}>on &lt; {p.assistStart} % · off ≥ {p.assistStop} %</Txt>
      </Block>
      <TonB x={X.tin} y={106} id="p.stagger" t={tm.stagger} title="TON  STAGGER" sub="assist" />
      <Wire pts={[[X.cond + TW, 134], [X.tin, 134]]} kind={kv(L.assistDemand)} />
      <Wire pts={[[X.cond + TW, 80], [X.logic, 80]]} kind={kv(L.pumpDemand)} label="DEMAND" />
      <Wire pts={el([X.tin + TW, 133], [X.logic, 112], X.logic - 20)} kind={kv(tm.stagger.q)} />
      <Block x={X.logic} y={58} w={220} h={76} title="DUTY / ASSIST" sub={p.mode} kind={kv(L.pumpReq.some(Boolean))} id="p.duty">
        <Txt x={X.logic + 8} y={92}>duty PU-{p.duty} · lead PU-{p.lead}</Txt>
        <Txt x={X.logic + 8} y={112}>req PU-1 {L.pumpReq[0] ? '■' : '□'}  PU-2 {L.pumpReq[1] ? '■' : '□'}</Txt>
      </Block>

      <Tag x={X.in} y={208} w={TW} io="AI · LT-R1" label="Clear well R1" value={`${n1(p.reservoirLevelPct)} %`} kind="analog" id="p.res" />
      <Wire pts={[[X.in + TW, 225], [X.cond, 225]]} kind="analog" />
      <Block x={X.cond} y={202} w={TW} h={44} title="HYST  DRY-RUN" kind={kv(a.reservoirLow, true)} id="p.hyRes">
        <Txt x={X.cond + 8} y={236}>trip &lt; 15 % · reset &gt; 30 %</Txt>
      </Block>
      <Block x={X.cond} y={274} w={TW} h={44} title="HYST  OVERFLOW" kind={kv(a.tankHighHigh, true)} id="p.hyHH">
        <Txt x={X.cond + 8} y={308}>trip ≥ 97 % · reset &lt; {p.tankStop} %</Txt>
      </Block>
      <Tag x={X.in} y={352} w={TW} io="AI · PT-PS" label="Discharge" value={`${n1(p.dischargeBar, 2)} bar`} kind="analog" id="p.dis" />
      <Wire pts={[[X.in + TW, 369], [X.tin, 369]]} kind="analog" />
      <Block x={X.tin} y={340} w={TW} h={62} title="CMP·TON·SR  DEAD-HEAD" kind={kv(a.deadHead, true)} id="p.dead">
        <Bar x={X.tin + 10} y={374} w={TW - 20} frac={tfrac(tm.deadHead)} text={`> 5.5 bar: ${ttxt(tm.deadHead)}`} alarm />
        {a.deadHead && <Txt x={X.tin + 120} y={394} c="alarm">LATCHED</Txt>}
      </Block>
      <Xref x={X.tin + 40} y={436} w={150} name={p.qualityOK ? 'QualityOK (dosing)' : 'QUALITY HOLD'} on={p.qualityOK} good id="q.turb" />
      <Block x={X.logic} y={176} w={220} h={176} title="AND  PUMPING PERMIT" kind={permit ? 'on' : 'alarm'} id="p.permit">
        <Dots x={X.logic + 10} y={202} step={21} terms={[
          { label: '¬ E-stop · ¬ mains fail', ok: !a.eStop && !a.powerFail }, { label: '¬ reservoir low', ok: !a.reservoirLow },
          { label: '¬ tank high-high', ok: !a.tankHighHigh }, { label: '¬ dead-head', ok: !a.deadHead },
          { label: 'QualityOK', ok: p.qualityOK }, { label: 'mode ≠ OFF', ok: p.mode !== 'OFF' },
          { label: `available ${L.pumpAvail.map((v, i) => (v ? `PU-${i + 1}` : '')).filter(Boolean).join(' ') || 'none'}`, ok: L.pumpAvail.some(Boolean) }]} />
      </Block>
      <Wire pts={el([X.cond + TW, 224], [X.logic, 224], X.logic - 44)} kind={a.reservoirLow ? 'alarm' : 'off'} />
      <Wire pts={el([X.cond + TW, 296], [X.logic, 266], X.logic - 44)} kind={a.tankHighHigh ? 'alarm' : 'off'} />
      <Wire pts={el([X.tin + TW, 370], [X.logic, 290], X.logic - 30)} kind={a.deadHead ? 'alarm' : 'off'} />
      <Wire pts={el([X.tin + 190, 436], [X.logic, 310], X.logic - 16)} kind={p.qualityOK ? 'on' : 'alarm'} />
      {[0, 1].map(i => {
        const y = 58 + i * 104
        return (
          <g key={i}>
            <Wire pts={el([X.logic + 220, 96], [X.tout, y + 30], X.tout - 26)} kind={kv(L.pumpReq[i])} />
            <Wire pts={el([X.logic + 220, 260], [X.tout, y + 58], X.tout - 14)} kind={permit ? 'on' : 'alarm'} />
            <Block x={X.tout} y={y} w={250} h={88} title={`MOTOR  PU-${i + 1}`} sub={a.pumpFault[i] ? 'FAULT' : p.pumpEnabled[i] ? '' : 'disabled'}
              kind={a.pumpFault[i] ? 'alarm' : kv(p.pumpCmd[i])} id={`p.pu${i + 1}`}>
              <Bar x={X.tout + 10} y={y + 34} w={110} frac={tfrac(tm.minOff[i])} text={`min-off ${ttxt(tm.minOff[i])}`} />
              <Bar x={X.tout + 130} y={y + 34} w={110} frac={tfrac(tm.minRun[i])} text={`min-run ${ttxt(tm.minRun[i])}`} />
              <Bar x={X.tout + 10} y={y + 68} w={230} frac={tfrac(tm.feedback[i])} text={`feedback TON ${ttxt(tm.feedback[i])}`} alarm />
            </Block>
            <Wire pts={[[X.tout + 250, y + 30], [X.out, y + 30]]} kind={kv(p.pumpCmd[i])} />
            <Tag x={X.out} y={y + 13} w={200} io={`DO · PU-${i + 1}`} label="Transfer pump" value={p.pumpRunning[i] ? 'RUN' : p.pumpCmd[i] ? 'START' : 'STOP'}
              kind={a.pumpFault[i] ? 'alarm' : kv(p.pumpCmd[i])} id={`p.pu${i + 1}.do`} />
          </g>
        )
      })}
      <text x={X.out} y={284} className="bsub">station flow {n1(p.flowM3h, 0)} m³/h → tank T1</text>
    </svg>
  )
}

/* =========================== DOSING AND QUALITY ========================== */

function QualityFbd({ s }: { s: S }) {
  const q = s.quality, L = s.logic, tm = L.timers, a = q.alarms
  const doseKind: Kind = q.doseMgL > 0 ? 'analog' : 'off'
  return (
    <svg viewBox={`0 0 ${W} ${690 + (q.clDmaMgL.length - 3) * 62}`} role="img" aria-label="Dosing and quality function block diagram">
      <ArrowDefs />
      <Cols labels={['FIELD INPUTS', 'SIGNAL CONDITIONING', 'CONTROL', 'OUTPUT LOGIC', 'PROTECTION', 'FIELD OUTPUTS']} />
      <Section y={46} w={W} title="① CHLORINE RESIDUAL — flow-paced feed-forward + PI trim" />

      <Tag x={X.in} y={62} w={TW} io="AI · FT-PS" label="Station flow" value={`${n1(s.pumpStation.flowM3h, 0)} m³/h`} kind="analog" id="q.flow" />
      <Wire pts={[[X.in + TW, 79], [X.cond, 79]]} kind="analog" />
      <TonB x={X.cond} y={56} id="q.prove" t={tm.flowProve} title="CMP+TON  FLOW PROVEN" sub="> 5" />
      <Tag x={X.in} y={142} w={TW} io="AI · AIT-CL" label="Free chlorine" value={a.analyzer[0] ? 'FAULT' : `${n1(q.clPlantMgL, 2)} mg/L`} kind={a.analyzer[0] ? 'alarm' : 'analog'} id="q.cl" />
      <Wire pts={[[X.in + TW, 159], [X.cond, 159]]} kind="analog" />
      <Block x={X.cond} y={136} w={TW} h={46} title="RANGE·SR  PLAUSIBLE" kind={a.analyzer[0] ? 'alarm' : 'on'} id="q.range">
        <Txt x={X.cond + 8} y={170}>0 … 5 mg/L {a.analyzer[0] ? '→ FAULT' : '✓'}</Txt>
      </Block>
      <Wire pts={el([X.cond + TW, 83], [X.tin, 92], X.tin - 20)} kind={kv(q.flowProven)} />
      <Wire pts={el([X.cond + TW, 150], [X.tin, 112], X.tin - 32)} kind={a.analyzer[0] ? 'alarm' : 'off'} />
      <Block x={X.tin} y={56} w={TW} h={84} title="OR  PI HOLD" kind={kv(L.doseHold)} id="q.hold">
        <Dots x={X.tin + 10} y={80} step={19} terms={[{ label: '¬ analyzer fault', ok: !a.analyzer[0] }, { label: 'flow proven', ok: q.flowProven }, { label: 'mode = AUTO', ok: q.mode === 'AUTO' }]} />
      </Block>
      <Wire pts={[[X.cond + TW, 172], [X.cond + TW + 10, 172], [X.cond + TW + 10, 200], [X.tin, 200]]} kind="analog" label="PV" />
      <Wire pts={[[X.tin + 95, 140], [X.tin + 95, 160]]} kind={kv(L.doseHold)} />
      <Block x={X.tin} y={160} w={TW} h={80} title="PI  TRIM" sub="Kp 0.6 · Ti 300 s" kind="analog" id="q.pi">
        <Txt x={X.tin + 8} y={194}>SP {n1(q.clSetMgL, 2)} − PV = <tspan className="analog">{n1(L.clError, 2)}</tspan></Txt>
        <Txt x={X.tin + 8} y={212}>∫ {n1(L.integral, 3)} · trim <tspan className="analog">{n1(q.trimMgL, 2)}</tspan></Txt>
      </Block>
      <Wire pts={el([X.tin + TW, 200], [X.logic, 112])} kind="analog" label="trim" />
      <Block x={X.logic} y={56} w={220} h={126} title="ADD·SEL·LIMIT·AND  DOSE" sub={q.mode} kind={doseKind} id="q.sum">
        <Txt x={X.logic + 8} y={92}>{q.mode === 'AUTO' ? `0.90 FF + ${n1(q.trimMgL, 2)} trim` : q.mode === 'MANUAL' ? 'MANUAL operator dose' : 'OFF → 0'}</Txt>
        <Dots x={X.logic + 10} y={112} step={19} terms={[{ label: 'flow proven', ok: q.flowProven }, { label: '¬ overdose', ok: !a.overdose }, { label: '¬ E-stop', ok: !s.pumpStation.alarms.eStop }]} />
        <Txt x={X.logic + 8} y={174}>set point <tspan className="analog">{n1(q.doseMgL, 2)} mg/L</tspan></Txt>
      </Block>
      <Wire pts={[[X.logic + 220, 79], [X.out, 79]]} kind={doseKind} />
      <Tag x={X.out} y={62} w={200} io="AO · DP-1" label="Hypochlorite pump" value={`${n1(q.doseMgL, 2)} mg/L`} kind={doseKind} id="q.dp1" />
      <Wire pts={[[X.cond + TW + 10, 200], [X.cond + TW + 10, 270], [X.tout, 270]]} kind="analog" arrow />
      <Block x={X.tout} y={232} w={250} h={70} title="CMP·TON·SR  OVERDOSE" kind={kv(a.overdose, true)} id="q.od">
        <Bar x={X.tout + 10} y={268} w={230} frac={tfrac(tm.overdose)} text={`Cl > 2.5 mg/L: ${ttxt(tm.overdose)}`} alarm />
        {a.overdose && <Txt x={X.tout + 130} y={294} c="alarm">LATCHED</Txt>}
      </Block>
      <Wire pts={el([X.tout + 125, 232], [X.logic + 220, 150], X.tout + 125)} kind={kv(a.overdose, true)} />

      <Section y={346} w={W} title="② QUALITY PERMIT — no dirty water into the tank (QualityOK → pump station)" />
      <Tag x={X.in} y={366} w={TW} io="AI · AIT-TU" label="Filtered water" value={`${n1(q.turbPlantNtu, 2)} NTU`} kind="analog" id="q.turbAI" />
      <Wire pts={[[X.in + TW, 383], [X.tin, 383]]} kind="analog" />
      <Block x={X.tin} y={360} w={TW} h={86} title="TON·TON·SR  TURBIDITY" kind={kv(a.plantTurbidity, true)} id="q.turb">
        <Bar x={X.tin + 10} y={390} w={TW - 20} frac={tfrac(tm.turb)} text={`set > 1 NTU: ${ttxt(tm.turb)}`} alarm />
        <Bar x={X.tin + 10} y={424} w={TW - 20} frac={tfrac(tm.turbClear)} text={`clear < 0.7: ${ttxt(tm.turbClear)}`} />
      </Block>
      <Wire pts={[[X.tin + TW, 400], [X.out, 400]]} kind={q.qualityOK ? 'on' : 'alarm'} label={q.qualityOK ? 'QualityOK' : 'QUALITY HOLD'} />
      <Xref x={X.out} y={400} w={200} name={q.qualityOK ? 'QualityOK → PUMP STATION' : 'HOLD → PUMP STATION'} on={q.qualityOK} good id="p.permit" />

      <Section y={484} w={W} title="③ DMA QUALITY ALARMS — on-delay, self-clearing (operator + SPECTRAL quality agent)" />
      {q.clDmaMgL.map((_, i) => {
        const y = 500 + i * 62
        const id = s.network.dmaIds[i] ?? `DMA${i + 1}`
        const any = a.chlorineLow[i] || a.chlorineHigh[i] || a.turbidity[i] || a.ph[i]
        return (
          <g key={i}>
            <Tag x={X.in} y={y + 4} w={TW + 20} io={`AI · ${id}`} label={`Cl ${n1(q.clDmaMgL[i], 2)} · ${n1(q.turbDmaNtu[i], 2)} NTU`} value={`pH ${n1(q.phDma[i])}`} kind="analog" id={`q.dma${i + 1}`} />
            <Wire pts={[[X.in + TW + 20, y + 21], [X.tin, y + 21]]} kind="analog" />
            <Block x={X.tin} y={y} w={440} h={44} title={`CMP×4 · TON×4  ${id}`} kind={any ? 'alarm' : 'on'} id={`q.dma${i + 1}`}>
              <Chips x={X.tin + 200} y={y + 17} items={[
                { t: 'Cl LOW', ok: !a.chlorineLow[i] }, { t: 'Cl HIGH', ok: !a.chlorineHigh[i] }, { t: 'TURB', ok: !a.turbidity[i] }, { t: 'pH', ok: !a.ph[i] }]} />
              <text x={X.tin + 200} y={y + 36} className="bsub">0.2–2.0 mg/L · 1 NTU · pH 6.5–8.5</text>
            </Block>
            <Wire pts={[[X.tin + 440, y + 22], [X.out, y + 22]]} kind={any ? 'alarm' : 'off'} />
            <Xref x={X.out} y={y + 22} w={200} name={any ? `${id} QUALITY ALARM` : `${id} quality OK`} on={any} id={`q.dma${i + 1}`} />
          </g>
        )
      })}
    </svg>
  )
}

/* ============================ NETWORK + SPECTRAL ========================== */

function NetworkFbd({ s }: { s: S }) {
  const n = s.network, L = s.logic, tm = L.timers
  const m = n.dmaIds.length, off = (m - 3) * 112          // rows follow the loaded topology
  const VY = (k2: number) => 446 + off + k2 * 56
  const dv = demoValve()
  const mb = mailboxTerms(s, dv)
  const mbOk = mb.every(t => t.v)
  const H = Math.max(790 + off, VY(n.valves.length - 1) + 70)
  return (
    <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-label="Network and SPECTRAL write path function block diagram">
      <ArrowDefs />
      <Cols labels={['FIELD INPUTS', 'SIGNAL CONDITIONING', 'DETECTION', 'LEAKAGE', 'VALVE FUNCTION BLOCKS', 'FIELD OUTPUTS']} />
      <Section y={46} w={W} title="① DMA SUPERVISION — burst, low pressure, minimum night flow" />
      <TonB x={X.tout} y={60} w={250} id="n.arm" t={tm.arm} title="TON  BURST DETECTION ARMED" sub={L.armed ? 'armed' : 'settling'} />
      {n.dmaIds.map((id, i) => {
        const y = 66 + i * 112
        const b = n.baselineM3h[i]
        const thr = b == null ? NaN : 1.3 * b + 20
        return (
          <g key={i}>
            <Tag x={X.in} y={y} w={TW} io={`AI · FT-${id}`} label="Inlet flow" value={`${n1(n.dmaFlowM3h[i], 0)} m³/h`} kind="analog" id={`n.q${i + 1}`} />
            <Tag x={X.in} y={y + 52} w={TW} io={`AI · PT-${id}`} label="Critical node" value={n.alarms.pressureSensor[i] ? 'FAULT' : `${n1(n.dmaPressureBar[i], 2)} bar`}
              kind={n.alarms.pressureSensor[i] ? 'alarm' : 'analog'} id={`n.p${i + 1}`} />
            <Wire pts={[[X.in + TW, y + 17], [X.cond, y + 17]]} kind="analog" />
            <Block x={X.cond} y={y - 4} w={TW} h={44} title="EWMA  BASELINE" kind="analog" id={`n.base${i + 1}`}>
              <Txt x={X.cond + 8} y={y + 30}>{b == null ? 'initialising' : `${n1(b, 0)} m³/h · thr ${n1(thr, 0)}`}</Txt>
            </Block>
            <Wire pts={[[X.cond + TW, y + 17], [X.tin, y + 17]]} kind="analog" />
            <Block x={X.tin} y={y - 4} w={TW} h={50} title="CMP·TON·SR  BURST" kind={kv(n.alarms.burst[i], true)} id={`n.burst${i + 1}`}>
              <Bar x={X.tin + 10} y={y + 30} w={TW - 20} frac={tfrac(tm.burst[i])} text={n.alarms.burst[i] ? 'LATCHED' : `Q > thr: ${ttxt(tm.burst[i])}`} alarm />
            </Block>
            <Wire pts={[[X.in + TW, y + 69], [X.tin, y + 69]]} kind="analog" />
            <Block x={X.tin} y={y + 52} w={TW} h={50} title="CMP+TON  LOW PRESSURE" kind={kv(n.alarms.lowPressure[i], true)} id={`n.low${i + 1}`}>
              <Bar x={X.tin + 10} y={y + 86} w={TW - 20} frac={tfrac(tm.lowPress[i])} text={`P < 1.5 bar: ${ttxt(tm.lowPress[i])}`} alarm />
            </Block>
            <Xref x={X.logic - 22} y={y + 26} w={70} name={`FT-${id}`} on state="analog" id={`n.q${i + 1}`} />
            <Wire pts={[[X.logic + 48, y + 26], [X.logic + 62, y + 26]]} kind="analog" />
            <Block x={X.logic + 62} y={y + 4} w={190} h={44} title="INTEGRATE  NIGHT FLOW" kind={kv(n.alarms.nightFlow[i], true)} id={`n.mnf${i + 1}`}>
              <Txt x={X.logic + 70} y={y + 38}>02–04 h {L.mnfWindow ? '● ' : ''}avg {n.mnfM3h[i] == null ? '—' : n1(n.mnfM3h[i] as number, 0)} / {n.mnfLimitM3h[i]} m³/h</Txt>
            </Block>
            <Chips x={X.logic + 62} y={y + 72} items={[
              { t: 'BURST', ok: !n.alarms.burst[i] }, { t: 'LOW P', ok: !n.alarms.lowPressure[i] }, { t: 'NIGHT', ok: !n.alarms.nightFlow[i] }, { t: 'PT OK', ok: !n.alarms.pressureSensor[i] }]} />
          </g>
        )
      })}

      <Section y={404 + off} w={W} title="② SPECTRAL WRITE PATH — every remote command is checked by the PLC (final enforcer)" />
      <Tag x={X.in} y={430 + off} w={TW} io="LINK · SPECTRAL" label="Safety Gateway" value={n.linkAlive ? 'ALIVE' : 'LOST'} kind={n.linkAlive ? 'on' : n.alarms.linkLost ? 'alarm' : 'off'} id="n.link" />
      <Wire pts={[[X.in + TW, 447 + off], [X.tin, 447 + off]]} kind={n.linkAlive ? 'on' : 'off'} label="remoteValve" />
      <TonB x={X.cond} y={530 + off} id="n.gap" t={tm.gap} title="OR+TON  BUSY / GAP" sub={L.busy ? 'BUSY' : 'free'} />
      <Wire pts={[[X.cond + TW, 557 + off], [X.tin, 557 + off]]} kind={L.busy ? 'alarm' : 'on'} />
      <Block x={X.tin} y={430 + off} w={TW + 30} h={196} title="AND (ordered)  MAILBOX" sub={`${n.valves[dv]?.id ?? '—'} · Mode 5`} kind={mbOk ? 'on' : 'off'} id="n.mailbox">
        <Dots x={X.tin + 10} y={454 + off} step={20} terms={mb.map(t => ({
          ok: t.v, label: t.label.replace('Mode 5: ', 'M5: ').replace(' (granted on the HMI)', '').replace('OperatorApproved (4) or ClosedLoop (5)', '4 or 5').replace(' (no travel fault)', '').slice(0, 30) }))} />
      </Block>
      <text x={X.tin} y={646 + off} className="bsub">last refusal: {n.lastReject || '—'}</text>
      <text x={X.tin} y={662 + off} className="bsub">Mode 5 active {n.closedLoopActive}/{n.maxClosedLoopActive} · reverts {n.revertCount}</text>
      <Wire pts={[[X.tin + TW + 30, 466 + off], [X.tout - 30, 466 + off], [X.tout - 30, VY(n.valves.length - 1) + 20]]} kind={mbOk ? 'on' : 'off'} arrow={false} />
      {n.valves.map((v, k2) => {
        const y = VY(k2)
        const kind: Kind = v.fault ? 'alarm' : v.revertPending ? 'analog' : v.cmdOpen ? 'on' : 'off'
        return (
          <g key={k2}>
            <Wire pts={[[X.tout - 30, y + 20], [X.tout, y + 20]]} kind={v.authority === 'REMOTE' ? 'on' : 'off'} />
            <Block x={X.tout} y={y} w={250} h={46} title={`VALVE  ${v.id}`} sub={v.authority} kind={kind} id={`n.v${k2 + 1}`}>
              {v.revertPending
                ? <Bar x={X.tout + 10} y={y + 32} w={150} frac={tfrac(tm.revert[k2])} text={`revert in ${n1(v.revertRemainingS, 0)} s`} />
                : <Txt x={X.tout + 8} y={y + 36}>{v.source}{v.moving ? ' · moving' : ''}{v.closedLoopAllowed ? ' · M5 env' : ''}</Txt>}
            </Block>
            <Wire pts={[[X.tout + 250, y + 20], [X.out, y + 20]]} kind={kind} />
            <Tag x={X.out} y={y + 3} w={200} io={`DO · ${v.id}`} label={v.fault ? 'TRAVEL FAULT' : v.moving ? 'moving' : v.open ? 'open (ZSO)' : v.closed ? 'closed (ZSC)' : '—'}
              value={`${n1(v.positionPct, 0)} %`} kind={kind} id={`n.v${k2 + 1}.do`} />
          </g>
        )
      })}
    </svg>
  )
}

/* --------------------------- plain-language why -------------------------- */

type Line = { sev: 'ok' | 'info' | 'warn' | 'alarm'; text: string }

function Explain({ s, prog }: { s: S; prog: Prog }) {
  const lines: Line[] = []
  let structure: string[] = []
  let file = ''
  if (prog === 'treat') {
    const t = s.treatment, a = t.alarms, f = t.filters
    file = 'TreatmentPlantController.m'
    if (a.eStop) lines.push({ sev: 'alarm', text: 'E-STOP → intake pumps, coagulant, blow-down and any backwash stopped.' })
    if (a.powerFail) lines.push({ sev: 'alarm', text: 'Mains failure → treatment works stopped; the clear well carries the town.' })
    if (t.mode !== 'AUTO') lines.push({ sev: t.mode === 'OFF' ? 'warn' : 'info', text: `Treatment mode ${t.mode}${t.mode === 'MANUAL' ? ' → intake and coagulant follow operator commands; interlocks stay active' : ' → no production'}.` })
    if (a.rawHigh) lines.push({ sev: 'alarm', text: `RIVER EVENT: raw turbidity ${n1(t.rawTurbNtu, 0)} NTU stayed above ${t.rawStop} NTU → intake stopped. It restarts by itself after ${mmss(t.timers.rawClear.pt)} below ${t.rawResume} NTU (now ${ttxt(t.timers.rawClear)}).` })
    else if (t.timers.rawHigh.et > 0) lines.push({ sev: 'warn', text: `Raw turbidity ${n1(t.rawTurbNtu, 0)} NTU above ${t.rawStop} NTU — the intake stops if it lasts (${ttxt(t.timers.rawHigh)}).` })
    if (a.rawAnalyzer) lines.push({ sev: 'alarm', text: 'Raw-water analyzer fault → coagulant dose held at the last good value.' })
    a.intakeFault.forEach((x, i) => { if (x) lines.push({ sev: 'alarm', text: `IP-${i + 1} FAULT: commanded but no running feedback → standby pump takes over. Reset alarms after repair.` }) })
    const run = t.intakeCmd.map((c, i) => (c ? `IP-${i + 1}` : '')).filter(Boolean)
    if (run.length) lines.push({ sev: 'ok', text: `Intake ${run.join(' + ')} running, ${n1(t.rawFlowM3h, 0)} m³/h: clear well ${n1(t.clearWellPct)} % — stops at ${t.cwStop} %${run.length > 1 ? `, assist leaves at ${t.cwAssistStop} %` : ''}.` })
    else if (t.mode === 'AUTO' && !t.logic.inhibit) lines.push({ sev: 'info', text: `Intake idle: clear well ${n1(t.clearWellPct)} % — restarts below ${t.cwStart} %${t.logic.demand ? ' (waiting for the min-off timer)' : ''}.` })
    if (t.coagDoseMgL > 0) lines.push({ sev: 'ok', text: `Coagulant ${n1(t.coagDoseMgL)} mg/L (= ${t.coagA} + ${t.coagB} × ${n1(t.rawTurbNtu, 0)} NTU) → settled water ${n1(t.settledTurbNtu, 2)} NTU.` })
    if (a.coagFault) lines.push({ sev: 'alarm', text: 'COAGULANT PUMP FAULT → no flocculation; settled water and filters will degrade.' })
    if (a.settledHigh) lines.push({ sev: 'warn', text: `Settled water ${n1(t.settledTurbNtu, 2)} NTU > 3 NTU — check the coagulant dose and the sludge blankets.` })
    t.blowDown.forEach((b, i) => { if (b) lines.push({ sev: 'info', text: `CL-${i + 1} blow-down open (${t.sludgeExtra[i] ? `blanket ${n1(t.sludgePct[i], 0)} % > ${t.sludgeBlowOn} %` : `timed, ${ttxt(t.timers.blow[i])}`}).` }) })
    a.sludgeHigh.forEach((b, i) => { if (b) lines.push({ sev: 'alarm', text: `CL-${i + 1} sludge blanket ${n1(t.sludgePct[i], 0)} % ≥ ${t.sludgeHigh} % — floc carry-over to the filters.` }) })
    if (t.bwActive) {
      const i = t.bwActive - 1
      lines.push({ sev: 'ok', text: `BACKWASH F${t.bwActive}: step ${f.step[i]} ${f.stepName[i]} (${ttxt(t.timers.step)}). The other ${f.step.filter(x => x === 0).length} filters carry the flow.` })
    }
    if (t.bwBlocked) lines.push({ sev: 'warn', text: `A filter is waiting for backwash — permissive missing: ${t.clearWellPct <= t.cwMinBackwash ? `clear well ${n1(t.clearWellPct)} % ≤ ${t.cwMinBackwash} %` : f.step.filter(x => x === 0).length - 1 < t.minInService ? 'too few filters would stay in service' : 'see AND WASH PERMIT'}.` })
    if (a.backwashFault) lines.push({ sev: 'alarm', text: 'BACKWASH ABORTED: blower or wash pump did not confirm → filter held out of service until “Reset alarms”.' })
    a.filterHeadLoss.forEach((b, i) => { if (b) lines.push({ sev: 'alarm', text: `F${i + 1} head loss ${n1(f.headLossM[i], 2)} m ≥ ${t.hlHigh} m — filter is clogging.` }) })
    if (a.noFilter) lines.push({ sev: 'alarm', text: 'NO FILTER IN SERVICE → intake stopped (no path for the water).' })
    f.request.forEach((r, i) => { if (r && t.bwActive !== i + 1) lines.push({ sev: 'info', text: `F${i + 1} requests a backwash (HL ${n1(f.headLossM[i], 2)} m, filtrate ${n1(f.turbNtu[i], 2)} NTU).` }) })
    structure = ['Raw water: analyzer plausibility, RAW HIGH stop / resume TONs', 'Intake: clear-well HYSTs, duty rotation, failover, stagger, min-run / min-off, feedback fault',
      'Coagulation: flow proving, jar-test feed-forward, hold on analyzer fault, pump feedback', 'Clarifiers: free-running TON pulse, alternate, sludge HYST, timed blow-down',
      'Filters: HL / turbidity / run-time requests, wash permissives, 4-step sequencer with blower and pump supervision', 'Outputs: filter valves per step, intake, dose, blow-down']
  } else if (prog === 'station') {
    const p = s.pumpStation, a = p.alarms, L = s.logic
    file = 'PumpStationController.m'
    if (a.eStop) lines.push({ sev: 'alarm', text: 'E-STOP → both transfer pumps stopped.' })
    if (a.powerFail) lines.push({ sev: 'alarm', text: 'Mains failure → pumps stopped; the tank feeds the town by gravity.' })
    if (a.reservoirLow) lines.push({ sev: 'alarm', text: `Clear well ${n1(p.reservoirLevelPct)} % < 15 % → dry-run protection; pumps blocked until > 30 %.` })
    if (a.tankHighHigh) lines.push({ sev: 'alarm', text: 'Tank high-high → overflow protection stopped the pumps.' })
    if (a.deadHead) lines.push({ sev: 'alarm', text: `DEAD-HEAD: discharge ${n1(p.dischargeBar, 2)} bar with a pump running → tripped (latched). Open the discharge valve, then reset.` })
    if (!p.qualityOK) lines.push({ sev: 'alarm', text: `QUALITY HOLD from the dosing program (filtered water ${n1(s.quality.turbPlantNtu, 2)} NTU) → no filling until the water is clean again.` })
    a.pumpFault.forEach((x, i) => { if (x) lines.push({ sev: 'alarm', text: `PU-${i + 1} FAULT: no running feedback → standby pump takes over.` }) })
    const run = p.pumpCmd.map((c, i) => (c ? `PU-${i + 1}` : '')).filter(Boolean)
    if (run.length) lines.push({ sev: 'ok', text: `${run.join(' + ')} filling tank T1 (${n1(p.tankLevelPct)} %), ${n1(p.flowM3h, 0)} m³/h — stops at ${p.tankStop} %.` })
    else if (!L.pumpInhibit && p.mode === 'AUTO') lines.push({ sev: 'info', text: `Pumps idle: tank ${n1(p.tankLevelPct)} % — next fill below ${p.tankStart} %.` })
    if (p.mode !== 'AUTO') lines.push({ sev: p.mode === 'OFF' ? 'warn' : 'info', text: `Pump station mode ${p.mode}.` })
    structure = ['Input conditioning: dry-run and overflow HYSTs, dead-head CMP → TON → SR', 'Permit AND (incl. QualityOK from dosing, same scan)', 'Duty / assist selector with rotation and failover, stagger TON',
      'Anti-cycling: min-run / min-off TONs', 'Feedback TON → pump fault latch → outputs']
  } else if (prog === 'quality') {
    const q = s.quality, a = q.alarms, L = s.logic
    file = 'QualityController.m'
    if (q.doseMgL > 0) lines.push({ sev: 'ok', text: `Dosing ${n1(q.doseMgL, 2)} mg/L: residual ${n1(q.clPlantMgL, 2)} mg/L vs set point ${n1(q.clSetMgL, 2)} (trim ${n1(q.trimMgL, 2)}).` })
    if (!q.flowProven) lines.push({ sev: 'info', text: 'No proven flow → dose 0 (no chlorine into a dead pipe); PI held.' })
    if (a.analyzer[0]) lines.push({ sev: 'alarm', text: 'Chlorine analyzer fault → PI held: dose = feed-forward + last trim (keep disinfecting).' })
    if (a.overdose) lines.push({ sev: 'alarm', text: 'OVERDOSE latched → dosing stopped until “Reset alarms”.' })
    if (a.plantTurbidity) lines.push({ sev: 'alarm', text: `Filtered water ${n1(q.turbPlantNtu, 2)} NTU > 1 NTU → QualityOK withdrawn: the pump station stops filling. Clears after ${mmss(L.timers.turbClear.pt)} below 0.7 NTU.` })
    else lines.push({ sev: 'ok', text: `Filtered water ${n1(q.turbPlantNtu, 2)} NTU → QualityOK to the pump station.` })
    for (const i of q.clDmaMgL.keys()) {
      const w = [a.chlorineLow[i] && 'chlorine low', a.chlorineHigh[i] && 'chlorine high', a.turbidity[i] && 'turbidity', a.ph[i] && 'pH'].filter(Boolean)
      if (w.length) lines.push({ sev: 'warn', text: `${s.network.dmaIds[i]}: ${w.join(', ')}.` })
    }
    structure = ['Analyzer plausibility (RANGE → SR)', 'Flow proving TON', 'PI trim with anti-windup, hold OR', 'Feed-forward + trim → mode select → limit → interlock AND → AO',
      'Overdose CMP → TON → SR', 'QualityOK set / reset TONs → pump-station permit', 'DMA alarms: CMP + TON, self-clearing']
  } else {
    const n = s.network, L = s.logic
    file = 'NetworkController.m'
    if (!L.armed) lines.push({ sev: 'info', text: `Burst detection arming (${ttxt(L.timers.arm)}) — baselines settling after start-up.` })
    for (const [i, d] of n.dmaIds.entries()) {
      if (n.alarms.burst[i]) lines.push({ sev: 'alarm', text: `${d} BURST: ${n1(n.dmaFlowM3h[i], 0)} m³/h vs baseline ${n1(n.baselineM3h[i] ?? NaN, 0)} → SPECTRAL proposes the isolation.` })
      if (n.alarms.lowPressure[i]) lines.push({ sev: 'alarm', text: `${d} low pressure ${n1(n.dmaPressureBar[i], 2)} bar.` })
      if (n.alarms.nightFlow[i]) lines.push({ sev: 'warn', text: `${d} night flow ${n1(n.mnfM3h[i] ?? NaN, 0)} m³/h above ${n.mnfLimitM3h[i]} → hidden leakage.` })
      if (n.alarms.pressureSensor[i]) lines.push({ sev: 'alarm', text: `${d} pressure transmitter fault (wire break).` })
    }
    lines.push({ sev: n.linkAlive ? 'ok' : 'warn', text: n.linkAlive ? 'SPECTRAL link alive — remote valve requests are checked by the mailbox AND.' : 'SPECTRAL link not alive → every remote write is refused; local control unaffected.' })
    if (n.alarms.linkLost) lines.push({ sev: 'alarm', text: 'LINK LOST while valves are in REMOTE authority.' })
    n.valves.forEach(v => {
      if (v.revertPending) lines.push({ sev: 'info', text: `${v.id}: Mode 5 action by SPECTRAL — reverts in ${n1(v.revertRemainingS, 0)} s unless confirmed.` })
      if (v.fault) lines.push({ sev: 'alarm', text: `${v.id}: travel fault (limit switch not reached).` })
    })
    if (n.lastReject) lines.push({ sev: 'warn', text: `Last refused remote command: ${n.lastReject}.` })
    structure = ['Link supervision (heartbeat)', 'Mode 5 revert timers', 'DMA supervision: PT plausibility, low pressure, EWMA baseline, burst CMP → TON → SR, night flow',
      'Valve travel supervision, one valve at a time', 'Operator command (take-over)', 'SPECTRAL mailbox: ordered checks → valve outputs']
  }
  if (!lines.length) lines.push({ sev: 'ok', text: 'All within limits — nothing to do.' })
  return (
    <div className="fbd-card explain">
      <h3>What the PLC is doing now</h3>
      <ul>{lines.map((l, i) => <li key={i} className={l.sev}>{l.text}</li>)}</ul>
      <h3 style={{ marginTop: 16 }}>Program structure</h3>
      <ol className="prog">{structure.map(x => <li key={x}>{x}</li>)}</ol>
      <small className="text-[11px] text-[var(--sp-text-muted)]">MATLAB: {file} (runs now). Click any block for its live pins and source{prog === 'treat' ? '' : ', including the IEC 61131-3 ST port'}.</small>
    </div>
  )
}
