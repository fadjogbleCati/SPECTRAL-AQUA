# Model card: S-17 leak / burst classifier (`aqua.s17-leak-classifier` 0.1.0)

| | |
|---|---|
| Task | classification: `none` / `leak` / `burst` on segment S-17 (DMA3) |
| SPECTRAL labels | model_class `DataDriven`, input_basis `Simulated`, may_default `false`, advisory |
| Contract | spectral-sidecar-onnx/1. `s17_leak_classifier.validation.json` is **PASS**. |
| Files | `spectral_model.yaml` (spec), `train.py`, `s17_leak_classifier.onnx` (203 KiB) |

## What it does

The input is 10 minutes of process time at a 60 s sample period (W = 10), made of:
- DMA3 flow and pressure;
- DMA2 flow and pressure, as a reference;
- pump-station discharge pressure;
- the process hour.

The output is a probability for each class. It is a **worked example of the pipeline**, not a
production detector.

## Training data

- One run of the twin: 15.3 process hours, 9 157 samples, recorded by the gateway's Parquet recorder.
- Faults came from `scripts/daf_campaign.py --time-scale 60 --compress 3 --seed 5`. The campaign
  injected leaks, bursts and confounding faults (DMA3 pressure transmitter, DMA3 analyzer, pump PU-1).
- Labels: the simulator's ground truth, `label.leak`.
- This gave 831 windows (75 could not be scored because of gaps): none 415, leak 298, burst 118.
- Split: by time. The first 70 % trains and the last 30 % tests.

## Results (held-out last 30 %, 250 windows)

| Class | Precision | Recall |
|---|---|---|
| none | 0.45 | 0.96 |
| leak | 0.92 | 0.18 |
| burst | 0.93 | 0.93 |

- **Bursts** are found reliably.
- **Small leaks are mostly missed.** A leak's extra flow is small next to the daily swing in
  demand, and a forest trained on raw values from 15 hours of one run can't separate the two.

These are the next steps a data scientist would take, all inside the same template:
- record more runs on different days;
- add derived features inside the graph, such as flow minus the same hour's baseline, or the
  night-flow trend;
- or use the estimator / GNN residuals as features.

The PLC's own `burst3` and `nightFlow3` alarms in the `alarms` column are the baseline to beat.

## Limits

- Simulator only, with one leak location and one size per class.
- Not valid with V-DMA3 or V-ISO-17/18 closed, under fire flow, or with valve line-ups never seen in training.
- Must be retrained on measured data before it leaves shadow mode.

## Reproduce

```
python scripts/daf_campaign.py --gateway http://localhost:5081 --hours 15 --time-scale 60 --compress 3 --seed 5
cd model-template/examples/s17_leak_classifier && python train.py --lake ../../../data/daf
cd ../.. && python -m spectral_sdk validate examples/s17_leak_classifier/s17_leak_classifier.onnx --lake ../data/daf
```

Run the campaign against a twin you can disturb, because it injects faults into that plant.
