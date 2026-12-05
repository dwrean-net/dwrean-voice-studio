@echo off
setlocal
chcp 65001 >nul
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Test.ps1"
set "result=%errorlevel%"
echo.
pause
exit /b %result%
