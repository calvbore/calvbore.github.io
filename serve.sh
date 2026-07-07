#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python3 publish.py
exec python3 -m http.server 8000
