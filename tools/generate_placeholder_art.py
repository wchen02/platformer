#!/usr/bin/env python3
"""Generate placeholder PNG sprites for the platformer. No external deps. Run from project root.

Targets gameplay visuals (player, enemies, terrain, items) at 3x resolution (48x48, 96x96, etc.)
for more detailed sprites and better visuals. UI assets stay minimal. Paths per specs/04-technical-godot.md.
Output: assets/art/characters/, tiles/, items/, ui/."""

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


def darken(c: bytes, factor: float) -> bytes:
    """Return rgba bytes darkened by factor (0=black, 1=unchanged)."""
    r, g, b, a = c[0], c[1], c[2], c[3]
    return bytes([max(0, int(r * factor)), max(0, int(g * factor)), max(0, int(b * factor)), a])


def lighten(c: bytes, factor: float) -> bytes:
    """Return rgba bytes lightened toward white; factor 0=unchanged, 1=white."""
    r, g, b, a = c[0], c[1], c[2], c[3]
    def blend(v: int) -> int:
        return min(255, int(v + (255 - v) * factor))
    return bytes([blend(r), blend(g), blend(b), a])


# Gameplay palette: consistent colors for characters, tiles, items (used by scenes/player, scenes/enemies, etc.)
class Pal:
    # Player
    cap = rgba(200, 60, 60)
    cap_dark = rgba(160, 40, 40)
    cap_highlight = rgba(255, 100, 100)
    skin = rgba(255, 220, 180)
    skin_shadow = rgba(220, 180, 140)
    skin_highlight = rgba(255, 235, 210)
    overalls = rgba(40, 80, 200)
    overalls_stripe = rgba(255, 255, 255)
    overalls_shadow = rgba(30, 60, 160)
    shoe = rgba(60, 40, 30)
    shoe_dark = rgba(40, 25, 20)
    eye = rgba(30, 20, 15)
    # Enemies
    goomba_brown = rgba(140, 70, 40)
    goomba_brown_dark = rgba(100, 50, 25)
    goomba_eye = rgba(40, 25, 15)
    goomba_belly = rgba(100, 55, 35)
    koopa_shell = rgba(60, 160, 60)
    koopa_shell_dark = rgba(40, 120, 40)
    koopa_shell_light = rgba(100, 200, 100)
    koopa_body = rgba(50, 140, 50)
    koopa_leg = rgba(80, 50, 30)
    spiny_shell = rgba(120, 90, 70)
    spiny_shell_dark = rgba(80, 60, 50)
    spiny_shell_light = rgba(160, 130, 100)
    spiny_spine = rgba(60, 45, 35)
    piranha_stem = rgba(40, 120, 50)
    piranha_stem_dark = rgba(30, 90, 40)
    piranha_head = rgba(50, 140, 60)
    piranha_mouth = rgba(180, 50, 50)
    piranha_mouth_dark = rgba(140, 30, 30)
    # Tiles
    qblock_fill = rgba(220, 180, 80)
    qblock_border = rgba(180, 140, 40)
    qblock_highlight = rgba(255, 230, 160)
    qblock_shadow = rgba(140, 110, 50)
    brick_fill = rgba(180, 80, 70)
    brick_border = rgba(120, 50, 45)
    brick_mortar = rgba(100, 45, 40)
    brick_highlight = rgba(200, 100, 90)
    ground_grass = rgba(100, 140, 80)
    ground_grass_dark = rgba(60, 90, 50)
    ground_dirt = rgba(80, 120, 60)
    ground_line = rgba(50, 75, 40)
    pipe_green = rgba(30, 140, 50)
    pipe_green_dark = rgba(20, 100, 35)
    pipe_stripe = rgba(25, 120, 45)
    hills_green = rgba(70, 130, 70)
    # Background clouds (parallax sky)
    cloud_white = rgba(255, 255, 255)
    cloud_light = rgba(248, 250, 252)
    cloud_soft = rgba(240, 244, 248)
    goal_pole = rgba(180, 160, 100)
    goal_pole_shine = rgba(220, 200, 140)
    goal_flag = rgba(220, 50, 50)
    goal_flag_shadow = rgba(180, 30, 30)
    # Items
    coin_gold = rgba(255, 210, 50)
    coin_highlight = rgba(255, 240, 180)
    coin_shadow = rgba(180, 140, 30)
    mushroom_cap = rgba(200, 50, 50)
    mushroom_cap_dark = rgba(160, 30, 30)
    mushroom_cap_spot = rgba(255, 100, 100)
    mushroom_stem = rgba(255, 230, 200)
    mushroom_stem_shadow = rgba(220, 200, 170)
    fire_flower_center = rgba(255, 100, 30)
    fire_flower_petal = rgba(255, 180, 50)
    fire_flower_petal_light = rgba(255, 220, 120)
    star_yellow = rgba(255, 220, 60)
    star_highlight = rgba(255, 245, 180)


def main() -> None:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    chars = os.path.join(root, "assets", "art", "characters")
    tiles = os.path.join(root, "assets", "art", "tiles")
    items = os.path.join(root, "assets", "art", "items")
    ui = os.path.join(root, "assets", "art", "ui")
    for d in (chars, tiles, items, ui):
        os.makedirs(d, exist_ok=True)

    # --- Characters: player and enemies; used by scenes/player/, scenes/enemies/
    # Player small form; 48x48; used by player.tscn. Cap brim, face, overalls stripe, legs/shoes, shading.
    player = fill(48, 48, rgba(0, 0, 0, 0))
    paste(player, rect(30, 12, Pal.cap_dark), 9, 0)       # cap brim (dark)
    paste(player, rect(30, 10, Pal.cap), 9, 2)
    paste(player, rect(12, 4, Pal.cap_highlight), 18, 2)    # cap highlight
    paste(player, rect(24, 24, Pal.skin), 12, 12)         # face
    paste(player, rect(8, 6, Pal.skin_highlight), 20, 14) # forehead/nose highlight
    paste(player, rect(4, 4, Pal.eye), 16, 18)            # left eye
    paste(player, rect(4, 4, Pal.eye), 28, 18)             # right eye
    paste(player, rect(24, 14, Pal.overalls), 12, 36)    # body
    paste(player, rect(6, 14, Pal.overalls_stripe), 21, 36)  # overalls center stripe
    paste(player, rect(4, 14, Pal.overalls_shadow), 12, 36)
    paste(player, rect(12, 12, Pal.shoe), 6, 36)         # left leg
    paste(player, rect(6, 4, Pal.shoe_dark), 6, 44)
    paste(player, rect(12, 12, Pal.shoe), 30, 36)        # right leg
    paste(player, rect(6, 4, Pal.shoe_dark), 30, 44)
    write_png(os.path.join(chars, "player_small.png"), 48, 48, player)

    # --- Tiles: 96x96 / 96x192 / 1536x384; used by scenes/blocks/, scenes/world/
    # question_block.png 96x96 — blocks; inner highlight and shadow, bold ?
    qblock = rect(96, 96, Pal.qblock_fill, Pal.qblock_border)
    for i in range(12, 84, 24):
        for j in range(12, 84, 24):
            paste(qblock, rect(18, 18, Pal.qblock_shadow), i, j)
    paste(qblock, rect(18, 18, Pal.qblock_highlight), 14, 14)
    paste(qblock, rect(36, 30, Pal.qblock_highlight), 30, 33)  # ? shape
    write_png(os.path.join(tiles, "question_block.png"), 96, 96, qblock)

    # brick.png 96x96 — brick block; mortar lines, top-edge highlight
    brick_img = rect(96, 96, Pal.brick_fill, Pal.brick_border)
    for y in range(24, 72, 24):
        paste(brick_img, rect(84, 12, Pal.brick_mortar), 6, y)
    paste(brick_img, rect(84, 4, Pal.brick_highlight), 6, 24)
    write_png(os.path.join(tiles, "brick.png"), 96, 96, brick_img)

    # brick_dark.png 96x96 — darker brick variant (visual variety)
    brick_dark_fill = darken(Pal.brick_fill, 0.65)
    brick_dark_border = darken(Pal.brick_border, 0.6)
    brick_dark_mortar = darken(Pal.brick_mortar, 0.55)
    brick_dark_img = rect(96, 96, brick_dark_fill, brick_dark_border)
    for y in range(24, 72, 24):
        paste(brick_dark_img, rect(84, 12, brick_dark_mortar), 6, y)
    write_png(os.path.join(tiles, "brick_dark.png"), 96, 96, brick_dark_img)

    # brick_cracked.png 96x96 — cracked brick variant (visual variety)
    brick_cracked_img = rect(96, 96, Pal.brick_fill, Pal.brick_border)
    for y in range(24, 72, 24):
        paste(brick_cracked_img, rect(84, 12, Pal.brick_mortar), 6, y)
    paste(brick_cracked_img, rect(84, 4, Pal.brick_highlight), 6, 24)
    # crack lines (dark)
    crack_c = darken(Pal.brick_border, 0.4)
    paste(brick_cracked_img, rect(6, 60, crack_c), 45, 18)
    paste(brick_cracked_img, rect(4, 40, crack_c), 30, 50)
    paste(brick_cracked_img, rect(30, 4, crack_c), 12, 42)
    write_png(os.path.join(tiles, "brick_cracked.png"), 96, 96, brick_cracked_img)

    # ground.png 96x96 — grass top, dirt below, dark line
    ground = rect(96, 96, Pal.ground_grass, Pal.ground_grass_dark)
    paste(ground, rect(96, 24, Pal.ground_dirt), 0, 0)
    paste(ground, rect(96, 4, Pal.ground_line), 0, 22)
    write_png(os.path.join(tiles, "ground.png"), 96, 96, ground)

    # --- Items: 48x48; used by scenes/items/
    def circle_n(n: int, r: int, g: int, b: int) -> list[bytes]:
        mid = (n - 1) / 2
        rad_sq = (n / 2) ** 2
        rows = []
        for y in range(n):
            row = bytearray(n * 4)
            for x in range(n):
                if (x - mid) ** 2 + (y - mid) ** 2 <= rad_sq:
                    row[x * 4 : x * 4 + 4] = rgba(r, g, b)
                else:
                    row[x * 4 : x * 4 + 4] = rgba(0, 0, 0, 0)
            rows.append(bytes(row))
        return rows

    # coin.png 48x48 — collectible; highlight and shadow
    coin = fill(48, 48, rgba(0, 0, 0, 0))
    paste(coin, circle_n(48, Pal.coin_shadow[0], Pal.coin_shadow[1], Pal.coin_shadow[2]), 0, 2)
    paste(coin, circle_n(48, Pal.coin_gold[0], Pal.coin_gold[1], Pal.coin_gold[2]), 0, 0)
    paste(coin, rect(16, 16, Pal.coin_highlight), 8, 8)
    write_png(os.path.join(items, "coin.png"), 48, 48, coin)

    # mushroom.png 48x48 — power-up; cap spot, stem shadow
    mushroom = fill(48, 48, rgba(0, 0, 0, 0))
    paste(mushroom, rect(42, 18, Pal.mushroom_cap, Pal.mushroom_cap_dark), 3, 0)
    paste(mushroom, rect(12, 12, Pal.mushroom_cap_spot), 18, 6)
    paste(mushroom, rect(36, 30, Pal.mushroom_stem), 6, 18)
    paste(mushroom, rect(12, 30, Pal.mushroom_stem_shadow), 6, 18)
    paste(mushroom, rect(12, 12, Pal.shoe), 6, 42)
    paste(mushroom, rect(12, 12, Pal.shoe), 30, 42)
    write_png(os.path.join(items, "mushroom.png"), 48, 48, mushroom)

    # fire_flower.png 48x48 — power-up; petals highlight, dark center
    fire_flower = fill(48, 48, rgba(0, 0, 0, 0))
    paste(fire_flower, rect(18, 30, Pal.fire_flower_center), 15, 6)
    paste(fire_flower, rect(12, 12, Pal.fire_flower_petal_light), 6, 12)
    paste(fire_flower, rect(12, 12, Pal.fire_flower_petal_light), 30, 12)
    paste(fire_flower, rect(12, 12, Pal.fire_flower_petal), 6, 24)
    paste(fire_flower, rect(12, 12, Pal.fire_flower_petal), 30, 24)
    write_png(os.path.join(items, "fire_flower.png"), 48, 48, fire_flower)

    # star.png 48x48 — power-up; star points with highlight
    star_img = fill(48, 48, rgba(0, 0, 0, 0))
    paste(star_img, rect(12, 12, Pal.star_highlight), 18, 6)
    paste(star_img, rect(12, 12, Pal.star_yellow), 6, 18)
    paste(star_img, rect(12, 12, Pal.star_yellow), 30, 18)
    paste(star_img, rect(12, 12, Pal.star_yellow), 6, 30)
    paste(star_img, rect(12, 12, Pal.star_yellow), 30, 30)
    paste(star_img, rect(12, 12, Pal.star_yellow), 18, 18)
    write_png(os.path.join(items, "star.png"), 48, 48, star_img)

    # --- Enemies: 48x48 / 48x60 / 48x42 / 48x96; used by scenes/enemies/
    # goomba.png 48x48 — patrol enemy; brow/eyes, underbelly, feet
    goomba = fill(48, 48, rgba(0, 0, 0, 0))
    paste(goomba, rect(48, 30, Pal.goomba_brown, Pal.goomba_brown_dark), 0, 6)
    paste(goomba, rect(24, 12, Pal.goomba_belly), 12, 18)
    paste(goomba, rect(18, 12, Pal.goomba_eye), 6, 12)
    paste(goomba, rect(18, 12, Pal.goomba_eye), 24, 12)
    paste(goomba, rect(12, 8, Pal.shoe_dark), 6, 40)
    paste(goomba, rect(12, 8, Pal.shoe_dark), 30, 40)
    write_png(os.path.join(chars, "goomba.png"), 48, 48, goomba)

    # koopa.png 48x60 — shell enemy; shell highlight/shadow, head, legs
    koopa = fill(48, 60, rgba(0, 0, 0, 0))
    paste(koopa, rect(42, 18, Pal.koopa_shell, Pal.koopa_shell_dark), 3, 0)
    paste(koopa, rect(18, 12, Pal.koopa_shell_light), 15, 6)
    paste(koopa, rect(36, 36, Pal.koopa_body), 6, 18)
    paste(koopa, rect(12, 18, Pal.koopa_leg), 6, 42)
    paste(koopa, rect(12, 18, Pal.koopa_leg), 30, 42)
    write_png(os.path.join(chars, "koopa.png"), 48, 60, koopa)

    # spiny.png 48x42 — stomp-proof enemy; spines, shell highlight
    spiny = fill(48, 42, rgba(0, 0, 0, 0))
    paste(spiny, rect(42, 30, Pal.spiny_shell, Pal.spiny_shell_dark), 3, 6)
    paste(spiny, rect(12, 12, Pal.spiny_shell_light), 18, 6)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 6, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 18, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 30, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 36, 0)
    write_png(os.path.join(chars, "spiny.png"), 48, 42, spiny)

    # piranha_plant.png 48x96 — stem, head with mouth
    piranha_plant = fill(48, 96, rgba(0, 0, 0, 0))
    paste(piranha_plant, rect(30, 60, Pal.piranha_stem, Pal.piranha_stem_dark), 9, 36)
    paste(piranha_plant, rect(42, 30, Pal.piranha_head), 3, 6)
    paste(piranha_plant, rect(36, 12, Pal.piranha_mouth, Pal.piranha_mouth_dark), 6, 12)
    write_png(os.path.join(chars, "piranha_plant.png"), 48, 96, piranha_plant)

    # pipe.png 96x192 — terrain; vertical stripe shading, rim
    pipe = rect(96, 192, Pal.pipe_green, Pal.pipe_green_dark)
    for x in range(12, 84, 24):
        paste(pipe, rect(12, 168, Pal.pipe_stripe), x, 12)
    paste(pipe, rect(96, 12, Pal.pipe_green_dark), 0, 0)
    write_png(os.path.join(tiles, "pipe.png"), 96, 192, pipe)

    # cloud.png 96x48 — parallax background; single fluffy cloud, transparent bg
    def ellipse(w: int, h: int, color: bytes) -> list[bytes]:
        """Approximate ellipse (filled) in a w x h image."""
        rows = []
        cx, cy = (w - 1) / 2, (h - 1) / 2
        for y in range(h):
            row = bytearray(w * 4)
            for x in range(w):
                nx = (x - cx) / max(cx, 0.5)
                ny = (y - cy) / max(cy, 0.5)
                if nx * nx + ny * ny <= 1.0:
                    row[x * 4 : x * 4 + 4] = color
                else:
                    row[x * 4 : x * 4 + 4] = rgba(0, 0, 0, 0)
            rows.append(bytes(row))
        return rows

    def cloud_blob(w: int, h: int, color: bytes) -> list[bytes]:
        """Soft blob by combining overlapping ellipses."""
        out = fill(w, h, rgba(0, 0, 0, 0))
        # center
        e = ellipse(56, 28, color)
        paste(out, e, (w - 56) // 2, (h - 28) // 2)
        # left bump
        e2 = ellipse(36, 22, color)
        paste(out, e2, (w - 56) // 2 - 20, (h - 22) // 2 + 2)
        # right bump
        paste(out, e2, (w - 56) // 2 + 24, (h - 22) // 2 + 2)
        # top bump (smaller)
        e3 = ellipse(28, 18, color)
        paste(out, e3, (w - 28) // 2, (h - 28) // 2 - 6)
        return out

    cloud_img = fill(96, 48, rgba(0, 0, 0, 0))
    paste(cloud_img, cloud_blob(96, 48, Pal.cloud_soft), 0, 0)
    paste(cloud_img, cloud_blob(88, 44, Pal.cloud_light), 4, 2)
    paste(cloud_img, cloud_blob(80, 40, Pal.cloud_white), 8, 4)
    write_png(os.path.join(tiles, "cloud.png"), 96, 48, cloud_img)

    # hills.png 1536x384 — parallax background; gradient
    hills = fill(1536, 384, rgba(0, 0, 0, 0))
    for start_x in range(0, 1560, 480):
        for i in range(0, 240, 12):
            x = start_x + i
            if x >= 1536:
                break
            h = 180 - i
            if h > 0:
                paste(hills, rect(12, h, Pal.hills_green), x, 384 - h)
    write_png(os.path.join(tiles, "hills.png"), 1536, 384, hills)

    # goal_flag.png 96x192 — goal visual; pole shine, flag fold
    goal_pole = fill(96, 192, rgba(0, 0, 0, 0))
    paste(goal_pole, rect(18, 192, Pal.goal_pole), 39, 0)
    paste(goal_pole, rect(12, 192, Pal.goal_pole_shine), 42, 0)
    paste(goal_pole, rect(72, 48, Pal.goal_flag), 0, 0)
    paste(goal_pole, rect(24, 48, Pal.goal_flag_shadow), 48, 12)
    write_png(os.path.join(tiles, "goal_flag.png"), 96, 192, goal_pole)

    # --- UI: HUD/menus; coin_icon stays 16x16
    def circle_16(r: int, g: int, b: int) -> list[bytes]:
        return circle_n(16, r, g, b)
    write_png(os.path.join(ui, "coin_icon.png"), 16, 16, circle_16(255, 210, 50))

    print("Placeholder art written:")
    for folder, label in [(chars, "characters"), (tiles, "tiles"), (items, "items"), (ui, "ui")]:
        files = [f for f in os.listdir(folder) if f.endswith(".png")]
        if files:
            print(f"  assets/art/{label}/: {', '.join(sorted(files))}")


if __name__ == "__main__":
    main()
