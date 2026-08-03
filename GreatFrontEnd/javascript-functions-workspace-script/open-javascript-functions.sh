#!/usr/bin/env bash
# Thin wrapper for Git Bash / WSL-style runs on Windows.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$SCRIPT_DIR/open-javascript-functions.ps1"
