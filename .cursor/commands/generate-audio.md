# Add AI-generated music and SFX

Guide the user to create or obtain SFX and BGM using external AI audio tools, then place files in the right folders and (optionally) wire them in Godot. Cursor cannot generate audio; this command makes the workflow clear so someone who has never made a game knows what to generate and where it goes.

1. **Paths** (per `specs/04-technical-godot.md` and `specs/05-ui-audio.md`):
   - **SFX**: `assets/audio/sfx/` — one file per effect (e.g. `jump.ogg`, `stomp.ogg`).
   - **Music**: `assets/audio/music/` — one file per track (e.g. `title.ogg`, `overworld.ogg`).
   - **Format**: OGG preferred (smaller, good for streaming); WAV OK for short SFX. Keep SFX short (about 0.1–1 s).

2. **When the user runs this command**:
   - **List** the required SFX and BGM from `specs/05-ui-audio.md` (§3.1 SFX list, §4.1 BGM tracks). For each, give:
     - **Name** and **suggested filename** (e.g. `jump.ogg`, `overworld.ogg`).
     - **Short AI prompt** they can paste into an AI audio tool (e.g. Suno, Udio, ElevenLabs, or a free SFX generator) to generate a matching sound — e.g. "Short 8-bit jump sound for a platform game, 0.3 seconds" or "Cheerful 8-bit overworld level music, loopable, 30 seconds."
   - **Paths**: Tell them to save (or export) each file into the correct folder with the suggested filename so the project stays consistent.
   - **Wire in Godot**: Briefly explain that once files are in `assets/audio/sfx/` and `assets/audio/music/`, they can add `AudioStreamPlayer` nodes (or an AudioManager autoload per `specs/05-ui-audio.md` §3.2, §4.2) and assign the OGG/WAV files. If the project already has an AudioManager or scene hooks for SFX/BGM, say where to connect the new files.

3. **Optional**: If the user says they don’t have an AI audio tool, suggest 1–2 free options (e.g. Freesound for SFX, or a simple AI music tool) and still provide the list of needed files, filenames, and paths so they can add files manually later.

End with a short summary: which files to create, where to put them, and that playback is done via AudioStreamPlayer or AudioManager in Godot.
