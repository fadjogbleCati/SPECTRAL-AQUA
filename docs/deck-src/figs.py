"""Illustrative figures for the SPECTRAL-Water deck (synthetic data, labelled as such on the slides)."""
import sys, numpy as np, networkx as nx
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch

OUT = sys.argv[1]
NAVY, TEAL, BLUE, PURPLE, AMBER, RED, GREY = "#0B3C5D", "#1B998B", "#2E6F95", "#7B5EA7", "#E08E2B", "#D1495B", "#6F8796"
plt.rcParams.update({"font.family": "Calibri", "font.size": 12, "axes.edgecolor": "#B8C4CC", "axes.labelcolor": "#0F2A3D",
                     "xtick.color": "#4A5A66", "ytick.color": "#4A5A66", "axes.spines.top": False, "axes.spines.right": False})
rng = np.random.default_rng(7)

# ---------- 1. estimation loop chart ----------
t = np.arange(0, 72, 5 / 60)
daily = 4.0 * np.sin(2 * np.pi * (t - 6) / 24) + 1.5 * np.sin(4 * np.pi * t / 24)
true = 52 + daily
leak_t = 46
true = true - np.where(t > leak_t, 3.2 * (1 - np.exp(-(t - leak_t) / 0.7)), 0)
meas = true + rng.normal(0, 0.45, t.size)
bias = 4.5 * np.exp(-t / 9)                       # uncalibrated twin offset fades
half = 0.6 + 4.0 * np.exp(-t / 8)                 # band narrows
detect_t = 49.5
miss = np.where((t > leak_t) & (t < detect_t), 3.2 * (1 - np.exp(-(t - leak_t) / 0.7)), 0)
pred = true + bias + miss
half = half + np.where((t > leak_t) & (t < detect_t + 2), 1.2, 0)

fig, axes = plt.subplots(1, 3, figsize=(13.5, 4.1), gridspec_kw={"width_ratios": [2.3, 1.3, 1.1]})
ax = axes[0]
ax.fill_between(t, pred - half, pred + half, color=TEAL, alpha=0.22, lw=0, label="twin 90% band")
ax.plot(t, pred, color=TEAL, lw=2, label="twin prediction")
ax.plot(t[::3], meas[::3], ".", color=NAVY, ms=3.5, label="sensor reading")
ax.axvline(leak_t, color=RED, lw=1.2, ls="--"); ax.text(leak_t - 0.8, 61.5, "leak starts", color=RED, ha="right", fontsize=11)
ax.axvline(detect_t, color=AMBER, lw=1.2, ls="--"); ax.text(detect_t + 0.8, 61.5, "alarm, leak added\nto the twin", color=AMBER, ha="left", va="top", fontsize=11)
ax.annotate("uncalibrated: wide, offset", xy=(3, 57.2), xytext=(5, 61.3), fontsize=11, color=NAVY, arrowprops=dict(arrowstyle="->", color=NAVY))
ax.set_xlabel("hours"); ax.set_ylabel("pressure head (m)"); ax.set_title("Pressure at sensor n54: twin vs reading", loc="left", fontsize=13, color=NAVY)
ax.set_ylim(38, 63); ax.legend(loc="lower left", fontsize=10, frameon=False, ncol=3)

ax = axes[1]
th = np.arange(0, 48, 0.25)
est = 105 + 25 * np.exp(-th / 7) + rng.normal(0, 0.6, th.size) * np.exp(-th / 20)
sd = 1.5 + 14 * np.exp(-th / 7)
ax.fill_between(th, est - 1.64 * sd, est + 1.64 * sd, color=PURPLE, alpha=0.2, lw=0)
ax.plot(th, est, color=PURPLE, lw=2); ax.axhline(105, color=NAVY, lw=1, ls=":")
ax.text(47, 106.5, "true C = 105", ha="right", fontsize=10, color=NAVY)
ax.text(1, 152, "EPANET file: C = 130", fontsize=10, color=PURPLE)
ax.set_ylim(80, 158)
ax.set_xlabel("hours"); ax.set_ylabel("Hazen-Williams C"); ax.set_title("Roughness group 7 converges", loc="left", fontsize=13, color=NAVY)

ax = axes[2]
nodes = ["n412", "n409", "n415", "n388", "other"]; p = [0.71, 0.14, 0.08, 0.04, 0.03]
bars = ax.barh(nodes[::-1], p[::-1], color=[GREY, GREY, GREY, GREY, RED])
for b, v in zip(bars, p[::-1]): ax.text(v + 0.02, b.get_y() + b.get_height() / 2, f"{v:.2f}", va="center", fontsize=11)
ax.set_xlim(0, 0.95); ax.set_xlabel("posterior probability"); ax.set_title("Leak location, 3 h after onset", loc="left", fontsize=13, color=NAVY)
fig.tight_layout(); fig.savefig(f"{OUT}/fig_loop.png", dpi=200); plt.close(fig)

# ---------- 2. isolation and reroute on a network ----------
G = nx.grid_2d_graph(9, 6)
pos = {n: (n[0] + rng.normal(0, 0.12), n[1] + rng.normal(0, 0.12)) for n in G}
for e in [((2, 2), (3, 3)), ((5, 1), (6, 2)), ((6, 4), (7, 5))]: G.add_edge(*e)
for e in [((1, 4), (1, 5)), ((7, 0), (8, 0)), ((4, 5), (5, 5))]: G.remove_edge(*e)
src = (0, 3); pos[src] = (-0.9, 3.0); G.add_edge(src, (0, 2)) if False else None
leak = ((5, 2), (5, 3))
isolated_nodes = {(5, 2), (5, 3)}
closed = [((4, 2), (5, 2)), ((5, 1), (5, 2)), ((6, 3), (5, 3)), ((5, 4), (5, 3)), ((4, 3), (5, 3)), ((6, 2), (5, 2))]
closed = [e for e in closed if G.has_edge(*e)]
reroute = [(0, 3), (1, 3), (2, 3), (3, 3), (4, 3), (4, 4), (5, 4), (6, 4), (7, 4), (7, 3), (7, 2), (6, 2)]
reroute = [n for n in reroute]
dist = nx.single_source_shortest_path_length(G, (0, 3))
head = {n: 58 - 2.0 * dist[n] + rng.normal(0, 0.8) for n in G}

fig, ax = plt.subplots(figsize=(8.2, 5.6))
for u, v in G.edges():
    xs, ys = zip(pos[u], pos[v]); ax.plot(xs, ys, color="#C9D3DA", lw=3, zorder=1, solid_capstyle="round")
for i in range(len(reroute) - 1):
    a, b = reroute[i], reroute[i + 1]
    if G.has_edge(a, b):
        ax.add_patch(FancyArrowPatch(pos[a], pos[b], arrowstyle="-|>", mutation_scale=14, color=TEAL, lw=3.2, zorder=3, shrinkA=6, shrinkB=6))
(xa, ya), (xb, yb) = pos[leak[0]], pos[leak[1]]
ax.plot([xa, xb], [ya, yb], color=RED, lw=5, zorder=2)
ax.scatter([(xa + xb) / 2], [(ya + yb) / 2], s=900, color=RED, alpha=0.18, zorder=2)
ax.text((xa + xb) / 2 + 0.15, (ya + yb) / 2, "leak\np = 0.71", color=RED, fontsize=12, fontweight="bold", va="center")
for u, v in closed:
    (x1, y1), (x2, y2) = pos[u], pos[v]; mx, my = x1 + 0.35 * (x2 - x1), y1 + 0.35 * (y2 - y1)
    ax.scatter([mx], [my], marker="X", s=170, color=AMBER, edgecolor=NAVY, linewidth=1, zorder=4)
live = [n for n in G if n not in isolated_nodes]
sc = ax.scatter([pos[n][0] for n in live], [pos[n][1] for n in live], c=[head[n] for n in live], cmap="viridis", vmin=36, vmax=58, s=70, edgecolor="white", linewidth=1, zorder=5)
ax.scatter([pos[n][0] for n in isolated_nodes], [pos[n][1] for n in isolated_nodes], s=70, facecolor="white", edgecolor=GREY, linewidth=1.5, zorder=5)
ax.scatter([pos[(0, 3)][0] - 0.5], [pos[(0, 3)][1]], marker="s", s=260, color=BLUE, zorder=5)
ax.plot([pos[(0, 3)][0] - 0.5, pos[(0, 3)][0]], [pos[(0, 3)][1]] * 2, color=BLUE, lw=3, zorder=1)
ax.text(pos[(0, 3)][0] - 0.5, pos[(0, 3)][1] + 0.35, "tank", ha="center", fontsize=11, color=BLUE)
cb = fig.colorbar(sc, ax=ax, fraction=0.035, pad=0.02); cb.set_label("pressure head after isolation (m)")
from matplotlib.lines import Line2D
hand = [Line2D([], [], color=RED, lw=5, label="suspected pipe"), Line2D([], [], marker="X", color=AMBER, ls="", ms=11, markeredgecolor=NAVY, label="valve closed"),
        Line2D([], [], color=TEAL, lw=3, label="rerouted supply"), Line2D([], [], marker="o", color="white", markeredgecolor=GREY, ls="", ms=9, label="isolated, 38 customers")]
ax.legend(handles=hand, loc="upper center", bbox_to_anchor=(0.5, -0.02), ncol=4, frameon=False, fontsize=11)
ax.set_aspect("equal"); ax.axis("off")
ax.text(-1.4, 5.55, "Option A · min pressure kept at all live nodes: 94% (WNTR, 24 h, 50 filter states)", fontsize=11, color=NAVY)
fig.tight_layout(); fig.savefig(f"{OUT}/fig_isolation.png", dpi=200); plt.close(fig)

# ---------- 3. water lost by autonomy mode ----------
m = np.linspace(0, 300, 601)
q = 3.2 * 60 / 1000  # m3 per minute at 3.2 L/s
def lost(t_iso): return np.where(m < t_iso, q * m, q * t_iso)
fig, ax = plt.subplots(figsize=(7.4, 4.6))
for t_iso, col, lab in [(240, GREY, "Shadow: advice, crew isolates by hand (~4 h)"), (25, AMBER, "Mode 4: operator approves (~25 min)"), (4, RED, "Mode 5: closes within envelope (~4 min)")]:
    ax.plot(m, lost(t_iso), color=col, lw=2.6, label=lab)
    ax.text(302, q * t_iso, f"{q * t_iso:.0f} m³" if q * t_iso >= 1 else f"{q * t_iso:.1f} m³", va="center", fontsize=12, color=col, fontweight="bold")
ax.set_xlim(0, 330); ax.set_ylim(0, 52)
ax.set_xlabel("minutes after detection"); ax.set_ylabel("water lost after detection (m³)")
ax.set_title("Same 3.2 L/s leak, three levels of autonomy", loc="left", fontsize=13, color=NAVY)
ax.legend(loc="upper left", frameon=False, fontsize=11)
fig.tight_layout(); fig.savefig(f"{OUT}/fig_modes.png", dpi=200); plt.close(fig)
print("figures written")
