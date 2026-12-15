@echo off
rem Shanbay daily snapshot: called by Windows Task Scheduler, or run manually.
rem Use start /wait so Task Scheduler gets the real exit code.
setlocal
cd /d "%~dp0"

where pythonw >nul 2>&1
if errorlevel 1 (
    python "%~dp0sync_daily.py"
    exit /b %errorlevel%
)

start "" /wait pythonw "%~dp0sync_daily.py"
exit /b %errorlevel%
