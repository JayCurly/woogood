' 静默启动考研英语：先抓取最新释义，再打开 App（不显示黑色命令行窗口）。
Option Explicit
Dim shell, fso, root, cmd
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
root = fso.GetParentFolderName(WScript.ScriptFullName)
cmd = """" & root & "\run_windows.cmd"""
shell.Run cmd, 0, False
