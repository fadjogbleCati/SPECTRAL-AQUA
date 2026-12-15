# Stops the SPECTRAL-AQUA demo started by start-demo.bat. Only touches programs from this folder.
$ErrorActionPreference = 'SilentlyContinue'
$root = $PSScriptRoot.TrimEnd('\')
function Get-Mine($name) {
    Get-CimInstance Win32_Process | Where-Object { $_.Name -ieq $name -and $_.ExecutablePath -like "$root\*" }
}
Write-Host ''
Write-Host ' === Stopping the SPECTRAL-AQUA demo ==='

# 1. ask the PLC to stop gracefully: it polls plc\plc.stop
$stop = Join-Path $root 'plc\plc.stop'
New-Item -ItemType File -Force $stop | Out-Null
for ($i = 0; $i -lt 30 -and (Get-Mine 'water_plc_app.exe'); $i++) { Start-Sleep -Milliseconds 500 }
Get-Mine 'water_plc_app.exe' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host " PLC stopped (forced), pid $($_.ProcessId)" }
if (Test-Path $stop) { Remove-Item $stop -Force }
Write-Host ' [1/2] PLC stopped.'

# 2. the gateway: first close the open Parquet file, so no recorded data is lost
$port = if ($env:SPECTRAL_HTTP_PORT) { $env:SPECTRAL_HTTP_PORT } else { '5081' }
if (Get-Mine 'WaterGateway.exe') {
    try { Invoke-RestMethod -Method Post -Uri "http://localhost:$port/api/daf/recorder/rotate" -TimeoutSec 5 | Out-Null
          Start-Sleep -Milliseconds 800 } catch { }
}
Get-Mine 'WaterGateway.exe' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Write-Host ' [2/2] Gateway stopped.'
Write-Host ''
