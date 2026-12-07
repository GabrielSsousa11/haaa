#!/usr/bin/env bash
# Runs the headless test suite. Usage: GODOT=/path/to/godot ./run_tests.sh [filter]
set -euo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
timeout 900 "$GODOT" --headless --path . --script res://tests/run_tests.gd -- "${1:-}" < /dev/null
