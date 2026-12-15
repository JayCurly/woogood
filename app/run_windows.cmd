@echo off
rem Launch Wengu and import the Shanbay CSV snapshot once.
setlocal
set "ROOT=%~dp0.."
set "KAOYAN_BOOTSTRAP_CSV=%ROOT%\shanbay-sync\data\words.csv"

if exist "%~dp0build\windows\x64\runner\Release\Wengu.exe" (
    start "" "%~dp0build\windows\x64\runner\Release\Wengu.exe"
) else (
    start "" "%~dp0build\windows\x64\runner\Debug\Wengu.exe"
)
endlocal
