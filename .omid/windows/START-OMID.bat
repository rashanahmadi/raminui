@echo off
setlocal
cd /d "%~dp0"
title OMID-3xUI

if not exist "3x-ui.exe" (
    echo [ERROR] 3x-ui.exe was not found in this folder.
    echo Extract the complete OMID-3x-ui ZIP and keep START-OMID.bat next to 3x-ui.exe.
    pause
    exit /b 1
)

if not exist "bin\xray-windows-amd64.exe" (
    echo [ERROR] bin\xray-windows-amd64.exe was not found.
    echo The Windows package may be incomplete. Re-download and extract the full ZIP.
    pause
    exit /b 1
)

rem Keep Xray, mtg-multi and geo data beside this launcher.
set "XUI_BIN_FOLDER=%CD%\bin"

echo ========================================
echo          OMID-3x-ui for Windows
echo ========================================
echo.
echo Panel address: http://127.0.0.1:2053/
echo On the first run, the username and password are generated and shown below.
echo Keep this window open while using the panel. Press Ctrl+C to stop.
echo.

"%~dp03x-ui.exe"
set "APP_EXIT_CODE=%ERRORLEVEL%"
if not "%APP_EXIT_CODE%"=="0" goto launch_error

:normal_exit
echo.
echo OMID-3x-ui has stopped.
pause
exit /b 0

:launch_error
echo.
echo [ERROR] OMID-3x-ui exited with code %APP_EXIT_CODE%.
echo Review the messages above for details.
pause
exit /b %APP_EXIT_CODE%
