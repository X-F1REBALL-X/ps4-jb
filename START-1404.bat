@echo off
REM PS4 14.04 one-button GoldHEN host - double-click to start.
REM Works inside the repo and when downloaded on its own from GitHub.
title PS4 14.04 GoldHEN host
if exist "%~dp0run-1404.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-1404.ps1"
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "irm 'https://raw.githubusercontent.com/X-F1REBALL-X/ps4-jb/master/run-1404.ps1' | iex"
)
if %ERRORLEVEL% neq 0 (
    echo.
    echo The host stopped with an error. See the message above.
    pause
)
