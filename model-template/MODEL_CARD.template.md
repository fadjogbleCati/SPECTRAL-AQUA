# Model card: <model name> (`<model.id>` <version>)

| | |
|---|---|
| Task | classification / anomaly / regression |
| SPECTRAL labels | model_class `DataDriven`, input_basis `Simulated`, may_default `false`, advisory |
| Owner | |
| Contract | spectral-sidecar-onnx/1 (validator report: `<model>.validation.json`) |

## What it does
One paragraph: input (tags, window, sample period), output, who sees it, and what decision it supports.

## Training data
- DAF lake: runs, process-time span, date range, `daf_schema`
- Labels: where they come from (simulator `label.*`, work orders, operator confirmations)
- Class balance; split (by time / by run) and why

## Performance (held-out data)
Per-class precision / recall, confusion matrix, false alarms per day. Compare with the PLC's
own alarm (`alarms` column) as a baseline.

## Limits
Operating ranges seen in training, conditions never seen (valve line-ups, modes, seasons),
known failure cases. When SPECTRAL must not use the output.

## Monitoring
Drift features to watch in shadow mode, and the retraining trigger.
