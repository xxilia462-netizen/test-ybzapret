@echo off
title ybzapret - Select Strategy
color 07

:: Check for administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    color 0C
    echo [ERROR] Run as Administrator!
    pause
    exit /b
)

set "BASE_DIR=%~dp0.."
set "BIN=%BASE_DIR%\bin\winws.exe"
set "CONF=%BASE_DIR%\ybzapret.conf"

:: Default paths
set "LIST_GEN_REL=configs\lists\list-general.txt"
set "LIST_GOOG_REL=configs\lists\list-google.txt"
set "IPSET_REL=configs\lists\ipset-all.txt"
set "LIST_EX_REL=configs\lists\list-exclude.txt"
set "IPSET_EX_REL=configs\lists\ipset-exclude.txt"
set "GAME_FIX=1"

:: Read settings from ybzapret.conf if it exists
if exist "%CONF%" (
    for /f "usebackq tokens=1* delims==" %%A in ("%CONF%") do (
        if "%%A"=="LIST_GENERAL" set "LIST_GEN_REL=%%B"
        if "%%A"=="LIST_GOOGLE" set "LIST_GOOG_REL=%%B"
        if "%%A"=="IPSET_FILE" set "IPSET_REL=%%B"
        if "%%A"=="LIST_EXCLUDE" set "LIST_EX_REL=%%B"
        if "%%A"=="IPSET_EXCLUDE" set "IPSET_EX_REL=%%B"
        if "%%A"=="STRATEGY" set "CONF_STRAT=%%B"
        if "%%A"=="GAME_FIX" set "GAME_FIX=%%B"
    )
)

set "LIST_GEN=%BASE_DIR%\%LIST_GEN_REL%"
set "LIST_GOOG=%BASE_DIR%\%LIST_GOOG_REL%"
set "IPSET=%BASE_DIR%\%IPSET_REL%"
set "LIST_EX=%BASE_DIR%\%LIST_EX_REL%"
set "IPSET_EX=%BASE_DIR%\%IPSET_EX_REL%"

if not exist "%BIN%" (
    color 0C
    echo [ERROR] winws.exe not found in bin\ folder!
    pause
    exit /b
)

set "IPSET_ARG="
if exist "%IPSET%" set "IPSET_ARG=--ipset="%IPSET%""

set "EX_ARGS="
if exist "%LIST_EX%" set "EX_ARGS=%EX_ARGS% --hostlist-exclude="%LIST_EX%""
if exist "%IPSET_EX%" set "EX_ARGS=%EX_ARGS% --ipset-exclude="%IPSET_EX%""

if "%GAME_FIX%"=="1" (
    set "UDP_PORTS=443,19294-19344,50000-50100"
) else (
    set "UDP_PORTS=443,19294-19344"
)

set "ALL_LISTS=--hostlist="%LIST_GEN%" --hostlist="%LIST_GOOG%" %IPSET_ARG% %EX_ARGS%"
set "QUIC_BIN=%BASE_DIR%\bin\quic_initial_www_google_com.bin"
set "TLS_BIN=%BASE_DIR%\bin\tls_clienthello_www_google_com.bin"

:STRAT_MENU
color 07
cls
echo =========================================
echo      ybzapret - Choose DPI Strategy
echo =========================================
echo.
echo   ALT 1  (fake + multisplit + Google TLS/QUIC)
echo   ALT 2  (fake + fakedsplit + badseq)
echo   ALT 3  (hostfakesplit + Google/Ozon + md5sig)
echo   ALT 4  (syndata + multisplit + Google TLS)
echo   ALT 5  (fake + disorder2 + ts fooling)
echo   ALT 6  (hostfakesplit + seqovl + Google TLS)
echo   ALT 7  (fake + fakeddisorder + TTL 4)
echo   ALT 8  (multisplit + pos=1,midsld + Google TLS)
echo   ALT 9  (PROVEN: hostfakesplit + ip-id=zero + ts)
echo  ALT 10 (Ultra: syndata + hostfakesplit + QUIC)
echo  ALT 11 (Hard: fake repeats=11 + TLS/QUIC)
echo  ALT 12 (CUSTOM from ybzapret.conf)
echo   Back to Main Menu
echo.
echo =========================================
set /p strat="Select strategy (0-12): "

if "%strat%"=="0" exit /b

if "%strat%"=="1" set "RAW_STRAT=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=681 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=8 --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="2" set "RAW_STRAT=--dpi-desync=fake,fakedsplit --dpi-desync-split-pos=1 --dpi-desync-fooling=badseq --dpi-desync-repeats=6 --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="3" set "RAW_STRAT=--ip-id=zero --dpi-desync=hostfakesplit --dpi-desync-hostfakesplit-mod=host=://google.com --dpi-desync-fooling=md5sig" & goto BUILD_MODERN
if "%strat%"=="4" set "RAW_STRAT=--dpi-desync=syndata,multisplit --dpi-desync-split-pos=midsld --dpi-desync-fooling=ts --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="5" set "RAW_STRAT=--dpi-desync=fake,disorder2 --dpi-desync-split-pos=1 --dpi-desync-fooling=ts --dpi-desync-repeats=6 --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="6" set "RAW_STRAT=--dpi-desync=hostfakesplit --dpi-desync-split-seqovl=2 --dpi-desync-hostfakesplit-mod=host=ozon.ru --dpi-desync-fooling=ts --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="7" set "RAW_STRAT=--dpi-desync=fake,fakeddisorder --dpi-desync-ttl=4 --dpi-desync-fooling=badseq --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="8" set "RAW_STRAT=--dpi-desync=multisplit --dpi-desync-split-pos=1,midsld --dpi-desync-split-seqovl=681 --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="9" (
    set "ARGS=--wf-tcp=80,443,2053,2083,2087,2096,8443 --wf-udp=%UDP_PORTS% --filter-udp=443 %ALL_LISTS% --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%QUIC_BIN%" --new --filter-udp=19294-19344,50000-50100 --filter-l7=discord,stun --dpi-desync=fake --dpi-desync-repeats=6 --new --filter-tcp=443 --hostlist="%LIST_GOOG%" --ip-id=zero --dpi-desync=hostfakesplit --dpi-desync-hostfakesplit-mod=host=://google.com --dpi-desync-fooling=ts --new --filter-tcp=80,443,2053,2083,2087,2096,8443 %ALL_LISTS% --dpi-desync=hostfakesplit --dpi-desync-hostfakesplit-mod=host=ozon.ru --dpi-desync-fooling=ts"
    set "RAW_STRAT=--ip-id=zero --dpi-desync=hostfakesplit --dpi-desync-hostfakesplit-mod=host=://google.com --dpi-desync-fooling=ts"
    goto SAVE_AND_RUN
)
if "%strat%"=="10" set "RAW_STRAT=--dpi-desync=syndata,hostfakesplit --dpi-desync-hostfakesplit-mod=host=://google.com --dpi-desync-fooling=ts" & goto BUILD_MODERN
if "%strat%"=="11" set "RAW_STRAT=--dpi-desync=fake,multisplit --dpi-desync-repeats=11 --dpi-desync-fooling=ts --dpi-desync-fake-tls="%TLS_BIN%"" & goto BUILD_MODERN
if "%strat%"=="12" (
    if "%CONF_STRAT%"=="" (
        color 0C
        echo [ERROR] STRATEGY not found in ybzapret.conf!
        pause
        goto STRAT_MENU
    )
    set "RAW_STRAT=%CONF_STRAT%"
    goto BUILD_MODERN
)

color 0C
echo [ERROR] Invalid strategy!
timeout /t 1 >nul
goto STRAT_MENU

:BUILD_MODERN
set "ARGS=--wf-tcp=80,443,2053,2083,2087,2096,8443 --wf-udp=%UDP_PORTS% --filter-udp=443 %ALL_LISTS% --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%QUIC_BIN%" --new --filter-udp=19294-19344,50000-50100 --filter-l7=discord,stun --dpi-desync=fake --dpi-desync-repeats=6 --new --filter-tcp=80,443,2053,2083,2087,2096,8443 %ALL_LISTS% %RAW_STRAT%"

:SAVE_AND_RUN
(
echo MODE=windivert
echo LIST_GENERAL=%LIST_GEN_REL%
echo LIST_GOOGLE=%LIST_GOOG_REL%
echo IPSET_FILE=%IPSET_REL%
echo LIST_EXCLUDE=%LIST_EX_REL%
echo IPSET_EXCLUDE=%IPSET_EX_REL%
echo STRATEGY=%RAW_STRAT%
echo GAME_FIX=%GAME_FIX%
) > "%CONF%"

cls
color 0A
echo [*] Stopping previous instances...
taskkill /F /IM winws.exe >nul 2>&1
echo [*] Saved strategy to ybzapret.conf
echo [*] Starting ybzapret with Strategy #%strat%...
echo [*] Close this window or run Stop Bypass to disable.
echo.
start "ybzapret Engine (ALT %strat%)" "%BIN%" %ARGS%
echo [OK] Bypass is active!
timeout /t 2 >nul
exit /b
