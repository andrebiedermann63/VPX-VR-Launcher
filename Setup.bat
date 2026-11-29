@echo off
rem Opens the settings window of the VPX VR Launcher.
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0launcher_setup.ps1"
