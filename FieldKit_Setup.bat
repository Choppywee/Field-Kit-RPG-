@echo off
setlocal
title FieldKit Setup
echo FieldKit installer - install, update or uninstall
echo.
REM Use only the built-in Windows PowerShell; scope policy to this invocation.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\FieldKit_Setup.ps1" %*
set "FIELDKIT_RESULT=%ERRORLEVEL%"
echo.
if not "%FIELDKIT_RESULT%"=="0" echo Setup did not complete. Read the message above.
pause
exit /b %FIELDKIT_RESULT%
