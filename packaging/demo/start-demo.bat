@echo off
rem ======================================================================
rem  SPECTRAL-AQUA demo - start the twin (no build tools needed)
rem    gateway\WaterGateway.exe   REST + SignalR + HMI on http://localhost:5081
rem    plc\water_plc_app.exe      soft-PLC (needs the free MATLAB Runtime R2026b)
rem  Other ports, if 5081 / 5021 are busy:
rem    set SPECTRAL_HTTP_PORT=5083 & set SPECTRAL_PLC_PORT=5023 & start-demo.bat
rem  set SPECTRAL_NO_BROWSER=1 to not open the browser.
rem  Stop with stop-demo.bat.
rem ======================================================================
setlocal
set "ROOT=%~dp0"
if not defined SPECTRAL_HTTP_PORT set "SPECTRAL_HTTP_PORT=5081"
if not defined SPECTRAL_PLC_PORT set "SPECTRAL_PLC_PORT=5021"

echo.
echo  === SPECTRAL-AQUA demo ===
echo.

rem ---- MATLAB Runtime (or a MATLAB R2026b installation) -----------------
set "MCR=%ProgramFiles%\MATLAB\MATLAB Runtime\R2026b"
if exist "%MCR%\runtime\win64" (
  set "PATH=%MCR%\runtime\win64;%PATH%"
) else if exist "%ProgramFiles%\MATLAB\R2026b\runtime\win64" (
  echo  MATLAB Runtime not found - using the MATLAB R2026b installation instead.
  set "PATH=%ProgramFiles%\MATLAB\R2026b\runtime\win64;%PATH%"
) else (
  echo [ERROR] MATLAB Runtime R2026b is not installed.
  echo         Download it free from https://www.mathworks.com/products/compiler/mcr/
  echo         ^(Windows, R2026b^), install it, then run start-demo.bat again.
  exit /b 1
)

netstat -ano | findstr /R /C:":%SPECTRAL_HTTP_PORT% .*LISTENING" >nul && (
  echo [WARN] Port %SPECTRAL_HTTP_PORT% is in use - the demo seems to be running already.
  echo        Run stop-demo.bat first, or choose other ports ^(see the top of this file^).
  exit /b 1
)

echo [1/2] Starting gateway + HMI   http://localhost:%SPECTRAL_HTTP_PORT%
set "Urls=http://localhost:%SPECTRAL_HTTP_PORT%"
set "Plc__Port=%SPECTRAL_PLC_PORT%"
start "SPECTRAL-AQUA gateway" /D "%ROOT%gateway" "%ROOT%gateway\WaterGateway.exe"

echo [2/2] Starting soft-PLC        ^(first start can take a minute^)
start "SPECTRAL-AQUA PLC" /D "%ROOT%plc" "%ROOT%plc\water_plc_app.exe" 127.0.0.1 %SPECTRAL_PLC_PORT%

set /a TRIES=0
:waitGateway
ping -n 2 127.0.0.1 >nul
netstat -ano | findstr /R /C:":%SPECTRAL_HTTP_PORT% .*LISTENING" >nul && goto ready
set /a TRIES+=1
if %TRIES% lss 60 goto waitGateway
echo [WARN] The gateway did not start within 60 s - check the "SPECTRAL-AQUA gateway" window.
exit /b 1

:ready
if not defined SPECTRAL_NO_BROWSER start "" http://localhost:%SPECTRAL_HTTP_PORT%
echo.
echo  Running. HMI: http://localhost:%SPECTRAL_HTTP_PORT%  (PLC ONLINE appears when the PLC has started)
echo  Data is recorded in %ROOT%data\daf     Stop with stop-demo.bat
endlocal
