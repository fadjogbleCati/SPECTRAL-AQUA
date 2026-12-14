@echo off
rem ======================================================================
rem  Water network PLC demo - start everything
rem    start.bat            gateway + HMI + MATLAB soft-PLC (headless, -batch)
rem    start.bat desktop    gateway + HMI only; run the PLC yourself from
rem                         the MATLAB desktop:  water_plc_main
rem  Each part opens in its own console window (logs). Use stop.bat to stop.
rem ======================================================================
setlocal
set "ROOT=%~dp0"
set "MODE=%~1"

echo.
echo  === SPECTRAL water network: MATLAB soft-PLC + .NET gateway + React HMI ===
echo.

rem ---- prerequisites -----------------------------------------------------
where dotnet >nul 2>&1 || (echo [ERROR] .NET SDK not found on PATH. & exit /b 1)
where npm    >nul 2>&1 || (echo [ERROR] Node.js / npm not found on PATH. & exit /b 1)

set "MATLAB_EXE="
for /f "delims=" %%M in ('where matlab 2^>nul') do if not defined MATLAB_EXE set "MATLAB_EXE=%%M"
if not defined MATLAB_EXE if exist "C:\Program Files\MATLAB\R2026b\bin\matlab.exe" set "MATLAB_EXE=C:\Program Files\MATLAB\R2026b\bin\matlab.exe"
if /i not "%MODE%"=="desktop" if not defined MATLAB_EXE (echo [ERROR] MATLAB not found. & exit /b 1)

netstat -ano | findstr /R /C:":5081 .*LISTENING" >nul && (
  echo [WARN] Port 5081 is already in use - the app seems to be running. Run stop.bat first.
  exit /b 1
)

if not exist "%ROOT%frontend\node_modules" (
  echo [1/4] Installing frontend packages ^(first run only^)...
  call npm --prefix "%ROOT%frontend" install || (echo [ERROR] npm install failed. & exit /b 1)
)

rem ---- 1. C# gateway (REST + SignalR :5081, PLC link :5021) -------------
echo [2/4] Starting C# gateway       http://localhost:5081
start "Water Gateway" /D "%ROOT%backend\WaterGateway" cmd /k dotnet run

rem ---- 2. MATLAB soft-PLC (slow to boot, retries the gateway by itself) ----
if /i "%MODE%"=="desktop" (
  echo [3/4] Skipping headless PLC. In the MATLAB desktop run:
  echo          cd('%ROOT%plc-matlab'^); water_plc_main
) else (
  echo [3/4] Starting MATLAB soft-PLC  ^(takes ~20-40 s to boot^)
  start "Water PLC (MATLAB)" /D "%ROOT%plc-matlab" cmd /k ""%MATLAB_EXE%" -batch water_plc_main"
)

rem ---- wait for the gateway (dotnet run builds first) so the HMI proxy
rem      does not log "ECONNREFUSED" while the backend is still starting
echo       Waiting for the gateway to listen on :5081 ...
set /a TRIES=0
:waitGateway
ping -n 2 127.0.0.1 >nul
netstat -ano | findstr /R /C:":5081 .*LISTENING" >nul && goto gatewayReady
set /a TRIES+=1
if %TRIES% lss 90 goto waitGateway
echo [WARN] Gateway did not start within 90 s - check the "Water Gateway" window.
exit /b 1
:gatewayReady

rem ---- 3. React HMI (Vite dev server :5174) -------------------------------
echo [4/4] Starting React HMI        http://localhost:5174
start "Water HMI" /D "%ROOT%frontend" cmd /k npm run dev

rem ---- open the HMI once the dev server is listening ----------------------
set /a TRIES=0
:waitHmi
ping -n 2 127.0.0.1 >nul
netstat -ano | findstr /R /C:":5174 .*LISTENING" >nul && goto hmiReady
set /a TRIES+=1
if %TRIES% lss 60 goto waitHmi
echo [WARN] HMI did not come up within 60 s - check the "Water HMI" window.
exit /b 1

:hmiReady
start "" http://localhost:5174
echo.
echo  Running. HMI: http://localhost:5174   Stop everything with stop.bat
endlocal
