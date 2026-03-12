# Headless test and step acceptance

Run headless test from project root:

```bash
./scripts/run_headless.sh
```

Or: `GODOT_HEADLESS=1 godot --path . --headless --quit-after 3` (or `godot4`). Success = exit code 0; `GODOT_HEADLESS=1` avoids loading title/audio so exit is clean (no resource leak warnings).

## Step-specific acceptance (blackbox)

| Step | Acceptance |
|------|------------|
| 1 | `project.godot` exists; main scene path in `project.godot` is set and that scene file exists; headless run exits 0. |
| 2 | Main scene loads; headless run shows no "failed to load" or missing node errors in output. |
| 3 | Player scene and script exist; if a level exists that uses the player, headless run succeeds (no script/scene errors). |
| 4 | Level scene exists; it has spawn and goal (grep or quick read); headless run succeeds when main loads this level. |
| 5 | Running the game (headless) reaches the level and does not error on spawning the player at the spawn point. |
| 6 | Camera limits are set (in level or main); headless run succeeds. |
| 7 | Goal area is present; headless run succeeds (goal trigger not required to fire in headless). |
| 8 | Kill Y or death zone is implemented; headless run succeeds. |
| 9 | GameManager autoload exists (lives, score, coins); subtract life on death; game over when lives = 0; game_over scene loads; headless run succeeds. |
| 10 | HUD scene exists; level instances HUD; HUD shows lives, score, coins from GameManager; headless run succeeds. |
| 11 | Question block and brick exist; head bump bounces player; ? block spawns coin (GameManager) and turns used; headless run succeeds. |
| 12 | Goomba enemy exists; patrol and turn at edges; stomp kills and bounces player, adds score; side contact damages player (died → respawn); headless run succeeds. |
| 13 | More content: GameManager has LEVEL_LIST; level_1_2.tscn exists with Spawn and Goal; reaching goal in level_1_1 loads level_1_2; headless run succeeds. |
| 14 | Koopa enemy: scene and script; first stomp → shell; second stomp or kick shell; moving shell damages player and kills other enemies; headless run succeeds. |
| 15 | Mushroom power-up: scene/script; ? block can spawn mushroom; collect → player big (or +score if big); big breaks brick; headless run succeeds. |
| 16 | AudioManager autoload exists; SFX/BGM wired (jump, stomp, bump, coin, powerup, break, 1up, death, goal; BGM overworld); no crash when audio files missing; headless run succeeds. |
| 17 | Title screen: scenes/ui/title_screen.tscn exists; main loads title first; key/button starts first level; headless run succeeds. |
| 18 | Pause menu: scenes/ui/pause_menu.tscn exists; level instances it; Escape opens menu and pauses; Resume/Restart/Quit to Title work; headless run succeeds. |
| 19 | Persistence: GameManager loads save in _ready (high_score, last_level_unlocked, options); save_game() on level complete and game over; high score shown on game over; user://save.cfg written; headless run succeeds. |
| 20 | Options menu: scenes/ui/options_menu.tscn exists; volume slider and fullscreen toggle; GameManager apply_and_save_options / get_volume_linear / is_fullscreen; accessible from title and pause; Back closes overlay; headless run succeeds. |
| 21 | Level complete screen: scenes/ui/level_complete.tscn exists; on goal reached level shows overlay "WORLD X-X CLEAR" (or "LEVEL CLEAR"), score, Next button; Next loads next level or reloads current; headless run succeeds. |
| 22 | Fire flower power-up: scenes/items/fire_flower.tscn, scenes/projectiles/fireball.tscn; ? block can spawn fire_flower; collect → player fire state (big if small), shoot (X) spawns fireballs; fireballs kill enemies; already fire → 1-up; headless run succeeds. |
| 23 | Star power-up: scenes/items/star.tscn; ? block can spawn star; collect → temporary invincibility (10–15 s); enemy contact hurts enemy; after expiry return to previous state; headless run succeeds. |
| 24 | Level select: scenes/ui/level_select.tscn; list from GameManager.LEVEL_LIST; locked vs unlocked (last_level_unlocked); select level → load level (reset); Back → title; title and pause have Level Select; headless run succeeds. |
| 25 | Quality gate blocking: player has jump_buffer_time (0.08–0.13) and consumes buffer on land; invincibility after respawn/hit (start_invincibility, 2–3 s); variable jump height (reduced gravity while rising + jump held); level calls start_invincibility after respawn; big/fire hit → power-down + invincibility; headless run succeeds. |
| 26 | Quality gate high: player collision_mask includes one_way (layer 2, e.g. mask 14); every level sets limit_left/limit_right (and top/bottom); headless run succeeds. |
| 27 | Placeholder SFX in assets/audio/sfx/ (jump, stomp, bump, break, coin, powerup, 1up, death, goal, shoot); headless run succeeds. |
| 28 | Placeholder BGM: AudioManager play_bgm tries .ogg then .wav; assets/audio/music/ has overworld.wav and title.wav; level and title play BGM when files present; headless run succeeds. |
| 29 | More content: level_1_3.tscn exists with Spawn and Goal; in GameManager.LEVEL_LIST; level select and next-level flow include 1-3; headless run succeeds. |
| 30 | More content: level_1_4.tscn exists with Spawn and Goal; in GameManager.LEVEL_LIST; level select and next-level flow include 1-4; headless run succeeds. |
| 31 | Checkpoints: scenes/world/checkpoint.tscn (Node2D, group "checkpoint"); invisible, progress-based (player x passes checkpoint x sets respawn); level.gd respawns at last checkpoint or Spawn; at least one Checkpoint in level_1_1..1_4; headless run succeeds. |
| 32 | Visual enhancement: scenes/world/level_background.tscn (sky + parallax hills); levels 1_1..1_4 instance LevelBackground; terrain uses ground.png/pipe.png (Sprite2D); assets/art/tiles/ has pipe.png, hills.png; headless run succeeds. Background visible: Hills sprite Y position within viewport (e.g. ≤ 720 for 720p) so sky and parallax hills show in-game. |
| 33 | More enemy types: Spiny (stomp-proof, fireball/shell kill) and Piranha Plant (emerge on timer; always hides 0.5 s before emerging via hide_duration/initial_hide_time); level 1-1 mostly Goomba + 2 Koopas; 1-3 adds Spinies; 1-4 adds Spinies and Piranha Plants; headless run succeeds. |
| 44 | Lakitu enemy: scene and script; floats/patrols, throws spike projectiles on timer; stomp and fireball kill; spike damages player; at least one level (e.g. 1-6) includes Lakitu; headless run succeeds. |
| 45 | Full enemy mix including Lakitu in 1-4, 1-5, 1-6: level_1_4.tscn and level_1_5.tscn each have at least one Lakitu instance; level_1_6 already has Lakitu; headless run succeeds. |
| 46 | Warp pipe (burrow to sub-world): player crouch (ui_down on ground); scenes/blocks/warp_pipe.tscn + scripts/blocks/warp_pipe.gd; GameManager set_return_path/get_return_path/clear_return_path; level_1_1 has WarpPipe with target_scene_path = level_1_1_underground; level_1_1_underground has Spawn and exit warp pipe (is_exit_pipe); enter = crouch on entrance → sub-world; exit = overlap exit pipe → overworld; headless run succeeds. |
| 47 | Beanstalk (bean tree) and cloud world: scenes/blocks/beanstalk.tscn + scripts/blocks/beanstalk.gd; player set_climbing() for up/down on vine; ClimbZone and TopTrigger; at top → level_1_1_cloud; level_1_1_cloud has Spawn, Goal, exit WarpPipe; level_1_1 has Beanstalk instance; headless run succeeds. |
| 48 | Underworld and cloud art/BGM: tools/generate_placeholder_art.py outputs ground_underground.png, ground_cloud.png, brick_underground.png, brick_cloud.png, hills_underground.png, hills_cloud.png, cloud_underground.png in assets/art/tiles/; tools/generate_placeholder_sfx.py outputs underground.wav and cloud.wav in assets/audio/music/; level.gd plays BGM by scene path (underground/cloud/overworld); level_background_underground.tscn and level_background_cloud.tscn exist; level_1_1_underground uses underground background and ground_underground; level_1_1_cloud uses cloud background and ground_cloud; headless run succeeds. |
| 49 | Moving platform vertical + flaky platform: moving_platform.gd has move_vertical (up/down); flaky_platform.tscn + flaky_platform.gd (collapses ~1 s after step); tools/generate_placeholder_art.py outputs platform_flaky.png; level_1_2 has MovingPlatformVertical and FlakyPlatform; headless run succeeds. |
| 34 | More content: level_1_5.tscn exists with Spawn, Goal, blocks, checkpoint, full enemy mix (Goomba, Koopa, Spiny, Piranha); in GameManager.LEVEL_LIST; level select and next-level flow include 1-5; headless run succeeds. |
| 35 | Progressive difficulty/terrain: level_1_6.tscn exists with Spawn, Goal, checkpoint; terrain more complicated (multiple ground segments, gaps, elevated platforms, pipes); full enemy mix; in GameManager.LEVEL_LIST; level select and next-level flow include 1-6; headless run succeeds. |
| 36+ | See `.cursor/commands/next.md` §6 Blackbox test and fix. |
| Level design review | Coins in multiple levels (not level 1 only): 1-1, 1-2, 1-3, 1-4, 1-5, 1-6 all have coins on solid ground/platforms. Levels differ: 1-2/1-3 gaps + platforms; 1-4/1-5 pipes + gaps; 1-6 multi-segment + pipes. Power-ups: mushroom and/or fire_flower ? blocks in 1-1, 1-2, 1-3, 1-4, 1-5, 1-6. Headless run succeeds. |
| Level design | Coins: placed on ground/terrain (not floating); checkpoints: placed where there is solid ground below (no empty gap). Level 1-1: coins on GroundLeft/GroundMid/GroundRight or elevated platform; checkpoint on GroundMid. |
| Enemy movement | Goomba and Koopa: check edges/walls after move_and_slide(); set velocity after turn so next frame moves correctly; wall_turn_nudge (e.g. 4 px) when turning at wall to avoid getting stuck; headless run succeeds. |
| Enemy sprite scale | All enemies (Goomba, Koopa, Spiny, Piranha Plant): Visual Sprite2D scaled in _ready to match collision size (16×14, 16×20, 16×14, 16×32) so sprites display at correct in-game size regardless of texture resolution; headless run succeeds. |
| Terrain visual = collision | Every ground/platform StaticBody2D has a Visual (Sprite2D) whose scale matches the collision shape size so the player never stands on invisible floor. Ground/platform collision height 96px and Visual scale.y = 1.0 (same block height as bricks); pipe unchanged. Levels 1_1..1_6 verified; headless run succeeds. |
| Ground height match bricks | Flooring ground tiles 96px tall (collision and visual) in levels 1_1..1_6; ground position Y +24 so top surface unchanged; brick bump behavior per Super Mario (single bounce, small = crack, big = break). Headless run succeeds. |
| Brick placement and variation | Bricks are above ground (center Y < 864 where ground at 936); reachable (Y in ~528–816); stacks (same X, Y step 96) and rows (same Y, X step 96) in levels 1_1..1_6; floating/mid-air placement allowed. Brick scene has variant export (-1 = random, 0 = default, 1 = dark, 2 = cracked); assets/art/tiles/ has brick.png, brick_dark.png, brick_cracked.png. Headless run succeeds. |
| Brick crack on head-bump | Small Mario head-bump: brick switches to cracked texture (Super Mario style); big Mario head-bump: brick breaks (queue_free) and adds score. scripts/blocks/brick.gd head_bump() cracks on first small hit, breaks when bumper is big. Headless run succeeds. |
| Level generator | scripts/world/level_generator_config.gd (LevelGeneratorConfig); scripts/world/level_generator.gd (LevelGenerator.build_level); scenes/world/generated_level_holder.tscn builds level with Spawn, Goal, terrain, blocks, enemies, coins from config. Level select has "Generated level (random)" button; loading holder runs without error. Headless run succeeds. |
| Level generator tool | tools/generate_level.sh runs Godot with res://tools/run_generate_level.tscn; tools/run_generate_level.gd builds level from env (GEN_LEVEL_SEED, etc.), sets owner for pack(), saves .tscn to scenes/world/. GEN_LEVEL_SEED=1 ./tools/generate_level.sh produces a non-empty generated_level_1.tscn. Headless run succeeds. |
| Level validation tool | tools/validate_level.sh runs Godot with res://tools/run_validate_level.tscn; LevelValidator (scripts/world/level_validator.gd) checks level against spec 03 (Spawn, Goal, spawn/checkpoints/coins on ground, goal placement, kill_y, terrain floor visual). ./tools/validate_level.sh res://scenes/world/generated_level_7.tscn exits 0; output is OK or line-per-issue. |
| Placeholder animations | tools/generate_placeholder_art.py generates animation sprite sheets (player_idle/run/jump, goomba_walk/squished, coin_spin) and player_frames.tres, goomba_frames.tres. Player uses AnimatedSprite2D with idle/run/jump; Goomba uses AnimatedSprite2D with walk/squished on stomp. Headless run succeeds. |
| Player state visuals | Player looks different by state: small (48x48), big and fire (96x96, 2x size). tools/generate_placeholder_art.py outputs player_big_* and player_fire_*; PlaceholderAnimations.build_player_frames(state); player.gd _update_visual_for_state() on _ready and on power change. Headless run succeeds. |
| Quality gate medium/low | Music/SFX buses and options sliders (Master, Music, SFX); pause ducks BGM, resume restores via reapply_audio_options; camera horizontal dead zone (player camera_dead_zone_x); title "Press any key or Start to play" with pulse; level complete and game over play BGM (level_clear, game_over); fireball plays fireball_hit SFX on enemy kill; specs/01 documents 3× world scale. Headless run succeeds. |
