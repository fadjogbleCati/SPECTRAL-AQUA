// SPECTRAL-Water architecture deck v2: every slide carries a real figure.
const pptxgen = require("pptxgenjs");
const path = require("path");
const { applyTheme } = require(path.join(__dirname, "k/scripts/apply_theme.js"));

const OUT = process.argv[2];
const FIG = path.join(__dirname, "fig");
const fig = (f) => path.join(FIG, f);
const ico = (n) => path.join(FIG, "icons", `${n}.png`);

const THEME = {
  name: "SPECTRAL Water", headFontFace: "Cambria", bodyFontFace: "Calibri",
  colors: { dk1: "0F2A3D", lt1: "FFFFFF", dk2: "0B3C5D", lt2: "EAF4F4", accent1: "1B998B", accent2: "2E6F95", accent3: "7B5EA7",
    accent4: "E08E2B", accent5: "D1495B", accent6: "6F8796", hlink: "1B998B", folHlink: "7B5EA7" },
};
const HEX = THEME.colors;
const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";
pres.title = "SPECTRAL-Water: adaptive digital twin architecture";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor, S = pres.shapes;

pres.defineSlideMaster({
  title: "Title dark", background: { color: C.text2 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.6, y: 1.6, w: 5.6, h: 2.4, fontSize: 40, bold: true, color: C.background1, valign: "bottom", align: "left" }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.6, y: 4.2, w: 5.6, h: 1.8, fontSize: 18, color: C.background2, valign: "top", align: "left" }, text: "" } },
  ],
});
pres.defineSlideMaster({
  title: "Title only", background: { color: C.background1 },
  objects: [
    { placeholder: { options: { name: "title", type: "title", x: 0.5, y: 0.3, w: 12.33, h: 0.7, fontSize: 32, bold: true, color: C.text2, valign: "middle", align: "left", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "body", type: "body", x: 0.5, y: 1.0, w: 12.33, h: 0.42, fontSize: 15, color: C.accent6, valign: "top", margin: 0 }, text: "" } },
    { text: { text: "SPECTRAL-Water · architecture draft · 14 Dec 2026", options: { x: 0.5, y: 7.05, w: 8, h: 0.3, fontSize: 10, color: C.accent6, margin: 0 } } },
  ],
  slideNumber: { x: 12.33, y: 7.05, w: 0.5, h: 0.3, fontSize: 10, color: C.accent6, align: "right" },
});

// ---------- helpers ----------
function txt(slide, name, s, x, y, w, h, o = {}) {
  slide.addText(s, { x, y, w, h, objectName: name, isTextBox: true, margin: 0, fontSize: o.fs ?? 14, bold: o.bold ?? false, italic: o.italic ?? false,
    color: o.color || C.text1, align: o.align || "left", valign: o.valign || "middle", fontFace: o.font, paraSpaceAfter: o.psa });
}
function iconCircle(slide, name, x, y, d, icon, color) {
  slide.addShape(S.OVAL, { x, y, w: d, h: d, objectName: name, fill: { color }, line: { color } });
  const p = d * 0.26;
  slide.addImage({ path: ico(icon), x: x + p, y: y + p, w: d - 2 * p, h: d - 2 * p, altText: `${icon} icon`, objectName: `${name}-icon` });
}
function numCircle(slide, name, x, y, d, n, color, fs = 15) {
  slide.addText(n, { shape: S.OVAL, x, y, w: d, h: d, objectName: name, isTextBox: true, fill: { color }, line: { color }, fontSize: fs, bold: true, color: C.background1, align: "center", valign: "middle", margin: 0 });
}
function box(slide, name, x, y, w, h, text, color, o = {}) {
  slide.addText(text, { shape: S.ROUNDED_RECTANGLE, rectRadius: 0.08, x, y, w, h, objectName: name, isTextBox: true,
    fill: { color, transparency: o.tint ?? 85 }, line: { color, width: 1, dashType: o.dash || "solid" },
    fontSize: o.fs ?? 11, color: C.text1, bold: o.bold ?? false, align: o.align || "center", valign: o.valign || "middle", margin: o.margin ?? 4 });
}
function arrow(slide, name, x1, y1, x2, y2, color, o = {}) {
  slide.addShape(S.LINE, { x: Math.min(x1, x2), y: Math.min(y1, y2), w: Math.abs(x2 - x1) || 0.001, h: Math.abs(y2 - y1) || 0.001, flipH: x2 < x1, flipV: y2 < y1, objectName: name,
    line: { color, width: o.w ?? 1.75, dashType: o.dash || "solid", endArrowType: "triangle", beginArrowType: o.both ? "triangle" : undefined } });
}
function caption(slide, name, s, x, y, w) { txt(slide, name, s, x, y, w, 0.25, { fs: 10, italic: true, color: C.accent6 }); }
function titled(slide, title, lead) { slide.addText(title, { placeholder: "title" }); if (lead) slide.addText(lead, { placeholder: "body" }); }
// icon row: icon circle + bold head + text
function iconRow(slide, name, x, y, w, icon, color, head, body, o = {}) {
  const d = o.d ?? 0.55;
  iconCircle(slide, `${name}-c`, x, y, d, icon, color);
  slide.addText([{ text: head, options: { bold: true, color, breakLine: true, fontSize: o.hfs ?? 15 } }, { text: body, options: { fontSize: o.bfs ?? 13 } }],
    { x: x + d + 0.2, y: y - 0.05, w: w - d - 0.2, h: o.h ?? 0.75, objectName: `${name}-t`, isTextBox: true, color: C.text1, valign: "top", margin: 0 });
}

// ================= 1. Title =================
pres.addSection({ title: "Overview" });
let s = pres.addSlide({ masterName: "Title dark", sectionTitle: "Overview" });
s.addText("SPECTRAL-Water: an adaptive digital twin for water networks", { placeholder: "title" });
s.addText("Built from scratch on SPECTRAL, with the hydraulic, ML and estimation models in sidecars.\nArchitecture for the Global Water Hackathon 2026 brief.", { placeholder: "body" });
s.addImage({ path: fig("fig_mockup.png"), x: 6.55, y: 1.35, w: 6.3, h: 3.94, altText: "Mockup of the SPECTRAL-Water dashboard: network map, leak alert, recommendation, band chart and chat", objectName: "hero" });
txt(s, "hero-cap", "Mockup of the water dashboard, not a built screen", 6.55, 5.38, 6.3, 0.3, { fs: 11, italic: true, color: C.background2 });
s.addNotes("Purpose: agree the architecture. SPECTRAL-Water is a new SPECTRAL domain pack built from scratch on SPECTRAL's stack. WNTR, the GNN surrogate and the estimator run as Python sidecars. The picture is a mockup of where we are going.");

// ================= 2. Installation sketch =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Overview" });
titled(s, "What gets installed, and how SPECTRAL is configured", "Field devices report through RTUs to SCADA; DAF, the SPECTRAL host and the model sidecars sit in the plant control room");
s.addImage({ path: fig("fig_installation.png"), x: 0.5, y: 1.5, w: 8.2, h: 5.125, altText: "Sketch of a water treatment plant, pump station, elevated tank and town network with sensors, valves, RTUs and the control room running DAF, SPECTRAL and the model sidecars", objectName: "sketch" });
caption(s, "sketch-cap", "Illustrative sketch, not a specific site. Numbers match the configuration sections.", 0.5, 6.68, 8.2);
const cfg = [
  ["# 1 site and host", 1], ["site: ltown-plant", 0], ["pack: spectral-water@0.1", 0],
  ["# 2 DAF sources", 1], ["daf:", 0], ["  - opcua: scada.plant.local:4840", 0], ["  - replay: battledim-2019", 0],
  ["# 3 signals (UCUM units)", 1], ["signals:", 0], ["  P-n54: {pressure, kPa}", 0], ["  F-in1: {flow, m3/h}", 0], ["  Q-n31: {chlorine, mg/L}", 0],
  ["# 4 units and autonomy", 1], ["units:", 0], ["  PU-1:     {pump, mode: Shadow}", 0], ["  V-DMA3:   {valve, mode: OperatorApproved}", 0], ["  V-ISO-17: {valve, mode: ClosedLoop,", 0], ["             envelope: iso-playbook-A}", 0],
  ["# 5 model sidecars", 1], ["sidecars:", 0], ["  wntr: http://models:8101", 0], ["  gnn: http://models:8102", 0], ["  estimator: http://models:8103", 0],
  ["# 6 twin", 1], ["estimation: {step: 5min, filter: EnKF}", 0],
];
s.addShape(S.ROUNDED_RECTANGLE, { x: 8.95, y: 1.5, w: 3.88, h: 5.125, rectRadius: 0.08, objectName: "cfg-panel", fill: { color: "1A1C2C" }, line: { color: "1A1C2C" } });
txt(s, "cfg-head", "spectral-water.profile.yaml", 9.1, 1.58, 3.6, 0.3, { fs: 11, bold: true, color: C.background2 });
s.addText(cfg.map(([l, c], i) => ({ text: l, options: { color: c ? HEX.accent4 : "E6E9F2", bold: !!c, breakLine: i < cfg.length - 1 } })), {
  x: 9.1, y: 1.92, w: 3.65, h: 4.6, objectName: "cfg-body", isTextBox: true, fontFace: "Courier New", fontSize: 10, valign: "top", margin: 0, lineSpacingMultiple: 0.95 });
caption(s, "cfg-cap", "Illustrative profile; schema not final.", 8.95, 6.68, 3.88);
s.addNotes("Read the sketch from the river to the town: intake, treatment, clear-water reservoir, pump station, elevated tank, then the distribution network with pressure (P), flow (F), quality (Q) and tank level (L) sensors, motorised valves, smart meters and RTUs. RTUs report over 4G or radio to SCADA; DAF reads SCADA over OPC-UA. The control room holds three things: the DAF edge, the SPECTRAL host with the water pack and TimescaleDB, and a GPU box for the model sidecars. The profile on the right is how one site is configured: each numbered section matches a number on the sketch. Section 4 is where the utility grants autonomy, per valve or pump.");

// ================= 3. Three layers =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Overview" });
titled(s, "One platform, three layers", "Most of the brief already exists in SPECTRAL core; we build the water pack and three model sidecars");
s.addImage({ path: fig("fig_stack.png"), x: 0.5, y: 1.5, w: 6.3, h: 5.27, altText: "Stack of layers: DAF, SPECTRAL core, water pack, dashboard, with three model sidecars beside the water pack", objectName: "stack" });
iconRow(s, "l1", 7.2, 1.75, 5.6, "server", C.accent2, "SPECTRAL core: reused", "DAF ingestion, state with provenance, model labels, shadow mode and drift, uncertainty, modes and Safety Gateway, approvals, audit, AI gateway", { h: 1.2 });
iconRow(s, "l2", 7.2, 3.25, 5.6, "water", C.accent1, "Water pack: new, .NET", "Network-flow engine (SPECTRAL's first continuous-flow engine), leak and quality detectors, isolation and reroute planner, agent tools, pages", { h: 1.2 });
iconRow(s, "l3", 7.2, 4.75, 5.6, "python", C.accent3, "Model sidecars: new, Python", "WNTR hydraulics and quality, GNN surrogate with Jacobians, estimator (EKF / EnKF and leak particle filter), on the SPECTRAL sidecar kit", { h: 1.2 });
txt(s, "tagline", "The pack never computes physics; the sidecars never write to the plant.", 7.2, 6.25, 5.6, 0.4, { fs: 15, italic: true, color: C.text2 });
s.addNotes("Bottom to top: DAF normalises every source; SPECTRAL core is reused unchanged; the water pack is new .NET code behind IDomainPack; the dashboard and chat sit on top. The three sidecars are stateless model services the pack calls over HTTP.");

// ================= 4. Architecture =================
pres.addSection({ title: "Architecture" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Architecture" });
titled(s, "Architecture", "Data enters through DAF, the pack runs the twin on SPECTRAL core, the sidecars compute the models");
iconCircle(s, "src-ic", 0.5, 1.48, 0.32, "tower", C.accent6);
txt(s, "src-head", "Data sources", 0.9, 1.48, 1.6, 0.32, { fs: 12, bold: true, color: C.accent6 });
["BattLeDIM SCADA\n(L-Town, replay)", "LeakDB scenarios", "WNTR scenario generator\n(leaks, intrusion)", "Utility SCADA\n(OPC-UA, pilot)"].forEach((t, i) => {
  const y = 1.9 + i * 0.9;
  box(s, `src-${i + 1}`, 0.5, y, 2.0, 0.7, t, C.accent6, { dash: i === 3 ? "dash" : "solid" });
  arrow(s, `src-${i + 1}-a`, 2.5, y + 0.35, 2.85, y + 0.35, HEX.accent6, { w: 1.25 });
});
box(s, "daf", 2.85, 1.9, 1.45, 3.4, [{ text: "DAF", options: { bold: true, fontSize: 16, breakLine: true } }, { text: "signal bus", options: { bold: true, breakLine: true } }, { text: " ", options: { breakLine: true } },
  { text: "instance · tag · value · time · quality", options: { breakLine: true } }, { text: " ", options: { breakLine: true } }, { text: "UCUM units", options: {} }], C.accent6, { tint: 75 });
iconCircle(s, "daf-ic", 3.38, 2.0, 0.38, "network", C.accent6);
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.65, y: 1.4, w: 5.35, h: 4.55, rectRadius: 0.08, objectName: "host", fill: { color: C.background2 }, line: { color: C.text2, width: 1.25 } });
iconCircle(s, "host-ic", 4.78, 1.47, 0.32, "server", C.text2);
txt(s, "host-head", "SPECTRAL host · .NET 10 · ASP.NET Core · SignalR", 5.18, 1.47, 4.7, 0.32, { fs: 12, bold: true, color: C.text2 });
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.8, y: 1.9, w: 5.05, h: 1.55, rectRadius: 0.06, objectName: "pack", fill: { color: C.background1 }, line: { color: C.accent1, width: 1.25 } });
txt(s, "pack-head", "Water pack (new)", 4.92, 1.93, 4.8, 0.3, { fs: 11, bold: true, color: C.accent1 });
[["Network-flow engine", "cogs"], ["Leak and quality detectors", "warn"], ["Isolation and reroute planner", "route"], ["Agent tools, pages", "robot"]].forEach(([t, ic], i) => {
  const x = 4.95 + i * 1.225;
  box(s, `pack-${i + 1}`, x, 2.25, 1.075, 1.05, t, C.accent1, { valign: "bottom", margin: 5 });
  iconCircle(s, `pack-${i + 1}-ic`, x + 0.36, 2.32, 0.36, ic, C.accent1);
});
s.addShape(S.ROUNDED_RECTANGLE, { x: 4.8, y: 3.6, w: 5.05, h: 2.2, rectRadius: 0.06, objectName: "core", fill: { color: C.background1 }, line: { color: C.accent2, width: 1.25 } });
txt(s, "core-head", "SPECTRAL core (reused)", 4.92, 3.63, 4.8, 0.3, { fs: 11, bold: true, color: C.accent2 });
[["State and provenance", "database"], ["Model registry, labels", "tags"], ["Shadow mode, drift", "eye"], ["Uncertainty quantifier", "chart"],
 ["Modes 1-5, Safety Gateway", "shield"], ["Approvals and audit", "clipboard"], ["AI gateway (cited)", "comments"], ["OIDC, RBAC, write ACL", "lock"]].forEach(([t, ic], i) => {
  const col = i % 4, row = Math.floor(i / 4), x = 4.95 + col * 1.225, y = 3.95 + row * 0.9, c = i === 4 ? C.accent4 : C.accent2;
  box(s, `core-${i + 1}`, x, y, 1.075, 0.78, t, c, { valign: "bottom", fs: 10, margin: 3 });
  iconCircle(s, `core-${i + 1}-ic`, x + 0.4, y + 0.05, 0.28, ic, c);
});
iconCircle(s, "sc-ic", 10.35, 1.47, 0.32, "python", C.accent3);
txt(s, "sc-head", "Model sidecars (HTTP)", 10.75, 1.47, 2.1, 0.32, { fs: 12, bold: true, color: C.accent3 });
[["WNTR / EPANET", "hydraulics, chlorine, age, source trace · Physics", "faucet"], ["GNN surrogate", "fast heads and flows, Jacobians, ensemble of 5 · DataDriven", "brain"], ["Estimator", "EKF / EnKF on roughness and demand, leak particle filter", "filter"]].forEach(([h, b, ic], i) => {
  const y = 1.9 + i * 1.15;
  box(s, `sc-${i + 1}`, 10.35, y, 2.5, 1.0, "", C.accent3);
  iconCircle(s, `sc-${i + 1}-ic`, 10.45, y + 0.31, 0.38, ic, C.accent3);
  s.addText([{ text: h, options: { bold: true, breakLine: true, fontSize: 12 } }, { text: b, options: { fontSize: 10 } }], { x: 10.92, y, w: 1.88, h: 1.0, objectName: `sc-${i + 1}-t`, isTextBox: true, color: C.text1, valign: "middle", margin: 0 });
  arrow(s, `sc-${i + 1}-a`, 10.0, y + 0.5, 10.35, y + 0.5, HEX.accent3, { both: true, w: 1.5 });
});
txt(s, "sc-note", "Sidecar kit: health, model label on every response, invocation log", 10.35, 5.3, 2.5, 0.55, { fs: 10, color: C.accent6, valign: "top" });
arrow(s, "daf-in", 4.3, 2.75, 4.65, 2.75, HEX.accent6);
txt(s, "daf-in-l", "read", 4.3, 2.37, 0.35, 0.3, { fs: 10, color: C.accent6, align: "center" });
arrow(s, "daf-out", 4.65, 4.95, 4.3, 4.95, HEX.accent4, { dash: "dash" });
txt(s, "daf-out-l", "valve write", 4.28, 4.45, 0.4, 0.45, { fs: 9, color: C.accent4, align: "center" });
box(s, "users", 0.5, 6.15, 3.8, 0.6, "", C.text2, { tint: 88 });
txt(s, "users-t", "Operator · Engineer · Viewer (OIDC, Keycloak)", 1.1, 6.15, 3.15, 0.6, { fs: 12 });
iconCircle(s, "users-ic", 0.6, 6.25, 0.4, "users", C.text2);
box(s, "ui", 4.65, 6.15, 5.35, 0.6, "Web dashboard and chat · React 19 · MapLibre · SignalR", C.accent1, { fs: 12, tint: 80, bold: true });
iconCircle(s, "ui-ic", 4.75, 6.25, 0.4, "map", C.accent1);
box(s, "tsdb", 10.35, 6.15, 2.5, 0.6, "TimescaleDB: signals, states, covariance, audit", C.accent2, { fs: 10.5, margin: 4 });
arrow(s, "users-ui", 4.3, 6.45, 4.65, 6.45, HEX.text2, { both: true, w: 1.5 });
arrow(s, "host-ui", 7.33, 5.95, 7.33, 6.15, HEX.accent1, { both: true, w: 1.5 });
arrow(s, "host-tsdb", 10.0, 5.75, 10.35, 6.3, HEX.accent2, { w: 1.5 });
s.addNotes("Left to right. DAF normalises every source onto one signal bus. The host runs the water pack on SPECTRAL core. Sidecars are stateless model services called over HTTP. The only path back to the plant is the dashed amber arrow: a valve write through the Safety Gateway and DAF.");

// ================= 5. Estimation loop =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Architecture" });
titled(s, "Every five minutes the twin corrects itself", "Shadow-mode residuals feed a filter that updates the model, narrows its bands and localises leaks");
[["Ingest", "DAF reading", C.accent6, "tower"], ["Predict", "GNN + Jacobian", C.accent3, "brain"], ["Update", "EKF / EnKF", C.accent3, "filter"],
 ["Check", "NIS, WNTR guard", C.accent2, "gauge"], ["Localise", "leak particle filter", C.accent3, "map"], ["Publish", "bands, SignalR", C.accent1, "chart"]].forEach(([h, b, c, ic], i) => {
  const x = 0.5 + i * 2.1;
  iconCircle(s, `st-${i + 1}-c`, x, 1.55, 0.6, ic, c);
  s.addText([{ text: `${i + 1}  ${h}`, options: { bold: true, color: c, fontSize: 15, breakLine: true } }, { text: b, options: { fontSize: 13 } }],
    { x: x + 0.7, y: 1.53, w: 1.3, h: 0.68, objectName: `st-${i + 1}-t`, isTextBox: true, color: C.text1, valign: "middle", margin: 0 });
  if (i < 5) arrow(s, `st-${i + 1}-a`, x + 1.92, 1.85, x + 2.08, 1.85, HEX.text2, { w: 1.5 });
});
s.addImage({ path: fig("fig_loop.png"), x: 0.5, y: 2.45, w: 12.33, h: 3.745, altText: "Three charts: twin prediction band narrowing against sensor readings with a leak, roughness estimate converging, leak location probabilities", objectName: "loop-fig" });
caption(s, "loop-cap", "Illustrative, synthetic data: shows the behaviour we will demonstrate on BattLeDIM.", 0.5, 6.3, 8);
s.addNotes("The left chart is the 'alive twin' story: at the start the EPANET file is wrong, so the band is wide and offset. As readings arrive the filter corrects roughness (middle chart) and the band narrows. When the leak starts, readings fall below the band; the residual detector raises the alarm, the particle filter localises it (right chart) and the leak is added to the twin, which fits again.");

// ================= 6. Alert to valve =================
pres.addSection({ title: "Decisions" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Decisions" });
titled(s, "From alert to valve: isolate the leak, keep the water flowing", "The planner isolates the suspected pipe and reroutes supply; WNTR verifies the option before anyone sees it");
s.addImage({ path: fig("fig_isolation.png"), x: 0.5, y: 1.5, w: 7.6, h: 5.19, altText: "Network map with the suspected leak pipe, closed valves, isolated nodes and rerouted supply path, nodes coloured by pressure", objectName: "iso-fig" });
caption(s, "iso-cap", "Schematic network, illustrative values.", 0.5, 6.72, 7.6);
const steps = [["Alert", "leak or quality anomaly", C.accent5], ["Plan", "valve sets that isolate the segment", C.accent1], ["Verify", "GNN screens, WNTR checks the top 3", C.accent3],
  ["Recommend", "rationale, customers, probability", C.accent2], ["Discuss", "AI gateway: tools only, cited", C.accent2], ["Authorise", "Mode 4 approval or Mode 5 envelope", C.accent4],
  ["Enforce", "Safety Gateway rechecks mode, ACL", C.accent4], ["Act and learn", "write via DAF, audit, twin updated", C.accent1]];
steps.forEach(([h, b, c], i) => {
  const y = 1.55 + i * 0.64;
  numCircle(s, `fl-${i + 1}-n`, 8.45, y, 0.42, String(i + 1), c, 14);
  s.addText([{ text: `${h}: `, options: { bold: true, color: c } }, { text: b }], { x: 9.0, y: y - 0.06, w: 3.85, h: 0.54, objectName: `fl-${i + 1}-t`, isTextBox: true, fontSize: 13, color: C.text1, valign: "middle", margin: 0 });
  if (i < 7) s.addShape(S.LINE, { x: 8.66, y: y + 0.42, w: 0.001, h: 0.22, objectName: `fl-${i + 1}-l`, line: { color: HEX.accent6, width: 1.25 } });
});
s.addNotes("Brief items II and V. The planner works on the network graph: find the valves that bound the suspected segment, close them, check that the rest of the network is still supplied. Every option is screened by the GNN and then verified by a full WNTR run over 24 hours and across filter states, which gives the probability of keeping minimum pressure. Step 6 depends on the autonomy the utility granted for that valve: next slide.");

// ================= 7. Mode 4 and Mode 5 =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Decisions" });
titled(s, "Demo autonomy: Mode 4 and Mode 5", "Same leak, three levels of autonomy; Mode 5 acts on its own only inside an envelope an Engineer signed");
s.addImage({ path: fig("fig_modes.png"), x: 0.5, y: 1.5, w: 6.45, h: 4.01, altText: "Chart of water lost after detection: about 46 cubic metres in Shadow, 5 in Mode 4, under 1 in Mode 5", objectName: "modes-fig" });
caption(s, "modes-cap", "Illustrative: 3.2 L/s leak, assumed response times.", 0.5, 5.52, 6.45);
[["Shadow", "default: advice only", C.accent6, "eye"], ["Mode 4", "OperatorApproved: approve, then write", C.accent4, "usercheck"], ["Mode 5", "ClosedLoop: acts inside the envelope", C.accent5, "bolt"]].forEach(([h, b, c, ic], i) => {
  const x = 0.5 + i * 2.2;
  s.addShape(S.ROUNDED_RECTANGLE, { x, y: 5.85, w: 2.05, h: 0.95, rectRadius: 0.08, objectName: `mode-${i + 1}`, fill: { color: c, transparency: 85 }, line: { color: c, width: 1 } });
  iconCircle(s, `mode-${i + 1}-ic`, x + 0.1, 6.0, 0.42, ic, c);
  s.addText([{ text: h, options: { bold: true, color: c, breakLine: true, fontSize: 14 } }, { text: b, options: { fontSize: 11 } }], { x: x + 0.6, y: 5.9, w: 1.42, h: 0.85, objectName: `mode-${i + 1}-t`, isTextBox: true, color: C.text1, valign: "middle", margin: 0 });
});
txt(s, "g-head", "Mode 5 guardrails in the demo", 7.3, 1.5, 5.5, 0.4, { fs: 18, bold: true, color: C.accent5 });
const guards = [
  ["clipboard", "Signed playbook", "per valve, by a named Engineer; demo on the DAF simulator only"],
  ["sliders", "Envelope", "at most 2 valves; WNTR-verified minimum pressure at every live node; leak probability ≥ 0.6"],
  ["undo", "Rollback and override", "revert timer, one-click undo, operator can take over at any time"],
  ["clock", "Read-back and time", "DAF confirms the valve moved; clock within 2 s, as SPECTRAL requires for Mode 5"],
  ["lock", "Audit", "every action, refusal and rollback recorded"],
  ["warn", "Core work needed", "SPECTRAL's ClosedLoop is not implemented for platform controllers today: the pack builds it, with a safety case"],
];
guards.forEach(([ic, h, b], i) => iconRow(s, `g-${i + 1}`, 7.3, 2.05 + i * 0.8, 5.53, ic, i === 5 ? C.accent4 : C.accent5, h, b, { d: 0.48, hfs: 14, bfs: 12, h: 0.78 }));
s.addNotes("Mode 4: the twin proposes, a named Operator or Engineer approves, the Safety Gateway rechecks the mode at write time. Mode 5: for valves the utility puts in ClosedLoop, the twin closes them itself, but only inside a signed envelope; outside it, it falls back to Mode 4. Today SPECTRAL's security checklist says ClosedLoop is not implemented for the platform's own controllers, so Mode 5 for water is new work in the pack, with a safety case, and the demo runs it on the DAF simulator only, never on a real network.");

// ================= 8. Dashboard and brief objectives =================
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Decisions" });
titled(s, "What the utility manager sees", "One screen answers every objective of the brief");
s.addImage({ path: fig("fig_mockup.png"), x: 0.5, y: 1.5, w: 8.2, h: 5.125, altText: "Dashboard mockup with numbered callouts for brief objectives", objectName: "mock" });
caption(s, "mock-cap", "Mockup, not a built screen; style follows SPECTRAL's current UI.", 0.5, 6.68, 8.2);
[["I", "Twin in sync, with 90% bands", "hybrid physics-ML, live calibration"], ["II", "Alerts", "leak and water-quality anomalies, with probability"],
 ["III", "Act", "approve in Mode 4; Mode 5 acts within its envelope"], ["IV", "Network map", "pressure, leak probability, quality spikes"],
 ["V", "Reroute with rationale", "verified by WNTR, customers and pressure stated"], ["AI", "Ask the twin", "answers cite tool results and model runs"]].forEach(([n, h, b], i) => {
  const y = 1.55 + i * 0.84;
  numCircle(s, `ob-${i + 1}-n`, 9.0, y, 0.5, n, C.accent4, n.length > 2 ? 12 : 14);
  s.addText([{ text: h, options: { bold: true, color: C.text2, breakLine: true, fontSize: 14 } }, { text: b, options: { fontSize: 12 } }], { x: 9.65, y: y - 0.04, w: 3.2, h: 0.75, objectName: `ob-${i + 1}-t`, isTextBox: true, color: C.text1, valign: "top", margin: 0 });
});
s.addNotes("Roman numerals are the objectives of the hackathon brief. The chat answers only from tool calls: every number comes with its model run and interval. The approve button exists for Mode 4 valves; Mode 5 valves show what the twin did and a revert button.");

// ================= 9. Build order =================
pres.addSection({ title: "Next steps" });
s = pres.addSlide({ masterName: "Title only", sectionTitle: "Next steps" });
titled(s, "Build order and decisions for today", "Sidecars and contracts first, so the loop runs on replay data before any UI exists");
const gx = 2.9, gw = 5.4, weeks = 6, wk = gw / weeks, gy = 1.85;
for (let i = 0; i <= weeks; i++) {
  s.addShape(S.LINE, { x: gx + i * wk, y: gy - 0.05, w: 0.001, h: 4.75, objectName: `grid-${i}`, line: { color: HEX.lt2, width: 1 } });
  if (i < weeks) txt(s, `wk-${i + 1}`, `wk ${i + 1}`, gx + i * wk, gy - 0.38, wk, 0.3, { fs: 11, color: C.accent6, align: "center" });
}
const ph = [["W0 Contracts and data", 0, 1, C.accent6], ["W1 WNTR sidecar", 0.5, 1.5, C.accent3], ["W2 GNN sidecar", 1, 2.5, C.accent3], ["W3 Engine and estimator", 2, 3.5, C.accent1],
  ["W4 Decisions, Mode 4", 3.5, 4.5, C.accent4], ["W4b Mode 5 envelope", 4, 5.5, C.accent5], ["W5 Pages, chat, demo", 4.5, 6, C.accent1]];
ph.forEach(([n, a, b, c], i) => {
  const y = gy + 0.1 + i * 0.66;
  txt(s, `ph-${i + 1}-l`, n, 0.5, y, 2.3, 0.45, { fs: 14, bold: true, color: c });
  s.addShape(S.ROUNDED_RECTANGLE, { x: gx + a * wk, y: y + 0.05, w: (b - a) * wk, h: 0.36, rectRadius: 0.06, objectName: `ph-${i + 1}-bar`, fill: { color: c }, line: { color: c } });
});
caption(s, "gantt-cap", "Estimate for 3-4 people; overlapping bars run in parallel.", 0.5, 6.62, 7.8);
s.addShape(S.ROUNDED_RECTANGLE, { x: 8.75, y: 1.5, w: 4.08, h: 5.3, rectRadius: 0.08, objectName: "dec", fill: { color: C.accent4, transparency: 88 }, line: { color: C.accent4, width: 1 } });
iconCircle(s, "dec-ic", 8.95, 1.65, 0.5, "calendar", C.accent4);
txt(s, "dec-head", "To decide today", 9.6, 1.65, 3.1, 0.5, { fs: 18, bold: true, color: C.text2 });
const dec = ["Hackathon date and team size", "Team access to the SPECTRAL host and DAF", "Repository name: SPECTRAL-Water",
  "Demo autonomy: Mode 4 and Mode 5 on the DAF simulator; who signs the Mode 5 playbook", "Mode 5 executor: built in the pack, or requested from SPECTRAL core", "Who starts the water simulator pack for DAF"];
s.addText(dec.map((t, k) => ({ text: t, options: { bullet: { type: "number" }, breakLine: k < dec.length - 1 } })), { x: 8.95, y: 2.3, w: 3.75, h: 4.35, objectName: "dec-body", isTextBox: true, fontSize: 14, color: C.text1, valign: "top", paraSpaceAfter: 7, margin: 0 });
s.addNotes("Adding Mode 5 adds about one week (W4b): the envelope, the rollback, the read-back check and the safety case. Mode 5 runs on the DAF simulator only in the demo.");

(async () => { await pres.writeFile({ fileName: OUT }); await applyTheme(OUT, THEME); console.log("wrote", OUT); })();
