# Model card: tank T1 level, 30 min ahead (`aqua.t1-level-forecast` 0.1.0)

| | |
|---|---|
| Task | regression: the level of elevated tank T1 (%) 30 minutes ahead |
| SPECTRAL labels | model_class `DataDriven`, input_basis `Simulated`, may_default `false`, advisory |
| Contract | spectral-sidecar-onnx/1. `t1_level_forecast.validation.json` is **PASS**. |
| Files | `spectral_model.yaml` (spec), `train.py`, `t1_level_forecast.onnx` (3 KiB) |
| Walkthrough | [`docs/guide/06-build-your-own-model.md`](../../../docs/guide/06-build-your-own-model.md) |

## What it does

The input is 15 minutes of process time at a 60 s sample period (W = 15), made of the tank level,
the pump-station flow and the inflow of DMA1, DMA2 and DMA3 (F = 5). The model is a mass balance
learned from data:

```
level(t + 30 min) = level(t) + a · slope(t) + b · (PS1 flow − DMA1 − DMA2 − DMA3)(t) + c
```

It outputs `y` (the forecast, in %) and `y_var` (a constant variance: the training residuals).
Every step is computed inside the ONNX graph from the raw window, as the contract requires.

## Training data

- The sample lake: one run of the twin, 15.3 process hours, recorded by the gateway's Parquet
  recorder. No labels are needed: the target is the recorded level 30 minutes later.
- 871 windows with a known future. The split is by time: the first 70 % trains and the last
  30 % tests.

## Results (held-out last 30 %, 262 windows)

| Forecast | Mean absolute error |
|---|---|
| naive: the level stays where it is | 1.21 % |
| **this model** | **0.69 %** |

- The flow-balance coefficient, 0.035 % per m³/h, is close to the 0.042 % that the mass balance
  of the 1 200 m³ tank predicts. The model can be explained.
- A gradient-boosted forest and a ridge regression on all 75 raw values did worse than the naive
  forecast (1.9 % and 4.5 %): not enough data to learn the physics from scratch.

## Limits

- Simulator only, default 3-DMA network, pump station in AUTO.
- Not valid with the pump station in MANUAL or OFF, during a burst, or on a network with other
  DMAs: the features name DMA1–DMA3.
- It cannot foresee a pump start or stop that has not happened yet. The error is largest then.
- Must be retrained on measured data before it leaves shadow mode.

## Reproduce

```
cd model-template
python examples/t1_level_forecast/train.py --lake sample-data/daf
python -m spectral_sdk validate examples/t1_level_forecast/t1_level_forecast.onnx --lake sample-data/daf
```
