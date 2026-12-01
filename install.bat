@echo off
chcp 65001 >nul
title Turn Off Screen - Installer
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
if %errorlevel% neq 0 (
    echo.
    echo Installation failed. Please check the messages above.
    pause
    exit /b 1
)
pause
