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
set "LIST_REL=configs\lists\blacklist.txt"
set "GAME_FIX=1"

:: Read current settings from ybzapret.conf if it exists
if exist "%CONF%" (
    for /f "usebackq tokens=1* delims==" %%A in ("%CONF%") do (
        if "%%A"=="LIST_TOTAL" set "LIST_REL=%%B"
        if "%%A"=="STRATEGY" set "CONF_STRAT=%%B"
        if "%%A"=="GAME_FIX" set "GAME_FIX=%%B"
    )
)

set "LIST=%BASE_DIR%\%LIST_REL%"

if not exist "%BIN%" (
    color 0C
    echo [ERROR] winws.exe not found in bin\ folder!
    pause
    exit /b
)

:: Configure UDP ports based on GAME_FIX
if "%GAME_FIX%"=="1" (
    set "UDP_PORTS=443,50000-50100"
) else (
    set "UDP_PORTS=443"
)

:STRAT_MENU
color 07
cls
echo =========================================
echo      ybzapret - Choose DPI Strategy
echo =========================================
echo.
echo   ALT 1  (split2 + multisplit)
echo   ALT 2  (fake + split2, TTL 4)
echo   ALT 3  (fake + multisplit, badseq)
echo   ALT 4  (disorder2 + autottl)
echo   ALT 5  (fake + disorder2, md5sig)
echo   ALT 6  (syndata + split2)
echo   ALT 7  (fake + fakedsplit, TTL 5)
echo   ALT 8  (multisplit + seqovl)
echo   ALT 9  (Recommended: fake + multisplit + QUIC)
echo  [10] FAKE ONLY (pure fake packets, TTL 3)
echo  [11] ALT 11 (Ultra TLS + QUIC Google Fake)
echo  [12] ALT 12 (Hard DPI + Discord Voice L7)
echo  [13] CUSTOM (Load from ybzapret.conf)
echo  [0]  Back to Main Menu
echo.
echo =========================================
set /p strat="Select strategy (0-13): "

if "%strat%"=="0" exit /b

if "%strat%"=="1" set "RAW_STRAT=--dpi-desync=split2 --dpi-desync-split-pos=1" & goto BUILD_ARGS
if "%strat%"=="2" set "RAW_STRAT=--dpi-desync=fake,split2 --dpi-desync-ttl=4" & goto BUILD_ARGS
if "%strat%"=="3" set "RAW_STRAT=--dpi-desync=fake,multisplit --dpi-desync-fooling=badseq" & goto BUILD_ARGS
if "%strat%"=="4" set "RAW_STRAT=--dpi-desync=disorder2 --dpi-desync-autottl=2" & goto BUILD_ARGS
if "%strat%"=="5" set "RAW_STRAT=--dpi-desync=fake,disorder2 --dpi-desync-fooling=md5sig" & goto BUILD_ARGS
if "%strat%"=="6" set "RAW_STRAT=--dpi-desync=syndata,split2" & goto BUILD_ARGS
if "%strat%"=="7" set "RAW_STRAT=--dpi-desync=fake,fakedsplit --dpi-desync-ttl=5" & goto BUILD_ARGS
if "%strat%"=="8" set "RAW_STRAT=--dpi-desync=multisplit --dpi-desync-split-seqovl=1" & goto BUILD_ARGS
if "%strat%"=="9" (
    set "ARGS=--wf-tcp=80,443 --wf-udp=%UDP_PORTS% --filter-udp=443 --hostlist="%LIST%" --dpi-desync=fake --dpi-desync-repeats=6 --new --filter-tcp=443 --hostlist="%LIST%" --dpi-desync=fake,multisplit --dpi-desync-split-seqovl=2 --dpi-desync-fooling=badseq"
    set "RAW_STRAT=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=2 --dpi-desync-fooling=badseq"
    goto SAVE_AND_RUN
)
if "%strat%"=="10" set "RAW_STRAT=--dpi-desync=fake --dpi-desync-ttl=3" & goto BUILD_ARGS
if "%strat%"=="11" (
    set "ARGS=--wf-tcp=80,443 --wf-udp=%UDP_PORTS% --filter-udp=443 --hostlist="%LIST%" --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%BASE_DIR%\bin\quic_initial_www_google_com.bin" --new --filter-tcp=443 --hostlist="%LIST%" --dpi-desync=fake,multisplit --dpi-desync-split-seqovl=2 --dpi-desync-split-pos=1 --dpi-desync-fooling=badseq --dpi-desync-fake-tls="%BASE_DIR%\bin\tls_clienthello_www_google_com.bin""
    set "RAW_STRAT=--dpi-desync=fake,multisplit --dpi-desync-split-seqovl=2 --dpi-desync-split-pos=1 --dpi-desync-fooling=badseq --dpi-desync-fake-tls="%BASE_DIR%\bin\tls_clienthello_www_google_com.bin""
    goto SAVE_AND_RUN
)
if "%strat%"=="12" (
    set "ARGS=--wf-tcp=80,443 --wf-udp=%UDP_PORTS% --filter-udp=50000-50100 --filter-l7=discord,stun --dpi-desync=fake --dpi-desync-repeats=6 --new --filter-udp=443 --hostlist="%LIST%" --dpi-desync=fake --dpi-desync-repeats=6 --dpi-desync-fake-quic="%BASE_DIR%\bin\quic_initial_www_google_com.bin" --new --filter-tcp=443 --hostlist="%LIST%" --dpi-desync=fake,fakedsplit --dpi-desync-ttl=5 --dpi-desync-fooling=md5sig --dpi-desync-fake-tls="%BASE_DIR%\bin\tls_clienthello_www_google_com.bin""
    set "RAW_STRAT=--dpi-desync=fake,fakedsplit --dpi-desync-ttl=5 --dpi-desync-fooling=md5sig --dpi-desync-fake-tls="%BASE_DIR%\bin\tls_clienthello_www_google_com.bin""
    goto SAVE_AND_RUN
)
if "%strat%"=="13" (
    if "%CONF_STRAT%"=="" (
        color 0C
        echo [ERROR] STRATEGY not found in ybzapret.conf!
        pause
        goto STRAT_MENU
    )
    set "RAW_STRAT=%CONF_STRAT%"
    goto BUILD_ARGS
)

color 0C
echo [ERROR] Invalid strategy!
timeout /t 1 >nul
goto STRAT_MENU

:BUILD_ARGS
set "ARGS=--wf-tcp=80,443 --wf-udp=%UDP_PORTS% --filter-tcp=443 --hostlist="%LIST%" %RAW_STRAT%"

:SAVE_AND_RUN
(
echo MODE=windivert
echo LIST_TOTAL=%LIST_REL%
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
