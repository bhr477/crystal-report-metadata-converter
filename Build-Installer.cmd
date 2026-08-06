@echo off
setlocal
set "APP_DIR=%~dp0"
set "PS32=%SystemRoot%\SysWOW64\WindowsPowerShell\v1.0\powershell.exe"

if not exist "%PS32%" set "PS32=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"

"%PS32%" -NoProfile -ExecutionPolicy Bypass -File "%APP_DIR%build\Build-App.ps1" -BuildInstaller

echo.
pause
endlocal
