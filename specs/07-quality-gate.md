# Quality Gate — Acceptance, QA, Tuning, and Fixes

This document captures the Quality Gate + Game Director audit deliverables. Use it with **/next** and implementation work to fix red flags, meet acceptance criteria, and align tuning. Source: quality-gate-game-director agent run.

---

## A) Acceptance checklist

| Requirement | How to test | Pass criteria | Priority |
|-------------|-------------|----------------|----------|
| First 30s fun (responsive, readable 1-1, satisfying jump) | Manual: start level 1-1, move/jump within 30s | Can move L/R, jump feels responsive; no stuck/crash | P0 |
| Coyote time in range | Inspect `scripts/player/player.gd`: `@export var coyote_time` | `coyote_time` in [0.08, 0.13] (or spec 0.1–0.15) | P0 |
| Jump buffer in range | Inspect `scripts/player/player.gd`: jump buffer var and consume on land | Buffer 0.08–0.13 s present and consumed when grounded | P0 |
| Variable jump height | Manual: tap vs hold jump | Tap = short hop, hold = full height (reduced gravity while rising) | P0 |
| No falling through tiles | Play level; run on ground and blocks | No pass-through; CharacterBody2D on floor | P0 |
| Camera bounds | Level has Camera2D; `scripts/world/level.gd` sets limits | `limit_left`/`limit_right` (and top/bottom) set from level exports | P0 |
| Checkpoint per level (optional) | If in spec: checkpoint node + respawn update | At least one checkpoint after ~30–45s; respawn updates | Optional |
| Two enemy types | Scenes/scripts present | Goomba and Koopa in `scenes/enemies/`, `scripts/enemies/` | P0 |
| Secret/hidden collectible per level (optional) | Per-level design | At least one hidden/secret per level | Optional |
| SFX: jump, stomp, coin, damage, checkpoint | `AudioManager.play_sfx("jump"\|"stomp"\|"coin"\|"death"\|"goal")` called | Calls present; files in `assets/audio/sfx/` or fallback beep | P0 |
| No copyrighted art/audio | Audit `assets/art/`, `assets/audio/` | Original or placeholder only; no Nintendo assets | P0 |
| Headless run | `GODOT_HEADLESS=1 godot --path . --headless --quit-after 3` (or `./scripts/run_headless.sh`) from project root | Exit code 0, no errors in stderr | P0 |
| Main scene set | `project.godot` | `run/main_scene="res://scenes/main.tscn"` | P0 |

---

## B) QA test plan

1. **Smoke**
   - Open project in Godot; confirm main scene is `scenes/main.tscn`.
   - From project root run: `GODOT_HEADLESS=1 godot --path . --headless --quit-after 3` (or `./scripts/run_headless.sh`). Expect exit 0 and no errors in stderr.

2. **Core mechanics**
   - Move left/right; confirm acceleration/deceleration and max speed (spec: 180–220 px/s).
   - Jump: tap (short hop) vs hold (full height).
   - Stomp: land on Goomba/Koopa from above → bounce, enemy defeated, SFX.
   - Power-up: mushroom → big; fire flower → fire; shoot (X) when fire.
   - Death: fall below kill Y or touch enemy from side → life lost, respawn at Spawn.
   - Respawn: invincibility 2–3 s (no immediate death from hazard).

3. **Levels**
   - Level 1-1 and 1-2 load from title/level select or flow.
   - Reach goal → level complete screen, next level or level select.
   - Fall below kill Y or die to enemy → subtract life, respawn at Spawn (or checkpoint if implemented); lives = 0 → game over.

4. **Edge cases**
   - One-way platforms: land from above, pass through from below (if used); player collision mask includes one_way (layer 2).
   - Stomp vs side: small form side contact = damage; stomp = bounce + kill.
   - Koopa shell: idle → kick; moving shell kills other enemies and damages player on contact.
   - Fireball: hits enemy → enemy defeated.
   - Invincibility after hit/spawn: 2–3 s no damage (blink optional).

5. **Performance**
   - Target 60 fps on a typical laptop; no stutter.
   - Play 1–2 minutes; no obvious memory growth or runaway allocations.

---

## C) Fun audit rubric

| Dimension | 0 | 1 | 2 | 3 | 4 | 5 |
|-----------|---|---|---|---|---|---|
| Control responsiveness | Unplayable lag / wrong callback | Noticeable delay | Acceptable | Snappy | Very responsive | Instant, no lag |
| Jump feel (arc, variable height) | Broken / no variable height | Floaty or stiff | Acceptable | Good arc | Great tap/hold difference | Classic Mario-like |
| Readability (silhouettes, contrast, UI) | Can't read state or UI | Poor contrast | Acceptable | Clear | Very clear | Excellent |
| Feedback (SFX, hit reaction) | No feedback | Minimal | Some | Good | Strong | Every action clear |
| Level pacing (first 30s, ramp) | Confusing or unfair | Boring or frustrating | OK | Good flow | Strong 30s + ramp | Excellent |
| Mario-like feel (momentum, stomp, cadence) | Not platformer-like | Off | Recognizable | Good | Strong | Feels like classic Mario |

**PASS threshold:** Average ≥ 3.5 and no 0 in "Control responsiveness" or "No dead ends from bugs" (treat "no dead ends" as mandatory; any 0 there = fail).

---

## D) Tuning targets

| Parameter | Spec range | Where to tune in this project |
|-----------|------------|-------------------------------|
| Run speed | 180–220 px/s | `scripts/player/player.gd`: `run_speed` (e.g. 200) |
| Jump initial velocity | -280 to -320 px/s | `scripts/player/player.gd`: `jump_velocity` (e.g. -300) |
| Gravity | 900–1100 px/s² | `scripts/player/player.gd`: `gravity_amount` (e.g. 1000) |
| Terminal velocity | 400–500 px/s | `scripts/player/player.gd`: `terminal_velocity` (e.g. 450) |
| Coyote time | 0.08–0.13 s (or spec 0.1–0.15 s) | `scripts/player/player.gd`: `coyote_time` (e.g. 0.12) |
| Jump buffer | 0.08–0.13 s | `scripts/player/player.gd`: add `jump_buffer_time` and buffer logic |
| Invincibility after hit/spawn | 2–3 s | `scripts/player/player.gd`: add `_invincibility_timer`; level `_respawn_player()` starts it |
| Fireball speed | 300–400 px/s | `scripts/projectiles/fireball.gd` |
| Goomba walk speed | 40–80 px/s | `scripts/enemies/goomba.gd`: `speed` (e.g. 60) |
| Koopa walk / shell speed | Walk ~50; shell ~280 | `scripts/enemies/koopa.gd`: `walk_speed`, `shell_speed` |
| Kill Y | Per level | `scripts/world/level.gd` / level `.tscn`: `kill_y` (e.g. 400) |
| Camera limits | Level bounds | `scripts/world/level.gd`: `limit_left`/`limit_right`/`limit_top`/`limit_bottom`; set on player's Camera2D in `_ready` |
| Camera dead zone / look-ahead | Spec 01 §3 | Player scene `Camera2D`: `position_smoothing_*`, optional offset |

---

## E) Red flags and fixes

Fix in order: blocking first, then high priority, then medium/polish.

### Blocking (fix first)

1. **No jump buffer**  
   - **Spec:** 01 §2.2, 04 §3.3 require ~0.1 s buffer.  
   - **Cause:** No buffer timer or consume-on-land.  
   - **Where:** `scripts/player/player.gd`.  
   - **Fix:** Add `@export var jump_buffer_time: float = 0.1`, `var _jump_buffer_timer: float = 0.0`. On `ui_accept`/`ui_up` just pressed, if not grounded and not coyote, set `_jump_buffer_timer = jump_buffer_time`. In `_physics_process`, when `is_on_floor()` and `_jump_buffer_timer > 0`, set `velocity.y = jump_velocity`, consume buffer, play jump SFX. Each frame decrement `_jump_buffer_timer` by `delta` (clamp ≥ 0).

2. **No invincibility after respawn/hit**  
   - **Spec:** 01 §9, 02 §1.2: 2–3 s after respawn and after power-down.  
   - **Cause:** Respawn and power-down don't set an invincibility timer; player can die immediately.  
   - **Where:** `scripts/player/player.gd`, `scripts/world/level.gd` (`_respawn_player`).  
   - **Fix:** In `player.gd` add `@export var invincibility_duration: float = 2.5`, `var _invincibility_timer: float = 0.0`. In `_check_enemy_damage`, if `_invincibility_timer > 0` (and not star), return without emitting `died`. In `_physics_process` decrement `_invincibility_timer` by delta. In `level.gd` after repositioning player in `_respawn_player()`, call e.g. `player.start_invincibility()` (new method that sets `_invincibility_timer = invincibility_duration`). On power-down (when implemented), also call `start_invincibility()`.

3. **Variable jump height missing**  
   - **Spec:** 01 §2.2: hold = full height, tap = short hop (e.g. reduced gravity while rising and jump held).  
   - **Cause:** Full gravity applied whenever not on floor.  
   - **Where:** `scripts/player/player.gd` (gravity / jump section).  
   - **Fix:** When `velocity.y < 0` and `Input.is_action_pressed("ui_accept")` (or `ui_up`), use a lower gravity (e.g. `gravity_amount * 0.5`) so holding extends the jump; when not holding or falling, use full `gravity_amount`.

### High priority

4. **One-way platforms: player mask**  
   - **Spec:** 04: player collides with world and one_way.  
   - **Cause:** Player `collision_mask` may omit one_way (layer 2, value 4).  
   - **Where:** `scenes/player/player.tscn` (CollisionShape2D / root mask).  
   - **Fix:** Set player collision mask to include layer 2 (one_way), e.g. mask = 14 (2+4+8) or 30 if collectibles use body collision.

5. **Camera limits**  
   - **Where:** Level scenes; `scripts/world/level.gd`.  
   - **Fix:** Every level scene sets `limit_left`/`limit_right` (and top/bottom if needed) so camera never shows void. Level 1-1 already overrides; apply to any new level.

### Medium / polish

6. **No SFX files** — Spec 05 §3.1: jump, stomp, bump, coin, death, goal. `assets/audio/sfx/` empty. Add placeholder SFX or use generate-audio workflow; AudioManager fallback prevents crash but feedback is weak.

7. **Power-down on hit not implemented** — Spec 02 §1.2: big/fire → one hit = power down + brief invincibility. In `scripts/player/player.gd`, on enemy damage always emits `died`. Fix: if `is_big()` or `is_fire()`, don't emit `died`; call power-down path (set `_power_state`, update collision/visual, start invincibility), emit `power_changed`; only emit `died` when small and hit.

8. **Falling through tiles** — If it appears: physics layer/mask mismatch or one-way not in mask (see #4). Ensure player mask includes world and one_way; tiles on correct layers.

9. **Input in wrong callback** — Keep movement and jump in `_physics_process`; avoid physics in `_process`. Already in `scripts/player/player.gd`; verify.

10. **Soft lock** — Respawn position never updates. In `scripts/autoload/game_manager.gd` and level script: on checkpoint touch, update stored respawn position; when lives = 0, game over (already in place).

---

## F) Build hygiene

- **Commands**
  - Headless: from project root run `GODOT_HEADLESS=1 godot --path . --headless --quit-after 3` or `./scripts/run_headless.sh`; expect exit 0.
  - After editing: run ReadLints on changed `.gd` and `.tscn` and fix reported issues.

- **Structure** (per `specs/04-technical-godot.md`)
  - `scenes/` (main, world, player, enemies, blocks, items, ui, projectiles), `scripts/` (autoload, player, enemies, blocks, items, ui, world, projectiles), `assets/art/`, `assets/audio/sfx/`, `assets/audio/music/`.
  - No stray scenes at repo root; main scene = `res://scenes/main.tscn`.
  - Autoloads: `GameManager`, `AudioManager` in `project.godot`.

- **CI-like**
  - From `.cursor/commands/next.md`: headless run as smoke test; step-specific acceptance (main scene set, level has spawn/goal, camera limits, kill Y, etc.).
  - Optional: GUT or small headless test scene for regressions.

- **Lint**
  - Run ReadLints on any modified `.gd` and `.tscn` before considering a step done.

---

## Summary for /next

1. **Blocking:** Implement jump buffer (E#1), invincibility after respawn/hit (E#2), and variable jump height (E#3) in `scripts/player/player.gd` and `scripts/world/level.gd`.
2. **High:** One-way collision mask (E#4), camera limits per level (E#5).
3. **Then:** Power-down on hit (E#7), SFX assets (E#6), and remaining items as needed.
4. Use **A)** as acceptance criteria and **B)** as QA steps; tune using **D)**; verify with **F)**.
