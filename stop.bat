@echo off
rem ======================================================================
rem  Water network PLC demo - stop everything started by start.bat
rem  1. asks the MATLAB soft-PLC to stop gracefully (plc.stop file)
rem  2. stops the C# gateway, the Vite dev server and their console windows
rem  Only this project's processes are touched - your MATLAB desktop and
rem  other dotnet / node apps keep running.
rem ======================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop-app.ps1"
