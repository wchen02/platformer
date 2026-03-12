# Testing Guide

This document covers all testing approaches for the platformer project: headless automated tests, level validation, acceptance criteria, and manual testing workflows.

## Headless Testing

### What It Does

The headless test boots the game without a display, runs through initialization (autoloads, main scene, level load), and exits. It catches:

- Missing or broken scene files
- Script errors (syntax, missing nodes, null references)
- Autoload initialization failures
- Missing resource references

### Running

```bash
# Preferred method (from project root):
./scripts/run_headless.sh

# Manual equivalent:
GODOT_HEADLESS=1 godot --path . --headless --quit-after 3
```

**Exit codes:**
- `0` — All clear, no errors
- `1` — Error detected (check output)

### What `GODOT_HEADLESS=1` Does

When this environment variable is set:
- `AudioManager` skips loading audio files (no resource leak warnings)
- Title screen auto-advances (no "press any key" wait)
- Visual-only features are skipped

### Reading Output

Look for these patterns in the output:

| Pattern | Meaning |
|---------|---------|
| `SCRIPT ERROR` | GDScript runtime error (crash) |
| `Failed to load` | Missing `.tscn` or `.gd` file |
| `Invalid call` | Method called on null or wrong type |
| `Nonexistent function` | Typo or API change |
| Clean exit, no errors | Success |

### When to Run

- **Before every PR** — headless must pass
- **After adding/modifying any scene or script** — catch broken references
- **After merging** — verify integration

## Level Validation

### What It Checks

The level validator (`scripts/world/level_validator.gd`) verifies levels against the rules in `specs/03-levels-world.md`:

- **Required nodes**: Spawn (Marker2D) and Goal (Area2D) exist
- **Spawn position**: On solid ground, not floating
- **Checkpoint positions**: On solid ground
- **Coin positions**: On solid ground or platforms
- **Goal placement**: At the end of the level, reachable
- **Kill Y**: Set appropriately below the level
- **Terrain floor**: Has visual representation matching collision
- **Camera limits**: Set correctly

### Running

```bash
# Validate a specific level:
./tools/validate_level.sh res://scenes/world/level_1_1.tscn

# Using environment variable:
GEN_LEVEL_VALIDATE=res://scenes/world/level_1_1.tscn ./tools/validate_level.sh
```

**Exit codes:**
- `0` — Level is valid
- `1` — Validation errors found

**Output format:**
```
[ERROR] Spawn node missing
[WARNING] Coin at (400, 200) not on solid ground
OK
```

### When to Validate

- After creating or editing any level scene
- After running the level generator
- Before merging level changes

## Acceptance Criteria

Each implementation step has specific acceptance criteria documented in `.cursor/tests-acceptance.md`. Here is a summary by category:

### Core Infrastructure

| Area | Criteria |
|------|----------|
| Project setup | `project.godot` exists, main scene set, headless exits 0 |
| Main scene | Loads without errors |
| Player | Scene + script exist, loads in level without errors |
| Level | Has Spawn and Goal nodes, loads successfully |

### Gameplay

| Area | Criteria |
|------|----------|
| Camera | Limits set, headless succeeds |
| Goal | Area present in level |
| Kill Y / death | Implemented, headless succeeds |
| GameManager | Lives/score/coins, subtract_life, game_over flow |
| HUD | Shows lives/score/coins from GameManager |
| Blocks | Question block spawns coin, brick breaks when big |
| Enemies | Patrol, stomp kills, side contact damages player |

### Content

| Area | Criteria |
|------|----------|
| Levels | Each level has Spawn, Goal, is in LEVEL_LIST, has coins and enemies |
| Enemy mix | Goomba + Koopa in early levels, Spiny/Piranha/Lakitu in later |
| Power-ups | Mushroom, Fire Flower, Star all functional |
| Checkpoints | At least one per level, respawn works |

### Polish

| Area | Criteria |
|------|----------|
| Audio | SFX for all actions, BGM for all world types |
| Visuals | Backgrounds, terrain matches collision, sprites scaled correctly |
| Persistence | High score and options saved/loaded |

## Manual Testing Checklist

Use this checklist when playtesting before a release or major merge:

### Player

- [ ] Run left and right smoothly
- [ ] Jump (tap for short, hold for full height)
- [ ] Coyote time works (jump briefly after leaving edge)
- [ ] Jump buffer works (press jump just before landing)
- [ ] Fall into pit → death animation → respawn
- [ ] Invincibility frames after respawn (flashing)

### Enemies

- [ ] Goomba walks and turns at edges
- [ ] Stomp Goomba → squish animation, score added, player bounces
- [ ] Side contact with Goomba → player takes damage
- [ ] Koopa → shell on first stomp → kick or second stomp
- [ ] Shell slides and kills other enemies
- [ ] Piranha Plant emerges and retreats on timer
- [ ] Spiny cannot be stomped (player takes damage)
- [ ] Lakitu floats and throws spikes

### Blocks

- [ ] Question block: hit from below → item spawns, block becomes used
- [ ] Brick (small Mario): hit → cracks
- [ ] Brick (big Mario): hit → breaks, score added
- [ ] Hidden block: hit from below → becomes visible, spawns item

### Power-ups

- [ ] Mushroom: collect → player grows to Big
- [ ] Fire Flower: collect → player enters Fire state, can shoot
- [ ] Star: collect → temporary invincibility, enemies hurt on contact
- [ ] 1-Up: collect → +1 life
- [ ] 100 coins → 1-up and coin counter resets

### Levels

- [ ] Level loads and player spawns at Spawn marker
- [ ] Checkpoint saves respawn position
- [ ] Goal triggers level complete overlay
- [ ] Next level loads from level complete screen
- [ ] Warp pipe enters/exits subworld correctly
- [ ] Beanstalk climb leads to cloud world

### UI

- [ ] Title screen: Start, Level Select, Options, Controls visible
- [ ] Level select: locked levels shown, unlocked levels playable
- [ ] HUD: lives, score, coins display correctly and update in real-time
- [ ] Pause menu: opens on Escape, Resume/Restart/Quit work
- [ ] Options: volume sliders and fullscreen toggle work and persist
- [ ] Level complete: score shown, Next button works
- [ ] Game over: high score shown, can return to title

### Audio

- [ ] Jump, stomp, bump, break, coin, powerup, 1up, death, goal SFX all play
- [ ] Overworld BGM plays in levels
- [ ] Underground BGM in underground subworld
- [ ] Cloud BGM in cloud world
- [ ] BGM ducks when paused, restores on resume
- [ ] No crashes when audio files are missing

## CI Integration

For automated pipelines, the minimal check is:

```bash
#!/bin/bash
set -e

# Headless smoke test
./scripts/run_headless.sh

# Validate all hand-crafted levels
for level in scenes/world/level_1_*.tscn; do
    ./tools/validate_level.sh "res://$level"
done

echo "All checks passed"
```

This can be added to any CI system (GitHub Actions, GitLab CI, etc.) with Godot installed in the runner image.

## Adding New Tests

### For New Game Features

1. Add acceptance criteria to `.cursor/tests-acceptance.md`
2. Ensure the feature doesn't break headless test
3. Add items to the manual testing checklist above
4. If the feature involves levels, add validation rules to `level_validator.gd`

### For Bug Fixes

1. Document the expected behavior
2. Verify headless test still passes
3. Manually test the specific scenario that caused the bug
4. Check that the fix doesn't introduce regressions in related systems
