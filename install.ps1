# Install.ps1 - silent installer for Turn Off Screen
# Run from install.bat. Creates the install directory, copies files, creates desktop shortcuts with icons and hotkeys.

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallDir = Join-Path $env:LOCALAPPDATA "TurnOffScreen"
$DesktopDir = [Environment]::GetFolderPath("Desktop")

Write-Host "Installing Turn Off Screen ..."
Write-Host ("Install directory: " + $InstallDir)
Write-Host ("Desktop directory: " + $DesktopDir)

# 1. Create install directory
if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
}

# 2. Copy core scripts (force overwrite)
Copy-Item -LiteralPath (Join-Path $RepoRoot "src\turn-off-screen.ps1") -Destination (Join-Path $InstallDir "turn-off-screen.ps1") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "src\lock-and-turn-off-screen.ps1") -Destination (Join-Path $InstallDir "lock-and-turn-off-screen.ps1") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "src\turn-off-screen.vbs") -Destination (Join-Path $InstallDir "turn-off-screen.vbs") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "src\lock-and-turn-off-screen.vbs") -Destination (Join-Path $InstallDir "lock-and-turn-off-screen.vbs") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "icons\turn-off-screen.ico") -Destination (Join-Path $InstallDir "turn-off-screen.ico") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "icons\lock-and-turn-off-screen.ico") -Destination (Join-Path $InstallDir "lock-and-turn-off-screen.ico") -Force
Copy-Item -LiteralPath (Join-Path $RepoRoot "uninstall.ps1") -Destination (Join-Path $InstallDir "uninstall.ps1") -Force

# 3. Create desktop shortcuts with icons and hotkeys
$WshShell = New-Object -ComObject WScript.Shell

# HotkeyRaw: low byte = virtual key code (O=0x4F, L=0x4C), high byte = modifiers (CTRL=2 + ALT=4 = 6)
$shortcuts = @(
    @{
        Name      = "Turn Off Screen.lnk"
        Launcher  = "turn-off-screen.vbs"
        Icon      = "turn-off-screen.ico"
        HotKey    = "Ctrl+Alt+O"
        HotKeyRaw = 0x064F
        Comment   = "Turn off the display without locking"
    },
    @{
        Name      = "Lock and Turn Off Screen.lnk"
        Launcher  = "lock-and-turn-off-screen.vbs"
        Icon      = "lock-and-turn-off-screen.ico"
        HotKey    = "Ctrl+Alt+L"
        HotKeyRaw = 0x064C
        Comment   = "Lock the workstation and turn off the display"
    }
)

foreach ($s in $shortcuts) {
    $lnkPath = Join-Path $DesktopDir $s.Name
    $shortcut = $WshShell.CreateShortcut($lnkPath)
    # wscript.exe is a GUI subsystem host - it never creates a console window.
    # The VBScript then starts PowerShell with SW_HIDE (0), so no black box flashes.
    $shortcut.TargetPath = "C:\Windows\System32\wscript.exe"
    $shortcut.Arguments = "`"$(Join-Path $InstallDir $s.Launcher)`""
    $shortcut.IconLocation = "$(Join-Path $InstallDir $s.Icon),0"
    $shortcut.Description = $s.Comment
    $shortcut.WorkingDirectory = $InstallDir
    $shortcut.Save()

    # WScript.Shell's Hotkey property is unreliable; patch the HotKey field at offset 0x46 directly.
    $bytes = [System.IO.File]::ReadAllBytes($lnkPath)
    $bytes[0x46] = [byte]($s.HotKeyRaw -band 0xFF)
    $bytes[0x47] = [byte](($s.HotKeyRaw -shr 8) -band 0xFF)
    [System.IO.File]::WriteAllBytes($lnkPath, $bytes)

    Write-Host ("  Shortcut created: " + $lnkPath + "  [" + $s.HotKey + "]")
}

Write-Host ""
Write-Host "Installation complete."
Write-Host "  Ctrl+Alt+O : turn off the display"
Write-Host "  Ctrl+Alt+L : lock and turn off the display"
Write-Host "Press any key to close ..."
