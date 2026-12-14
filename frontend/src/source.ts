/* =========================================================================
   Real PLC source, bundled at build time from ../plc-matlab/*.m and *.st.
   The drill-down panel shows excerpts cut out of these files by text
   anchors, so the HMI always shows the code that actually runs - if an
   anchor disappears after an edit, the panel says so instead of lying.
   ========================================================================= */

const RAW = import.meta.glob(['../../plc-matlab/*.{m,st}', '!../../plc-matlab/test_*.m'], { query: '?raw', import: 'default', eager: true }) as Record<string, string>

const FILES: Record<string, string[]> = {}
for (const [path, text] of Object.entries(RAW)) FILES[path.split('/').pop()!] = text.replace(/\r/g, '').split('\n')

/** Excerpt of a source file.
 *  from : text contained in the first line (first match at/after `after`)
 *  to   : text contained in the line that ENDS the excerpt (exclusive)
 *  n    : or a fixed number of lines (default 1 when `to` is absent)
 *  after: start searching after the first line containing this text      */
export interface SrcRef { file: string; from: string; to?: string; n?: number; after?: string; note?: string }

export interface Excerpt { file: string; start: number; lines: string[]; note?: string; missing?: string }

export function excerpt(r: SrcRef): Excerpt {
  const f = FILES[r.file]
  if (!f) return { file: r.file, start: 0, lines: [], missing: `file ${r.file} not bundled` }
  let i0 = 0
  if (r.after) {
    const a = f.findIndex(l => l.includes(r.after!))
    if (a >= 0) i0 = a + 1
  }
  const s = f.findIndex((l, i) => i >= i0 && l.includes(r.from))
  if (s < 0) return { file: r.file, start: 0, lines: [], missing: `anchor “${r.from}” not found — source changed?` }
  let e = s + (r.n ?? 1)
  if (r.to) {
    const t = f.findIndex((l, i) => i > s && l.includes(r.to!))
    e = t < 0 ? Math.min(f.length, s + 40) : t
  }
  // trim trailing blank lines
  while (e > s + 1 && !f[e - 1].trim()) e--
  return { file: r.file, start: s + 1, lines: f.slice(s, e), note: r.note }
}

export const sourceFiles = () => Object.keys(FILES)
