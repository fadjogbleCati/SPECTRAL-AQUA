# Builds the two packages handed to the teams, into dist\ (not in git):
#   spectral-aqua-demo-<version>.zip   demo users / testers: gateway + HMI + compiled soft-PLC
#                                      (no .NET, Node.js, Python or MATLAB licence needed;
#                                       the free MATLAB Runtime R2026b runs the PLC)
#   spectral-model-kit-<version>.zip   data scientists: model-template (SDK, examples, sample data),
#                                      campaign script and the guide
#
#   powershell -ExecutionPolicy Bypass -File scripts\build-packages.ps1 -Version 1.0.0
#
# Needs on the build machine: .NET 10 SDK, Node.js (npm), MATLAB R2026b with MATLAB Compiler.
# -SkipPlc reuses dist\stage\plc\water_plc_app.exe from an earlier build (compiling takes minutes).
param(
    [string]$Version = '1.0.0',
    [switch]$SkipPlc
)
$ErrorActionPreference = 'Stop'
$root  = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$dist  = Join-Path $root 'dist'
$stage = Join-Path $dist 'stage'
$demo  = Join-Path $dist "spectral-aqua-demo-$Version"
$kit   = Join-Path $dist "spectral-model-kit-$Version"

function Step($m) { Write-Host ''; Write-Host " == $m" -ForegroundColor Cyan }
function Copy-Tree($from, $to) {
    # robocopy: exit codes below 8 mean success
    robocopy $from $to /E /NFL /NDL /NJH /NJS /NP /XD __pycache__ .pytest_cache .venv node_modules '*.egg-info' /XF '*.pyc' | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "copy failed: $from" }
}
function New-Dir($p) { New-Item -ItemType Directory -Force $p | Out-Null }

foreach ($d in @($demo, $kit, "$demo.zip", "$kit.zip")) { if (Test-Path $d) { Remove-Item -Recurse -Force $d } }
New-Dir $stage

# ---- 1. soft-PLC: compile with MATLAB Compiler -------------------------------------
$plcExe = Join-Path $stage 'plc\water_plc_app.exe'
if (-not $SkipPlc) {
    Step 'Compiling the soft-PLC (MATLAB Compiler, a few minutes)'
    $matlab = (Get-Command matlab -ErrorAction SilentlyContinue).Source
    if (-not $matlab) { $matlab = 'C:\Program Files\MATLAB\R2026b\bin\matlab.exe' }
    if (-not (Test-Path $matlab)) { throw 'MATLAB R2026b not found' }
    $out = (Join-Path $stage 'plc') -replace '\\', '/'
    Push-Location (Join-Path $root 'plc-matlab')
    & $matlab -batch "compiler.build.standaloneApplication('water_plc_app.m', 'OutputDir', '$out', 'ExecutableName', 'water_plc_app', 'Verbose', 'off');"
    Pop-Location
    if ($LASTEXITCODE -ne 0) { throw 'PLC compile failed' }
}
if (-not (Test-Path $plcExe)) { throw "missing $plcExe (build without -SkipPlc)" }

# ---- 2. HMI: production build -------------------------------------------------------
Step 'Building the HMI'
Push-Location (Join-Path $root 'frontend')
if (-not (Test-Path 'node_modules')) { npm install; if ($LASTEXITCODE -ne 0) { throw 'npm install failed' } }
npx vite build --outDir (Join-Path $stage 'hmi') --emptyOutDir
if ($LASTEXITCODE -ne 0) { throw 'HMI build failed' }
Pop-Location

# ---- 3. gateway: self-contained single exe --------------------------------------------
Step 'Publishing the gateway (self-contained, win-x64)'
$gw = Join-Path $stage 'gateway'
if (Test-Path $gw) { Remove-Item -Recurse -Force $gw }
dotnet publish (Join-Path $root 'backend\WaterGateway') -c Release -r win-x64 --self-contained true `
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o $gw --nologo -v quiet
if ($LASTEXITCODE -ne 0) { throw 'dotnet publish failed' }

# ---- 4. demo package ------------------------------------------------------------------
Step "Assembling $demo"
New-Dir "$demo\gateway"; New-Dir "$demo\plc"; New-Dir "$demo\scripts"; New-Dir "$demo\docs"
Copy-Item "$gw\WaterGateway.exe" "$demo\gateway\"
Copy-Tree (Join-Path $stage 'hmi') "$demo\gateway\wwwroot"
$cfg = Get-Content (Join-Path $root 'backend\WaterGateway\appsettings.json') -Raw | ConvertFrom-Json
$cfg.Daf.Root = '../data/daf'                     # relative to gateway\
$cfg.Network.Root = '../data/network'
$cfg.Spectral.ApiKey = ''
$cfg | ConvertTo-Json -Depth 10 | Set-Content "$demo\gateway\appsettings.json" -Encoding UTF8
Copy-Item $plcExe "$demo\plc\"
Copy-Item (Join-Path $root 'packaging\demo\*') $demo
Copy-Item (Join-Path $root 'scripts\daf_campaign.py') "$demo\scripts\"
Copy-Tree (Join-Path $root 'docs\guide') "$demo\docs\guide"
Copy-Item (Join-Path $root 'LICENSE') $demo
Set-Content "$demo\VERSION.txt" "SPECTRAL-AQUA demo $Version (built $(Get-Date -Format s))" -Encoding UTF8

# ---- 5. model kit ---------------------------------------------------------------------
Step "Assembling $kit"
Copy-Tree (Join-Path $root 'model-template') "$kit\model-template"
New-Dir "$kit\scripts"; New-Dir "$kit\docs"
Copy-Item (Join-Path $root 'scripts\daf_campaign.py') "$kit\scripts\"
Copy-Tree (Join-Path $root 'docs\guide') "$kit\docs\guide"
Copy-Item (Join-Path $root 'docs\DAF-PARQUET-LAKE.md') "$kit\docs\"
Copy-Item (Join-Path $root 'packaging\model-kit\README.md') $kit
Copy-Item (Join-Path $root 'LICENSE') $kit
Set-Content "$kit\VERSION.txt" "SPECTRAL-AQUA model kit $Version (built $(Get-Date -Format s))" -Encoding UTF8

# ---- 6. zips --------------------------------------------------------------------------
Step 'Zipping'
# tar.exe (built into Windows 10+) writes standard zips with "/" separators; Compress-Archive in
# Windows PowerShell 5.1 writes "\", which breaks the folders on macOS and Linux.
foreach ($p in @($demo, $kit)) {
    tar.exe -a -c -f "$p.zip" -C $dist (Split-Path $p -Leaf)
    if ($LASTEXITCODE -ne 0) { throw "zip failed: $p" }
}
Get-Item "$demo.zip", "$kit.zip" | ForEach-Object { '{0,-40} {1,8:N1} MB' -f $_.Name, ($_.Length / 1MB) }
