@echo off
title ybzapret - Stop Bypass
color 07

:: Check for administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    color 0C
    echo [ERROR] Please run this script as Administrator!
    pause
    exit /b
)

echo =====================================
echo       Stopping ybzapret service...
echo =====================================
echo.

:: Stop Windows service if installed
sc query ybzapret >nul 2>&1
if %errorlevel% equ 0 (
    sc stop ybzapret >nul 2>&1
    echo [OK] Background service ybzapret stopped.
)

:: Kill main bypass process
taskkill /F /IM winws.exe >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Process winws.exe stopped.
) else (
    echo [-] Process winws.exe was not running.
)

:: Stop and remove WinDivert driver services
sc stop WinDivert >nul 2>&1
sc delete WinDivert >nul 2>&1
sc stop WinDivert14 >nul 2>&1
sc delete WinDivert14 >nul 2>&1
echo [OK] WinDivert drivers unloaded.

echo.
color 0A
echo Done! Network settings restored.
timeout /t 3 >nul
