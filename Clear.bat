@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM Script: Clear.bat
REM Purpose: Clear BMC crashdump, WHEA logs, and SEL (for MANUAL use)
REM Usage: Double-click or run manually - includes 6-second pause at end
REM Note: This will PERMANENTLY DELETE the following:
REM       - BMC ACD crashdump (slots 0 and 1)
REM       - BMC SMM crashdump
REM       - WHEA error logs
REM       - WHEA operational logs
REM       - System event logs
REM       - SEL (System Event Log)
REM ============================================================================

REM Build timestamp for log directory
set date_number=%date:~10,4%%date:~4,2%%date:~7,2%
set date_time=%time:~0,2%%time:~3,2%%time:~6,2%
set date_time=%date_time: =0%
set filename=Clear

REM Setup paths
set LOG_DIR=Logs\%filename%_%date_number%_%date_time%
set LOG_FILE_PREFIX=%LOG_DIR%\%filename%

REM Create directory
mkdir "%LOG_DIR%" 2>nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: Failed to create log directory
    pause
    exit /b 1
)

REM Main log file
set MAIN_LOG=%LOG_DIR%\main.log

echo ============================================================
echo RAS Log Clear Utility
echo ============================================================
echo Starting clear operation: %date_number%_%date_time%
echo Log file: %MAIN_LOG%
echo ============================================================
echo.

echo ==== Start Clear ====
echo ==== Start Clear ==== >> %MAIN_LOG%

REM ===== BMC CRASHDUMP CLEAR =====
echo [1/3] Clearing BMC ACD ^& SMM Crashdump...
echo Clearing BMC ACD ^& SMM Crashdump >> %MAIN_LOG%
ipmitool.exe -I ms raw 0x36 0xf5 0x08 0x00 >>%MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear ACD crashdump slot 0
    echo [WARNING] Failed to clear ACD crashdump slot 0 >> %MAIN_LOG%
)
ipmitool.exe -I ms raw 0x36 0xf5 0x08 0x01 >>%MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear ACD crashdump slot 1
    echo [WARNING] Failed to clear ACD crashdump slot 1 >> %MAIN_LOG%
)
ipmitool.exe -I ms raw 0x36 0xd4 0x04 >>%MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear SMM crashdump
    echo [WARNING] Failed to clear SMM crashdump >> %MAIN_LOG%
)
echo       Done
echo Done >> %MAIN_LOG%

REM ===== WHEA CLEAR =====
echo [2/3] Clearing WHEA logs...
echo Clearing WHEA >> %MAIN_LOG%
wevtutil.exe cl microsoft-windows-kernel-whea/errors 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear WHEA errors
    echo [WARNING] Failed to clear WHEA errors >> %MAIN_LOG%
)
wevtutil.exe cl microsoft-windows-kernel-whea/operational 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear WHEA operational
    echo [WARNING] Failed to clear WHEA operational >> %MAIN_LOG%
)
wevtutil.exe cl system 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear system log
    echo [WARNING] Failed to clear system log >> %MAIN_LOG%
)
echo       Done
echo Done >> %MAIN_LOG%

REM ===== SEL CLEAR =====
echo [3/3] Clearing SEL...
echo Clearing SEL >> %MAIN_LOG%
ipmitool.exe -I ms sel clear 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] Failed to clear SEL
    echo [WARNING] Failed to clear SEL >> %MAIN_LOG%
)
echo       Done
echo Done >> %MAIN_LOG%

REM ===== SUMMARY =====
echo.
echo ============================================================
echo Clear Operation Summary
echo ============================================================
echo Timestamp: %date_number%_%date_time%
echo.
echo Cleared:
echo   [X] BMC ACD crashdump (slots 0 and 1)
echo   [X] BMC SMM crashdump
echo   [X] WHEA error logs
echo   [X] WHEA operational logs
echo   [X] System event logs
echo   [X] SEL (System Event Log)
echo.
echo Operation log: %MAIN_LOG%
echo ============================================================
echo.

echo ====== Clear Completed ======
echo ====== Clear Completed ====== >> %MAIN_LOG%

timeout /t 6 >nul
exit /b 0