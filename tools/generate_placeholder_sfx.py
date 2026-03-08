#!/usr/bin/env python3
"""Generate placeholder WAV SFX for the platformer. No external deps. Run from project root."""

import math
import os
import wave
import struct

SAMPLE_RATE = 44100
AMP = 0.25  # avoid clipping


def write_wav(path: str, duration_sec: float, freq_hz: float, envelope: str = "decay") -> None:
    """Write a 16-bit mono WAV. envelope: 'decay' (fast decay), 'short', 'sustain'."""
    n = int(SAMPLE_RATE * duration_sec)
    data = []
    for i in range(n):
        t = i / SAMPLE_RATE
        s = math.sin(2 * math.pi * freq_hz * t)
        if envelope == "decay":
            s *= math.exp(-4 * t / duration_sec)
        elif envelope == "short":
            s *= 1.0 if t < duration_sec * 0.3 else max(0, 1 - (t - duration_sec * 0.3) / (duration_sec * 0.2))
        elif envelope == "sustain":
            s *= min(1.0, t / 0.02) * max(0, 1 - (t - (duration_sec - 0.05)) / 0.05)
        sample = int(s * AMP * 32767)
        sample = max(-32768, min(32767, sample))
        data.append(sample)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack(f"<{n}h", *data))


def write_two_tone(path: str, duration_sec: float, f1: float, f2: float) -> None:
    """Two-tone beep (e.g. 1-up, goal)."""
    n = int(SAMPLE_RATE * duration_sec)
    mid = n // 2
    data = []
    for i in range(n):
        t = i / SAMPLE_RATE
        f = f1 if i < mid else f2
        s = math.sin(2 * math.pi * f * t) * math.exp(-2 * t / duration_sec)
        sample = int(s * AMP * 32767)
        data.append(max(-32768, min(32767, sample)))
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack(f"<{n}h", *data))


def write_arpeggio(path: str, duration_sec: float, freqs: list[float]) -> None:
    """Short arpeggio (goal jingle)."""
    n = int(SAMPLE_RATE * duration_sec)
    seg = n // len(freqs)
    data = []
    for i in range(n):
        t = i / SAMPLE_RATE
        idx = min(i // seg, len(freqs) - 1)
        f = freqs[idx]
        s = math.sin(2 * math.pi * f * t) * math.exp(-1.5 * t / duration_sec)
        sample = int(s * AMP * 32767)
        data.append(max(-32768, min(32767, sample)))
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack(f"<{n}h", *data))


def write_bgm_loop(path: str, duration_sec: float, freqs_sequence: list[tuple[float, float]]) -> None:
    """Write a short BGM loop: list of (freq_hz, duration_sec). Quiet, no harsh envelope."""
    n = int(SAMPLE_RATE * duration_sec)
    data = []
    pos = 0.0
    amp_bgm = 0.12
    for (freq, seg_dur) in freqs_sequence:
        seg_samples = int(SAMPLE_RATE * seg_dur)
        for i in range(seg_samples):
            t = (pos + i) / SAMPLE_RATE
            s = math.sin(2 * math.pi * freq * t) * amp_bgm
            sample = int(s * 32767)
            data.append(max(-32768, min(32767, sample)))
        pos += seg_dur
    # pad or trim to exact duration
    current = len(data)
    target = int(SAMPLE_RATE * duration_sec)
    if current < target:
        data.extend([0] * (target - current))
    else:
        data = data[:target]
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack(f"<{len(data)}h", *data))


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    sfx_dir = os.path.join(root, "assets", "audio", "sfx")
    music_dir = os.path.join(root, "assets", "audio", "music")
    os.makedirs(sfx_dir, exist_ok=True)
    os.makedirs(music_dir, exist_ok=True)

    # Per specs/05-ui-audio.md and wired names in code
    write_wav(os.path.join(sfx_dir, "jump.wav"), 0.22, 523, "decay")
    write_wav(os.path.join(sfx_dir, "stomp.wav"), 0.18, 180, "decay")
    write_wav(os.path.join(sfx_dir, "bump.wav"), 0.12, 150, "short")
    write_wav(os.path.join(sfx_dir, "break.wav"), 0.25, 120, "decay")
    write_wav(os.path.join(sfx_dir, "coin.wav"), 0.15, 880, "decay")
    write_wav(os.path.join(sfx_dir, "powerup.wav"), 0.35, 660, "sustain")
    write_two_tone(os.path.join(sfx_dir, "1up.wav"), 0.55, 523, 784)
    write_wav(os.path.join(sfx_dir, "death.wav"), 0.45, 220, "sustain")
    write_arpeggio(os.path.join(sfx_dir, "goal.wav"), 0.65, [523, 659, 784, 1047])
    write_wav(os.path.join(sfx_dir, "shoot.wav"), 0.12, 400, "short")
    # Checkpoint: short save/checkpoint ding (per specs/05 and AUDIO_ASSETS.md)
    write_two_tone(os.path.join(sfx_dir, "checkpoint.wav"), 0.2, 523, 784)

    # BGM: overworld and title (loopable placeholder melodies)
    overworld_melody = [
        (392, 0.4), (392, 0.4), (440, 0.4), (523, 0.4),
        (440, 0.4), (523, 0.4), (587, 0.5), (523, 0.4),
        (392, 0.4), (440, 0.4), (523, 0.4), (440, 0.4),
        (392, 0.4), (523, 0.4), (440, 0.5), (392, 0.5),
    ]
    total_overworld = sum(d for _, d in overworld_melody)
    write_bgm_loop(os.path.join(music_dir, "overworld.wav"), total_overworld, overworld_melody)
    title_melody = [(330, 0.5), (392, 0.5), (440, 0.6), (392, 0.5)]
    write_bgm_loop(os.path.join(music_dir, "title.wav"), sum(d for _, d in title_melody), title_melody)

    # BGM: underground (lower/darker, slightly slower) and cloud (lighter/higher)
    underground_melody = [
        (262, 0.5), (262, 0.5), (294, 0.5), (330, 0.5),
        (294, 0.5), (330, 0.5), (392, 0.6), (330, 0.5),
        (262, 0.5), (294, 0.5), (330, 0.5), (294, 0.5),
        (262, 0.5), (330, 0.5), (294, 0.6), (262, 0.6),
    ]
    write_bgm_loop(os.path.join(music_dir, "underground.wav"), sum(d for _, d in underground_melody), underground_melody)
    cloud_melody = [
        (523, 0.35), (659, 0.35), (784, 0.35), (659, 0.35),
        (523, 0.35), (659, 0.4), (784, 0.4), (1047, 0.35),
        (784, 0.35), (659, 0.35), (523, 0.35), (659, 0.35),
        (523, 0.4), (784, 0.35), (659, 0.4), (523, 0.4),
    ]
    write_bgm_loop(os.path.join(music_dir, "cloud.wav"), sum(d for _, d in cloud_melody), cloud_melody)

    print("Placeholder SFX written to assets/audio/sfx/")
    for f in sorted(os.listdir(sfx_dir)):
        if f.endswith(".wav"):
            print(f"  {f}")
    print("Placeholder BGM written to assets/audio/music/")
    for f in sorted(os.listdir(music_dir)):
        if f.endswith(".wav"):
            print(f"  {f}")


if __name__ == "__main__":
    main()
