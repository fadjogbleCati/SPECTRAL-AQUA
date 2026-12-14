# Stops the water network PLC demo (used by stop.bat). Only touches this project's processes.
$ErrorActionPreference = 'SilentlyContinue'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\')

function Get-Procs { Get-CimInstance Win32_Process }
function Find-PlcBatch {
    Get-Procs | Where-Object { $_.Name -ieq 'MATLAB.exe' -and $_.CommandLine -match '-batch' -and $_.CommandLine -match 'water_plc_main' }
}

Write-Host ''
Write-Host ' === Stopping water network PLC demo ==='

# ---- 1. graceful PLC stop ---------------------------------------------------
$stopFile = Join-Path $root 'plc-matlab\plc.stop'
New-Item -ItemType File -Force $stopFile | Out-Null   # also stops a PLC running in the MATLAB desktop
if (Find-PlcBatch) {
    Write-Host ' [1/3] Asking MATLAB soft-PLC to stop...'
    for ($i = 0; $i -lt 20 -and (Find-PlcBatch); $i++) { Start-Sleep -Milliseconds 500 }
} else {
    Write-Host ' [1/3] No headless MATLAB PLC running (stop request left for a desktop PLC).'
}
# a desktop PLC deletes the file itself; remove it if nobody picked it up
Start-Sleep -Milliseconds 400
if (Test-Path $stopFile) { Remove-Item $stopFile -Force }

# ---- 2. find this app's processes -------------------------------------------
$all = Get-Procs
$byId = @{}; $all | ForEach-Object { $byId[[int]$_.ProcessId] = $_ }

$targets = @()
$targets += $all | Where-Object { $_.Name -ieq 'MATLAB.exe' -and $_.CommandLine -match '-batch' -and $_.CommandLine -match 'water_plc_main' }
$targets += $all | Where-Object { $_.Name -ieq 'WaterGateway.exe' -and $_.ExecutablePath -like "$root\*" }
$targets += $all | Where-Object { $_.Name -ieq 'node.exe' -and $_.CommandLine -like "*$root\frontend*vite*" }
# launcher console left open when start.bat was run via MATLAB system(... &)
$targets += $all | Where-Object { $_.Name -ieq 'cmd.exe' -and $_.CommandLine -match '\s/k\s' -and $_.CommandLine -like "*$root\start.bat*" }
# PLC console window left open after a graceful MATLAB exit
$targets += $all | Where-Object { $_.Name -ieq 'cmd.exe' -and $_.CommandLine -match '\s/k\s' -and $_.CommandLine -match 'water_plc_main' }

# Walk up to the launcher (dotnet run / npm / matlab launcher / start.bat's "cmd /k" window)
function Get-TopLauncher($p) {
    $top = $p
    while ($true) {
        $parent = $byId[[int]$top.ParentProcessId]
        if (-not $parent) { break }
        $cl = "$($parent.CommandLine)"
        $isHelper = ($parent.Name -ieq 'dotnet.exe' -and $cl -match '\srun\b') -or
                    ($parent.Name -ieq 'node.exe'   -and $cl -match 'npm-cli\.js') -or
                    ($parent.Name -ieq 'matlab.exe' -and $cl -match 'water_plc_main') -or
                    ($parent.Name -ieq 'cmd.exe'    -and $cl -match '\s/c\s')
        $isWindow = $parent.Name -ieq 'cmd.exe' -and $cl -match '\s/k\s'
        if ($isWindow) { return $parent }       # start.bat console window: close it too
        if (-not $isHelper) { break }
        $top = $parent
    }
    return $top
}

$roots = $targets | ForEach-Object { Get-TopLauncher $_ } | Sort-Object ProcessId -Unique

# ---- 3. stop them -------------------------------------------------------------
if (-not $roots) {
    Write-Host ' [2/3] Gateway / HMI not running.'
} else {
    Write-Host ' [2/3] Stopping gateway, HMI and their windows...'
    foreach ($r in $roots) {
        Write-Host ("        - {0} (pid {1})" -f $r.Name, $r.ProcessId)
        & taskkill.exe /PID $r.ProcessId /T /F | Out-Null
    }
}

Start-Sleep -Milliseconds 500
$left = Get-Procs | Where-Object {
    ($_.Name -ieq 'WaterGateway.exe' -and $_.ExecutablePath -like "$root\*") -or
    ($_.Name -ieq 'node.exe' -and $_.CommandLine -like "*$root\frontend*vite*") -or
    ($_.Name -ieq 'MATLAB.exe' -and $_.CommandLine -match 'water_plc_main')
}
if ($left) {
    Write-Host ' [3/3] WARNING - still running:' -ForegroundColor Yellow
    $left | ForEach-Object { Write-Host ("        - {0} (pid {1})" -f $_.Name, $_.ProcessId) }
    exit 1
}
Write-Host ' [3/3] All stopped.' -ForegroundColor Green
