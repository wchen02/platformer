# Super Mario Replica — UI & Audio

## 1. HUD (In-Game)

### 1.1 Elements

| Element | Content | Position | Update |
|---------|---------|----------|--------|
| **Lives** | "LIVES" label + number (e.g. "× 3") | Top-left | On life gain/loss |
| **Score** | "SCORE" label + number | Top-left, below lives | On score change |
| **Coins** | "COINS" or coin icon + number (e.g. "× 00") | Top-left or top-center | On coin collect; reset to 0 on 1-up |
| **World / Level** | "WORLD 1-1" (or "LEVEL 1-1") | Top-center or top-right | Set at level load |
| **Time** (optional) | Countdown "TIME" + seconds | Top-right | Every second; at 0 trigger timeout |

### 1.2 Style

- **Font**: Readable, preferably pixel or retro style to match the game. Size large enough for 1080p (e.g. 24–32 px).
- **Color**: High contrast (e.g. white with black outline, or solid color on dark bar).
- **Layout**: No overlap with critical gameplay area; keep important action in center.
- **Anchors**: Use Control node anchors so HUD scales or stays in place on different resolutions.

### 1.3 Feedback

- **Score pop**: Optional small "+100" floating text at point of action (stomp, coin).
- **Coin count**: When reaching 100, brief "1-UP" or extra life indicator.
- **Invincibility**: Player sprite blink; HUD can show a small "invincible" icon or timer (optional).

---

## 2. Menus

### 2.1 Title Screen

- **Content**: Game title/logo; "Press Start" or "Press any key"; optional "Options", "Level Select", "Credits".
- **Actions**: Start → Level Select or first level; Options → options menu; Level Select → level list.
- **Background**: Static or animated background (e.g. sky, hills); optional BGM.

### 2.2 Level Select (Optional)

- **Content**: Grid or list of levels (e.g. 1-1, 1-2, 1-3, …); each shows level name and optionally thumbnail or best score.
- **Actions**: Click/select level → load level scene and start. Back → title.
- **Unlock**: Show locked vs unlocked; or all unlocked for testing.

### 2.3 Pause Menu

- **Trigger**: Pause button (e.g. Escape or Start).
- **Content**: "Resume", "Restart Level", "Level Select", "Options", "Quit to Title".
- **Behavior**: Pause tree (process_mode) or stop physics; resume on "Resume". Restart reloads current level; others change scene.

### 2.4 Options (Optional)

- **Volume**: Master, Music, SFX sliders; persist in config.
- **Fullscreen**: Toggle; persist.
- **Controls**: Display key bindings; optional rebind (advanced).
- **Back**: Return to previous screen.

### 2.5 Game Over

- **Trigger**: When lives = 0 after death.
- **Content**: "GAME OVER" text; optional "Continue" (e.g. 3 lives, limited continues) or "Try Again" / "Back to Title".
- **Action**: Continue → restart level with N lives; Try Again → restart level with default lives; Back → title.

### 2.6 Level Complete

- **Trigger**: On goal reached.
- **Content**: "LEVEL CLEAR" or "WORLD 1-1 CLEAR"; score/time bonus; "Next" or auto-advance after delay.
- **Action**: Next → load next level in list; or return to level select.

---

## 3. Sound Effects (SFX)

### 3.1 List (Minimum)

| SFX | When | Notes |
|-----|------|--------|
| Jump | Player jump | Short, distinct |
| Stomp | Stomp enemy | Satisfying "squish" |
| Bump | Head bump block (no item) | Block hit |
| Break | Brick break | Crunch |
| Coin | Collect coin | Classic "ding" |
| Power-up | Collect mushroom/flower/star | Positive pickup |
| 1-up | Extra life | Celebratory |
| Shoot | Fireball spawn | Quick "fire" |
| Fireball hit | Fireball hits enemy | Small impact |
| Kill | Enemy defeated (generic) | If not using stomp-specific |
| Death | Player death | Short, clear |
| Flag / goal | Reach goal | Victory jingle or short tune |
| Timer low | Last 10 s (optional) | Urgent beep |
| Pause | Open/close pause | Simple click |

### 3.2 Implementation

- **Format**: WAV or OGG; short (0.1–1 s for most). Loop only for BGM or ambient.
- **Playback**: Use AudioStreamPlayer nodes (one-shots) or an AudioManager autoload that plays by name/id. Pool if many simultaneous sounds.
- **Volume**: Respect SFX volume from options; no clipping.

---

## 4. Music (BGM)

### 4.1 Tracks (Minimum)

| Track | Where |
|-------|--------|
| Title | Title screen |
| Overworld | Default level (e.g. 1-1, 1-2) |
| Underground (optional) | Underground level theme |
| Starman (optional) | When star invincibility active; can overlay or switch |
| Level clear | Level complete screen (short) |
| Game over | Game over screen (short) |

### 4.2 Implementation

- **Format**: OGG recommended for streaming; loop seamlessly (set loop points in file or in Godot).
- **Playback**: Single AudioStreamPlayer for BGM in autoload or main scene; crossfade on scene change if desired.
- **Volume**: Respect Music volume; duck or mute during pause if desired.

---

## 5. Accessibility & UX

- **Subtitles**: Optional text for critical SFX (e.g. "1-Up"); not required for first version.
- **Clear feedback**: Every important action (jump, collect, hit, death) has visual and audio feedback.
- **Consistent controls**: Same keys for jump/shoot across menus (e.g. Enter/Space to confirm).
- **No mandatory long unskippable cutscenes** in initial spec.

---

## 6. Persistence

- **Save**: High score (and optionally total coins, last level unlocked) via ConfigFile or custom save resource. Save on level complete or game over.
- **Load**: On startup, load high score and apply options (volume, fullscreen).
- **Location**: User data directory (e.g. `user://save.cfg`) so it survives updates.

This completes the set of specs for the Super Mario replica; implementation in Godot should follow these documents and the project structure in `04-technical-godot.md`.
