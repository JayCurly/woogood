@echo off
rem 启动考研英语：先抓取最新扇贝释义，再打开 App 并自动导入快照与释义。
rem 重复导入不会重复累计，也不会叠加释义。
setlocal
set "ROOT=%~dp0.."
set "KAOYAN_BOOTSTRAP_CSV=%ROOT%\shanbay-sync\data\words.csv"
set "KAOYAN_BOOTSTRAP_DEFS=%ROOT%\shanbay-sync\data\shanbay_definitions.json"

if not exist "%ROOT%\shanbay-sync\logs" mkdir "%ROOT%\shanbay-sync\logs"

where python >nul 2>&1
if not errorlevel 1 (
    python "%ROOT%\shanbay-sync\fetch_definitions.py" >"%ROOT%\shanbay-sync\logs\fetch_definitions.log" 2>&1
)

if exist "%~dp0build\windows\x64\runner\Release\Wengu.exe" (
    start "" "%~dp0build\windows\x64\runner\Release\Wengu.exe"
) else (
    start "" "%~dp0build\windows\x64\runner\Debug\Wengu.exe"
)
endlocal
