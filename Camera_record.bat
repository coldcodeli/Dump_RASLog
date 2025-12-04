@echo off
setlocal

:: 輸出目錄
set "LOG_DIR=C:\RAS\633201_RAS_Automation_Toolkit_2.5.0\logs\Records\"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

:: 產生穩定時間戳 yyyyMMdd_HHmmss
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%I"

:: 建立輸出與日誌檔名（完整路徑）
set "OUT_FILE=%LOG_DIR%output_%TS%.mp4"

:: 用 PowerShell 後台啟動 ffmpeg（不等待），並指定工作目錄與錯誤日誌
::powershell -NoProfile -Command "Start-Process ffmpeg -ArgumentList '-f dshow -rtbufsize 200M -use_wallclock_as_timestamps 1 -framerate 30 -video_size 1280x720 -i video="Integrated Camera" -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 23 -t 3 C:\RAS\633201_RAS_Automation_Toolkit_2.5.0\logs\Records\output1.mp4' -WindowStyle Hidden"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process ffmpeg -ArgumentList '-f dshow -rtbufsize 200M -use_wallclock_as_timestamps 1 -framerate 30 -video_size 1280x720 -i video=\"Integrated Camera\" -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 23 -t 20 %OUT_FILE%' -WindowStyle Hidden"

:: 立即返回（不等待 ffmpeg）
exit /b 0
