# SPECTRAL-AQUA user and developer guide

SPECTRAL-AQUA is a digital twin of a drinking-water system: a treatment works, chlorine dosing, a
pump station with an elevated tank, and a distribution network of district metered areas (DMAs).
A soft-PLC runs the control logic. An operator HMI shows the plant and drives it. A recorder
writes every signal to Parquet files. Data scientists turn those files into ONNX models that
SPECTRAL can run.

![The operator page of the HMI](images/hmi-operator.png)

## Chapters

| # | Chapter | For | What you learn |
|---|---|---|---|
| 1 | [Overview and architecture](01-overview.md) | everyone | the parts, how data flows, the words used everywhere (DMA, Mode 4 / Mode 5, run, DAF) |
| 2 | [Installation for developers](02-install.md) | developers | prerequisites, first start, each part on its own, tests, troubleshooting |
| 3 | [Using the HMI](03-using-the-hmi.md) | operators, demo presenters | every tab, step by step: modes, faults, valves, SPECTRAL Mode 4 / 5, network setup |
| 4 | [Recording data](04-recording-data.md) | operators, data scientists | start / pause / stop the recorder, the lake layout, labelled fault campaigns, reading the files |
| 5 | [The ONNX model template](05-model-template.md) | data scientists | the contract, the model spec, the SDK, validation, the worked S-17 leak classifier |
| 6 | [Tutorial: build your own model](06-build-your-own-model.md) | data scientists | from recorded data to a validated ONNX file, step by step, with a new example (tank level forecast) |
| 7 | [Reference](07-reference.md) | developers | REST API, SignalR, PLC commands, configuration, ports, file layout |

## Packages for each team

You do not need the whole repository to work with SPECTRAL-AQUA. Each release has two zips:

| Package | For | Contains | Needs |
|---|---|---|---|
| `spectral-aqua-demo-<version>.zip` | demo users, testers | the gateway with the HMI built in, the compiled soft-PLC, start / stop scripts, the campaign script, this guide | Windows 10/11 and the free **MATLAB Runtime R2026b**. No .NET, Node.js, Python or MATLAB licence. |
| `spectral-model-kit-<version>.zip` | data scientists | `model-template/` (installable SDK, examples, sample data), the campaign script, this guide | Python 3.10+ |

The demo team records data (chapter 4) and sends the `data\daf` folder to the data scientists,
who train and validate models with the kit (chapters 5–6). How the zips are built: chapter 2.9.

```mermaid
flowchart LR
    DEV["Developers<br/>(this repository)"] -- "scripts/build-packages.ps1" --> DEMO["Demo package<br/>testers"]
    DEV --> KIT["Model kit<br/>data scientists"]
    DEMO -- "recorded data (zip)" --> KIT
    KIT -- "model.onnx + validation report" --> SP["SPECTRAL registry"]
```

## Reading paths

```mermaid
flowchart LR
    A([New to the project]) --> C1[1 Overview]
    C1 --> Q{Your role?}
    Q -->|developer| C2[2 Install] --> C7[7 Reference]
    Q -->|operator / presenter| C3[3 HMI] --> C4[4 Recording]
    Q -->|data scientist| C4b[4 Recording] --> C5[5 Template] --> C6[6 Tutorial]
```

## In a hurry

```bat
start.bat                    :: gateway + HMI + MATLAB soft-PLC, opens http://localhost:5174
stop.bat
```

```bash
cd model-template
pip install -r requirements.txt
python examples/t1_level_forecast/train.py                    # trains on the sample lake
python -m spectral_sdk validate examples/t1_level_forecast/t1_level_forecast.onnx --lake sample-data/daf
```

Other documents in the repository:
- [`docs/DAF-PARQUET-LAKE.md`](../DAF-PARQUET-LAKE.md): design of the Parquet recorder.
- [`model-template/CONTRACT.md`](../../model-template/CONTRACT.md): the ONNX sidecar contract.
- [`plc-matlab/README.md`](../../plc-matlab/README.md): the PLC programs in detail.
- [`plc-simulink/README.md`](../../plc-simulink/README.md): Simulink models and generated Structured Text.
