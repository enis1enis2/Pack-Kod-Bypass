@echo off
setlocal
pushd "%~dp0"
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS_EXE%" set "PS_EXE=powershell.exe"
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Kodland - 2 Join Server.ps1" -Address "della-implants.tun.ply.gg"
set "EXIT_CODE=%ERRORLEVEL%"
popd
exit /b %EXIT_CODE%
