@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0PrepareAudio.ps1"
set "result=%errorlevel%"
pause
exit /b %result%
