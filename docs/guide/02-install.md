# 2. Installation for developers

This chapter takes you from a fresh Windows machine to a running twin, then shows how to run
each part on its own and how to run the tests.

## 2.1 Prerequisites

| Tool | Version used | Needed for | Check |
|---|---|---|---|
| Git | any | cloning | `git --version` |
| .NET SDK | 10.0 | the gateway | `dotnet --version` → `10.0.x` |
| Node.js + npm | 20 or newer (built with 26) | the HMI | `node --version` |
| MATLAB | R2026b | the soft-PLC | `matlab -batch "version"` |
| Simulink + Simulink PLC Coder | R2026b | only `plc-simulink/` (block diagrams, Structured Text) | — |
| Python | 3.10 or newer (built with 3.12) | the model template, the campaign script | `python --version` |

Notes:
- The scripts `start.bat` and `stop.bat` are for **Windows**. On Linux or macOS, start the three
  parts by hand (section 2.4).
- `start.bat` looks for `matlab` on the `PATH`, then in `C:\Program Files\MATLAB\R2026b\bin`.
- **Operators and data scientists do not need MATLAB.** They need the running twin (someone runs
  it) or only the Parquet files. The model template works on the sample data shipped in the repo.

## 2.2 Get the code

```bash
git clone https://github.com/fadjogbleCati/SPECTRAL-AQUA.git
cd SPECTRAL-AQUA
```

```
SPECTRAL-AQUA/
├── start.bat, stop.bat          one-click start / stop (Windows)
├── plc-matlab/                  soft-PLC programs, simulated plant, runtime, tests
├── plc-simulink/                Simulink models, generated Structured Text, equivalence tests
├── backend/WaterGateway/        .NET gateway (appsettings.json = configuration)
├── frontend/                    React HMI (Vite)
├── model-template/              ONNX model kit, SDK, examples, sample data
├── scripts/                     daf_campaign.py, stop-app.ps1
├── docs/                        this guide, DAF lake design, plan, architecture deck
└── data/                        created at run time: daf/ (Parquet lake), network/ (history) — not in git
```

## 2.3 First start (Windows)

```bat
start.bat
```

What it does:

```mermaid
flowchart TD
    A[start.bat] --> B{dotnet, npm,<br/>MATLAB found?}
    B -- no --> X[stops with an error]
    B -- yes --> C{port 5081 free?}
    C -- no --> Y["stops: already running,<br/>run stop.bat first"]
    C -- yes --> D["npm install<br/>(first run only)"]
    D --> E["window 'Water Gateway':<br/>dotnet run → :5081, PLC link :5021"]
    E --> F["window 'Water PLC (MATLAB)':<br/>matlab -batch water_plc_main<br/>(20–40 s to boot)"]
    F --> G[wait until :5081 listens]
    G --> H["window 'Water HMI':<br/>npm run dev → :5174"]
    H --> I[opens http://localhost:5174]
```

After about a minute the HMI shows **PLC ONLINE** in the top right corner. Each part logs to its
own console window.

| Variant | Command |
|---|---|
| Gateway + HMI only; you run the PLC from the MATLAB desktop (to debug it) | `start.bat desktop`, then in MATLAB: `cd plc-matlab; water_plc_main` |
| Stop everything | `stop.bat` |

`stop.bat` first asks the PLC to stop cleanly (it creates `plc-matlab/plc.stop`, which the PLC
polls), then stops the gateway, the Vite server and their console windows. It only touches this
project's processes; your MATLAB desktop and other dotnet or node programs keep running.

## 2.4 Each part on its own

Start them in this order: gateway, PLC, HMI. The PLC retries the gateway by itself, so the order
between those two is not strict.

**Gateway** (REST + SignalR on 5081, PLC link on 5021):
```bash
cd backend/WaterGateway
dotnet run
```

**Soft-PLC** (in MATLAB, or headless):
```matlab
cd plc-matlab
water_plc_main                                   % connects to 127.0.0.1:5021
% water_plc_main("127.0.0.1", 5022, inf, "C:/tmp/net.json")   % other port, own network file
```
```bash
matlab -batch "cd plc-matlab; water_plc_main"
```

**HMI** (Vite dev server on 5174, proxies `/api` and `/hubs` to 5081):
```bash
cd frontend
npm install        # once
npm run dev
```

**Without a browser dev server:** `npm run build` writes the HMI into
`backend/WaterGateway/wwwroot/`, and the gateway serves it on http://localhost:5081.

**Offline PLC run, no gateway at all:**
```matlab
cd plc-matlab
run_water_demo("offline")    % 24 h with a burst at 02:00: no action vs Mode 5 isolation, plotted
```

## 2.5 Configuration

The gateway reads `backend/WaterGateway/appsettings.json`:

```json
{
  "Urls": "http://localhost:5081",
  "Plc": { "Port": 5021, "AckTimeoutMs": 2000 },
  "Daf": { "Enabled": true, "Root": "../../data/daf", "SamplePeriodS": 0, "RollMinutes": 10, "RowGroupSeconds": 60 },
  "Network": { "Root": "../../data/network" },
  "Spectral": { "ApiKey": "" }
}
```

| Key | Meaning |
|---|---|
| `Urls` | Where the gateway listens. The HMI proxy expects 5081. |
| `Plc:Port` | TCP port the PLC connects to. |
| `Plc:AckTimeoutMs` | How long a command waits for the PLC's acknowledgement. |
| `Daf:Enabled` | `false` turns the Parquet recorder off completely (no buttons work). |
| `Daf:Root` | Lake folder, relative to the gateway folder. |
| `Daf:SamplePeriodS` | `0` records every PLC status line; a number keeps at most one sample per that many seconds of process time. |
| `Daf:RollMinutes` | A new Parquet file every N minutes. |
| `Network:Root` | Where every loaded network version is kept. |
| `Spectral:ApiKey` | If set, `/api/spectral/*` requires the header `X-Spectral-Key`. **Never commit a real key**: set it with an environment variable (`Spectral__ApiKey`) or `dotnet user-secrets`. |

Any key can be overridden by an environment variable with `__` for `:`, for example
`Daf__Root=D:\lake`. Run settings that operators change (modes, bands, network, recorder state)
are set on the HMI, not in files.

## 2.6 Tests

| Part | Command | Expected |
|---|---|---|
| PLC programs | in MATLAB: `cd plc-matlab; runtests(["test_treatment" "test_pump_station" "test_quality" "test_network" "test_scenarios" "test_topology"])` | all pass |
| Simulink = MATLAB | `cd plc-simulink; test_water_simulink_equivalence` | `EQUIVALENT` on every scan |
| Generated ST = Simulink | `cd plc-simulink; test_water_generated_st` | `EQUIVALENT` |
| Gateway builds | `cd backend/WaterGateway; dotnet build` | 0 errors |
| HMI type check | `cd frontend; npx tsc -b` | no output |
| Model SDK | `cd model-template; python -m pytest tests -q` | all pass |

## 2.7 Python environment for data work

```bash
cd model-template
python -m venv .venv
.venv\Scripts\activate            # Linux / macOS: source .venv/bin/activate
pip install -r requirements.txt   # numpy, pandas, pyarrow, pyyaml, onnx, onnxruntime, scikit-learn, skl2onnx
python -m spectral_sdk lake sample-data/daf
```

Expected output:
```
1 run(s), 9157 samples, 78 tags
  20261214T121900Z-db6c2a     9157 samples  process    0.00 -   15.26 h  time scale 60
label.leak: {'none': 4977, 'leak': 2975, 'burst': 1205}
```

PyTorch is optional (`pip install torch`), only if you train with it.

## 2.8 Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `start.bat` says port 5081 is in use | The app is already running, or another program uses 5081. Run `stop.bat`, or find the program with `netstat -ano \| findstr :5081`. |
| HMI shows **PLC OFFLINE** | MATLAB is still booting (wait 40 s), or the PLC window shows an error. Check the "Water PLC (MATLAB)" window. |
| Browser console: `ECONNREFUSED` / SignalR negotiation stopped | The gateway is not up yet, or was restarted. The HMI reconnects by itself. |
| Recorder buttons answer "not found (404)" | The gateway is an older build. Stop it and run `dotnet run` again. |
| A network is refused on *Apply to PLC* | The pump station must be OFF with no pump running. The page offers *Switch pump station OFF*. |
| `python -m spectral_sdk` not found | Run it from `model-template/`, or add that folder to `PYTHONPATH`. |
| `train.py` says "no training windows for class(es)" | Your lake has no data with that label. Record a fault campaign first (chapter 4). |

## 2.9 Building the release packages

The two zips for the teams (see the [guide index](README.md#packages-for-each-team)) are built by
one script. It needs the .NET 10 SDK, Node.js, and MATLAB R2026b **with MATLAB Compiler**:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-packages.ps1 -Version 1.0.0
```

```mermaid
flowchart LR
    M["plc-matlab/<br/>water_plc_app.m"] -- "MATLAB Compiler" --> PE["water_plc_app.exe"]
    F["frontend/"] -- "vite build" --> W["wwwroot/"]
    G["backend/WaterGateway/"] -- "dotnet publish<br/>self-contained" --> GE["WaterGateway.exe"]
    PE & W & GE --> DZ[["spectral-aqua-demo-1.0.0.zip"]]
    T["model-template/, docs/guide/,<br/>scripts/daf_campaign.py"] --> KZ[["spectral-model-kit-1.0.0.zip"]]
```

What it does:
1. Compiles the soft-PLC (`plc-matlab/water_plc_app.m`) into `water_plc_app.exe`. This takes a
   few minutes; `-SkipPlc` reuses the last build.
2. Builds the HMI and publishes the gateway as one self-contained `WaterGateway.exe` that serves
   the HMI on port 5081.
3. Assembles `dist/spectral-aqua-demo-<version>/`. The package adds:
   - `start-demo.bat`, `stop-demo.bat` and a README for testers (from `packaging/demo/`);
   - an `appsettings.json` whose data folders point to the package's own `data\` folder.
4. Assembles `dist/spectral-model-kit-<version>/`, with a README for data scientists (from
   `packaging/model-kit/`).
5. Zips both into `dist/` (git-ignored).

Notes:
- The compiled PLC runs on the free **MATLAB Runtime R2026b**. No MATLAB licence is needed on the
  tester's PC. If a full MATLAB R2026b is installed instead, `start-demo.bat` uses it.
- In the compiled PLC, `plc.stop` and `network.retain.json` live in the package's `plc\` folder.
- `start-demo.bat` takes other ports from `SPECTRAL_HTTP_PORT` and `SPECTRAL_PLC_PORT`, so a test
  copy can run next to a development copy.
- The SDK installs with pip (`model-template/pyproject.toml`). Data scientists can also install
  it straight from GitHub:
  `pip install "git+https://github.com/fadjogbleCati/SPECTRAL-AQUA.git#subdirectory=model-template"`.
- To share a version, attach both zips to a GitHub Release.

Next: [3. Using the HMI](03-using-the-hmi.md).
