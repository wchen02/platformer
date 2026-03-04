# Super Mario Replica — Characters & Enemies

## 1. Player (Mario)

### 1.1 Identity

- **Name**: “Mario” or a placeholder name (e.g. “Hero”) for the playable character.
- **Role**: Only controllable character; runs, jumps, collects, and defeats enemies to complete levels.

### 1.2 Size / Power States

| State | Condition | Hitbox size | Abilities | On hit by enemy |
|-------|-----------|-------------|-----------|------------------|
| **Small** | Default or after hit when big/fire | Small (e.g. 14×16 px) | Run, jump | Death (lose life) |
| **Big** | After mushroom | Tall (e.g. 14×32 px) | Run, jump, break bricks | Power down to small + brief invincibility |
| **Fire** | After fire flower (from small or big) | Same as big | Run, jump, break bricks, shoot fireball | Power down to big (or small if was small) + brief invincibility |
| **Invincible** (Star) | After star item | Same as current | Same + enemies hurt on touch | No damage; star has duration |

- **Invincibility frames**: After any “hit” that doesn’t kill (power-down or spawn), player cannot take damage for ~2–3 s (flashing optional).

### 1.3 Controls (Mapping)

- **Left / Right**: Move horizontally.
- **Jump**: Jump (or variable-height jump when held).
- **Run** (optional): Hold for max speed; otherwise walk. Can be merged with “move” for simplicity.
- **Shoot**: When in fire state; spawn fireball in facing direction.
- **Crouch**: Down on ground (optional; for pipes and duck).

### 1.4 Animations (Minimum Set)

- Idle (small / big).
- Run (cycle, small / big).
- Jump / fall (single or two frames).
- Crouch (big only, optional).
- Shoot (fire state, optional one frame).
- Death (e.g. bounce up and fade or shrink).
- Invincible blink (optional flash every 0.2 s during invincibility).
- Star invincibility (optional sparkle or tint).

### 1.5 Spawn & Respawn

- **Spawn**: At level’s start position; initial state small (or as defined by level).
- **Respawn after death**: Same position; small; invincibility frames.
- **Respawn after power-down**: Same position; new state (e.g. big); invincibility frames.

---

## 2. Enemies

### 2.1 General Rules

- **Damage to player**: Contact with enemy hurtbox (usually body) damages player unless: player is stomping from above, or player has star invincibility.
- **Stomp**: When player’s bottom (or feet) hits enemy’s top with downward velocity → stomp. Enemy is defeated; player bounces; score added.
- **Fireball**: Kills most enemies on contact; no bounce for player.
- **Enemy vs enemy**: Shells (from Koopa) can kill other enemies; optional for other types.
- **Patrol**: Enemies move along platforms or in patterns; turn at edges or walls.
- **Off-screen**: Enemies can be disabled or reset when far off-screen to save performance (optional).

### 2.2 Enemy: Goomba (Generic “Walking”)

- **Appearance**: Small, round; walks left/right.
- **Movement**: Constant horizontal speed; turn at edges (and optionally at walls).
- **Collision**: Solid to player (hurts on side contact); stomp from above kills.
- **Death**: Squished animation; maybe particle; remove body after short delay. Add score.
- **No item drop** (or optional coin for first implementation).

### 2.3 Enemy: Koopa (Shell)

- **Walking**: Similar to Goomba; slightly different speed/size. Optional: can have wings for flying variant.
- **Shell state**: When stomped once, Koopa retreats into shell. Shell can:
  - Sit still; second stomp or fireball kills.
  - Be kicked by player when moving: shell slides at high speed, kills other enemies and can hurt player.
- **Shell collision**: If shell is moving and hits player → damage. If player stomps moving shell → bounce, shell stops or reverses (design choice).
- **Turn at edges**: Same as Goomba when in walking state; shell bounces off walls or stops (design choice).

### 2.4 Optional Enemies (Later)

- **Piranha Plant**: Emerges from pipe on timer; player must time passage. Fireball or stomp (if possible) kills.
- **Lakitu**: Throws projectiles or spawns enemies; can be optional.
- **Spiny**: Hurts on top (no stomp); only fireball or shell kills. Document in later spec if added.

### 2.5 Enemy Spawn / Placement

- Placed in level as scenes or nodes; no random spawn unless specified.
- **Respawn**: Enemies do not respawn when leaving and re-entering screen (classic behavior). Optional: “respawn zone” that respawns when player re-enters.

---

## 3. Power-Ups & Items

### 3.1 Mushroom (Super / Grow)

- **Spawn**: From ? block or hidden block; moves horizontally (e.g. toward player initially), bounces off walls, affected by gravity.
- **Effect**: On collect, player becomes Big (tall hitbox, can break bricks).
- **If already big**: Often 1-up or extra score; or no effect. Define in level data.

### 3.2 Fire Flower

- **Spawn**: Same as mushroom; can be in ? block.
- **Effect**: Player enters Fire state (big if was small); can shoot fireballs.
- **If already fire**: 1-up or score; or no effect.

### 3.3 Star (Invincibility)

- **Spawn**: From ? block or hidden; may move and bounce.
- **Effect**: Temporary invincibility (e.g. 10–15 s); all enemy contact hurts enemy; flashing or sparkle effect.
- **After expiry**: Return to previous state (small/big/fire).

### 3.4 1-Up (Extra Life)

- **Spawn**: Green mushroom or 1-up item; from block or hidden.
- **Effect**: +1 life; play sound; no state change.

### 3.5 Coin

- **In-world**: Overlap → +1 coin; 100 coins → 1-up and reset to 0.
- **In block**: Released when block hit; same behavior as in-world coin.

---

## 4. Scoring (Reference)

| Action | Points (example) |
|--------|-------------------|
| Coin | 200 |
| Stomp enemy | 100 (×2 for second in a row, etc.; optional) |
| Brick break | 50 |
| ? block hit | 50 |
| Power-up collect | 1000 |
| Flag / goal (time bonus) | By time remaining |
| 1-up | — (life only) |

Exact values are tunable; high score can be persisted (see UI spec).

---

## 5. Lives

- **Starting lives**: e.g. 3 or 5.
- **Gain**: 1-up item; 100 coins.
- **Lose**: Death (fall, enemy, timer).
- **Game over**: When lives = 0; show game over screen, then title or level select. Option to continue (e.g. restart with 3 lives) can be specified later.

All of the above should be reflected in the Godot project (scenes, scripts, and signals) as described in the technical spec.
