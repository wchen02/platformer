# Follow project specs

Before implementing or changing gameplay, levels, or structure:

1. **Identify the area**: Player, enemies, blocks, levels, UI, or technical setup.
2. **Open the right spec** from `specs/`:
   - **00-overview.md** — Scope and feature list
   - **01-mechanics-physics.md** — Movement, jump, gravity, camera, blocks, goal, death
   - **02-characters-enemies.md** — Player states, enemies, power-ups, scoring, lives
   - **03-levels-world.md** — Level layout, tiles, layers, object placement
   - **04-technical-godot.md** — Project structure, nodes, physics layers, signals
   - **05-ui-audio.md** — HUD, menus, SFX, BGM, save
3. **Implement to match** the spec. If something is ambiguous, choose an interpretation that fits the rest of the spec and note it.
4. **Update the spec** if we intentionally change design or scope; keep specs the source of truth.

Use this command when starting a new feature or when the user asks to "follow the specs" or "check the specs."
