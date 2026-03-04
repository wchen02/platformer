# Add or edit an enemy

Implement or change an enemy type (e.g. Goomba, Koopa) according to the specs.

1. **Read** `specs/02-characters-enemies.md` (enemy behavior, stomp, fireball, scoring) and `specs/04-technical-godot.md` (scene structure, physics layers, groups).
2. **Scene**: Use `CharacterBody2D` (or `Area2D` if no sliding). Add CollisionShape2D, sprite, and optional RayCast2D or shape for edge detection.
3. **Behavior**:
   - **Patrol**: Move horizontally; turn at edges (RayCast2D or position check) and at walls.
   - **Stomp**: When player’s bottom hits enemy’s top with downward velocity → defeat enemy, bounce player, add score.
   - **Side contact**: Hurts player (unless star invincibility). Use layers so player and enemy collide correctly.
4. **Koopa-specific**: First stomp → shell state; shell can be kicked (moving shell damages player and other enemies). Implement per spec.
5. **Group**: Add node to `enemy` group so fireballs and player stomp logic can detect enemies.
6. **Death**: Play death animation/sound, add score, remove or hide node after a short delay.

Keep tuning values (speed, bounce) consistent with `specs/01-mechanics-physics.md` and `specs/02-characters-enemies.md`.
