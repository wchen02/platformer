# Run the Godot game

Run the platformer project in Godot so the user can play-test.

1. **If Godot editor is already open**: Tell the user to press **F5** (or click Play) in Godot to run the main scene.
2. **From terminal**: Run the Godot executable with the project path. Example (adjust path to Godot if needed):
   - macOS/Linux: `godot --path .` or `godot4 --path .` (then user presses F5 in editor), or export and run the exported binary.
   - Headless run for CI: `godot --path . --headless --quit-after 1` (optional).
3. **Main scene**: Ensure `project.godot` has the correct main scene set (e.g. `scenes/main.tscn` or first level). If the project is not yet created, say so and offer to scaffold it per `specs/04-technical-godot.md`.

Do not assume Godot is in PATH; suggest the user run from the Godot editor (F5) if they have the project open, or add Godot to PATH for CLI.
