@echo off
title ybzapret - Install Windows Service
color 07

:: Check for administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    color 0C
    echo [ERROR] Please run this script as Administrator!
    pause
    exit /b
)

set "BASE_DIR=%~dp0.."
set "CONF_PATH=%BASE_DIR%\ybzapret.conf"
set "BIN_PATH=%BASE_DIR%\bin\winws.exe"
set "SERVICE_NAME=ybzapret"

:: Default settings (Proven ALT 9 by default)
set "LIST_GEN_REL=configs\lists\list-general.txt"
set "LIST_GOOG_REL=configs\lists\list-google.txt"
set "IPSET_REL=configs\lists\ipset-all.txt"
set "LIST_EX_REL=configs\lists\list-exclude.txt"
set "IPSET_EX_REL=configs\lists\ipset-exclude.txt"
set "STRATEGY=--ip-id=zero --dpi-desync=hostfakesplit --dpi-desync-hostfakesplit-mod=host=://google.com --dpi-desync-fooling=ts"
set "GAME_FIX=1"
set "IPSET_MODE=1"

:: Read settings from ybzapret.conf if it exists
if exist "%CONF_PATH%" (
    for /f "usebackq tokens=1* delims==" %%A in ("%CONF_PATH%") do (
        if "%%A"=="LIST_GENERAL" set "LIST_GEN_REL=%%B"
        if "%%A"=="LIST_GOOGLE" set "LIST_GOOG_REL=%%B"
        if "%%A"=="IPSET_FILE" set "IPSET_REL=%%B"
        if "%%A"=="LIST_EXCLUDE" set "LIST_EX_REL=%%B"
        if "%%A"=="IPSET_EXCLUDE" set "IPSET_EX_REL=%%B"
        if "%%A"=="STRATEGY" set "STRATEGY=%%B"
        if "%%A"=="GAME_FIX" set "GAME_FIX=%%B"
        if "%%A"=="IPSET_MODE" set "IPSET_MODE=%%B"
    )
)

set "LIST_GEN=%BASE_DIR%\%LIST_GEN_REL%"
set "LIST_GOOG=%BASE_DIR%\%LIST_GOOG_REL%"
set "IPSET=%BASE_DIR%\%IPSET_REL%"
set "LIST_EX=%BASE_DIR%\%LIST_EX_REL%"
set "IPSET_EX=%BASE_DIR%\%IPSET_EX_REL%"
set "QUIC_BIN=%BASE_DIR%\bin\quic_initial_www_google_com.bin"

echo =====================================
echo    Installing ybzapret Service...
echo =====================================
echo.

if not exist "%BIN_PATH%" (
    color 0C
    echo [ERROR] File not found: %BIN_PATH%
    pause
    exit /b
)

:: Check optional list and exclude files (escaped quotes for sc create)
set "IPSET_ARG="
if "%IPSET_MODE%"=="1" (
    if exist "%IPSET%" set "IPSET_ARG=--ipset=\"%IPSET%\""
)

set "EX_ARGS="
if exist "%LIST_EX%" set "EX_ARGS=%EX_ARGS% --hostlist-exclude=\"%LIST_EX%\""
if exist "%IPSET_EX%" set "EX_ARGS=%EX_ARGS% --ipset-exclude=\"%IPSET_EX%\""

if "%GAME_FIX%"=="1" (
    set "UDP_PORTS=443,19294-19344,50000-50100"
) else (
    set "UDP_PORTS=443,19294-19344"
)

set "ALL_LISTS=--hostlist=\"%LIST_GEN%\" --hostlist=\"%LIST_GOOG%\" %IPSET_ARG% %EX_ARGS%"

:: Remove old service if it already exists
sc query "%SERVICE_NAME%" >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Removing existing service...
    sc stop "%SERVICE_NAME%" >nul 2>&1
    sc delete "%SERVICE_NAME%" >nul 2>&1
    timeout /t 2 >nul
)

:: Create and start the new service with modern QUIC + TCP desync
sc create "%SERVICE_NAME%" binPath= "\"%BIN_PATH%\" --wf-tcp=80,443,2053,2083,2087,2096,8443 --wf-udp=%UDP_PORTS% --filter-udp=443 %ALL_LISTS% --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic=\"%QUIC_BIN%\" --new --filter-udp=19294-19344,50000-50100 --filter-l7=discord,stun --dpi-desync=fake --dpi-desync-repeats=6 --new --filter-tcp=80,443,2053,2083,2087,2096,8443 %ALL_LISTS% %STRATEGY%" start= auto DisplayName= "ybzapret DPI Bypass" >nul

if %errorlevel% equ 0 (
    color 0A
    echo [OK] Service "%SERVICE_NAME%" created successfully!
    sc start "%SERVICE_NAME%" >nul
    if %errorlevel% equ 0 (
        echo [OK] Service started and running silently in background!
    ) else (
        color 0C
        echo [!] Service created, but failed to start. Check your arguments.
    )
) else (
    color 0C
    echo [ERROR] Failed to create Windows service.
)

echo.
pause
