@echo off
chcp 65001 >nul
title IT Asset Management - Khoi dong nhanh May chu LAN
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-lan-services.ps1"
