# Add or edit a level

Create or modify a level scene so it matches the project specs.

1. **Read** `specs/03-levels-world.md` and `specs/04-technical-godot.md` (level structure, layers, nodes).
2. **Level scene**: Root `Node2D`; add:
   - TileMapLayer(s) for terrain, one-way, blocks (per spec layer order).
   - Marker2D or Node2D for **spawn** position.
   - Area2D for **goal** (body_entered → trigger level complete).
   - Containers (Node2D) for enemies, blocks, collectibles; instance the appropriate scenes.
3. **Level script** (optional): Set camera limits (limit_left, limit_right, optionally top/bottom), kill Y, and connect goal to game flow (e.g. GameManager).
4. **Naming**: Use consistent names, e.g. `level_1_1.tscn`, and add the level to the game’s level list if one exists (e.g. level_list resource or GameManager array).
5. **Design**: Follow pacing and difficulty guidelines in `specs/03-levels-world.md` (start safe, introduce obstacles, clear goal).

If the project does not yet have a level template, create one that matches the technical spec and duplicate for new levels.
