#!/bin/bash
# One-time setup: Python venv and packages, the Rust attack simulator, and the attack data (d4/) that map generation needs.
# Safe to re-run: every step skips work that is already done.
#
#     ./setup.sh                      # uses python3 (3.10+)
#     PYTHON=python3.13 ./setup.sh    # pick the interpreter for a new .venv
set -euo pipefail
cd "$(dirname "$0")"

PYTHON="${PYTHON:-python3}"
if [ ! -x .venv/bin/python ]; then
  "$PYTHON" -c 'import sys; sys.exit(sys.version_info < (3, 10))' || { echo "Python 3.10+ needed; set PYTHON=python3.x"; exit 1; }
  echo "== creating .venv with $("$PYTHON" --version)"
  "$PYTHON" -m venv .venv
fi
echo "== installing Python packages"
.venv/bin/python -m pip install -q --upgrade pip
.venv/bin/python -m pip install -q -r requirements.txt

if ! command -v cargo >/dev/null; then
  echo "Rust is needed for the attack simulator. Install it, then re-run ./setup.sh:"
  echo "  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh    (or: brew install rust)"
  exit 1
fi
echo "== building the attack simulator"
(cd cs5rs && cargo build --release --quiet)

echo "== building the attack data (about 1.9 GB, a minute or two)"
.venv/bin/python regen_all.py

echo "== smoke test"
.venv/bin/python tests/smoke_test.py

echo
echo "Setup done. Start the web generator with:  source .venv/bin/activate && python3 server.py"
