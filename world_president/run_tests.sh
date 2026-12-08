#!/usr/bin/env bash
# Runs the headless test suite. Usage: GODOT=/path/to/godot ./run_tests.sh [filter]
set -euo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")"
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
status=0
timeout 900 "$GODOT" --headless --path . --script res://tests/run_tests.gd -- "${1:-}" < /dev/null 2>&1 | tee "$LOG" || status=$?
# A runtime error aborts only the failing test function, which the runner
# would still report as "ok": treat any script error as a failed run.
errors=$(grep -c "SCRIPT ERROR" "$LOG" || true)
if [ "$errors" -gt 0 ]; then
	echo "SCRIPT ERRORS: $errors (see above) - run failed"
	exit 1
fi
exit "$status"
