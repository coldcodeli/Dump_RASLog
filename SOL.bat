@echo off
setlocal EnableExtensions EnableDelayedExpansion

REM ============================================================================
REM Script: SOL.bat
REM Purpose: Persistent SSH connection to BMC for Serial Over LAN monitoring
REM Usage: Double-click or run manually - captures SAC output continuously
REM Note: This will run indefinitely and auto-reconnect on disconnect
REM       Press Ctrl+C to stop
REM ============================================================================

REM Load optional config file if exists
if exist "%~dp0config.bat" call "%~dp0config.bat"

REM Default BMC settings (override via config.bat or environment variables)
if not defined BMC_IP set BMC_IP=10.241.76.134
if not defined BMC_USER set BMC_USER=admin
if not defined BMC_PASS set BMC_PASS=admin

REM Configuration
set HOST=%BMC_IP%
set USER=%BMC_USER%
set PASS=%BMC_PASS%
set LOGFILE="%~dp0SAC_session.log"
set RETRY_SEC=60

REM Check if plink is available
where plink >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo ============================================================
    echo ERROR: plink not found in PATH
    echo ============================================================
    echo.
    echo This script requires PuTTY's plink.exe to connect to BMC.
    echo.
    echo Please install PuTTY from:
    echo   https://www.putty.org/
    echo.
    echo Or add plink.exe to your PATH environment variable.
    echo ============================================================
    pause
    exit /b 1
)

REM Display startup info
echo ============================================================
echo SOL (Serial Over LAN) Monitor
echo ============================================================
echo Target: %USER%@%HOST%
echo Log file: %LOGFILE%
echo Auto-reconnect: Enabled (%RETRY_SEC%s delay)
echo Press Ctrl+C to stop
echo ============================================================
echo.

>>"%LOGFILE%" echo =========================================================
>>"%LOGFILE%" echo [%date% %time%] Start persistent SSH to capture SAC output... Target %USER%@%HOST%
>>"%LOGFILE%" echo Appending output to: %LOGFILE%
>>"%LOGFILE%" echo =========================================================

:RECONNECT
>>"%LOGFILE%" echo(
>>"%LOGFILE%" echo [%date% %time%] [INFO] Connecting to %USER%@%HOST% ...

REM -t: request TTY, -batch: non-interactive, -no-antispoof: suppress banner
plink -ssh -t -batch -no-antispoof -pw "%PASS%" %USER%@%HOST% >>"%LOGFILE%" 2>&1

set "RC=!ERRORLEVEL!"
>>"%LOGFILE%" echo [%date% %time%] [WARN] Session ended or disconnected (rc=!RC!). Reconnecting in %RETRY_SEC%s...
echo [%date% %time%] Session disconnected (rc=!RC!). Reconnecting in %RETRY_SEC%s...
timeout /t %RETRY_SEC% >nul
goto RECONNECT
