# Uninstall.ps1 - remove Turn Off Screen
# Removes only the files and shortcuts created by install.ps1.

$ErrorActionPreference = "SilentlyContinue"

$InstallDir = Join-Path $env:LOCALAPPDATA "TurnOffScreen"
$DesktopDir = [Environment]::GetFolderPath("Desktop")

Write-Host "Uninstalling Turn Off Screen ..."

$shortcutNames = @("Turn Off Screen.lnk", "Lock and Turn Off Screen.lnk")
foreach ($name in $shortcutNames) {
    $path = Join-Path $DesktopDir $name
    if (Test-Path $path) {
        Remove-Item -LiteralPath $path -Force
        Write-Host ("  Removed shortcut: " + $path)
    }
}

if (Test-Path $InstallDir) {
    Remove-Item -LiteralPath $InstallDir -Recurse -Force
    Write-Host ("  Removed directory: " + $InstallDir)
}

Write-Host ""
Write-Host "Uninstall complete."
Write-Host "Press any key to close ..."
