@echo off
setlocal
title LiveCut Ultra - Install
rem Installs the latest Release build (run BUILD_WINDOWS.bat first). Close your DAW first.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Scripts\Install-Windows.ps1" %*
set "RC=%ERRORLEVEL%"
pause
exit /b %RC%
