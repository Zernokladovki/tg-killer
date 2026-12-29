#!/usr/bin/env bash
# tg-killer installer: Linux, macOS, Android Termux
set -euo pipefail
cd "$(dirname "$0")"

TERMUX=0
if [ -n "${TERMUX_VERSION:-}" ] || [[ "${PREFIX:-}" == *com.termux* ]]; then
    TERMUX=1
fi

if [ "$TERMUX" -eq 1 ]; then
    echo "[*] Termux detected"
    pkg install -y python >/dev/null
    PY="$(command -v python)"
else
    PY="$(command -v python3.12 || command -v python3.11 || command -v python3 || true)"
    if [ -z "$PY" ]; then
        echo "[!] Python 3 not found. Install python3 (e.g. sudo apt install python3 python3-venv)" >&2
        exit 1
    fi
fi
echo "[*] Python: $PY"

VPY="$PY"
if "$PY" -m venv .venv 2>/dev/null; then
    VPY=".venv/bin/python"
    echo "[*] venv ready: $VPY"
else
    echo "[*] venv unavailable, installing to user site"
    PIPEXTRA="--user"
    if [ "$TERMUX" -eq 1 ]; then
        PIPEXTRA=""
    fi
    "$PY" -m pip install --upgrade pip $PIPEXTRA
    "$PY" -m pip install $PIPEXTRA -r requirements.txt
    "$PY" killer.py --selftest
    echo "[+] ready: ./run.sh +79991234567 --dry-run"
    exit 0
fi

echo "[*] installing requirements"
"$VPY" -m pip install --upgrade pip --quiet
"$VPY" -m pip install -r requirements.txt

echo "[*] self-test"
"$VPY" killer.py --selftest
echo "[+] ready: ./run.sh +79991234567 --dry-run"
