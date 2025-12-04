@echo off
setlocal enabledelayedexpansion

REM ============================================================================
REM Script: Dump_and_Clear.bat
REM Purpose: Collect RAS logs and clear error logs (for AUTOMATION use)
REM Usage: Called by automation scripts - exits immediately without timeout
REM ============================================================================

REM Load optional config file if exists
if exist "%~dp0config.bat" call "%~dp0config.bat"

REM Default BMC settings (override via config.bat or environment variables)
if not defined BMC_IP set BMC_IP=10.241.76.134
if not defined BMC_USER set BMC_USER=admin
if not defined BMC_PASS set BMC_PASS=admin

REM Track errors for exit code
set COLLECT_ERROR=0
set CLEAR_ERROR=0

REM Build timestamp
set date_number=%date:~10,4%%date:~4,2%%date:~7,2%
set date_time=%time:~0,2%%time:~3,2%%time:~6,2%
set date_time=%date_time: =0%
set filename=RAS

echo %date_number%_%date_time%

REM Setup paths
set LOG_DIR=Logs\%filename%_%date_number%_%date_time%
set LOG_FILE_PREFIX=%LOG_DIR%\%filename%
set BMC_crashdump=Logs\%filename%_%date_number%_%date_time%\BMC_crashdump

REM Create directories
mkdir "%LOG_DIR%" 2>nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: Failed to create log directory
    exit /b 1
)
mkdir "%BMC_crashdump%" 2>nul

REM Main log file
set MAIN_LOG=%LOG_FILE_PREFIX%_main_log.txt
echo ==== Start Collect ====
echo ==== Start Collect ==== >> %MAIN_LOG%

REM ===== COLLECTION PHASE =====

echo Collecting WHEA
echo Collecting WHEA >> %MAIN_LOG%
wevtutil.exe epl microsoft-windows-kernel-whea/errors "%LOG_FILE_PREFIX%_whea_errs.evtx" 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to export WHEA errors
    echo [WARNING] Failed to export WHEA errors >> %MAIN_LOG%
    set COLLECT_ERROR=1
)
wevtutil.exe epl microsoft-windows-kernel-whea/operational "%LOG_FILE_PREFIX%_whea_op.evtx" 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to export WHEA operational
    echo [WARNING] Failed to export WHEA operational >> %MAIN_LOG%
    set COLLECT_ERROR=1
)
wevtutil.exe epl system "%LOG_FILE_PREFIX%_system.evtx" 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to export system log
    echo [WARNING] Failed to export system log >> %MAIN_LOG%
    set COLLECT_ERROR=1
)
echo Done
echo Done >> %MAIN_LOG%

echo Collecting Dumprec
echo Collecting Dumprec >> %MAIN_LOG%
dumprec.exe > "%LOG_FILE_PREFIX%_dumprec.log" 2>&1
dumprecnew.exe > "%LOG_FILE_PREFIX%_dumprecnew.log" 2>&1
dumprec_2021_11 > "%LOG_FILE_PREFIX%_dumprec_2021_11.log" 2>&1
dumprec_2022_10 > "%LOG_FILE_PREFIX%_dumprec_2022_10.log" 2>&1
echo Done
echo Done >> %MAIN_LOG%

echo Collecting SEL
echo Collecting SEL >> %MAIN_LOG%
ipmitool.exe -I ms sel elist > "%LOG_FILE_PREFIX%_sel.log" 2>&1
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to collect SEL logs
    echo [WARNING] Failed to collect SEL logs >> %MAIN_LOG%
    set COLLECT_ERROR=1
)
ipmitool.exe -I ms -v sel elist > "%LOG_FILE_PREFIX%_sel_v.log" 2>&1
ipmitool.exe -I ms -vv sel elist > "%LOG_FILE_PREFIX%_sel_vv.log" 2>&1
ipmiutil_x64.exe sel -r > "%LOG_FILE_PREFIX%_sel_raw.log" 2>&1
echo Done
echo Done >> %MAIN_LOG%

echo Collecting OS EdpcReg ^& WheaReg
echo Collecting OS EdpcReg ^& WheaReg >> %MAIN_LOG%
reg export "HKLM\SYSTEM\CurrentControlSet\Control\PnP\PCI" %LOG_FILE_PREFIX%_OsEdpcReg.txt /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\WHEA" %LOG_FILE_PREFIX%_OsWheaReg.txt /y >nul 2>&1
echo Done
echo Done >> %MAIN_LOG%

echo Collecting BMC crashdump
echo Collecting BMC crashdump >> %MAIN_LOG%

REM Check if pscp is available
where pscp >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [WARNING] pscp not found in PATH - skipping BMC crashdump collection
    echo [WARNING] pscp not found in PATH - skipping BMC crashdump collection >> %MAIN_LOG%
    echo [INFO] Install PuTTY tools to enable BMC crashdump collection
    echo [INFO] Install PuTTY tools to enable BMC crashdump collection >> %MAIN_LOG%
    goto skip_bmc_collection
)

REM Collect BMC crashdump files (non-fatal if files don't exist)
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.1.b64 %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo [INFO] bmc_crashdump.1.b64 not found or BMC not accessible
    echo [INFO] bmc_crashdump.1.b64 not found or BMC not accessible >> %MAIN_LOG%
)
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.1.json %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo [INFO] bmc_crashdump.1.json not found or BMC not accessible
    echo [INFO] bmc_crashdump.1.json not found or BMC not accessible >> %MAIN_LOG%
)
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.2.b64 %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo [INFO] bmc_crashdump.2.b64 not found or BMC not accessible
    echo [INFO] bmc_crashdump.2.b64 not found or BMC not accessible >> %MAIN_LOG%
)
pscp -pw %BMC_PASS% %BMC_USER%@%BMC_IP%:/var/wcs/home/bmc_crashdump.2.json %BMC_crashdump% >> %MAIN_LOG% 2>&1
if %ERRORLEVEL% neq 0 (
    echo [INFO] bmc_crashdump.2.json not found or BMC not accessible
    echo [INFO] bmc_crashdump.2.json not found or BMC not accessible >> %MAIN_LOG%
)

:skip_bmc_collection
echo Done
echo Done >> %MAIN_LOG%

echo ==== Collect Finished ====
echo ==== Collect Finished ==== >> %MAIN_LOG%

REM ===== CLEAR PHASE =====

echo ==== Start Clear ====
echo ==== Start Clear ==== >> %MAIN_LOG%

echo Clearing WHEA
echo Clearing WHEA >> %MAIN_LOG%
wevtutil.exe cl microsoft-windows-kernel-whea/errors 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to clear WHEA errors
    echo [WARNING] Failed to clear WHEA errors >> %MAIN_LOG%
    set CLEAR_ERROR=1
)
wevtutil.exe cl microsoft-windows-kernel-whea/operational 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to clear WHEA operational
    echo [WARNING] Failed to clear WHEA operational >> %MAIN_LOG%
    set CLEAR_ERROR=1
)
wevtutil.exe cl system 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to clear system log
    echo [WARNING] Failed to clear system log >> %MAIN_LOG%
    set CLEAR_ERROR=1
)
echo Done
echo Done >> %MAIN_LOG%

echo Clearing SEL
echo Clearing SEL >> %MAIN_LOG%
ipmitool.exe -I ms sel clear 2>>%MAIN_LOG%
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Failed to clear SEL
    echo [WARNING] Failed to clear SEL >> %MAIN_LOG%
    set CLEAR_ERROR=1
)
echo Done
echo Done >> %MAIN_LOG%

echo ====== Collect and Clear Completed ======
echo ====== Collect and Clear Completed ====== >> %MAIN_LOG%

REM Determine exit code based on errors
if %COLLECT_ERROR%==1 if %CLEAR_ERROR%==1 (
    echo Exit Code: 3 ^(Both collection and clear had errors^)
    echo Exit Code: 3 ^(Both collection and clear had errors^) >> %MAIN_LOG%
    exit /b 3
)
if %COLLECT_ERROR%==1 (
    echo Exit Code: 1 ^(Collection had errors^)
    echo Exit Code: 1 ^(Collection had errors^) >> %MAIN_LOG%
    exit /b 1
)
if %CLEAR_ERROR%==1 (
    echo Exit Code: 2 ^(Clear had errors^)
    echo Exit Code: 2 ^(Clear had errors^) >> %MAIN_LOG%
    exit /b 2
)

echo Exit Code: 0 ^(Success^)
echo Exit Code: 0 ^(Success^) >> %MAIN_LOG%
exit /b 0
