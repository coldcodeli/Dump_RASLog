@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM Script: Dump.bat
REM Purpose: Collect RAS logs only (for MANUAL use)
REM Usage: Double-click or run manually - includes 6-second pause at end
REM ============================================================================

REM Load optional config file if exists
if exist "%~dp0config.bat" call "%~dp0config.bat"

REM Default BMC settings (override via config.bat or environment variables)
if not defined BMC_IP set BMC_IP=10.241.76.134
if not defined BMC_USER set BMC_USER=admin
if not defined BMC_PASS set BMC_PASS=admin

REM Build timestamp
set date_number=%date:~10,4%%date:~4,2%%date:~7,2%
set date_time=%time:~0,2%%time:~3,2%%time:~6,2%
set date_time=%date_time: =0%
set filename=RAS

echo Starting RAS Log Collection: %date_number%_%date_time%

REM Setup paths
set LOG_DIR=Logs\%filename%_%date_number%_%date_time%
set LOG_FILE_PREFIX=%LOG_DIR%\%filename%
set BMC_crashdump=Logs\%filename%_%date_number%_%date_time%\BMC_crashdump

REM Create directories
mkdir "%LOG_DIR%" 2>nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: Failed to create log directory
    pause
    exit /b 1
)
mkdir "%BMC_crashdump%" 2>nul

REM Main log file
set MAIN_LOG=%LOG_FILE_PREFIX%_main_log.txt
echo ==== Start Collect ====
echo ==== Start Collect ==== >> %MAIN_LOG%

REM ===== COLLECTION PHASE =====

echo [1/6] Collecting WHEA logs...
echo Collecting WHEA >> %MAIN_LOG%
wevtutil.exe epl microsoft-windows-kernel-whea/errors "%LOG_FILE_PREFIX%_whea_errs.evtx" 2>>%MAIN_LOG%
wevtutil.exe epl microsoft-windows-kernel-whea/operational "%LOG_FILE_PREFIX%_whea_op.evtx" 2>>%MAIN_LOG%
wevtutil.exe epl system "%LOG_FILE_PREFIX%_system.evtx" 2>>%MAIN_LOG%
echo       Done
echo Done >> %MAIN_LOG%

echo [2/6] Collecting Dumprec logs...
echo Collecting Dumprec >> %MAIN_LOG%
dumprec.exe > "%LOG_FILE_PREFIX%_dumprec.log" 2>&1
dumprecnew.exe > "%LOG_FILE_PREFIX%_dumprecnew.log" 2>&1
dumprec_2021_11 > "%LOG_FILE_PREFIX%_dumprec_2021_11.log" 2>&1
dumprec_2022_10 > "%LOG_FILE_PREFIX%_dumprec_2022_10.log" 2>&1
echo       Done
echo Done >> %MAIN_LOG%

echo [3/6] Collecting SEL logs...
echo Collecting SEL >> %MAIN_LOG%
ipmitool.exe -I ms sel elist > "%LOG_FILE_PREFIX%_sel.log" 2>&1
ipmitool.exe -I ms -v sel elist > "%LOG_FILE_PREFIX%_sel_v.log" 2>&1
ipmitool.exe -I ms -vv sel elist > "%LOG_FILE_PREFIX%_sel_vv.log" 2>&1
ipmiutil_x64.exe sel -r > "%LOG_FILE_PREFIX%_sel_raw.log" 2>&1
echo       Done
echo Done >> %MAIN_LOG%

echo [4/6] Collecting OS Registry...
echo Collecting OS EdpcReg ^& WheaReg >> %MAIN_LOG%
reg export "HKLM\SYSTEM\CurrentControlSet\Control\PnP\PCI" %LOG_FILE_PREFIX%_OsEdpcReg.txt /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\WHEA" %LOG_FILE_PREFIX%_OsWheaReg.txt /y >nul 2>&1
echo       Done
echo Done >> %MAIN_LOG%

echo [5/6] Collecting BMC crashdump...
echo Collecting BMC crashdump >> %MAIN_LOG%

REM Check if pscp is available
where pscp >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo       [WARNING] pscp not found - skipping BMC collection
    echo       [INFO] Install PuTTY tools to enable BMC crashdump collection
    echo [WARNING] pscp not found in PATH - skipping BMC crashdump collection >> %MAIN_LOG%
    goto skip_bmc_collection
)

REM Collect BMC crashdump files (non-fatal if files don't exist)
set BMC_FILES_FOUND=0
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.1.b64 %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL%==0 set /a BMC_FILES_FOUND+=1
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.1.json %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL%==0 set /a BMC_FILES_FOUND+=1
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.2.b64 %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL%==0 set /a BMC_FILES_FOUND+=1
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.2.json %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL%==0 set /a BMC_FILES_FOUND+=1

if %BMC_FILES_FOUND%==0 (
    echo       [INFO] No BMC crashdump files found or BMC not accessible
    echo [INFO] No BMC crashdump files found >> %MAIN_LOG%
) else (
    echo       Collected %BMC_FILES_FOUND% BMC crashdump file^(s^)
    echo Collected %BMC_FILES_FOUND% BMC crashdump files >> %MAIN_LOG%
)

:skip_bmc_collection
echo       Done
echo Done >> %MAIN_LOG%

echo [6/6] Finalizing...
echo ==== Collect Finished ==== >> %MAIN_LOG%

REM ===== SUMMARY =====
echo.
echo ============================================================
echo Collection Summary
echo ============================================================
echo Timestamp: %date_number%_%date_time%
echo Log Directory: %LOG_DIR%
echo.
echo Files Collected:
echo   - WHEA event logs (errors, operational, system)
echo   - Dumprec logs (4 versions)
echo   - SEL logs (4 verbosity levels)
echo   - OS Registry (EdpcReg, WheaReg)
if %BMC_FILES_FOUND% GTR 0 echo   - BMC crashdump files (%BMC_FILES_FOUND% files)
if %BMC_FILES_FOUND%==0 if defined BMC_IP echo   - BMC crashdump files (not found/not accessible)
echo.
echo Main log: %MAIN_LOG%
echo ============================================================
echo.

timeout /t 6 >nul
exit /b 0
