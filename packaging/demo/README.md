# SPECTRAL-AQUA demo package

A ready-built digital twin of a drinking-water system: soft-PLC, simulated plant, gateway and
operator HMI. You do **not** need .NET, Node.js, Python or a MATLAB licence.

## 1. Install once

1. **Windows 10 or 11, 64-bit.**
2. **MATLAB Runtime R2026b** (free, a download of several GB, needs administrator rights). Download it from
   https://www.mathworks.com/products/compiler/mcr/ and choose *R2026b*, *Windows*.
   A full MATLAB R2026b installation also works; then you can skip the Runtime.
3. Unzip this package to a folder you can write to, for example `C:\SPECTRAL-AQUA-demo`.
   Do not run it from inside the zip file.

## 2. Start and stop

| | |
|---|---|
| Start | double-click **`start-demo.bat`**. Two windows open (gateway, PLC) and then the browser, at http://localhost:5081. **PLC ONLINE** appears top right once the PLC runs (the first start can take a minute). |
| Stop | double-click **`stop-demo.bat`**. The PLC stops cleanly and the open data file is closed. |

If ports 5081 or 5021 are already used on your PC, start it from a command prompt with other ports:
```bat
set SPECTRAL_HTTP_PORT=5083
set SPECTRAL_PLC_PORT=5023
start-demo.bat
```
(Set the same `SPECTRAL_HTTP_PORT` before `stop-demo.bat`.)

## 3. What to do with it

The full guide is in the `docs/guide` folder of this package. Start with:

- **[Using the HMI](docs/guide/03-using-the-hmi.md):** every tab, with examples. Watch the PLC
  find a burst, isolate a pipe segment through SPECTRAL Mode 4 / Mode 5, and build your own DMA
  network.
- **[Recording data](docs/guide/04-recording-data.md):** start, pause and stop the recorder on the
  *DAF signals* tab. The recorded data goes to the **`data\daf`** folder of this package. Zip that
  folder and send it to the data-science team; it is what they train models on.

## 4. Record labelled data for the data scientists (optional)

The *Simulation* panel on the Operator tab injects faults by hand. To record many labelled faults
automatically, run the campaign script (needs Python 3.10 or newer, nothing else):
```bat
python scripts\daf_campaign.py --gateway http://localhost:5081 --hours 24 --time-scale 120 --seed 1
```
24 process hours at ×120 take about 12 minutes. Ctrl+C stops it and clears every fault.

## 5. Folder layout

```
start-demo.bat, stop-demo.bat, stop-demo.ps1
gateway\WaterGateway.exe    gateway + HMI (appsettings.json = settings)
plc\water_plc_app.exe       soft-PLC (compiled MATLAB); keeps the loaded network in network.retain.json
data\daf\                   recorded Parquet data (created on first start)
data\network\               every network version loaded into the PLC
scripts\daf_campaign.py     labelled-data campaign
docs\guide\                 the guide
```

## 6. Problems

| Symptom | Fix |
|---|---|
| "MATLAB Runtime R2026b is not installed" | install it (step 1.2) |
| PLC window closes at once | the Runtime is a different release; R2026b is needed |
| HMI shows PLC OFFLINE for more than 2 minutes | look at the "SPECTRAL-AQUA PLC" window for an error |
| "Port 5081 is in use" | run `stop-demo.bat`, or use other ports (section 2) |
| Windows SmartScreen blocks the .bat or .exe | *More info* → *Run anyway* (the files are not code-signed) |
