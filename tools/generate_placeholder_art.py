#!/usr/bin/env python3
"""Generate placeholder PNG sprites for the platformer. No external deps. Run from project root.
Output: assets/art/characters/, tiles/, items/, ui/ — 16x16 and 32x32 per specs."""

import os
import struct
import zlib


def crc32(data: bytes) -> int:
    return zlib.crc32(data) & 0xFFFFFFFF


def write_png(path: str, width: int, height: int, rgba_rows: list[bytes]) -> None:
    """Write a PNG file. rgba_rows is list of width*4 bytes per row (top to bottom)."""
    assert len(rgba_rows) == height
    for row in rgba_rows:
        assert len(row) == width * 4
    raw = b""
    for row in rgba_rows:
        raw += b"\x00" + row  # filter 0 (None)
    compressed = zlib.compress(raw, 9)

    def chunk(ctype: bytes, payload: bytes) -> bytes:
        c = struct.pack(">I", len(payload)) + ctype + payload
        return c + struct.pack(">I", crc32(ctype + payload))

    signature = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)  # 8bit RGBA
    with open(path, "wb") as f:
        f.write(signature)
        f.write(chunk(b"IHDR", ihdr))
        f.write(chunk(b"IDAT", compressed))
        f.write(chunk(b"IEND", b""))


def rgba(r: int, g: int, b: int, a: int = 255) -> bytes:
    return bytes([r, g, b, a])


def rect(w: int, h: int, fill: bytes, border: bytes | None = None) -> list[bytes]:
    rows = []
    for y in range(h):
        row = b""
        for x in range(w):
            if border and (x == 0 or x == w - 1 or y == 0 or y == h - 1):
                row += border
            else:
                row += fill
        rows.append(row)
    return rows


def fill(w: int, h: int, color: bytes) -> list[bytes]:
    row = color * w
    return [row for _ in range(h)]


def paste(dest: list[bytes], src: list[bytes], dx: int, dy: int) -> None:
    sh, sw4 = len(src), len(src[0]) if src else 0
    for y in range(sh):
        if dy + y < 0 or dy + y >= len(dest):
            continue
        row = bytearray(dest[dy + y])
        for x in range(0, sw4, 4):
            sx = x // 4
            if dx + sx < 0 or dx + sx >= len(row) // 4:
                continue
            i = (dx + sx) * 4
            row[i : i + 4] = src[y][x : x + 4]
        dest[dy + y] = bytes(row)


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    chars = os.path.join(root, "assets", "art", "characters")
    tiles = os.path.join(root, "assets", "art", "tiles")
    items = os.path.join(root, "assets", "art", "items")
    ui = os.path.join(root, "assets", "art", "ui")
    for d in (chars, tiles, items, ui):
        os.makedirs(d, exist_ok=True)

    # --- Characters: player small 14x16 (export as 16x16 for Godot centering)
    # Blue overalls, red cap, skin
    player = fill(16, 16, rgba(0, 0, 0, 0))
    paste(player, rect(10, 4, rgba(200, 60, 60)), 3, 0)   # cap
    paste(player, rect(6, 8, rgba(255, 220, 180)), 5, 4)  # face
    paste(player, rect(8, 8, rgba(40, 80, 200)), 4, 8)   # body
    paste(player, rect(4, 4, rgba(60, 40, 30)), 2, 12)    # left leg
    paste(player, rect(4, 4, rgba(60, 40, 30)), 10, 12)   # right leg
    write_png(os.path.join(chars, "player_small.png"), 16, 16, player)

    # --- Tiles: 32x32 question block, brick, ground
    qblock = rect(32, 32, rgba(220, 180, 80), rgba(180, 140, 40))
    for i in range(4, 28, 8):
        for j in range(4, 28, 8):
            paste(qblock, rect(6, 6, rgba(200, 160, 50)), i, j)
    paste(qblock, rect(12, 10, rgba(200, 160, 50)), 10, 11)  # ? shape
    write_png(os.path.join(tiles, "question_block.png"), 32, 32, qblock)

    brick_img = rect(32, 32, rgba(180, 80, 70), rgba(120, 50, 45))
    for y in range(8, 24, 8):
        paste(brick_img, rect(28, 4, rgba(140, 60, 55)), 2, y)
    write_png(os.path.join(tiles, "brick.png"), 32, 32, brick_img)

    ground = rect(32, 32, rgba(100, 140, 80), rgba(60, 90, 50))
    paste(ground, rect(32, 8, rgba(80, 120, 60)), 0, 0)
    write_png(os.path.join(tiles, "ground.png"), 32, 32, ground)

    # --- Items: coin 16x16, mushroom 16x16
    def circle_16(r: int, g: int, b: int) -> list[bytes]:
        rows = []
        for y in range(16):
            row = bytearray(16 * 4)
            for x in range(16):
                if (x - 7.5) ** 2 + (y - 7.5) ** 2 <= 36:
                    row[x * 4 : x * 4 + 4] = rgba(r, g, b)
                else:
                    row[x * 4 : x * 4 + 4] = rgba(0, 0, 0, 0)
            rows.append(bytes(row))
        return rows

    coin = circle_16(255, 210, 50)
    write_png(os.path.join(items, "coin.png"), 16, 16, coin)

    mushroom = fill(16, 16, rgba(0, 0, 0, 0))
    paste(mushroom, rect(14, 6, rgba(200, 50, 50), rgba(160, 30, 30)), 1, 0)
    paste(mushroom, rect(12, 10, rgba(255, 230, 200)), 2, 6)
    paste(mushroom, rect(4, 4, rgba(80, 50, 30)), 2, 10)
    paste(mushroom, rect(4, 4, rgba(80, 50, 30)), 10, 10)
    write_png(os.path.join(items, "mushroom.png"), 16, 16, mushroom)

    fire_flower = fill(16, 16, rgba(0, 0, 0, 0))
    paste(fire_flower, rect(6, 10, rgba(255, 100, 30)), 5, 2)
    paste(fire_flower, rect(4, 4, rgba(255, 180, 50)), 2, 4)
    paste(fire_flower, rect(4, 4, rgba(255, 180, 50)), 10, 4)
    paste(fire_flower, rect(4, 4, rgba(255, 180, 50)), 2, 8)
    paste(fire_flower, rect(4, 4, rgba(255, 180, 50)), 10, 8)
    write_png(os.path.join(items, "fire_flower.png"), 16, 16, fire_flower)

    star_img = fill(16, 16, rgba(0, 0, 0, 0))
    paste(star_img, rect(4, 4, rgba(255, 220, 60)), 6, 2)
    paste(star_img, rect(4, 4, rgba(255, 220, 60)), 2, 6)
    paste(star_img, rect(4, 4, rgba(255, 220, 60)), 10, 6)
    paste(star_img, rect(4, 4, rgba(255, 220, 60)), 6, 10)
    paste(star_img, rect(4, 4, rgba(255, 220, 60)), 6, 6)
    write_png(os.path.join(items, "star.png"), 16, 16, star_img)

    # --- Enemies: goomba 16x14, koopa 16x20 — save in characters (or tiles); spec says characters for sprites
    goomba = fill(16, 16, rgba(0, 0, 0, 0))
    paste(goomba, rect(16, 10, rgba(140, 70, 40), rgba(100, 50, 25)), 0, 2)
    paste(goomba, rect(6, 4, rgba(40, 25, 15)), 2, 4)
    paste(goomba, rect(6, 4, rgba(40, 25, 15)), 8, 4)
    write_png(os.path.join(chars, "goomba.png"), 16, 16, goomba)

    koopa = fill(16, 20, rgba(0, 0, 0, 0))
    paste(koopa, rect(14, 6, rgba(60, 160, 60), rgba(40, 120, 40)), 1, 0)
    paste(koopa, rect(12, 12, rgba(50, 140, 50)), 2, 6)
    paste(koopa, rect(4, 6, rgba(80, 50, 30)), 2, 14)
    paste(koopa, rect(4, 6, rgba(80, 50, 30)), 10, 14)
    write_png(os.path.join(chars, "koopa.png"), 16, 20, koopa)

    # Spiny 16x14 — round body with spines on top (stomp-proof enemy)
    spiny = fill(16, 14, rgba(0, 0, 0, 0))
    paste(spiny, rect(14, 10, rgba(120, 90, 70), rgba(80, 60, 50)), 1, 2)
    paste(spiny, rect(2, 2, rgba(60, 45, 35)), 2, 0)
    paste(spiny, rect(2, 2, rgba(60, 45, 35)), 6, 0)
    paste(spiny, rect(2, 2, rgba(60, 45, 35)), 10, 0)
    paste(spiny, rect(2, 2, rgba(60, 45, 35)), 12, 0)
    write_png(os.path.join(chars, "spiny.png"), 16, 14, spiny)

    # Piranha Plant 16x32 — stem + head with mouth
    piranha_plant = fill(16, 32, rgba(0, 0, 0, 0))
    paste(piranha_plant, rect(10, 20, rgba(40, 120, 50), rgba(30, 90, 40)), 3, 12)  # stem
    paste(piranha_plant, rect(14, 10, rgba(50, 140, 60), rgba(35, 100, 45)), 1, 2)   # head
    paste(piranha_plant, rect(12, 4, rgba(180, 50, 50)), 2, 4)   # mouth/lip
    write_png(os.path.join(chars, "piranha_plant.png"), 16, 32, piranha_plant)

    # --- Pipe 32x64 (terrain element)
    pipe = rect(32, 64, rgba(30, 140, 50), rgba(20, 100, 35))
    for x in range(4, 28, 8):
        paste(pipe, rect(4, 56, rgba(25, 120, 45)), x, 4)
    write_png(os.path.join(tiles, "pipe.png"), 32, 64, pipe)

    # --- Hills 512x128 (parallax background)
    hills = fill(512, 128, rgba(0, 0, 0, 0))
    for start_x in range(0, 520, 160):
        for i in range(0, 80, 4):
            x = start_x + i
            if x >= 512:
                break
            h = 60 - i * 2
            if h > 0:
                paste(hills, rect(4, h, rgba(70, 130, 70)), x, 128 - h)
    write_png(os.path.join(tiles, "hills.png"), 512, 128, hills)

    # --- Goal: flag pole 32x64 (goal visual in levels)
    goal_pole = fill(32, 64, rgba(0, 0, 0, 0))
    paste(goal_pole, rect(6, 64, rgba(180, 160, 100)), 13, 0)
    paste(goal_pole, rect(24, 16, rgba(220, 50, 50)), 0, 0)
    write_png(os.path.join(tiles, "goal_flag.png"), 32, 64, goal_pole)

    # --- UI: coin icon 16x16 for HUD
    write_png(os.path.join(ui, "coin_icon.png"), 16, 16, circle_16(255, 210, 50))

    print("Placeholder art written:")
    for folder, label in [(chars, "characters"), (tiles, "tiles"), (items, "items"), (ui, "ui")]:
        files = [f for f in os.listdir(folder) if f.endswith(".png")]
        if files:
            print(f"  assets/art/{label}/: {', '.join(sorted(files))}")


if __name__ == "__main__":
    main()
