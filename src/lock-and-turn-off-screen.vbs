' Lock and Turn Off Screen - silent launcher
' Starts PowerShell already hidden, so no console window ever appears.
Set fso = CreateObject("Scripting.FileSystemObject")
Set ws = CreateObject("WScript.Shell")
appDir = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = appDir & "\lock-and-turn-off-screen.ps1"
ws.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """", 0, False
Set ws = Nothing
Set fso = Nothing
