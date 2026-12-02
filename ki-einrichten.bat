@echo off
title Block-Schmiede: eigene KI einrichten
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0ki-einrichten.ps1" %*
echo.
pause
