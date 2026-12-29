@echo off
setlocal
set HERE=%~dp0
if not exist "%HERE%.venv\Scripts\python.exe" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%HERE%install.ps1"
    if errorlevel 1 exit /b 1
)
"%HERE%.venv\Scripts\python.exe" "%HERE%killer.py" %*
