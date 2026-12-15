@echo off
title Administration du site - Commune de Zio 1
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serveur-admin.ps1" -Open
pause
