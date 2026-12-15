@echo off
rem SPECTRAL-AQUA demo - stop the PLC (gracefully) and the gateway started by start-demo.bat.
rem Only programs from this folder are stopped.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop-demo.ps1"
