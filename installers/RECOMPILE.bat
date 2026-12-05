@echo off
rem Recompiles every Inno Setup script (*.iss) in this folder.
rem The Setup .exe files are written to this folder. Build the plug-ins (Release) first.
setlocal
cd /d "%~dp0"
set "ISCC=C:\Program Files\Inno Setup 7\ISCC.exe"
if not exist "%ISCC%" set "ISCC=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
    echo ERROR: Inno Setup compiler ISCC.exe not found.
    pause
    exit /b 1
)
set "FAILED=0"
for %%F in ("%~dp0*.iss") do (
    echo.
    echo ==== Compiling %%~nxF
    "%ISCC%" /Q "%%F"
    if errorlevel 1 (
        echo FAILED: %%~nxF
        set "FAILED=1"
    )
)
echo.
if "%FAILED%"=="1" (echo One or more installers FAILED to compile.) else (echo All installers compiled.)
pause
