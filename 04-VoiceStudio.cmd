@echo off
setlocal
start "dwrean Voice Studio" powershell.exe -NoLogo -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0VoiceStudio.ps1"
exit /b
