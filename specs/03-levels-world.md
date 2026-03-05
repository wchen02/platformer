# Super Mario Replica — Levels & World

## 1. Level Structure

### 1.1 Single Level

- **Bounds**: Each level has a defined width and height in tiles (e.g. 400×15 tiles for 6400×240 px at 16 px/tile).
- **Start**: Spawn point (X, Y) for the player; usually left side, on solid ground.
- **Goal**: Goal region or object (flag, door, zone) at or near the right side.
- **Kill line**: Y threshold below which the player is considered “fallen” and dies (e.g. bottom of level + margin).
- **Camera limits**: Left = 0 or level start; right = level width (or goal); top/bottom optional.

### 1.2 World / Progression

- **Level list**: Ordered list of level scene paths or level IDs (e.g. `scenes/world/level_1_1.tscn`, `scenes/world/level_1_2.tscn`). See path conventions in `specs/06-implementation-next.md`.
- **Progression**: Linear (complete 1-1 → 1-2 → …) or via level select screen.
- **Unlocks**: All levels available from select, or only completed + next (design choice).
- **No overworld map** in initial spec; can be added later as a separate scene.

### 1.3 Save / Progress (Optional)

- **Persist**: Last level unlocked; high score; total coins (optional).
- **Per level**: No mid-level save in classic style; optional checkpoint position for longer levels.

---

## 2. Tiles & Layers

### 2.1 Tile Size

- **Standard**: 16×16 px (or 32×32 if using 2× assets).
- **Consistent**: All terrain, blocks, and grid-aligned objects use the same base size for snapping.

### 2.2 Recommended Tilemap Layers (Order, bottom to top)

| Layer | Purpose | Collision |
|-------|---------|-----------|
| **Background** | Sky, hills, clouds, parallax (optional) | No |
| **Terrain** | Ground, pipes, solid platforms | Yes (solid) |
| **One-way** | One-way platforms | Yes (one-way) |
| **Blocks** | Bricks, ? blocks, used blocks, hidden | Yes + scripted behavior |
| **Decor** | Bushes, trees, non-interactive | No (or decorative only) |
| **Foreground** (optional) | Overlay details | No |

### 2.3 Tile Types (Logical)

- **Empty**: No collision, no art (or background).
- **Ground**: Solid; top can have “grass” or “dirt” cap.
- **Pipe**: Solid sides and top; optional entrance tile for warp.
- **Brick**: Breakable (when big) or with item inside.
- **Question**: First hit spawns item/coin; then used.
- **Used**: Empty block look; solid.
- **Hidden**: Invisible until hit; then reveal and behave as ? or brick.
- **One-way**: Platform; pass through from below.
- **Coin / collectible**: Often not a tile but a placed node; can be tile with script.

Collision shapes should match tile bounds (rectangle or polygon per tile type).

---

## 3. Objects & Placements

### 3.1 Placed Nodes (Not Tiles)

- **Player spawn**: Marker or area; level script or game manager sets player position on start.
- **Enemies**: Instances of Goomba, Koopa, etc.; position in level.
- **Coins**: Static coins (overlap to collect); or from blocks.
- **Power-ups**: Usually spawned by blocks; optional standalone spawn points.
- **Goal**: Area2D or node at end; on body entered → trigger goal sequence.
- **Checkpoint** (optional): Area2D; on enter set respawn point.
- **Death boundary**: Invisible region or Y value; player below → death.
- **Moving platforms**: Path or script; solid when touched.

### 3.2 Block Behavior (Scripted)

- **? block**: On head bump → spawn linked item (mushroom, flower, coin, star, 1-up), play animation/sound, switch to “used” tile or state.
- **Brick**: On head bump (big or fire) → break (particles, sound), maybe spawn item; otherwise just bump.
- **Hidden**: On first bump → reveal (change tile or enable sprite), then behave as ? or brick.
- **Coin block**: On bump → spawn coin (up to N times), then used.

Item type can be set per block instance (e.g. export variable or metadata).

---

## 4. Level Design Guidelines

### 4.1 Pacing

- **Start**: Safe area for first jumps and movement.
- **Middle**: Introduce enemies, gaps, and blocks; optional secrets (hidden blocks, alternate paths).
- **End**: Goal clearly visible; optional timer pressure or harder obstacles.

### 4.2 Difficulty Curve

- **1-1**: Tutorial-like; few enemies, clear platforms, one or two ? blocks.
- **Later levels**: Each level should be more difficult than the previous; terrain should be more complicated (more gaps, elevated platforms, pipes, stepped sections, tighter enemy placement). More enemies, longer pits, more blocks, tighter timing. No sudden spikes without warning.

### 4.3 Secrets (Optional)

- **Hidden blocks**: Above obvious path; contain 1-up, coin block, or power-up.
- **Alternative routes**: Higher path with more coins or power-ups; lower path faster but riskier.
- **Warp pipes**: If implemented, pipe leads to shortcut or bonus area.

### 4.4 Aesthetics

- **Theming**: Per world (e.g. grass, underground, sky) via tileset and background.
- **Consistency**: Same tile size and grid; no misaligned sprites.
- **Readability**: Clear distinction between solid, breakable, and hazard; goal visible.

### 4.5 Floor visual matches collision

- **No invisible floor**: Every walkable surface (where the player or enemies can stand) must have visible terrain art. Do not leave collision that extends beyond the sprite—scale the ground/platform sprite so its displayed size matches the collision shape (e.g. for a 32×32 px ground texture and 16 px height: `scale.x = collision_width / 32`, `scale.y = 0.5`).

---

## 5. Example Level Layout (1-1 Sketch)

- **Length**: ~200–300 tiles (3200–4800 px).
- **Start**: Flat ground, 2–3 blocks of run space.
- **First obstacle**: Single gap (1–2 tiles); then first Goomba.
- **Blocks**: 2–3 ? blocks (mushroom, coins); 1–2 bricks after first mushroom.
- **Mid**: Slightly elevated section with pipes and 1–2 Koopas; coins along path.
- **End**: Short approach to flag or goal zone; optional pit before goal.
- **Kill line**: Below lowest terrain; no pit that extends infinitely (or use kill zone).

This is a reference only; actual layout is built in Godot with TileMap and scenes.

---

## 6. File & Scene Organization

- **Scenes**: One scene per level under `scenes/world/`, e.g. `scenes/world/level_1_1.tscn`, `scenes/world/level_1_2.tscn`. See path conventions in `specs/06-implementation-next.md`.
- **Shared**: Use shared tilesets and object scenes (enemies, blocks, collectibles) so levels only place instances.
- **Naming**: Consistent names (e.g. `level_1_1`, `level_1_2` for files; `Level_1_1` for root node if desired) for loading and level select.
- **Config**: Level list and metadata (name, thumbnail, unlock) can live in a resource or config file (e.g. `level_list.godot` or JSON).

All level content should align with mechanics (spec 01) and character/enemy behavior (spec 02).
