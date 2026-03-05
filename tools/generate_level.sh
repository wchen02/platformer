#!/usr/bin/env bash
# Generate a level .tscn using LevelGenerator. Run from project root.
# Usage:
#   ./tools/generate_level.sh                    # save to scenes/world/generated_level.tscn (random seed)
#   GEN_LEVEL_SEED=42 ./tools/generate_level.sh  # reproducible level, save to generated_level_42.tscn
#   GEN_LEVEL_OUTPUT=scenes/world/my_level.tscn ./tools/generate_level.sh
# Optional env: GEN_LEVEL_SEED, GEN_LEVEL_DIFFICULTY (0-1), GEN_LEVEL_WIDTH (2400-12000), GEN_LEVEL_OUTPUT (res path)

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

"$GODOT" --path . --headless res://tools/run_generate_level.tscn
exit $?
