"""Build the single-file, self-contained installer (no unzip, no exe).

Reads the payload files from src/, icons/ and uninstall.ps1, embeds them as
base64 inside a self-contained PowerShell installer, then wraps that in a
double-clickable .bat. The .bat decodes itself at runtime.
"""
import base64
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "dist", "一键安装.bat")

PAYLOAD = [
    "turn-off-screen.ps1",
    "lock-and-turn-off-screen.ps1",
    "turn-off-screen.vbs",
    "lock-and-turn-off-screen.vbs",
    "turn-off-screen.ico",
    "lock-and-turn-off-screen.ico",
]


def b64(rel):
    with open(os.path.join(ROOT, rel), "rb") as f:
        return base64.b64encode(f.read()).decode("ascii")


def build_installer():
    entries = []
    for name in PAYLOAD:
        sub = "src" if name.endswith((".ps1", ".vbs")) else "icons"
        entries.append('    "%s" = "%s"' % (name, b64(os.path.join(sub, name))))
    entries.append('    "uninstall.ps1" = "%s"' % b64("uninstall.ps1"))
    payload_block = "\n".join(entries)

    return """$ErrorActionPreference = "Stop"
$global:InstallResult = 1
try {
    $InstallDir = Join-Path $env:LOCALAPPDATA "TurnOffScreen"
    $DesktopDir = [Environment]::GetFolderPath("Desktop")
    if (-not (Test-Path -LiteralPath $InstallDir)) {
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }

    $payload = @{
%s
    }
    foreach ($name in $payload.Keys) {
        $target = Join-Path $InstallDir $name
        [IO.File]::WriteAllBytes($target, [Convert]::FromBase64String($payload[$name]))
    }

    $WshShell = New-Object -ComObject WScript.Shell
    $shortcuts = @(
        @{ Name = "Turn Off Screen.lnk"; Launcher = "turn-off-screen.vbs"; Icon = "turn-off-screen.ico"; HotKeyRaw = 0x064F; Comment = "Turn off the display without locking" },
        @{ Name = "Lock and Turn Off Screen.lnk"; Launcher = "lock-and-turn-off-screen.vbs"; Icon = "lock-and-turn-off-screen.ico"; HotKeyRaw = 0x064C; Comment = "Lock the workstation and turn off the display" }
    )
    foreach ($s in $shortcuts) {
        $lnk = Join-Path $DesktopDir $s.Name
        $sc = $WshShell.CreateShortcut($lnk)
        $sc.TargetPath = "C:\\Windows\\System32\\wscript.exe"
        $sc.Arguments = '"' + (Join-Path $InstallDir $s.Launcher) + '"'
        $sc.IconLocation = (Join-Path $InstallDir $s.Icon) + ",0"
        $sc.Description = $s.Comment
        $sc.WorkingDirectory = $InstallDir
        $sc.Save()

        $bytes = [IO.File]::ReadAllBytes($lnk)
        $bytes[0x46] = [byte]($s.HotKeyRaw -band 0xFF)
        $bytes[0x47] = [byte](($s.HotKeyRaw -shr 8) -band 0xFF)
        [IO.File]::WriteAllBytes($lnk, $bytes)
    }

    Write-Host ""
    Write-Host "Installation complete."
    Write-Host "  Ctrl+Alt+O : turn off the display"
    Write-Host "  Ctrl+Alt+L : lock and turn off the display"
    $global:InstallResult = 0
} catch {
    Write-Host ("ERROR: " + $_.Exception.Message)
    $global:InstallResult = 1
}
""" % payload_block


def build_bat(installer):
    blob = base64.b64encode(installer.encode("utf-8")).decode("ascii")
    lines = [blob[i:i + 120] for i in range(0, len(blob), 120)]
    head = [
        "@echo off",
        "chcp 65001 >nul",
        "title Turn Off Screen - Installer",
        "echo.",
        "echo   Turn Off Screen - installing, please wait ...",
        "echo.",
        "powershell.exe -NoProfile -ExecutionPolicy Bypass -Command \"$a=Get-Content -LiteralPath '%~f0'; $i=[Array]::IndexOf($a,'::PAYLOAD'); $b=($a|Select-Object -Skip ($i+1))-join ''; $p=Join-Path $env:TEMP 'tos-installer.ps1'; [IO.File]::WriteAllBytes($p,[Convert]::FromBase64String($b)); & $p; exit $global:InstallResult\"",
        "if errorlevel 1 (",
        "  echo.",
        "  echo   Installation failed. See messages above.",
        "  pause",
        "  exit /b 1",
        ")",
        "echo.",
        "echo   Done. Two shortcuts are on your desktop:",
        "echo     Ctrl+Alt+O   turn off display",
        "echo     Ctrl+Alt+L   lock and turn off display",
        "echo.",
        "pause",
        "exit /b 0",
        "::PAYLOAD",
    ]
    return "\r\n".join(head + lines) + "\r\n"


if __name__ == "__main__":
    content = build_bat(build_installer())
    with open(OUT, "w", encoding="utf-8", newline="") as f:
        f.write(content)
    print("written:", OUT)
    print("size:", len(content.encode("utf-8")), "bytes")
    print("payload lines:", content.count("\r\n") - 19)
