# Generate placeholder art with AI

Use AI (Cursor image generation) to create placeholder sprites and tiles for the platformer. Saves files into `assets/art/` so the game can use them without you drawing anything.

1. **Paths** (per `specs/04-technical-godot.md`):
   - **Player / characters**: `assets/art/characters/`
   - **Tiles** (ground, blocks, pipes): `assets/art/tiles/`
   - **Items** (coins, power-ups): `assets/art/items/`
   - **UI** (HUD, buttons): `assets/art/ui/`

2. **Tile size**: 16×16 px (or 32×32 if the user wants 2× scale). Keep sprites and tiles consistent.

3. **When the user runs this command** (with or without a specific request like "player sprite" or "Goomba"):
   - If they name what they need: generate those assets (e.g. "player small", "goomba", "ground tile", "question block", "coin").
   - If they don’t specify: offer to generate a **default set**: player (16×32 or 32×32), Goomba, ground tile, brick, question block, coin; save each with a clear filename (e.g. `player_small.png`, `goomba.png`, `ground.png`, `brick.png`, `question_block.png`, `coin.png`) in the correct subfolder.
   - Use **image generation** to create each asset: pixel-art or simple 2D style, transparent background where needed (items, characters), readable at 16×16 or 32×32. Match a Super Mario–style platformer look without copying Nintendo IP.
   - **Save** each image under the project (e.g. `assets/art/characters/player_small.png`). Create subfolders if they don’t exist.
   - After saving, briefly say what was created and where, and that scenes can now reference these (e.g. Sprite2D texture, or TileSet for tiles).

4. **Optional**: If the project already has scenes (e.g. `scenes/player/player.tscn`), offer to update the scene to use the new texture; otherwise the user can do it later or in a later `/next` step.

Do not generate assets the user did not ask for beyond the default set if they asked for "everything" or "default placeholders."
