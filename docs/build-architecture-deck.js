const pptxgen = require("pptxgenjs");
const { applyTheme } = require("C:/Users/arg/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/local-agent-mode-sessions/skills-plugin/2850f770-50b5-4f2e-b281-09776b459dcb/954a20fe-41d4-48f5-ad3e-9ed1772b5da7/skills/pptx/scripts/apply_theme.js");

const OUT = process.argv[2];
const THEME = {
  name: "SPECTRAL Water",
  headFontFace: "Cambria",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "0F2A3D", lt1: "FFFFFF", dk2: "0B3C5D", lt2: "EAF4F4",
    accent1: "1B998B", accent2: "2E6F95", accent3: "7B5EA7",
    accent4: "E08E2B", accent5: "D1495B", accent6: "6F8796",
    hlink: "1B998B", folHlink: "7B5EA7",
  },
};
const HEX = THEME.colors;

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.333 x 7.5
pres.title = "SPECTRAL-Water: adaptive digital twin architecture";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;
const S = pres.shapes;

// ---------- layouts ----------
pres.defineSlideMaster({
  title: "Title dark",
  background: { color: C.text2 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.8, y: 2.3, w: 11.7, h: 1.6, fontSize: 44, bold: true, color: C.background1, valign: "bottom", align: "left" }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.8, y: 4.05, w: 11.7, h: 1.4, fontSize: 20, color: C.background2, valign: "top" }, text: "" } },
  ],
});
pres.defineSlideMaster({
  title: "Title only",
  background: { color: C.background1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.5, y: 0.3, w: 12.33, h: 0.7, fontSize: 32, bold: true, color: C.text2, valign: "middle", align: "left", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.5, y: 1.0, w: 12.33, h: 0.42, fontSize: 15, color: C.accent6, valign: "top", margin: 0 }, text: "" } },
    { text: { text: "SPECTRAL-Water · architecture draft · 14 Dec 2026", options: { x: 0.5, y: 7.05, w: 8, h: 0.3, fontSize: 10, color: C.accent6, margin: 0 } } },
  ],
  slideNumber: { x: 12.33, y: 7.05, w: 0.5, h: 0.3, fontSize: 10, color: C.accent6, align: "right" },
});

// ---------- helpers ----------
function box(slide, name, x, y, w, h, text, color, opt = {}) {
  slide.addText(text, {
    shape: S.ROUNDED_RECTANGLE, rectRadius: 0.08, x, y, w, h, objectName: name, isTextBox: true,
    fill: { color, transparency: opt.solid ? 0 : (opt.tint ?? 85) },
    line: { color, width: opt.lineW ?? 1, dashType: opt.dash || "solid" },
    fontSize: opt.fs ?? 11, color: opt.solid ? C.background1 : C.text1, bold: opt.bold ?? false,
    align: opt.align || "center", valign: opt.valign || "middle", margin: opt.margin ?? 4,
    fit: "none",
  });
}
function label(slide, name, x, y, w, h, text, opt = {}) {
  slide.addText(text, {
    x, y, w, h, objectName: name, isTextBox: true, margin: 0,
    fontSize: opt.fs ?? 12, bold: opt.bold ?? true, color: opt.color || C.text2,
    align: opt.align || "left", valign: opt.valign || "middle", italic: opt.italic || false,
  });
}
function arrow(slide, name, x1, y1, x2, y2, color, opt = {}) {
  slide.addShape(S.LINE, {
    x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.abs(x2 - x1) || 0.001, h: Math.abs(y2 - y1) || 0.001,
    flipH: x2 < x1, flipV: y2 < y1, objectName: name,
    line: { color, width: opt.w ?? 1.75, dashType: opt.dash || "solid", endArrowType: "triangle", beginArrowType: opt.both ? "triangle" : undefined },
  });
}
function circleNum(slide, name, x, y, d, text, color) {
  slide.addText(text, {
    shape: S.OVAL, x, y, w: d, h: d, objectName: name, isTextBox: true,
    fill: { color }, line: { color }, fontSize: 16, bold: true, color: C.background1, align: "center", valign: "middle", margin: 0,
  });
}
function titled(slide, title, lead) {
  slide.addText(title, { placeholder: "title" });
  if (lead) slide.addText(lead, { placeholder: "body" });
}

// ================= 1. Title =================
pres.addSection({ title: "Overview" });
let s = pres.addSlide({ masterName: "Title dark", sectionTitle: "Overview" });
s.addText("SPECTRAL-Water: an adaptive digital twin for water networks", { placeholder: "title" });
s.addText("Built from scratch on SPECTRAL, with the hydraulic, ML and estimation models in sidecars\nArchitecture for the Global Water Hackathon 2026 brief", { placeholder: "body" });
s.addNotes("Purpose of the meeting: agree the architecture. The twin is a new SPECTRAL domain pack (SPECTRAL-Water) built from scratch on SPECTRAL's stack. Models (WNTR, GNN surrogate, estimator) run as Python sidecars behind SPECTRAL's sidecar pattern.");

// ================= 2. Three layers =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Overview" });
titled(s, "One platform, three layers", "Most of the brief is already in SPECTRAL core; the water pack and three model sidecars are what we build");
const cards = [
  { n: "1", head: "SPECTRAL core: reused", color: C.accent2, items: [
    "DAF ingestion: replay, simulator, OPC-UA",
    "EntityState with units and provenance",
    "Model registry and honesty labels",
    "Shadow mode, drift, uncertainty",
    "Operating modes, Safety Gateway, approvals, audit",
    "AI gateway with cited retrieval, OIDC, TimescaleDB",
  ]},
  { n: "2", head: "Water pack: new, .NET", color: C.accent1, items: [
    "Network-flow execution engine (first continuous-flow engine)",
    "Leak and water-quality detectors",
    "Valve isolation and reroute planner",
    "Agent tools, pages, water profile section",
    "Signal declarations in UCUM units",
  ]},
  { n: "3", head: "Sidecars: new, Python", color: C.accent3, items: [
    "WNTR / EPANET hydraulics and water quality",
    "GNN surrogate with Jacobians",
    "Estimator: EKF / EnKF and leak particle filter",
    "On the SPECTRAL sidecar kit: health, model label on every response, invocation log",
  ]},
];
cards.forEach((c, i) => {
  const x = 0.5 + i * 4.19, y = 1.65, w = 3.95, h = 4.0;
  s.addShape(S.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.1, objectName: `card-${i + 1}`, fill: { color: c.color, transparency: 90 }, line: { color: c.color, width: 1 } });
  circleNum(s, `card-${i + 1}-num`, x + 0.3, y + 0.3, 0.55, c.n, c.color);
  label(s, `card-${i + 1}-head`, x + 1.0, y + 0.3, w - 1.2, 0.55, c.head, { fs: 19, color: c.color });
  s.addText(c.items.map((t, k) => ({ text: t, options: { bullet: true, breakLine: k < c.items.length - 1 } })), {
    x: x + 0.3, y: y + 1.05, w: w - 0.55, h: h - 1.25, objectName: `card-${i + 1}-body`, isTextBox: true,
    fontSize: 14, color: C.text1, valign: "top", paraSpaceAfter: 6, margin: 0,
  });
});
label(s, "tagline", 0.5, 6.0, 12.33, 0.45, "The pack never computes physics; the sidecars never write to the plant.", { fs: 16, italic: true, bold: false, color: C.text2 });
s.addNotes("Core: reused unchanged, neutral already per the restructure plan. Pack: .NET assemblies behind IDomainPack (mirror types until Core.Abstractions 0.1). Sidecars: Python because WNTR and PyTorch Geometric are Python; they compute, they never command.");

// ================= 3. Architecture diagram =================
pres.addSection({ title: "Architecture" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Architecture" });
titled(s, "Architecture", "Data enters through DAF, the pack runs the twin on SPECTRAL core, the sidecars compute the models");

// sources
label(s, "src-head", 0.5, 1.5, 2.0, 0.3, "Data sources", { fs: 12, color: C.accent6 });
const srcs = ["BattLeDIM SCADA\n(L-Town, replay)", "LeakDB scenarios", "WNTR scenario generator\n(leaks, intrusion)", "Utility SCADA\n(OPC-UA, pilot)"];
srcs.forEach((t, i) => {
  const y = 1.9 + i * 0.9;
  box(s, `src-${i + 1}`, 0.5, y, 2.0, 0.7, t, C.accent6, { fs: 11, dash: i === 3 ? "dash" : "solid" });
  arrow(s, `src-${i + 1}-arrow`, 2.5, y + 0.35, 2.85, y + 0.35, HEX.accent6, { w: 1.25 });
});
// DAF
box(s, "daf", 2.85, 1.9, 1.45, 3.4, [
  { text: "DAF", options: { bold: true, fontSize: 16, breakLine: true } },
  { text: "signal bus", options: { bold: true, breakLine: true } },
  { text: " ", options: { breakLine: true } },
  { text: "instance · tag · value · time · quality", options: { breakLine: true } },
  { text: " ", options: { breakLine: true } },
  { text: "UCUM units", options: {} },
], C.accent6, { tint: 75, fs: 11 });

// host container
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.65, y: 1.5, w: 5.35, h: 4.45, rectRadius: 0.08, objectName: "host", fill: { color: C.background2 }, line: { color: C.text2, width: 1.25 } });
label(s, "host-head", 4.8, 1.55, 5.1, 0.32, "SPECTRAL host · .NET 10 · ASP.NET Core · SignalR", { fs: 12, color: C.text2 });
// pack
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.8, y: 1.9, w: 5.05, h: 1.55, rectRadius: 0.06, objectName: "pack", fill: { color: C.background1 }, line: { color: C.accent1, width: 1.25 } });
label(s, "pack-head", 4.92, 1.93, 4.8, 0.3, "Water pack (new)", { fs: 11, color: C.accent1 });
["Network-flow engine\n(5-min step)", "Leak and quality detectors", "Isolation and reroute planner", "Agent tools, pages, profile"].forEach((t, i) => {
  box(s, `pack-${i + 1}`, 4.95 + i * 1.225, 2.25, 1.075, 1.05, t, C.accent1, { fs: 11 });
});
// core
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.8, y: 3.6, w: 5.05, h: 2.2, rectRadius: 0.06, objectName: "core", fill: { color: C.background1 }, line: { color: C.accent2, width: 1.25 } });
label(s, "core-head", 4.92, 3.63, 4.8, 0.3, "SPECTRAL core (reused)", { fs: 11, color: C.accent2 });
const core = ["EntityState and provenance", "Model registry, labels", "Shadow mode and drift", "Uncertainty quantifier",
  "Modes 1-5, Safety Gateway", "Approvals and audit", "AI gateway (cited)", "OIDC, RBAC, write ACL"];
core.forEach((t, i) => {
  const col = i % 4, row = Math.floor(i / 4);
  const isSafety = i === 4;
  box(s, `core-${i + 1}`, 4.95 + col * 1.225, 3.95 + row * 0.9, 1.075, 0.75, t, isSafety ? C.accent4 : C.accent2, { fs: 11 });
});
// sidecars
label(s, "sc-head", 10.35, 1.5, 2.5, 0.3, "Model sidecars (Python, HTTP)", { fs: 12, color: C.accent3 });
const sc = [
  ["WNTR / EPANET", "hydraulics, chlorine, water age, source trace · Physics"],
  ["GNN surrogate", "fast heads and flows, Jacobians, ensemble of 5 · DataDriven"],
  ["Estimator", "EKF / EnKF on roughness and demand, leak particle filter"],
];
sc.forEach((t, i) => {
  const y = 1.9 + i * 1.15;
  box(s, `sc-${i + 1}`, 10.35, y, 2.5, 1.0, [{ text: t[0], options: { bold: true, breakLine: true } }, { text: t[1], options: { fontSize: 10 } }], C.accent3, { fs: 12 });
  arrow(s, `sc-${i + 1}-arrow`, 10.0, y + 0.5, 10.35, y + 0.5, HEX.accent3, { both: true, w: 1.5 });
});
label(s, "sc-note", 10.35, 5.3, 2.5, 0.55, "Sidecar kit: health, model label on every response, invocation log", { fs: 10, bold: false, color: C.accent6, valign: "top" });

// DAF <-> host
arrow(s, "daf-in", 4.3, 2.75, 4.65, 2.75, HEX.accent6, { w: 1.75 });
label(s, "daf-in-lbl", 4.3, 2.35, 0.4, 0.35, "read", { fs: 10, bold: false, color: C.accent6, align: "center" });
arrow(s, "daf-out", 4.65, 4.95, 4.3, 4.95, HEX.accent4, { w: 1.75, dash: "dash" });
label(s, "daf-out-lbl", 4.28, 4.45, 0.42, 0.45, "valve write", { fs: 9, bold: false, color: C.accent4, align: "center" });

// bottom row
box(s, "users", 0.5, 6.15, 3.8, 0.6, "Operator · Engineer · Viewer (OIDC, Keycloak)", C.text2, { fs: 12, tint: 88 });
box(s, "ui", 4.65, 6.15, 5.35, 0.6, "Web dashboard and chat · React 19 · MapLibre · SignalR", C.accent1, { fs: 12, tint: 80, bold: true });
box(s, "tsdb", 10.35, 6.15, 2.5, 0.6, "TimescaleDB: signals, states, covariance, audit", C.accent2, { fs: 10.5, tint: 85 });
arrow(s, "users-ui", 4.3, 6.45, 4.65, 6.45, HEX.text2, { both: true, w: 1.5 });
arrow(s, "host-ui", 7.33, 5.95, 7.33, 6.15, HEX.accent1, { both: true, w: 1.5 });
arrow(s, "host-tsdb", 10.0, 5.75, 10.35, 6.3, HEX.accent2, { w: 1.5 });
s.addNotes("Read left to right. DAF normalises every source to one signal bus; BattLeDIM and LeakDB come in through the replay source, WNTR scenarios through a water simulator pack for DAF, real SCADA later over OPC-UA. The host runs the water pack on SPECTRAL core. Sidecars are stateless model services called over HTTP. The only path back to the plant is the dashed amber arrow: a valve write through the Safety Gateway and DAF.");

// ================= 4. Real-time loop =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Architecture" });
titled(s, "Every five minutes the twin corrects itself", "The estimation loop: shadow-mode residuals feed a filter that updates the model and its confidence");
const steps = [
  ["Ingest", "DAF delivers pressures, flows, tank level, chlorine, turbidity", C.accent6, "DAF"],
  ["Predict", "GNN predicts every node and link and returns the Jacobian", C.accent3, "sidecar"],
  ["Update", "EKF / EnKF updates roughness groups and demand multipliers", C.accent3, "sidecar"],
  ["Check", "Residuals, NIS test, interval coverage; WNTR guard every N steps", C.accent2, "core + sidecar"],
  ["Localise", "Particle filter gives a leak probability for each node", C.accent3, "sidecar"],
  ["Publish", "EntityState with provenance and 90% bands, pushed over SignalR", C.accent1, "pack + core"],
];
steps.forEach((st, i) => {
  const x = 0.5 + i * 2.1, y = 1.75, w = 1.85, h = 2.3;
  s.addShape(S.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.08, objectName: `step-${i + 1}`, fill: { color: st[2], transparency: 88 }, line: { color: st[2], width: 1 } });
  circleNum(s, `step-${i + 1}-num`, x + 0.15, y + 0.18, 0.5, String(i + 1), st[2]);
  label(s, `step-${i + 1}-head`, x + 0.75, y + 0.18, w - 0.85, 0.5, st[0], { fs: 16, color: st[2] });
  s.addText(st[1], { x: x + 0.15, y: y + 0.85, w: w - 0.3, h: 1.45, objectName: `step-${i + 1}-body`, isTextBox: true, fontSize: 13, color: C.text1, valign: "top", margin: 0 });
  label(s, `step-${i + 1}-where`, x + 0.15, y + h - 0.45, w - 0.3, 0.3, st[3], { fs: 10, bold: false, italic: true, color: C.accent6 });
  if (i < steps.length - 1) arrow(s, `step-${i + 1}-arrow`, x + w + 0.02, y + h / 2, x + 2.08, y + h / 2, HEX.text2, { w: 1.5 });
});
// loop back arrow (elbow drawn with three lines)
s.addShape(S.LINE, { x: 12.0, y: 4.05, w: 0.001, h: 0.35, objectName: "loop-1", line: { color: HEX.text2, width: 1.5, dashType: "dash" } });
s.addShape(S.LINE, { x: 1.42, y: 4.4, w: 10.58, h: 0.001, objectName: "loop-2", line: { color: HEX.text2, width: 1.5, dashType: "dash" } });
arrow(s, "loop-3", 1.42, 4.4, 1.42, 4.05, HEX.text2, { w: 1.5, dash: "dash" });
label(s, "loop-lbl", 4.5, 4.43, 4.3, 0.3, "next step starts from the corrected state", { fs: 11, bold: false, italic: true, color: C.text2, align: "center" });
// outcome panels
const outs = [
  ["Twin health green", "NIS inside its chi-square band, residuals unbiased: bands narrow", C.accent1],
  ["Twin uncertain", "NIS out of band with no leak to explain it: widen process noise, flag the twin as uncertain", C.accent4],
  ["Leak found", "Persistent residual the slow states cannot absorb: emitter added to the twin, alert raised", C.accent5],
];
outs.forEach((o, i) => {
  const x = 0.5 + i * 4.19;
  box(s, `out-${i + 1}`, x, 5.15, 3.95, 1.25, [{ text: o[0], options: { bold: true, fontSize: 15, color: o[2], breakLine: true } }, { text: o[1], options: { fontSize: 13 } }], o[2], { tint: 90, align: "left", valign: "top", margin: 8 });
});
s.addNotes("This is the 'alive twin'. SPECTRAL shadow mode gives the residual between prediction and reading; the estimator turns it into parameter updates and a covariance, which the uncertainty quantifier turns into the confidence bands on the dashboard. The GNN makes the Jacobian cheap; WNTR checks the GNN every N steps and before any recommendation.");

// ================= 5. Decision & safety path =================
pres.addSection({ title: "Decisions" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Decisions" });
titled(s, "From alert to valve: advice first, writes only by approval", "The conversational layer proposes; people approve; the Safety Gateway enforces the autonomy the utility granted");
const flow = [
  ["Alert", "Leak or water-quality anomaly with probability", C.accent5],
  ["Plan", "Planner finds valve sets that isolate the segment", C.accent1],
  ["Verify", "GNN screens options; WNTR checks the top 3 over 24 h", C.accent3],
  ["Recommend", "Advisory record: rationale, customers affected, chance of holding minimum pressure", C.accent2],
  ["Discuss", "Operator asks the AI gateway; tools only, every number cited", C.accent2],
  ["Approve", "Named Operator or Engineer approves in the queue", C.accent4],
  ["Enforce", "Safety Gateway rechecks mode and write ACL at write time", C.accent4],
  ["Write and learn", "Valve command through DAF; audit; twin state updated", C.accent1],
];
flow.forEach((f, i) => {
  const row = Math.floor(i / 4), col = row === 0 ? i % 4 : 3 - (i % 4);
  const x = 0.5 + col * 2.2, y = 1.7 + row * 2.25, w = 1.9, h = 1.6;
  box(s, `flow-${i + 1}`, x, y, w, h, [{ text: f[0], options: { bold: true, fontSize: 15, color: f[2], breakLine: true } }, { text: f[1], options: { fontSize: 12 } }], f[2], { tint: 88, align: "left", valign: "top", margin: 8 });
  if (i < 3) arrow(s, `flow-${i + 1}-arrow`, x + w + 0.02, y + h / 2, x + 2.18, y + h / 2, HEX.text2, { w: 1.5 });
  if (i === 3) arrow(s, "flow-4-arrow", x + w / 2, y + h + 0.02, x + w / 2, y + 2.23, HEX.text2, { w: 1.5 });
  if (i > 3 && i < 7) arrow(s, `flow-${i + 1}-arrow`, x - 0.02, y + h / 2, x - 0.28, y + h / 2, HEX.text2, { w: 1.5 });
});
// mode ladder
s.addShape(S.ROUNDED_RECTANGLE, { x: 9.4, y: 1.7, w: 3.43, h: 3.85, rectRadius: 0.08, objectName: "modes", fill: { color: C.background2 }, line: { color: C.text2, width: 1 } });
label(s, "modes-head", 9.6, 1.85, 3.1, 0.4, "Autonomy per valve and pump", { fs: 15, color: C.text2 });
const modes = [
  ["Shadow (default)", "Advice only; shows what it would do", C.accent6],
  ["Mode 4 · OperatorApproved", "Proposal, then approval, then write", C.accent4],
  ["Mode 5 · ClosedLoop", "Not used for platform controllers", C.accent5],
];
modes.forEach((m, i) => {
  box(s, `mode-${i + 1}`, 9.6, 2.35 + i * 0.95, 3.03, 0.82, [{ text: m[0], options: { bold: true, fontSize: 13, breakLine: true } }, { text: m[1], options: { fontSize: 12 } }], m[2], { tint: 82, align: "left", margin: 8 });
});
label(s, "modes-note", 9.6, 5.17, 3.1, 0.3, "Set by a named Engineer, per unit", { fs: 11, bold: false, italic: true, color: C.accent6 });
s.addNotes("Brief items II, III and V. Every unit starts in Shadow. A utility that grants more autonomy moves a valve to OperatorApproved on the day its writes are commissioned. ClosedLoop is not used, matching the SPECTRAL security checklist. The AI gateway cannot change modes or approve; it can only create a proposal.");

// ================= 6. Traceability =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Decisions" });
titled(s, "Every brief objective has a home and a proof", "Hackathon brief items mapped to the component that delivers them and how we show it works");
const hdr = (t) => ({ text: t, options: { bold: true, color: C.background1, fill: { color: C.text2 } } });
const rows = [
  [hdr("Brief objective"), hdr("Where it lives"), hdr("How we prove it")],
  ["I · Hybrid physics-ML sync", "WNTR + GNN sidecars, estimator, shadow mode", "Held-out sensor error falls after calibration and stays low"],
  ["Confidence intervals", "Filter covariance + GNN ensemble → uncertainty quantifier", "About 90% of readings inside the 90% band"],
  ["Water quality, not only hydraulics", "WNTR chlorine, age, source trace; intrusion at leaks", "Injected intrusion flagged downstream"],
  ["II · Alerts", "Pack detectors → advisory records", "BattLeDIM 2019 score: detections, false alarms, time, distance"],
  ["III · Redirect or stop flow", "Modes + Safety Gateway + approvals + DAF write", "No write outside an allowed mode; every write audited"],
  ["IV · Dashboard", "Pack pages on React, MapLibre, SignalR", "L-Town live at 5-min steps with bands"],
  ["V · Reroute with rationale", "Planner + WNTR verification + AI gateway", "Every option verified by a full WNTR run before display"],
];
s.addTable(rows, {
  x: 0.5, y: 1.6, w: 12.33, colW: [3.1, 4.6, 4.63], objectName: "trace-table",
  fontSize: 13, color: C.text1, border: { type: "solid", pt: 0.75, color: HEX.lt2 }, rowH: 0.6, valign: "middle",
  fill: { color: C.background1 }, margin: 0.08,
});
s.addNotes("Use this slide if the judges or the team ask 'where is objective X'. The proof column is what the demo and the metrics slide must show.");

// ================= 7. Build order =================
pres.addSection({ title: "Next steps" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Next steps" });
titled(s, "Build order and decisions for today", "Sidecars and contracts first, so the loop runs on replay data before any UI exists");
const phases = [
  ["W0", "Contracts and data", "Pack manifest on mirror types, signal declarations, BattLeDIM through DAF replay", C.accent6],
  ["W1", "WNTR sidecar", "Hydraulics and quality service, scenario generator, baseline error", C.accent3],
  ["W2", "GNN sidecar", "Training on WNTR runs, 5-model ensemble, Jacobian endpoint, WNTR guard", C.accent3],
  ["W3", "Engine and estimator", "Network-flow engine, EKF / EnKF, NIS, leak particle filter on 2018 data", C.accent1],
  ["W4", "Decisions", "Detectors, planner, approvals and Safety Gateway path, agent tools", C.accent4],
  ["W5", "Pages and demo", "Live map, bands, twin health, chat; scripted demo on 2019 data", C.accent1],
];
phases.forEach((p, i) => {
  const y = 1.6 + i * 0.85;
  circleNum(s, `ph-${i + 1}-num`, 0.5, y + 0.08, 0.58, p[0], p[3]);
  label(s, `ph-${i + 1}-head`, 1.3, y, 2.4, 0.72, p[1], { fs: 15, color: p[3] });
  s.addText(p[2], { x: 3.75, y, w: 4.55, h: 0.72, objectName: `ph-${i + 1}-body`, isTextBox: true, fontSize: 13, color: C.text1, valign: "middle", margin: 0 });
});
s.addShape(S.ROUNDED_RECTANGLE, { x: 8.75, y: 1.6, w: 4.08, h: 5.0, rectRadius: 0.08, objectName: "decisions", fill: { color: C.accent4, transparency: 88 }, line: { color: C.accent4, width: 1 } });
label(s, "dec-head", 9.0, 1.75, 3.6, 0.45, "To decide today", { fs: 18, color: C.text2 });
const dec = [
  "Hackathon date and team size, to fix the calendar",
  "Team access to the SPECTRAL host and DAF before Core.Abstractions 0.1",
  "Repository name: SPECTRAL-Water",
  "Demo autonomy: Mode 4 with approval only",
  "Water simulator pack for DAF: who starts it, and when",
];
s.addText(dec.map((t, k) => ({ text: t, options: { bullet: { type: "number" }, breakLine: k < dec.length - 1 } })), {
  x: 9.0, y: 2.3, w: 3.6, h: 4.1, objectName: "dec-body", isTextBox: true, fontSize: 14, color: C.text1, valign: "top", paraSpaceAfter: 8, margin: 0,
});
s.addNotes("W1 and W2 can run in parallel once W0 lands. Timing estimate from the plan: about 4 to 5 weeks for 3 to 4 people to reach the demo. The pack codes against mirror types until Core.Abstractions 0.1 (February 2027 at the earliest), then swaps to the package.");

(async () => {
  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log("wrote", OUT);
})();
