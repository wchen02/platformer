# Super Mario Replica — Mechanics & Physics

## 1. Coordinate System & Units

- **2D**: All gameplay in the X–Y plane. X increases right, Y increases down (Godot default).
- **Units**: Use pixels for art and layout; physics in pixels/second or pixels/frame as appropriate.
- **Tile size**: Define a constant (e.g. 16×16 px) for tiles; all level and collision math should align to this.
- **World scale (this project)**: The game uses a **3× scale** for world and physics: run speed ~600 px/s (≈ 200×3), jump ~-900 px/s, gravity ~3000 px/s². Spec numbers above (e.g. 180–220 px/s) are the “logical” values; in code they are multiplied so the view and collision feel consistent at the chosen resolution. When tuning, keep this 3× relationship so movement and jump arc match the intended Mario feel.

---

## 2. Player Movement

### 2.1 Horizontal Movement

- **Run speed**: Constant max horizontal velocity (e.g. 180–220 px/s). Tune for “Mario feel.”
- **Acceleration**: Smooth acceleration when holding left/right; deceleration when releasing (or opposite key).
- **Ground friction**: Optional; can use instant stop or short slide. Prefer responsive, snappy control.
- **Air control**: Slightly reduced horizontal acceleration in air (e.g. 70–85% of ground) so jumps are controllable but not floaty.
- **Direction**: Sprite and hitbox face left/right based on input; one-way platforms respected.

### 2.2 Jump

- **Initial jump velocity**: Single upward impulse on jump press (e.g. -280 to -320 px/s on Y).
- **Variable height**: Hold jump for full height; tap for short hop. Implement via “cut gravity” or reduced gravity while jump held and velocity.y < 0.
- **Coyote time**: Allow jump for a short window (e.g. 0.1–0.15 s) after leaving a platform.
- **Jump buffer**: If jump is pressed slightly before landing (e.g. 0.1 s), queue one jump on next grounded frame.
- **One jump per press**: No automatic double-jump unless specified (e.g. for a “raccoon” power-up later).
- **Jump lock**: Brief lockout after release so repeated taps don’t double-trigger.

### 2.3 Gravity

- **Gravity**: Constant downward acceleration (e.g. 900–1100 px/s²).
- **Terminal velocity**: Cap fall speed (e.g. 400–500 px/s) to avoid tunneling through thin floors.
- **Jump gravity**: Optional: use lower gravity while moving upward and jump held for “floaty” peak.

### 2.4 Crouch (Optional)

- **Crouch**: Hold down on ground to crouch; reduce hitbox height, disable run, keep collision with ground.
- **Crouch on pipes**: Allow “enter pipe” when crouching on specific pipe tiles/areas.

### 2.5 Collision

- **Solid**: Blocks and terrain are solid from all sides (or define top/sides separately for one-way platforms).
- **One-way platforms**: Pass through from below; solid on top. Use layer/mask or area checks.
- **Slopes** (optional): If supported, 45° or 22.5° slopes; slide along surface when grounded.
- **Corner correction**: Small horizontal nudge when landing near block edge to avoid getting stuck.
- **Wall stick**: No wall stick; player slides off. No wall jump unless added as explicit feature.

---

## 3. Camera

- **Follow**: Camera follows player horizontally; no or minimal vertical follow (classic side-scroller).
- **Dead zone**: Small horizontal dead zone so small movements don’t jitter the camera.
- **Bounds**: Camera does not show beyond level bounds (left/right); use limit_left, limit_right (and optionally top/bottom).
- **Look-ahead** (optional): Slight horizontal offset when running toward screen edge to show more of the path ahead.
- **No rotation or zoom** for standard gameplay.

---

## 4. Blocks & Interactables

### 4.1 Block Types (Behavior)

- **Solid / Ground**: Immovable; full collision. No response to hit from below.
- **Brick**: Breakable when player is big (or with fireball); spawns debris/particles; may contain item or coin.
- **Question / ? Block**: First hit: spawn item (mushroom, flower, coin, etc.) and optionally turn into used block. Subsequent hits: maybe coin or nothing.
- **Used block**: Empty; no item; can still be collided with.
- **Hidden block**: Invisible until hit from below; then behaves like ? or brick.
- **Coin block**: Multiple hits give coins (e.g. 5–10); then becomes used or empty.

### 4.2 Hit Response

- **Hit from below**: Player’s head bounces; brief upward velocity (e.g. -100 to -150 px/s) so player doesn’t pass through. Block plays “bump” animation/sound and may spawn item or break.
- **Hit from side**: Player stops; no push-through.

---

## 5. Pipes

- **Collision**: Solid on sides and top; can have entrance at top when crouching.
- **Pipe entrance**: Defined by area or tile; when player crouches on it, trigger “enter pipe” (warp or transition to sub-area). Optional for initial release.
- **Pipe as obstacle**: Otherwise just a solid that blocks movement and projectiles.

---

## 6. Projectiles (Fireball)

- **Spawn**: At player’s position (or slightly ahead), when fire power-up and shoot input.
- **Direction**: Horizontal, in facing direction.
- **Speed**: Constant (e.g. 300–400 px/s).
- **Collision**: With enemies (kill), solid blocks (destroy or bounce), level bounds (destroy).
- **Bounce** (optional): On floor/ceiling, reflect vertically; limit bounces or lifetime.
- **One or two on screen**: Limit concurrent fireballs (e.g. 2) to avoid spam.

---

## 7. Collectibles

- **Coins**: Overlap with player → add to coin count, play sound, optional brief animation. 100 coins → 1-up and reset coin counter.
- **Power-ups**: Overlap → apply effect (see Characters/Enemies spec), play sound, remove collectible.
- **Score items**: 1-up mushroom, star, etc.; defined in character/power-up spec.

---

## 8. Goal / Win Condition

- **Goal object**: Flag pole, door, or end zone (e.g. rectangle at end of level).
- **Trigger**: On overlap or touch, lock player control, play goal animation (e.g. slide down flag), then: add score, advance to next level or level select, or show “level complete” screen.
- **Timer** (optional): Countdown timer; at 0, player takes damage or level ends. Time remaining can add to score.

---

## 9. Death & Respawn

- **Death triggers**: Fall below kill Y, touch enemy (without stomp), timer 0 (if implemented).
- **Death behavior**: Brief death animation (e.g. small bounce and fade), subtract life, then respawn at level start or check point. If lives = 0 → game over.
- **Respawn**: Player appears at defined spawn point; invincibility frames (e.g. 2–3 s) so immediate hazard doesn’t kill again.
- **Power-down on hit**: When big or fire, one hit → power down (and brief invincibility). Second hit or small form → death.

---

## 10. Numeric Summary (Tuning Reference)

| Parameter | Suggested range | Notes |
|-----------|------------------|--------|
| Tile size | 16×16 px | Match classic or scale 2× (32) |
| Run speed | 180–220 px/s | Feel responsive |
| Jump initial velocity | -280 to -320 px/s | Arc similar to SMB |
| Gravity | 900–1100 px/s² | |
| Terminal velocity | 400–500 px/s | |
| Coyote time | 0.1–0.15 s | |
| Jump buffer | ~0.1 s | |
| Fireball speed | 300–400 px/s | |
| Invincibility after hit | 2–3 s | |
| Invincibility after spawn | 2–3 s | |

All values are placeholders; final numbers should come from playtesting in Godot.
