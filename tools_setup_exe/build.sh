#!/bin/sh
# Builds Setup.exe (Windows, 64-bit) with the yellow setup icon. Needs Go 1.24+ and Python 3.
# Works on Linux, macOS and Windows (Git Bash). Output: ../Setup.exe
set -e
cd "$(dirname "$0")"
python3 make_syso.py ../VPX_VR_Launcher_Setup.ico rsrc_windows_amd64.syso
GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -H windowsgui" -o ../Setup.exe .
rm -f rsrc_windows_amd64.syso
echo "Setup.exe written"
