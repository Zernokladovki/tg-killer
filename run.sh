#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ -x ".venv/bin/python" ]; then
    PY=".venv/bin/python"
elif [ -n "${TERMUX_VERSION:-}" ] || [[ "${PREFIX:-}" == *com.termux* ]]; then
    PY="$(command -v python)"
else
    PY="$(command -v python3.12 || command -v python3 || true)"
fi

if [ -z "$PY" ] || [ ! -x "$PY" ]; then
    echo "[!] Python not found; run ./install.sh first" >&2
    exit 1
fi

exec "$PY" killer.py "$@"
