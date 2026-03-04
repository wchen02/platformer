# Audio assets for platformer

Per `specs/05-ui-audio.md`. Place generated or sourced files here. Playback is wired via **AudioManager** autoload; if a file is missing, that sound is simply skipped (no crash).

**Placeholder SFX:** The project includes procedurally generated placeholder WAV files in `assets/audio/sfx/` (jump, stomp, bump, break, coin, powerup, 1up, death, goal, shoot). **Placeholder BGM:** `assets/audio/music/` has overworld.wav and title.wav (short loopable melodies). AudioManager plays .ogg or .wav for BGM. To regenerate all placeholders, run from project root: `python3 tools/generate_placeholder_sfx.py`. Replace with real SFX/BGM when ready.

## Paths

- **SFX**: `assets/audio/sfx/` — one file per effect (e.g. `jump.ogg`).
- **Music**: `assets/audio/music/` — one file per track (e.g. `overworld.ogg`).
- **Format**: OGG preferred; WAV OK for short SFX. Keep SFX short (about 0.1–1 s).

---

## Sound effects (minimum set)

| Name | Filename | When | AI prompt (example) |
|------|----------|------|---------------------|
| Jump | `jump.ogg` | Player jump | Short 8-bit jump sound for a platform game, 0.3 seconds, bright and bouncy. |
| Stomp | `stomp.ogg` | Stomp enemy | Satisfying 8-bit squish/stomp sound, 0.2 seconds, for stepping on an enemy. |
| Bump | `bump.ogg` | Head bump block (no item) | Short 8-bit block hit sound, 0.15 seconds, dull thud. |
| Break | `break.ogg` | Brick break | Quick 8-bit crunch/break sound, 0.25 seconds. |
| Coin | `coin.ogg` | Collect coin | Classic 8-bit coin pickup ding, 0.2 seconds. |
| Power-up | `powerup.ogg` | Collect mushroom/power-up | Positive 8-bit power-up pickup, 0.4 seconds, cheerful. |
| 1-up | `1up.ogg` | Extra life | Celebratory 8-bit 1-up jingle, 0.5–1 second. |
| Death | `death.ogg` | Player death | Short 8-bit death sound, 0.4 seconds, clear and sad. |
| Goal | `goal.ogg` | Reach goal | Short 8-bit victory jingle, 0.5–1 second. |
| Checkpoint | `checkpoint.ogg` | Touch checkpoint | Short 8-bit save/checkpoint ding, 0.2 seconds. |

---

## Music (minimum set)

| Name | Filename | Where | AI prompt (example) |
|------|----------|--------|----------------------|
| Overworld | `overworld.ogg` | Default level (1-1, 1-2) | Cheerful 8-bit overworld level music, loopable, 30–60 seconds, catchy melody. |
| Level clear | `level_clear.ogg` | Level complete (optional) | Short 8-bit level clear fanfare, 2–3 seconds. |
| Game over | `game_over.ogg` | Game over screen (optional) | Short 8-bit game over sting, 2–3 seconds. |

---

## Wiring in Godot

- **AudioManager** autoload (`scripts/autoload/audio_manager.gd`) already calls:
  - `AudioManager.play_sfx("jump")` — player jump
  - `AudioManager.play_sfx("bump")` — head bump block
  - `AudioManager.play_sfx("stomp")` — stomp enemy
  - `AudioManager.play_sfx("coin")` — ? block coin
  - `AudioManager.play_sfx("powerup")` — collect mushroom
  - `AudioManager.play_sfx("break")` — brick break
  - `AudioManager.play_sfx("1up")` — extra life (100 coins)
  - `AudioManager.play_sfx("death")` — player death
  - `AudioManager.play_sfx("goal")` — reach goal
  - `AudioManager.play_sfx("checkpoint")` — touch checkpoint (fallback beep if file missing)
  - `AudioManager.play_bgm("overworld")` — level start
- Once you add files to `assets/audio/sfx/` and `assets/audio/music/` with the filenames above, they will play automatically. No extra wiring needed.

## Free options if you don’t use AI audio

- **Freesound** (freesound.org) — search "8-bit jump", "coin pickup", etc.
- **OpenGameArt** — royalty-free SFX and BGM.
