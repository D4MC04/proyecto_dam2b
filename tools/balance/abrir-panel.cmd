@echo off
rem Abre el panel de balanceo ya cargado con el proyecto de esta carpeta (ver abrir-panel.ps1).
start "Panel de balanceo" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0abrir-panel.ps1"
