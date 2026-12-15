# SPECTRAL-AQUA model kit

Everything a data scientist needs to build models for SPECTRAL from the twin's recorded data.
You need only **Python 3.10 or newer**: no MATLAB, .NET or Node.js.

```
model-template/              the kit: SDK (spectral_sdk), contract, spec template, examples, sample data
  sample-data/daf/           a 15-hour recording of the twin, with leaks, bursts and confounding faults
  examples/s17_leak_classifier/   worked example: leak / burst classifier
  examples/t1_level_forecast/     tutorial example: tank level forecast
scripts/daf_campaign.py      records labelled data from a running twin
docs/guide/                  the guide (chapters 4–6 are for you)
```

## 1. Set up (5 minutes)

```bash
cd model-template
python -m venv .venv
.venv\Scripts\activate                 # Linux / macOS: source .venv/bin/activate
pip install -e ".[examples,test]"      # the SDK + scikit-learn, skl2onnx, pytest
python -m pytest tests -q              # the kit's own tests: all pass
```

`pip install -e .` installs `spectral_sdk` so that `from spectral_sdk import lake, contract` works
from any folder, and adds the `spectral-sdk` command (the same as `python -m spectral_sdk`).

## 2. First run, on the sample data

```bash
spectral-sdk lake sample-data/daf
python examples/t1_level_forecast/train.py --lake sample-data/daf
spectral-sdk validate examples/t1_level_forecast/t1_level_forecast.onnx --lake sample-data/daf
```

The last line must say `RESULT: PASS`.

## 3. Then read, in this order

1. [Recording data](docs/guide/04-recording-data.md): what is in the Parquet files, and how to read them.
2. [The ONNX model template](docs/guide/05-model-template.md): the contract, the window rules,
   the S-17 example and the validator.
3. [Tutorial: build your own model](docs/guide/06-build-your-own-model.md): nine steps, from the
   question to a registered model.

## 4. Your own data

The demo team runs the twin and sends you its `data\daf` folder as a zip. Unzip it anywhere and
point the tools at it:

```bash
spectral-sdk lake D:/recordings/daf
python examples/t1_level_forecast/train.py --lake D:/recordings/daf
```

Several recordings can be merged: copy the `signals`, `events` and `runs` folders of each into one
`daf` folder. File names carry the run id, so nothing is overwritten.
