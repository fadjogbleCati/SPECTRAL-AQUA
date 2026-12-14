// Illustrations for the SPECTRAL-Water deck: installation sketch, layer stack, dashboard mockup, icons.
const sharp = require("sharp");
const fs = require("fs");
const path = require("path");
const OUT = process.argv[2];

const NAVY = "#0B3C5D", TEAL = "#1B998B", BLUE = "#2E6F95", PURPLE = "#7B5EA7", AMBER = "#E08E2B", RED = "#D1495B", GREY = "#6F8796", INK = "#2B3A44";
const F = `font-family="Calibri, Arial, sans-serif"`;
const t = (x, y, s, size = 18, fill = INK, extra = "") => `<text x="${x}" y="${y}" ${F} font-size="${size}" fill="${fill}" ${extra}>${s}</text>`;
const badge = (x, y, n, col = AMBER) => `<circle cx="${x}" cy="${y}" r="17" fill="${col}" stroke="white" stroke-width="3"/>${t(x, y + 7, n, 20, "white", 'font-weight="bold" text-anchor="middle"')}`;

async function png(svg, file, density = 150) {
  await sharp(Buffer.from(svg), { density }).png().toFile(path.join(OUT, file));
  console.log("wrote", file);
}

// ---------------------------------------------------------------- installation sketch
function house(x, y, meter = false) {
  return `<g stroke="${INK}" stroke-width="2" stroke-linejoin="round">
    <rect x="${x}" y="${y}" width="34" height="24" fill="#FBF7F0"/><path d="M${x - 4} ${y} L${x + 17} ${y - 16} L${x + 38} ${y} Z" fill="#C97B63"/>
    <rect x="${x + 13}" y="${y + 10}" width="9" height="14" fill="#8FA3B0" stroke-width="1.5"/></g>` +
    (meter ? `<rect x="${x + 36}" y="${y + 8}" width="13" height="13" rx="2" fill="${TEAL}" stroke="white" stroke-width="1.5"/>${t(x + 42.5, y + 19, "M", 11, "white", 'text-anchor="middle" font-weight="bold"')}` : "");
}
function sensor(x, y, letter, col) {
  return `<circle cx="${x}" cy="${y}" r="15" fill="${col}" stroke="white" stroke-width="3"/>${t(x, y + 6, letter, 16, "white", 'text-anchor="middle" font-weight="bold"')}`;
}
function valve(x, y, col = AMBER) {
  return `<g stroke="${INK}" stroke-width="2"><path d="M${x - 14} ${y - 10} L${x + 14} ${y + 10} L${x + 14} ${y - 10} L${x - 14} ${y + 10} Z" fill="${col}"/>
    <line x1="${x}" y1="${y}" x2="${x}" y2="${y - 20}"/><rect x="${x - 9}" y="${y - 30}" width="18" height="11" fill="${col}"/></g>`;
}
function rtu(x, y) {
  return `<g stroke="${INK}" stroke-width="2"><rect x="${x}" y="${y}" width="30" height="42" rx="3" fill="#E8EEF2"/>
    <line x1="${x + 15}" y1="${y}" x2="${x + 15}" y2="${y - 32}"/><circle cx="${x + 15}" cy="${y - 34}" r="4" fill="${INK}"/>
    <path d="M${x + 4} ${y - 44} Q${x + 15} ${y - 56} ${x + 26} ${y - 44}" fill="none" stroke-dasharray="4 3"/>
    <path d="M${x - 4} ${y - 50} Q${x + 15} ${y - 70} ${x + 34} ${y - 50}" fill="none" stroke-dasharray="4 3"/>
    <rect x="${x + 6}" y="${y + 8}" width="18" height="6" fill="${TEAL}" stroke="none"/><rect x="${x + 6}" y="${y + 20}" width="18" height="4" fill="${GREY}" stroke="none"/></g>`;
}
function rack(x, y, col, label1, label2) {
  let s = `<rect x="${x}" y="${y}" width="96" height="190" rx="6" fill="#26303A" stroke="${INK}" stroke-width="2"/>`;
  for (let i = 0; i < 7; i++) {
    const yy = y + 14 + i * 25;
    s += `<rect x="${x + 10}" y="${yy}" width="76" height="17" rx="2" fill="#3A4652"/><circle cx="${x + 20}" cy="${yy + 8.5}" r="3.5" fill="${i % 3 === 0 ? col : "#7CE0B8"}"/>`;
    s += `<line x1="${x + 32}" y1="${yy + 8.5}" x2="${x + 78}" y2="${yy + 8.5}" stroke="#55616D" stroke-width="2"/>`;
  }
  s += `<rect x="${x}" y="${y - 10}" width="96" height="12" rx="3" fill="${col}"/>`;
  s += t(x + 48, y + 216, label1, 17, INK, 'text-anchor="middle" font-weight="bold"') + t(x + 48, y + 238, label2, 15, GREY, 'text-anchor="middle"');
  return s;
}
function monitor(x, y, kind) {
  let s = `<rect x="${x}" y="${y}" width="120" height="78" rx="4" fill="#1A1C2C" stroke="${INK}" stroke-width="2"/><line x1="${x + 60}" y1="${y + 78}" x2="${x + 60}" y2="${y + 96}" stroke="${INK}" stroke-width="4"/><line x1="${x + 38}" y1="${y + 96}" x2="${x + 82}" y2="${y + 96}" stroke="${INK}" stroke-width="4"/>`;
  if (kind === "map") {
    const pts = [[15, 15], [45, 12], [80, 18], [105, 14], [20, 40], [55, 38], [85, 44], [18, 64], [50, 62], [95, 64]];
    [[0, 1], [1, 2], [2, 3], [0, 4], [1, 5], [2, 6], [4, 5], [5, 6], [4, 7], [5, 8], [6, 9], [7, 8], [8, 9], [3, 6]].forEach(([a, b]) => s += `<line x1="${x + pts[a][0]}" y1="${y + pts[a][1]}" x2="${x + pts[b][0]}" y2="${y + pts[b][1]}" stroke="${TEAL}" stroke-width="2"/>`);
    pts.forEach((p, i) => s += `<circle cx="${x + p[0]}" cy="${y + p[1]}" r="3" fill="${i === 6 ? RED : "#7CE0B8"}"/>`);
    s += `<circle cx="${x + 85}" cy="${y + 44}" r="9" fill="${RED}" opacity="0.35"/>`;
  } else {
    s += `<path d="M${x + 8} ${y + 50} L${x + 112} ${y + 50} L${x + 112} ${y + 22} Q${x + 60} ${y + 10} ${x + 8} ${y + 22} Z" fill="${TEAL}" opacity="0.35"/>`;
    s += `<path d="M${x + 8} ${y + 38} Q${x + 35} ${y + 18} ${x + 60} ${y + 36} T${x + 112} ${y + 34}" fill="none" stroke="#7CE0B8" stroke-width="2.5"/>`;
    for (let i = 0; i < 10; i++) s += `<circle cx="${x + 12 + i * 10}" cy="${y + 36 + Math.sin(i) * 7}" r="2" fill="white"/>`;
    s += `<rect x="${x + 8}" y="${y + 58}" width="60" height="10" rx="2" fill="${AMBER}"/>`;
  }
  return s;
}
function person(x, y) {
  return `<circle cx="${x}" cy="${y}" r="16" fill="#9C6B4E" stroke="${INK}" stroke-width="2"/><path d="M${x - 26} ${y + 60} Q${x - 24} ${y + 20} ${x} ${y + 20} Q${x + 24} ${y + 20} ${x + 26} ${y + 60} Z" fill="${BLUE}" stroke="${INK}" stroke-width="2"/>`;
}

function installation() {
  let s = `<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1000" viewBox="0 0 1600 1000">
  <defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#E3F1F6"/><stop offset="1" stop-color="#F7FBFC"/></linearGradient>
  <pattern id="water" width="40" height="14" patternUnits="userSpaceOnUse"><rect width="40" height="14" fill="#A9D2EC"/><path d="M0 7 Q10 2 20 7 T40 7" stroke="#7FB8DD" stroke-width="2" fill="none"/></pattern></defs>
  <rect width="1600" height="1000" fill="url(#sky)"/>
  <path d="M0 640 Q300 610 640 640 Q800 655 1000 600 Q1300 560 1600 590 L1600 1000 L0 1000 Z" fill="#E6EFE1"/>
  <path d="M690 820 Q800 640 905 520 Q1000 620 1120 820 Z" fill="#D2E3CB" stroke="#A9C39F" stroke-width="2"/>
  <path d="M0 690 Q60 720 40 780 Q20 860 90 900 Q130 940 110 1000 L0 1000 Z" fill="url(#water)" stroke="#7FB8DD" stroke-width="2"/>`;
  s += t(12, 990, "river", 17, BLUE, 'font-style="italic"');

  // plant compound
  s += `<rect x="150" y="575" width="500" height="240" rx="10" fill="#F3F6F2" stroke="${GREY}" stroke-width="2.5" stroke-dasharray="10 6"/>`;
  s += t(165, 805, "Water treatment plant", 19, NAVY, 'font-weight="bold"');
  s += `<path d="M60 760 L180 745" stroke="${INK}" stroke-width="7" stroke-linecap="round"/>`;
  s += t(60, 740, "intake", 15, GREY);
  [[245, 705], [375, 705]].forEach(([cx, cy]) => {
    s += `<ellipse cx="${cx}" cy="${cy + 10}" rx="58" ry="24" fill="#B9C8D2" stroke="${INK}" stroke-width="2"/><ellipse cx="${cx}" cy="${cy}" rx="58" ry="24" fill="#8CC3E3" stroke="${INK}" stroke-width="2"/><ellipse cx="${cx}" cy="${cy}" rx="22" ry="9" fill="#BFDDF0" stroke="${INK}" stroke-width="1.5"/>`;
  });
  s += t(310, 760, "clarifiers", 15, GREY, 'text-anchor="middle"');
  s += `<path d="M455 680 L585 680 L605 735 L475 735 Z" fill="#CFE6F2" stroke="${INK}" stroke-width="2"/>`;
  for (let i = 1; i < 4; i++) s += `<line x1="${455 + i * 32.5 + i * 5}" y1="680" x2="${475 + i * 32.5 + i * 5}" y2="735" stroke="${INK}" stroke-width="1.5"/>`;
  s += t(530, 757, "filters", 15, GREY, 'text-anchor="middle"');
  s += `<rect x="485" y="600" width="70" height="52" fill="#F7E7D4" stroke="${INK}" stroke-width="2"/><path d="M480 600 L520 584 L560 600 Z" fill="${AMBER}" stroke="${INK}" stroke-width="2"/>`;
  s += t(520, 633, "Cl₂", 18, INK, 'text-anchor="middle" font-weight="bold"') + t(520, 670, "dosing", 14, GREY, 'text-anchor="middle"');
  // control building
  s += `<rect x="190" y="590" width="130" height="70" fill="#EEF2F5" stroke="${INK}" stroke-width="2.5"/><rect x="185" y="580" width="140" height="12" fill="${NAVY}"/>`;
  for (let i = 0; i < 3; i++) s += `<rect x="${202 + i * 40}" y="605" width="26" height="22" fill="#9FD3E8" stroke="${INK}" stroke-width="1.5"/>`;
  s += `<rect x="242" y="632" width="22" height="28" fill="${GREY}" stroke="${INK}" stroke-width="1.5"/>`;
  s += t(255, 677, "control room", 14, GREY, 'text-anchor="middle"');
  // clear-water reservoir + pump station
  s += `<rect x="560" y="760" width="80" height="40" fill="#8CC3E3" stroke="${INK}" stroke-width="2"/>` + t(600, 785, "clear water", 13, INK, 'text-anchor="middle"');
  s += `<path d="M640 780 L690 780" stroke="${INK}" stroke-width="7"/>`;
  s += `<rect x="690" y="740" width="90" height="62" fill="#EEF2F5" stroke="${INK}" stroke-width="2.5"/><path d="M684 740 L735 718 L786 740 Z" fill="${GREY}" stroke="${INK}" stroke-width="2"/>`;
  s += `<circle cx="735" cy="772" r="17" fill="${BLUE}" stroke="${INK}" stroke-width="2"/><path d="M727 772 L745 772 M739 765 L746 772 L739 779" stroke="white" stroke-width="3" fill="none"/>`;
  s += t(735, 825, "pump station", 15, GREY, 'text-anchor="middle"');
  s += `<path d="M780 765 Q840 700 870 560" stroke="${INK}" stroke-width="7" fill="none" stroke-linecap="round"/>`;
  s += valve(800, 742, AMBER);
  // tank on hill
  s += `<g stroke="${INK}" stroke-width="2.5"><line x1="870" y1="470" x2="862" y2="560"/><line x1="940" y1="470" x2="948" y2="560"/><line x1="905" y1="470" x2="905" y2="560"/><line x1="866" y1="515" x2="944" y2="515"/>
    <rect x="860" y="400" width="90" height="70" fill="#C7DCE8"/><ellipse cx="905" cy="400" rx="45" ry="12" fill="#E3EEF4"/><ellipse cx="905" cy="470" rx="45" ry="12" fill="#C7DCE8"/></g>`;
  s += t(905, 385, "elevated tank", 16, GREY, 'text-anchor="middle"');
  s += sensor(965, 435, "L", BLUE);
  // main to town
  s += `<path d="M905 560 Q960 600 1040 640" stroke="${INK}" stroke-width="8" fill="none" stroke-linecap="round"/>`;

  // town network
  const H = [640, 750, 860, 960], V = [1040, 1180, 1320, 1460, 1575];
  H.forEach(y => s += `<line x1="1040" y1="${y}" x2="1575" y2="${y}" stroke="#7E929F" stroke-width="7" stroke-linecap="round"/>`);
  V.forEach(x => s += `<line x1="${x}" y1="640" x2="${x}" y2="960" stroke="#7E929F" stroke-width="7" stroke-linecap="round"/>`);
  const houses = [[1065, 680, 1], [1120, 680, 0], [1205, 680, 0], [1260, 680, 1], [1345, 680, 0], [1395, 680, 1], [1485, 680, 0], [1525, 680, 0],
    [1065, 790, 0], [1120, 790, 1], [1205, 790, 1], [1345, 790, 0], [1485, 790, 1], [1525, 790, 0], [1065, 900, 1], [1205, 900, 0], [1260, 900, 0], [1300, 900, 1], [1485, 900, 0]];
  houses.forEach(([x, y, m]) => s += house(x, y, !!m));
  s += `<path d="M1300 705 L1592 705 L1592 978 L1300 978 Z" fill="none" stroke="${PURPLE}" stroke-width="2.5" stroke-dasharray="12 7"/>`;
  s += t(1560, 730, "DMA 3", 17, PURPLE, 'text-anchor="end" font-weight="bold"');
  // leak
  s += `<circle cx="1400" cy="860" r="26" fill="${RED}" opacity="0.18"/><circle cx="1400" cy="860" r="40" fill="none" stroke="${RED}" stroke-width="2" opacity="0.5"/>`;
  s += `<path d="M1400 842 Q1412 860 1400 870 Q1388 860 1400 842 Z" fill="${RED}"/>` + t(1400, 915, "leak", 17, RED, 'text-anchor="middle" font-weight="bold"');
  // field devices
  s += sensor(1010, 620, "F", TEAL) + sensor(1180, 640, "Q", PURPLE) + sensor(1320, 640, "P", BLUE) + sensor(1040, 750, "P", BLUE) + sensor(1460, 860, "P", BLUE) + sensor(1180, 960, "P", BLUE) + sensor(1460, 960, "Q", PURPLE) + sensor(1290, 750, "F", TEAL);
  s += valve(1320, 765) + valve(1370, 860) + valve(1435, 860) + valve(1460, 815);
  s += rtu(1100, 585) + rtu(1530, 585);
  // telemetry link
  s += `<path d="M1115 520 Q900 240 610 250" stroke="${NAVY}" stroke-width="2.5" fill="none" stroke-dasharray="9 7"/><path d="M1545 520 Q1250 110 620 225" stroke="${NAVY}" stroke-width="2.5" fill="none" stroke-dasharray="9 7"/>`;
  s += `<path d="M622 244 L606 250 L622 258" stroke="${NAVY}" stroke-width="2.5" fill="none"/>`;
  s += t(870, 255, "4G / radio telemetry to SCADA (OPC-UA)", 17, NAVY, 'text-anchor="middle" font-style="italic"');
  s += `<path d="M255 380 L255 580" stroke="${NAVY}" stroke-width="2" stroke-dasharray="4 4"/>`;

  // control-room inset
  s += `<rect x="28" y="26" width="590" height="352" rx="14" fill="white" stroke="${NAVY}" stroke-width="2.5"/>`;
  s += t(48, 60, "Control room: SPECTRAL installation", 21, NAVY, 'font-weight="bold"');
  s += rack(50, 95, GREY, "DAF edge", "SCADA, replay") + rack(165, 95, BLUE, "SPECTRAL host", "pack, TimescaleDB") + rack(280, 95, PURPLE, "Model sidecars", "WNTR, GNN, filter");
  s += monitor(405, 92, "map") + monitor(405, 200, "chart");
  s += person(560, 150);
  s += `<rect x="395" y="300" width="205" height="10" fill="#B08A6B" stroke="${INK}" stroke-width="1.5"/>`;
  s += t(500, 345, "Operators: map, bands, chat", 15, GREY, 'text-anchor="middle"');

  // badges: 1 host, 2 DAF/SCADA, 3 sensors, 4 valves and pumps, 5 sidecars, 6 twin on screen
  s += badge(213, 82, "1") + badge(98, 82, "2") + badge(1205, 600, "3") + badge(1348, 735, "4") + badge(800, 700, "4") + badge(328, 82, "5") + badge(540, 92, "6");

  // legend
  const lg = [["P", BLUE, "pressure"], ["F", TEAL, "flow"], ["Q", PURPLE, "quality: Cl₂, turbidity, pH"], ["L", BLUE, "tank level"]];
  let lx = 175;
  s += `<rect x="160" y="858" width="790" height="128" rx="10" fill="white" stroke="#C9D3DA" stroke-width="1.5"/>`;
  lg.forEach(([l, c, d]) => { s += sensor(lx + 15, 888, l, c) + t(lx + 38, 894, d, 15); lx += d.length * 7.6 + 70; });
  s += valve(192, 960) + t(215, 966, "motorised valve", 15);
  s += `<rect x="370" y="953" width="14" height="14" rx="2" fill="${TEAL}"/>` + t(392, 966, "smart meter", 15);
  s += `<rect x="510" y="944" width="20" height="28" rx="3" fill="#E8EEF2" stroke="${INK}" stroke-width="2"/><rect x="514" y="950" width="12" height="5" fill="${TEAL}"/>` + t(540, 966, "RTU", 15);
  s += `<circle cx="625" cy="960" r="12" fill="${AMBER}"/>` + t(625, 965, "n", 13, "white", 'text-anchor="middle" font-weight="bold"') + t(645, 966, "= section of the configuration", 15);
  s += `</svg>`;
  return s;
}

// ---------------------------------------------------------------- layer stack
function plate(cx, y, w, d, top, side, label, sub) {
  const h = 22;
  return `<path d="M${cx - w / 2} ${y} L${cx} ${y + d / 2} L${cx} ${y + d / 2 + h} L${cx - w / 2} ${y + h} Z" fill="${side}" opacity="0.85"/>
  <path d="M${cx + w / 2} ${y} L${cx} ${y + d / 2} L${cx} ${y + d / 2 + h} L${cx + w / 2} ${y + h} Z" fill="${side}"/>
  <path d="M${cx - w / 2} ${y} L${cx} ${y - d / 2} L${cx + w / 2} ${y} L${cx} ${y + d / 2} Z" fill="${top}" stroke="white" stroke-width="2"/>
  ${t(cx, y + 22, label, 27, "white", 'text-anchor="middle" font-weight="bold"')}${t(cx, y + 50, sub, 17, "white", 'text-anchor="middle"')}`;
}
function cube(x, y, s, top, side, label, sub) {
  return `<path d="M${x} ${y} L${x + s} ${y - s / 2} L${x + 2 * s} ${y} L${x + s} ${y + s / 2} Z" fill="${top}"/>
  <path d="M${x} ${y} L${x + s} ${y + s / 2} L${x + s} ${y + s * 1.5} L${x} ${y + s} Z" fill="${side}" opacity="0.8"/>
  <path d="M${x + 2 * s} ${y} L${x + s} ${y + s / 2} L${x + s} ${y + s * 1.5} L${x + 2 * s} ${y + s} Z" fill="${side}"/>
  ${t(x + 2 * s + 18, y + s * 0.45, label, 21, INK, 'font-weight="bold"')}${t(x + 2 * s + 18, y + s * 0.45 + 24, sub, 16, GREY)}`;
}
function stack() {
  let s = `<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="920" viewBox="0 0 1100 920"><rect width="1100" height="920" fill="white"/>`;
  const cx = 340, w = 600, d = 220;
  s += plate(cx, 760, w, d, "#8FA3B0", "#5B6E7A", "DAF", "SCADA, replay, simulator → one signal bus");
  s += plate(cx, 570, w, d, BLUE, "#1F4F6C", "SPECTRAL core", "state, labels, shadow, UQ, modes, audit, AI");
  s += plate(cx, 380, w, d, TEAL, "#12705F", "Water pack", "engine, detectors, planner, tools");
  s += plate(cx, 190, w, d, "#5FC4B6", "#2E8C7F", "Dashboard + chat", "map, bands, approvals");
  // sidecars
  s += cube(735, 250, 52, "#A38BC8", PURPLE, "WNTR", "hydraulics, quality");
  s += cube(735, 420, 52, "#A38BC8", PURPLE, "GNN", "surrogate, Jacobians");
  s += cube(735, 590, 52, "#A38BC8", PURPLE, "Estimator", "EKF / EnKF, leak PF");
  [300, 470, 640].forEach(y => s += `<path d="M720 ${y} L${cx + w / 2 - 40} 392" stroke="${PURPLE}" stroke-width="2.5" stroke-dasharray="8 6" fill="none"/>`);
  s += t(735, 140, "Model sidecars", 24, PURPLE, 'font-weight="bold"') + t(735, 168, "Python, HTTP, stateless", 17, GREY);
  s += `</svg>`;
  return s;
}

// ---------------------------------------------------------------- dashboard mockup
function mockup() {
  const BG = "#232637", PANEL = "#1A1C2C", LINE = "#34384D", TXT = "#E6E9F2", MUTED = "#9AA3B8";
  let s = `<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1000" viewBox="0 0 1600 1000"><rect width="1600" height="1000" fill="${BG}"/>`;
  // sidebar
  s += `<rect width="250" height="1000" fill="#16182A"/><circle cx="40" cy="40" r="16" fill="none" stroke="${RED}" stroke-width="4"/>` + t(68, 48, "SPECTRAL", 24, TXT, 'font-weight="bold"');
  s += t(24, 110, "WATER", 14, MUTED, 'letter-spacing="2"');
  ["Network", "Leaks", "Quality", "Twin health", "Decisions", "Approvals"].forEach((n, i) => {
    const y = 150 + i * 52;
    if (i === 0) s += `<rect x="12" y="${y - 30}" width="226" height="44" rx="8" fill="#2A2E48"/>`;
    s += `<rect x="28" y="${y - 19}" width="20" height="20" rx="4" fill="none" stroke="${i === 0 ? TEAL : MUTED}" stroke-width="2"/>` + t(62, y - 2, n, 20, i === 0 ? TXT : MUTED);
  });
  s += t(24, 500, "PLATFORM", 14, MUTED, 'letter-spacing="2"');
  ["Model registry", "Shadow and drift", "Audit"].forEach((n, i) => s += t(62, 545 + i * 48, n, 19, MUTED) + `<rect x="28" y="${528 + i * 48}" width="20" height="20" rx="4" fill="none" stroke="${MUTED}" stroke-width="2"/>`);
  // top bar
  s += `<rect x="250" y="0" width="1350" height="64" fill="#1D2032"/>` + t(280, 40, "SPECTRAL / water / network", 20, TXT);
  s += `<circle cx="1000" cy="33" r="6" fill="#3BD18A"/>` + t(1014, 40, "Live", 18, TXT);
  s += `<rect x="1070" y="16" width="96" height="32" rx="16" fill="#203A5E"/>` + t(1118, 38, "Mode 4", 17, "#6CB4FF", 'text-anchor="middle"');
  s += `<rect x="1180" y="14" width="250" height="36" rx="8" fill="none" stroke="${LINE}" stroke-width="2"/>` + t(1196, 39, "Source: DAF / OPC-UA", 17, TXT) + `<circle cx="1410" cy="32" r="6" fill="#3BD18A"/>`;
  s += t(1460, 40, "op-alice", 17, MUTED);
  // map panel
  s += `<rect x="270" y="84" width="790" height="560" rx="12" fill="${PANEL}" stroke="${LINE}" stroke-width="2"/>` + t(292, 120, "L-Town · pressure and leak probability", 20, TXT, 'font-weight="bold"');
  let seed = 3; const rnd = () => (seed = (seed * 9301 + 49297) % 233280) / 233280;
  const nx = 11, ny = 7, P = [];
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) P.push([320 + i * 68 + (rnd() - 0.5) * 26, 160 + j * 70 + (rnd() - 0.5) * 22]);
  const col = (i) => { const v = (i % nx) / nx; return v < 0.4 ? "#3BD1A8" : v < 0.7 ? "#4FA3D9" : "#8E7CD6"; };
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) {
    const k = j * nx + i;
    if (i < nx - 1 && rnd() > 0.12) s += `<line x1="${P[k][0]}" y1="${P[k][1]}" x2="${P[k + 1][0]}" y2="${P[k + 1][1]}" stroke="${col(k)}" stroke-width="3" opacity="0.8"/>`;
    if (j < ny - 1 && rnd() > 0.15) s += `<line x1="${P[k][0]}" y1="${P[k][1]}" x2="${P[k + nx][0]}" y2="${P[k + nx][1]}" stroke="${col(k)}" stroke-width="3" opacity="0.8"/>`;
  }
  P.forEach((p, k) => s += `<circle cx="${p[0]}" cy="${p[1]}" r="4.5" fill="${col(k)}"/>`);
  const L = P[3 * nx + 7], Q = P[5 * nx + 3];
  s += `<circle cx="${L[0]}" cy="${L[1]}" r="46" fill="${RED}" opacity="0.18"/><circle cx="${L[0]}" cy="${L[1]}" r="24" fill="${RED}" opacity="0.35"/><circle cx="${L[0]}" cy="${L[1]}" r="8" fill="${RED}"/>`;
  s += t(L[0] + 30, L[1] - 30, "p-412 · 0.71", 17, "#FF8A99", 'font-weight="bold"');
  s += `<circle cx="${Q[0]}" cy="${Q[1]}" r="20" fill="none" stroke="#C59BFF" stroke-width="3"/>` + t(Q[0] + 26, Q[1] + 6, "Cl₂ 0.14 mg/L", 16, "#C59BFF");
  [[P[3 * nx + 6], P[3 * nx + 7]], [P[2 * nx + 7], P[3 * nx + 7]]].forEach(([a, b]) => s += `<rect x="${(a[0] + b[0]) / 2 - 7}" y="${(a[1] + b[1]) / 2 - 7}" width="14" height="14" fill="${AMBER}" transform="rotate(45 ${(a[0] + b[0]) / 2} ${(a[1] + b[1]) / 2})"/>`);
  // legend in map
  s += `<rect x="292" y="598" width="12" height="12" fill="#3BD1A8"/>` + t(310, 609, "high", 14, MUTED) + `<rect x="350" y="598" width="12" height="12" fill="#4FA3D9"/>` + t(368, 609, "mid", 14, MUTED) + `<rect x="402" y="598" width="12" height="12" fill="#8E7CD6"/>` + t(420, 609, "low pressure", 14, MUTED);
  // alert card
  s += `<rect x="1080" y="84" width="500" height="150" rx="12" fill="${PANEL}" stroke="${RED}" stroke-width="2"/>`;
  s += t(1102, 120, "Leak suspected · pipe p-412", 21, "#FF8A99", 'font-weight="bold"') + t(1102, 152, "probability 0.71 · 3.2 ± 0.8 L/s", 19, TXT) + t(1102, 182, "since 14:05 · detected by residual CUSUM", 17, MUTED) + t(1102, 212, "model: Estimator · DataDriven + Physics", 15, MUTED);
  // quality card
  s += `<rect x="1080" y="248" width="500" height="100" rx="12" fill="${PANEL}" stroke="#9B7BE0" stroke-width="2"/>`;
  s += t(1102, 284, "Chlorine low at n31", 20, "#C59BFF", 'font-weight="bold"') + t(1102, 316, "0.14 mg/L (limit 0.2) · source trace: tank T1", 17, TXT);
  // recommendation card
  s += `<rect x="1080" y="362" width="500" height="282" rx="12" fill="${PANEL}" stroke="${AMBER}" stroke-width="2"/>`;
  s += t(1102, 398, "Recommendation · isolate segment S-17", 20, "#FFC27A", 'font-weight="bold"');
  s += t(1102, 432, "Close V-ISO-17 and V-ISO-18", 18, TXT) + t(1102, 462, "38 customers out · supply rerouted via p-388", 17, TXT);
  s += t(1102, 492, "Min pressure kept: 94% [WNTR run 8812]", 17, TXT) + t(1102, 520, "Water saved vs manual: about 41 m³", 17, TXT);
  s += `<rect x="1102" y="560" width="210" height="50" rx="8" fill="${TEAL}"/>` + t(1207, 592, "Approve (Mode 4)", 18, "white", 'text-anchor="middle" font-weight="bold"');
  s += `<rect x="1328" y="560" width="120" height="50" rx="8" fill="none" stroke="${MUTED}" stroke-width="2"/>` + t(1388, 592, "Details", 18, TXT, 'text-anchor="middle"');
  // chart panel
  s += `<rect x="270" y="660" width="790" height="320" rx="12" fill="${PANEL}" stroke="${LINE}" stroke-width="2"/>` + t(292, 696, "Sensor n54 · twin vs reading, 90% band", 20, TXT, 'font-weight="bold"');
  let up = "", lo = "", mid = "", dots = "";
  for (let i = 0; i <= 60; i++) {
    const x = 300 + i * 12.3, base = 830 - 55 * Math.sin(i / 7) - (i > 44 ? 30 : 0), hw = 10 + (i > 44 && i < 50 ? 18 : 0);
    up += `${i ? "L" : "M"}${x} ${base - hw} `; lo = `L${x} ${base + hw} ` + lo; mid += `${i ? "L" : "M"}${x} ${base} `;
    dots += `<circle cx="${x}" cy="${base + Math.sin(i * 2.3) * 7}" r="3" fill="white"/>`;
  }
  s += `<path d="${up}${lo.replace(/^L/, "L")}Z" fill="${TEAL}" opacity="0.3"/><path d="${mid}" stroke="#3BD1A8" stroke-width="3" fill="none"/>${dots}`;
  s += `<line x1="${300 + 44 * 12.3}" y1="715" x2="${300 + 44 * 12.3}" y2="960" stroke="${RED}" stroke-width="2" stroke-dasharray="6 5"/>`;
  s += t(300 + 44 * 12.3 + 8, 735, "leak", 15, "#FF8A99");
  // chat panel
  s += `<rect x="1080" y="660" width="500" height="320" rx="12" fill="${PANEL}" stroke="${LINE}" stroke-width="2"/>` + t(1102, 696, "Ask the twin", 20, TXT, 'font-weight="bold"');
  s += `<rect x="1250" y="714" width="310" height="44" rx="12" fill="#2E5D9E"/>` + t(1266, 742, "Why is pressure low in area C?", 17, "white");
  s += `<rect x="1100" y="772" width="440" height="132" rx="12" fill="#2A2E48"/>`;
  ["Most likely a leak at p-412 (0.71).", "Isolating S-17 keeps minimum pressure", "at 94% of live nodes [WNTR run 8812].", "Send to the approval queue?"].forEach((l, i) => s += t(1116, 802 + i * 28, l, 17, TXT));
  s += `<rect x="1100" y="920" width="460" height="42" rx="10" fill="none" stroke="${LINE}" stroke-width="2"/>` + t(1116, 947, "Ask about the network…", 16, MUTED);
  // roman badges
  const B = (x, y, n) => `<circle cx="${x}" cy="${y}" r="22" fill="${AMBER}" stroke="white" stroke-width="3"/>${t(x, y + 7, n, 19, "white", 'text-anchor="middle" font-weight="bold"')}`;
  s += B(1035, 108, "IV") + B(1556, 108, "II") + B(1556, 386, "V") + B(1556, 585, "III") + B(1035, 684, "I") + B(1556, 684, "AI");
  s += `</svg>`;
  return s;
}

// ---------------------------------------------------------------- icons
async function icons() {
  const React = require("react"), RDS = require("react-dom/server");
  const fa = require("react-icons/fa6");
  const want = { database: "FaDatabase", server: "FaServer", water: "FaWater", brain: "FaBrain", chart: "FaChartLine", shield: "FaShieldHalved",
    robot: "FaRobot", comments: "FaComments", usercheck: "FaUserCheck", map: "FaMapLocationDot", gauge: "FaGaugeHigh", network: "FaNetworkWired",
    filter: "FaFilter", route: "FaRoute", warn: "FaTriangleExclamation", flask: "FaFlask", lock: "FaLock", clipboard: "FaClipboardCheck",
    diagram: "FaDiagramProject", python: "FaPython", tower: "FaTowerBroadcast", sliders: "FaSliders", bolt: "FaBolt", clock: "FaClock",
    undo: "FaRotateLeft", hand: "FaHand", eye: "FaEye", calendar: "FaCalendarDays", users: "FaUsers", tags: "FaTags", faucet: "FaFaucetDrip", cogs: "FaGears" };
  fs.mkdirSync(path.join(OUT, "icons"), { recursive: true });
  for (const [k, name] of Object.entries(want)) {
    const C = fa[name];
    if (!C) { console.log("missing icon", name); continue; }
    const svg = RDS.renderToStaticMarkup(React.createElement(C, { color: "#FFFFFF", size: 256 }));
    await sharp(Buffer.from(svg)).png().toFile(path.join(OUT, "icons", `${k}.png`));
  }
  console.log("icons done");
}

(async () => {
  fs.writeFileSync(path.join(OUT, "installation.svg"), installation());
  await png(installation(), "fig_installation.png", 144);
  await png(stack(), "fig_stack.png", 144);
  await png(mockup(), "fig_mockup.png", 144);
  await icons();
})();
