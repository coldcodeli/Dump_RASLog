RAS Log Collection Toolkit v3.0
Author: Li (Optimized by AI Assistant)
Date: December 2025
Platform: Windows OS only

============================================================================
OVERVIEW
============================================================================

This toolkit automates collection and clearing of RAS (Reliability,
Availability, Serviceability) logs for hardware debugging and validation.

============================================================================
PREREQUISITES
============================================================================

1. Windows OS (tested on Windows Server and Windows 10/11)
2. Administrative privileges (for registry export and log clearing)
3. PuTTY tools (optional, for BMC crashdump collection)
   - Required tools: pscp.exe, plink.exe
   - Download from: https://www.putty.org/
   - Add to PATH or place in script directory

============================================================================
SCRIPTS
============================================================================

FOR AUTOMATION (called by scripts):
  Dump_and_Clear.bat  - Collects logs AND clears them
                        Exits immediately with status codes
                        0=success, 1=collection error,
                        2=clear error, 3=both failed

FOR MANUAL USE (double-click):
  Dump.bat            - Only collects logs (no clearing)
                        Shows detailed summary at end
  
  Clear.bat           - Only clears logs (no collection)
                        Shows confirmation of what was cleared
  
  SOL.bat             - Serial Over LAN monitoring (BMC console)
                        Runs continuously, auto-reconnects
                        Press Ctrl+C to stop

UTILITIES:
  Camera_record.bat   - Records video during testing (ffmpeg required)

============================================================================
CONFIGURATION
============================================================================

OPTION 1: Use config file (RECOMMENDED)
  1. Copy config.bat.example to config.bat
  2. Edit config.bat with your BMC IP/credentials
  3. Do NOT commit config.bat to git (keeps credentials secure)

OPTION 2: Use environment variables
  Set these before running scripts:
    set BMC_IP=<your_bmc_ip>
    set BMC_USER=<username>
    set BMC_PASS=<password>

OPTION 3: Use defaults (10.241.76.134, admin/admin)
  No configuration needed, but only works with default BMC

============================================================================
WHAT GETS COLLECTED
============================================================================

1. WHEA Logs (Windows Hardware Error Architecture)
   - Error logs
   - Operational logs
   - System event logs

2. Dumprec Logs (4 versions)
   - dumprec.exe
   - dumprecnew.exe
   - dumprec_2021_11.exe
   - dumprec_2022_10.exe

3. SEL (System Event Log via IPMI)
   - Normal verbosity
   - Verbose (-v)
   - Very verbose (-vv)
   - Raw format

4. OS Registry Exports
   - EDPC Registry (PnP/PCI)
   - WHEA Registry

5. BMC Crashdump Files (if pscp available and BMC accessible)
   - bmc_crashdump.1.b64
   - bmc_crashdump.1.json
   - bmc_crashdump.2.b64
   - bmc_crashdump.2.json

============================================================================
WHAT GETS CLEARED
============================================================================

1. BMC Crashdumps
   - ACD (Autonomous Crash Dump) slots 0 and 1
   - SMM (System Management Mode) crashdump

2. WHEA Event Logs
   - Error logs
   - Operational logs
   - System logs

3. SEL (System Event Log)
   - All entries cleared

============================================================================
USAGE EXAMPLES
============================================================================

MANUAL COLLECTION:
  1. Double-click Dump.bat
  2. Wait for completion (shows summary)
  3. Logs saved in Logs\RAS_YYYYMMDD_HHMMSS\

MANUAL CLEARING:
  1. Double-click Clear.bat
  2. Confirms what was cleared
  3. Log of operation saved in Logs\Clear_YYYYMMDD_HHMMSS\

AUTOMATION:
  Dump_and_Clear.bat
  if %ERRORLEVEL% neq 0 (
      echo Log collection/clear failed with code %ERRORLEVEL%
  )

MONITORING:
  1. Double-click SOL.bat
  2. Watch BMC console output in real-time
  3. Output logged to SAC_session.log
  4. Press Ctrl+C when done

============================================================================
OUTPUT STRUCTURE
============================================================================

Logs\
  └── RAS_YYYYMMDD_HHMMSS\
      ├── RAS_main_log.txt           (Master log file)
      ├── RAS_whea_errs.evtx         (WHEA errors)
      ├── RAS_whea_op.evtx           (WHEA operational)
      ├── RAS_system.evtx            (System events)
      ├── RAS_dumprec.log            (Dumprec output)
      ├── RAS_dumprec_*.log          (Other dumprec versions)
      ├── RAS_sel.log                (SEL normal)
      ├── RAS_sel_v.log              (SEL verbose)
      ├── RAS_sel_vv.log             (SEL very verbose)
      ├── RAS_sel_raw.log            (SEL raw format)
      ├── RAS_OsEdpcReg.txt          (EDPC registry)
      ├── RAS_OsWheaReg.txt          (WHEA registry)
      └── BMC_crashdump\             (BMC crashdump files)
          ├── bmc_crashdump.1.b64
          ├── bmc_crashdump.1.json
          ├── bmc_crashdump.2.b64
          └── bmc_crashdump.2.json

============================================================================
TROUBLESHOOTING
============================================================================

"pscp not found" warning:
  - Install PuTTY tools from https://www.putty.org/
  - Add pscp.exe to PATH or script directory
  - BMC collections will be skipped if unavailable (non-fatal)

"plink not found" error (SOL.bat):
  - Install PuTTY tools
  - Required for BMC console access

"Failed to collect/clear" warnings:
  - Check if running with Administrator privileges
  - Verify BMC IP/credentials in config.bat
  - Check network connectivity to BMC

Exit codes from Dump_and_Clear.bat:
  0 = Complete success
  1 = Collection phase had errors
  2 = Clear phase had errors
  3 = Both collection and clear had errors

============================================================================
VERSION HISTORY
============================================================================

v3.0 (December 2025) - Optimization Release
  - Added config.bat support for BMC credentials
  - Improved error handling and exit codes
  - Added dependency checks (pscp, plink)
  - Removed timeout from automation script
  - Better progress indicators and summaries
  - Consolidated to golden versions

v2.0 (August 2025)
  - Added BMC crashdump collection via pscp
  - Improved main log consistency
  - Registry export added

v1.2 (August 2025)
  - Added BMC crashdump clearing
  - Added OS registry exports

v1.0 (July 2025)
  - Initial release
  - Basic WHEA, Dumprec, SEL collection

============================================================================