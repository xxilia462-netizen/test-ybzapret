@echo off
title ybzapret - Install Windows Service

:: Check for administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Please run this script as Administrator!
    pause
    exit /b
)

:: Base paths
set "BASE_DIR=%~dp0.."
set "CONF_PATH=%BASE_DIR%\ybzapret.conf"
set "BIN_PATH=%BASE_DIR%\bin\winws.exe"
set "SERVICE_NAME=ybzapret"

:: Check if config exists
if not exist "%CONF_PATH%" (
    echo [ERROR] Config not found: %CONF_PATH%
    pause
    exit /b
)

:: Read settings from ybzapret.conf
for /f "usebackq tokens=1* delims==" %%A in ("%CONF_PATH%") do (
    set "%%A=%%B"
)

set "LIST_PATH=%BASE_DIR%\%LIST_TOTAL%"

echo =====================================
echo    Installing ybzapret Service...
echo =====================================
echo.

:: Check if winws.exe exists
if not exist "%BIN_PATH%" (
    echo [ERROR] File not found: %BIN_PATH%
    echo Make sure winws.exe is placed in the bin folder.
    pause
    exit /b
)

:: Configure ports based on GAME_FIX
if "%GAME_FIX%"=="1" (
    set "UDP_PORTS=443,50000-50100"
) else (
    set "UDP_PORTS=443"
)

:: Remove old service if it already exists
sc query "%SERVICE_NAME%" >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Removing existing service...
    sc stop "%SERVICE_NAME%" >nul 2>&1
    sc delete "%SERVICE_NAME%" >nul 2>&1
    timeout /t 2 >nul
)

:: Create and start the new service using variables from ybzapret.conf
sc create "%SERVICE_NAME%" binPath= "\"%BIN_PATH%\" --wf-tcp=80,443 --wf-udp=%UDP_PORTS% --filter-tcp=443 --hostlist=\"%LIST_PATH%\" %STRATEGY%" start= auto DisplayName= "ybzapret DPI Bypass" >nul

if %errorlevel% equ 0 (
    echo [OK] Service "%SERVICE_NAME%" created successfully!
    sc start "%SERVICE_NAME%" >nul
    if %errorlevel% equ 0 (
        echo [OK] Service started and running in background.
    ) else (
        echo [!] Service created, but failed to start. Check your arguments.
    )
) else (
    echo [ERROR] Failed to create Windows service.
)

echo.
pause
