# Long-term memory (SQLite)

Persists context across `/next` runs and sessions so the agent can remember what was done, which step we're on, and past bugs/decisions.

## Database

- **Path**: `.cursor/memory/platformer_memory.db` (created on first `init` or `write`).
- **Table**: `memories` — id, created_at, type, step_number, summary, details, file_paths, spec_ref.
- The DB file is gitignored; it stays local.

## Commands (run from project root)

```bash
# Create DB and table (optional; write also creates it)
python .cursor/memory/memory.py init

# Read last N memories (default 20)
python .cursor/memory/memory.py read [--last 30]

# Write a memory
python .cursor/memory/memory.py write --type TYPE --summary "One line" [--step N] [--details "..."] [--files "path1,path2"] [--spec "specs/01-..."]
```

**Types**: `step_completed`, `bug_fix`, `decision`, `context`, `user_note`.

## When the agent should use it

1. **Start of `/next`**: Run `python .cursor/memory/memory.py read --last 15` and use the output to know:
   - Which step was last completed (so you don't redo it).
   - Recent bugs fixed or decisions (so you don't repeat mistakes).
   - Which files were touched recently.

2. **End of `/next`** (after test-and-fix, before saying "Run /next again"): Run:
   ```bash
   python .cursor/memory/memory.py write --type step_completed --summary "Short description of what was implemented" --step N [--details "..."] [--files "scenes/player/player.tscn,scripts/player/player.gd"] [--spec "specs/01-mechanics-physics.md"]
   ```
   So the next run has a record of what was done.

3. **When fixing a bug during test-and-fix**: Optionally write a `bug_fix` memory so future runs remember (e.g. "Headless run failed: main scene path was wrong; fixed in project.godot").

## Cursor rule

The rule `.cursor/rules/memory.mdc` tells the agent to load memory at the start of `/next` and save at the end.
