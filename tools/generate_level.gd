extends SceneTree
## Level generation (standalone script). Prefer running the scene so autoloads load:
##   godot --path . --headless res://tools/run_generate_level.tscn
## Or use: ./tools/generate_level.sh
## If you run this script with --script, dependent scripts may fail (no GameManager/AudioManager).
## Optional env: GEN_LEVEL_SEED, GEN_LEVEL_DIFFICULTY, GEN_LEVEL_WIDTH, GEN_LEVEL_OUTPUT.
