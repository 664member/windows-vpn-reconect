@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

:: === CONFIG ===
set "VPN_NAME=IMPUT_NAME"
set "VPN_USER=IMPUT_USER"
set "VPN_PASS=IMPUT_PASS"
:: ===============

:: --- Locate phonebook ---
set "PBK_USER=%AppData%\Microsoft\Network\Connections\Pbk\rasphone.pbk"
set "PBK_ALL=%ProgramData%\Microsoft\Network\Connections\Pbk\rasphone.pbk"
set "PBK="

if exist "%PBK_ALL%" findstr /I /C:"[%VPN_NAME%]" "%PBK_ALL%" >nul && set "PBK=%PBK_ALL%"
if not defined PBK if exist "%PBK_USER%" findstr /I /C:"[%VPN_NAME%]" "%PBK_USER%" >nul && set "PBK=%PBK_USER%"

if not defined PBK (
  echo [%date% %time%] ERROR: VPN entry "%VPN_NAME%" not found in phonebooks.
  pause
  exit /b
)

echo Using phonebook: "%PBK%"
echo [%date% %time%] Starting persistent VPN watcher...
echo.

:MAIN
:: Проверяем, подключен ли VPN
rasdial | findstr /I /C:"%VPN_NAME%" >nul
if errorlevel 1 (
    echo [%date% %time%] VPN not connected — connecting...
    rasdial "%VPN_NAME%" %VPN_USER% %VPN_PASS% /PHONEBOOK:"%PBK%" >nul 2>&1
    if errorlevel 1 (
        echo [%date% %time%] Failed to connect, retrying in 10 sec...
        timeout /t 10 >nul
        goto MAIN
    ) else (
        echo [%date% %time%] Connected successfully!
    )
) else (
    :: Проверяем доступность сети
    ping -n 3 8.8.8.8 >nul
    if errorlevel 1 (
        echo [%date% %time%] Internet unreachable — reconnecting...
        rasdial "%VPN_NAME%" /DISCONNECT >nul 2>&1
        timeout /t 5 >nul
        goto MAIN
    )
)

:: Частота проверок в секундах
timeout /t 5 >nul
goto MAIN
