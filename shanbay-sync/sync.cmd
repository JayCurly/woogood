@echo off
rem 扇贝错词快照：由 Windows 计划任务调用，也可双击手动运行。
rem 用 start /wait 等待 pythonw 结束，任务计划里才能拿到真实退出码。
setlocal
cd /d "%~dp0"

where pythonw >nul 2>&1
if errorlevel 1 (
    python "%~dp0sync_daily.py"
    exit /b %errorlevel%
)

start "" /wait pythonw "%~dp0sync_daily.py"
exit /b %errorlevel%
