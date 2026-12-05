@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
echo dwrean Voice Studio 1.0 - First-time preparation
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Prepare.ps1"
if errorlevel 1 goto failed
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0PrepareAudio.ps1"
if errorlevel 1 goto failed
echo Preparation completed. Open dwrean Voice Studio.exe.
pause
exit /b 0
:failed
echo Preparation failed. See the error above.
pause
exit /b 1
