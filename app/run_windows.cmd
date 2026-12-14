@echo off
rem 启动考研英语：先打开 App 并自动导入扇贝 CSV 快照。
rem 重复导入不会重复累计。
setlocal
set "ROOT=%~dp0.."
set "KAOYAN_BOOTSTRAP_CSV=%ROOT%\shanbay-sync\data\words.csv"

if exist "%~dp0build\windows\x64\runner\Release\Wengu.exe" (
    start "" "%~dp0build\windows\x64\runner\Release\Wengu.exe"
) else (
    start "" "%~dp0build\windows\x64\runner\Debug\Wengu.exe"
)
endlocal
