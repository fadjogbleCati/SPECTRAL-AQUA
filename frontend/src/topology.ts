/* Distribution network topology (schema water-network/1), as the PLC runs it
   (status.network.topology) and as the network configuration page edits it.

   The checks in validate() are the same rules the PLC applies in
   plc-matlab/water_topology_parse.m, so the page can show them while editing;
   the PLC checks again and stays the final judge.                         */

export type ValveKind = 'inlet' | 'boundary' | 'isolation'

export interface DmaDef {
  id: string; name: string
  baseDemand: number    // m3/h at demand pattern factor 1
  elevation: number     // m, critical node above the reservoir datum
  travelH: number       // h, water age from the tank (chlorine decay)
  bgLeak: number        // background leakage coefficient, m3/h per sqrt(m)
  mnfLimit: number      // m3/h, minimum night flow alarm limit
}
export interface ValveDef { id: string; kind: ValveKind; from: string; to: string; normalOpen: boolean }
export interface SegmentDef { id: string; dma: string; share: number }
export interface Topology {
  schema: 'water-network/1'; version: number; name: string; hash?: string
  dmas: DmaDef[]; valves: ValveDef[]; segments: SegmentDef[]
}
export interface Issue { level: 'error' | 'warning'; text: string }

export const LIMITS = { minDmas: 2, maxDmas: 8, minValves: 2, maxValves: 24, maxSegments: 8 }
export const TRUNK = 'TRUNK'

export const RANGES: Record<'baseDemand' | 'elevation' | 'travelH' | 'bgLeak' | 'mnfLimit', [number, number, string, string]> = {
  baseDemand: [1, 500, 'm³/h', 'Base demand'],
  elevation: [-20, 40, 'm', 'Elevation'],
  travelH: [0.1, 24, 'h', 'Water age'],
  bgLeak: [0, 5, '', 'Background leak'],
  mnfLimit: [1, 500, 'm³/h', 'Night-flow limit'],
}

export const KIND_LABEL: Record<ValveKind, string> = {
  inlet: 'DMA inlet (from trunk main)', boundary: 'Boundary (DMA → DMA)', isolation: 'Segment isolation',
}

export const clone = (t: Topology): Topology => JSON.parse(JSON.stringify(t))

/** Same content (name, version and hash ignored)? */
export const sameNetwork = (a?: Topology | null, b?: Topology | null) =>
  !!a && !!b && JSON.stringify([a.dmas, a.valves, a.segments]) === JSON.stringify([b.dmas, b.valves, b.segments])

export const dmaNo = (id: string) => Number(id.replace(/^DMA/, ''))
export const dmaLabel = (t: Topology | undefined, id: string) => {
  const d = t?.dmas.find(x => x.id === id)
  return d && d.name && d.name !== id ? `${id} · ${d.name}` : id
}

// ---- checks (mirror of water_topology_parse.m) --------------------------------------------
export function validate(t: Topology): Issue[] {
  const out: Issue[] = []
  const err = (text: string) => out.push({ level: 'error', text })
  const warn = (text: string) => out.push({ level: 'warning', text })
  const dmaIds = t.dmas.map(d => d.id), segIds = t.segments.map(s => s.id)
  if (t.dmas.length < LIMITS.minDmas || t.dmas.length > LIMITS.maxDmas) err(`A network needs ${LIMITS.minDmas} to ${LIMITS.maxDmas} DMAs.`)
  if (t.valves.length < LIMITS.minValves || t.valves.length > LIMITS.maxValves) err(`A network needs ${LIMITS.minValves} to ${LIMITS.maxValves} valves.`)
  if (t.segments.length > LIMITS.maxSegments) err(`At most ${LIMITS.maxSegments} segments.`)
  if (!t.name.trim()) warn('Give the network a name, so the history is easy to read.')
  const dup = (ids: string[]) => ids.filter((x, i) => ids.indexOf(x) !== i)
  for (const d of t.dmas) {
    if (!/^DMA[1-9]$/.test(d.id)) err(`DMA id "${d.id}": use DMA1 … DMA9.`)
    for (const [k, [lo, hi, , label]] of Object.entries(RANGES)) {
      const v = d[k as keyof typeof RANGES]
      if (!Number.isFinite(v) || v < lo || v > hi) err(`${d.id}: ${label.toLowerCase()} must be between ${lo} and ${hi}.`)
    }
  }
  for (const x of new Set(dup(dmaIds))) err(`DMA id ${x} is used twice.`)
  for (const s of t.segments) {
    if (!/^S-[A-Z0-9-]{1,10}$/.test(s.id)) err(`Segment id "${s.id}": use S-<name> in capitals, e.g. S-17.`)
    if (!dmaIds.includes(s.dma)) err(`Segment ${s.id}: unknown DMA.`)
    if (!(s.share >= 0 && s.share <= 0.8)) err(`Segment ${s.id}: demand share must be between 0 and 80 %.`)
    if (!t.valves.some(v => v.kind === 'isolation' && v.to === s.id)) err(`Segment ${s.id} has no isolation valve.`)
    else if (t.valves.filter(v => v.kind === 'isolation' && v.to === s.id).length === 1)
      warn(`Segment ${s.id} has one isolation valve: closing it cuts off the segment, but a leak cannot be isolated from both ends.`)
  }
  for (const x of new Set(dup(segIds))) err(`Segment id ${x} is used twice.`)
  for (const d of t.dmas) {
    const share = t.segments.filter(s => s.dma === d.id).reduce((a, s) => a + s.share, 0)
    if (share > 0.9) err(`${d.id}: its segments take more than 90 % of its demand.`)
  }
  for (const v of t.valves) {
    if (!/^V-[A-Z0-9-]{1,12}$/.test(v.id)) err(`Valve id "${v.id}": use V-<name> in capitals, e.g. V-ISO-17.`)
    if (v.kind === 'inlet') {
      if (v.from !== TRUNK) err(`${v.id}: an inlet valve is fed from the trunk main.`)
      if (!dmaIds.includes(v.to)) err(`${v.id}: unknown DMA "${v.to}".`)
    } else if (v.kind === 'boundary') {
      if (!dmaIds.includes(v.from) || !dmaIds.includes(v.to)) err(`${v.id}: connect two DMAs.`)
      else if (v.from === v.to) err(`${v.id}: a boundary valve joins two different DMAs.`)
      else if (v.normalOpen) warn(`${v.id} is normally open: ${v.from} and ${v.to} are then no longer metered separately.`)
    } else if (v.kind === 'isolation') {
      const s = t.segments.find(x => x.id === v.to)
      if (!dmaIds.includes(v.from)) err(`${v.id}: unknown DMA "${v.from}".`)
      else if (!s) err(`${v.id}: unknown segment "${v.to}".`)
      else if (s.dma !== v.from) err(`${v.id}: segment ${v.to} is not in ${v.from}.`)
    } else err(`${v.id}: kind must be inlet, boundary or isolation.`)
  }
  for (const x of new Set(dup(t.valves.map(v => v.id)))) err(`Valve id ${x} is used twice.`)
  for (const d of t.dmas) {
    const n = t.valves.filter(v => v.kind === 'inlet' && v.to === d.id).length
    if (n === 0) err(`${d.id} has no metered inlet valve from the trunk main.`)
    if (n > 1) warn(`${d.id} has ${n} inlets: its flow meter reads their sum.`)
  }
  const pairs = t.valves.filter(v => v.kind === 'boundary').map(v => [v.from, v.to].sort().join('↔'))
  for (const p of new Set(dup(pairs))) warn(`More than one boundary valve between ${p}.`)
  return out
}

// ---- editing helpers ------------------------------------------------------------------------
export function uniqueId(base: string, taken: string[]) {
  if (!taken.includes(base)) return base
  for (let k = 2; ; k++) if (!taken.includes(`${base}-${k}`)) return `${base}-${k}`
}

export function addDma(t: Topology): Topology {
  const n = [1, 2, 3, 4, 5, 6, 7, 8, 9].find(k => !t.dmas.some(d => d.id === `DMA${k}`))
  if (!n || t.dmas.length >= LIMITS.maxDmas) return t
  const id = `DMA${n}`
  const c = clone(t)
  c.dmas.push({ id, name: `Area ${n}`, baseDemand: 40, elevation: 2, travelH: 2, bgLeak: 0.3, mnfLimit: 16 })
  c.valves.push({ id: uniqueId(`V-DMA${n}`, c.valves.map(v => v.id)), kind: 'inlet', from: TRUNK, to: id, normalOpen: true })
  return c
}

export function removeDma(t: Topology, id: string): Topology {
  const c = clone(t)
  const segs = c.segments.filter(s => s.dma === id).map(s => s.id)
  c.dmas = c.dmas.filter(d => d.id !== id)
  c.segments = c.segments.filter(s => s.dma !== id)
  c.valves = c.valves.filter(v => v.from !== id && v.to !== id && !segs.includes(v.to))
  return c
}

export function addBoundary(t: Topology, from: string, to: string): Topology {
  const c = clone(t)
  const id = uniqueId(`V-BND-${dmaNo(from)}${dmaNo(to)}`, c.valves.map(v => v.id))
  c.valves.push({ id, kind: 'boundary', from, to, normalOpen: false })
  return c
}

export function addSegment(t: Topology, dma: string): Topology {
  const c = clone(t)
  let k = dmaNo(dma) * 10
  while (c.segments.some(s => s.id === `S-${k}`)) k++
  const id = `S-${k}`
  c.segments.push({ id, dma, share: 0.1 })
  const taken = c.valves.map(v => v.id)
  const a = uniqueId(`V-ISO-${k}A`, taken), b = uniqueId(`V-ISO-${k}B`, [...taken, a])
  c.valves.push({ id: a, kind: 'isolation', from: dma, to: id, normalOpen: true },
                { id: b, kind: 'isolation', from: dma, to: id, normalOpen: true })
  return c
}

export function removeSegment(t: Topology, id: string): Topology {
  const c = clone(t)
  c.segments = c.segments.filter(s => s.id !== id)
  c.valves = c.valves.filter(v => !(v.kind === 'isolation' && v.to === id))
  return c
}

/** Rename a segment and keep its isolation valves pointing at it. */
export function renameSegment(t: Topology, from: string, to: string): Topology {
  const c = clone(t)
  c.segments.forEach(s => { if (s.id === from) s.id = to })
  c.valves.forEach(v => { if (v.kind === 'isolation' && v.to === from) v.to = to })
  return c
}

/** Move a DMA up or down in the list (the order of the PLC arrays and of the diagram). */
export function moveDma(t: Topology, id: string, dir: -1 | 1): Topology {
  const c = clone(t)
  const i = c.dmas.findIndex(d => d.id === id), j = i + dir
  if (i < 0 || j < 0 || j >= c.dmas.length) return t
  ;[c.dmas[i], c.dmas[j]] = [c.dmas[j], c.dmas[i]]
  return c
}

// ---- diagram layout (shared by the live schematic and the configuration preview) -------------
export const GEO = { trunkX: 470, valveX: 525, boxX: 580, boxW: 220, boxH: 74, top: 43, gap: 46, segStep: 52, laneX0: 860, laneStep: 100 }

export interface SegGeo { id: string; y: number; xa: number; xb: number; valves: { id: string; x: number }[] }
export interface RowGeo { id: string; idx: number; y: number; mid: number; bottom: number; segs: SegGeo[]; inlets: { id: string; y: number }[] }
export interface LaneGeo { id: string; x: number; y1: number; y2: number; from: string; to: string }
export interface NetGeo { rows: RowGeo[]; lanes: LaneGeo[]; width: number; height: number; trunkBottom: number }

export function layoutNetwork(t: Topology, minHeight = 450): NetGeo {
  const rows: RowGeo[] = []
  let y = GEO.top
  t.dmas.forEach((d, idx) => {
    const segs = t.segments.filter(s => s.dma === d.id)
    const inl = t.valves.filter(v => v.kind === 'inlet' && v.to === d.id)
    const mid = y + GEO.boxH / 2
    const inlets = inl.map((v, k) => ({ id: v.id, y: mid + (k - (inl.length - 1) / 2) * 24 }))
    const bottom = y + GEO.boxH
    const sg: SegGeo[] = segs.map((s, k) => {
      const sy = bottom + GEO.segStep * (k + 1)
      const xa = GEO.boxX + 40 - 14 * k, xb = GEO.boxX + GEO.boxW - 10
      const vs = t.valves.filter(v => v.kind === 'isolation' && v.to === s.id)
      const lo = xa + 40, hi = xb - 40
      return { id: s.id, y: sy, xa, xb, valves: vs.map((v, j) => ({ id: v.id, x: vs.length === 1 ? (lo + hi) / 2 : lo + (hi - lo) * j / (vs.length - 1) })) }
    })
    rows.push({ id: d.id, idx, y, mid, bottom, segs: sg, inlets })
    y = bottom + (segs.length ? GEO.segStep * segs.length + 36 : 0) + GEO.gap
  })
  // boundary valves: vertical lanes right of the DMA boxes, greedy so spans do not overlap
  const used: { y1: number; y2: number }[][] = []
  const ports: Record<string, number> = {}
  const port = (id: string) => {
    const r = rows.find(x => x.id === id)
    if (!r) return GEO.top
    const k = ports[id] = (ports[id] ?? -1) + 1
    return r.y + 14 + (k % 4) * 15
  }
  const lanes: LaneGeo[] = t.valves.filter(v => v.kind === 'boundary').map(v => {
    const y1 = port(v.from), y2 = port(v.to)
    const lo = Math.min(y1, y2), hi = Math.max(y1, y2)
    let lane = used.findIndex(l => l.every(s => hi < s.y1 - 6 || lo > s.y2 + 6))
    if (lane < 0) { used.push([]); lane = used.length - 1 }
    used[lane].push({ y1: lo, y2: hi })
    return { id: v.id, x: GEO.laneX0 + GEO.laneStep * lane, y1, y2, from: v.from, to: v.to }
  })
  const width = Math.max(1000, GEO.laneX0 + GEO.laneStep * used.length + 140)
  const trunkBottom = rows.length ? Math.max(...rows.map(r => Math.max(...r.inlets.map(i => i.y), r.mid))) : GEO.top
  return { rows, lanes, width, height: Math.max(minHeight, y), trunkBottom }
}
