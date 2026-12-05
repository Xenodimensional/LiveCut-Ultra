@echo off
setlocal
title LiveCut Ultra - Windows Build
echo ============================================================
echo              LiveCut Ultra - Windows Build
echo ============================================================
echo Options: -Clean  -NoInstall  -SkipTests  -JuceDir C:\path\to\JUCE
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Scripts\Build-Windows.ps1" %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" echo BUILD FAILED. See Logs\latest-build.log and Logs\latest-install.log.
pause
exit /b %RC%
