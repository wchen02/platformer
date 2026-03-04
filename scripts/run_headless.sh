#!/usr/bin/env bash
# Run the game headless and assert exit code 0.
# Used for /next step acceptance (e.g. Step 1: project loads; main scene exists).
# GODOT_HEADLESS=1 skips loading title/audio so exit is clean (no resource leak warnings).
# Usage: from project root, run: ./scripts/run_headless.sh
#        or: bash scripts/run_headless.sh

set -e
cd "$(dirname "$0")/.."
QUIT_AFTER="${QUIT_AFTER:-3}"
export GODOT_HEADLESS=1

if command -v godot &>/dev/null; then
	GODOT=godot
elif command -v godot4 &>/dev/null; then
	GODOT=godot4
else
	echo "Error: godot or godot4 not found in PATH. Install Godot 4.x or add it to PATH." >&2
	exit 1
fi

"$GODOT" --path . --headless --quit-after "$QUIT_AFTER"
exit $?
