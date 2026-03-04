# Explore the platformer codebase

Get a clear picture of the project structure and where key behavior lives.

1. **Structure**: List or summarize `scenes/`, `scripts/`, `assets/`, and `specs/` (per `specs/04-technical-godot.md`). Note any missing folders or scenes.
2. **Entry point**: Identify main scene and how levels are loaded (e.g. `main.tscn`, GameManager autoload).
3. **Player**: Locate player scene and script; summarize movement, jump, state (small/big/fire), and signals.
4. **Enemies**: List enemy scenes and where they’re used (which levels or prefabs).
5. **Levels**: List level scenes and how they set spawn, goal, and camera limits.
6. **Spec alignment**: Briefly note any mismatch with `specs/` (e.g. missing nodes, different layer names).

Use **semantic search** or **grep** for specific behavior (e.g. "stomp", "goal_reached", "GameManager"). Prefer **explore** subagent for broad, multi-file exploration; use direct search for a single file or symbol.

Return a short written summary and, if useful, a bullet list of important file paths.
