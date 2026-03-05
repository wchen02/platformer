#!/usr/bin/env bash
# Validate a level .tscn against Super Mario map rules (specs/03-levels-world.md).
# Usage:
#   GEN_LEVEL_VALIDATE=res://scenes/world/generated_level_7.tscn ./tools/validate_level.sh
#   ./tools/validate_level.sh res://scenes/world/generated_level_7.tscn
# Exit: 0 = valid, 1 = invalid or error.

set -e
cd "$(dirname "$0")/.."

if command -v godot &>/dev/null; then
	GODOT=godot
elif command -v godot4 &>/dev/null; then
	GODOT=godot4
else
	echo "Error: godot or godot4 not found in PATH." >&2
	exit 1
fi

if [ -n "$1" ]; then
	export GEN_LEVEL_VALIDATE="$1"
fi

"$GODOT" --path . --headless res://tools/run_validate_level.tscn
exit $?
