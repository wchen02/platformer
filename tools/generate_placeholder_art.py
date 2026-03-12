#!/usr/bin/env python3
"""Generate placeholder PNG sprites and animation sprite sheets for the platformer. No external deps. Run from project root.

Targets gameplay visuals (player, enemies, terrain, items) at 3x resolution (48x48, 96x96, etc.)
for more detailed sprites and better visuals. Also outputs horizontal sprite sheets for animations
(idle/run/jump for player, walk/squished for Goomba, spin for coin). UI assets stay minimal.
Paths per specs/04-technical-godot.md. Output: assets/art/characters/, tiles/, items/, ui/."""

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


def horizontal_strip(frames: list[list[bytes]], frame_w: int, frame_h: int) -> list[bytes]:
    """Build one image that is frame_w*n x frame_h by placing each frame side by side."""
    n = len(frames)
    out_w = frame_w * n
    rows = []
    for y in range(frame_h):
        row = bytearray(out_w * 4)
        for i, fr in enumerate(frames):
            if y < len(fr):
                row[i * frame_w * 4 : (i + 1) * frame_w * 4] = fr[y]
        rows.append(bytes(row))
    return rows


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
    # Lakitu (cloud enemy; spec 02 §2.4)
    lakitu_cloud = rgba(248, 250, 252)
    lakitu_cloud_dark = rgba(230, 235, 240)
    lakitu_body = rgba(255, 220, 180)
    lakitu_glasses = rgba(40, 30, 25)
    lakitu_glasses_highlight = rgba(200, 220, 255)
    lakitu_shell = rgba(60, 160, 60)
    lakitu_shell_dark = rgba(40, 120, 40)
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
    # Moving platform (Super Mario–style brown wooden ledge)
    platform_wood = rgba(140, 90, 50)
    platform_wood_dark = rgba(100, 65, 35)
    platform_wood_highlight = rgba(180, 120, 70)
    platform_wood_edge = rgba(80, 50, 28)
    # Flaky / crumbling platform (cracked, unstable look)
    platform_flaky = rgba(120, 85, 55)
    platform_flaky_dark = rgba(85, 55, 35)
    platform_flaky_crack = rgba(60, 40, 25)
    platform_flaky_highlight = rgba(150, 110, 75)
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

    # Underworld (cave): dark brown/gray tones
    underground_ground_grass = rgba(50, 45, 40)
    underground_ground_grass_dark = rgba(35, 30, 28)
    underground_ground_dirt = rgba(45, 40, 35)
    underground_ground_line = rgba(30, 26, 22)
    underground_brick_fill = rgba(80, 75, 70)
    underground_brick_border = rgba(55, 50, 48)
    underground_brick_mortar = rgba(45, 42, 40)
    underground_brick_highlight = rgba(100, 95, 90)
    underground_hills = rgba(40, 38, 35)
    underground_cloud_dark = rgba(35, 33, 32)
    underground_cloud_light = rgba(50, 48, 46)

    # Cloud world: fluffy clouds, sun (Super Mario sky/cloud level)
    cloud_platform_white = rgba(255, 255, 255)
    cloud_platform_light = rgba(248, 250, 252)
    cloud_platform_soft = rgba(240, 244, 248)
    cloud_platform_shadow = rgba(230, 235, 240)
    cloud_brick_fill = rgba(230, 235, 245)
    cloud_brick_border = rgba(200, 210, 225)
    cloud_brick_mortar = rgba(190, 200, 215)
    cloud_brick_highlight = rgba(245, 248, 255)
    cloud_hills = rgba(220, 230, 245)
    sun_core = rgba(255, 240, 120)
    sun_glow = rgba(255, 220, 80)
    sun_highlight = rgba(255, 255, 200)

    # Cave (Super Mario underground): rock, dirt, stalactites
    cave_rock = rgba(55, 50, 48)
    cave_rock_dark = rgba(40, 36, 34)
    cave_rock_highlight = rgba(75, 68, 65)
    cave_dirt = rgba(65, 55, 50)
    cave_stalactite = rgba(45, 42, 40)
    cave_stalactite_dark = rgba(35, 32, 30)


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

    # --- Player animation frames (sprite sheets for AnimatedSprite2D; spec 02 §1.4)
    def player_frame(leg_left_dx: int, leg_right_dx: int, cap_dy: int = 0, arms_up: bool = False) -> list[bytes]:
        """One 48x48 frame. leg_*_dx: pixel shift for left/right leg; cap_dy: cap vertical shift; arms_up: jump pose."""
        p = fill(48, 48, rgba(0, 0, 0, 0))
        paste(p, rect(30, 12, Pal.cap_dark), 9, 0 + cap_dy)
        paste(p, rect(30, 10, Pal.cap), 9, 2 + cap_dy)
        paste(p, rect(12, 4, Pal.cap_highlight), 18, 2 + cap_dy)
        paste(p, rect(24, 24, Pal.skin), 12, 12)
        paste(p, rect(8, 6, Pal.skin_highlight), 20, 14)
        paste(p, rect(4, 4, Pal.eye), 16, 18)
        paste(p, rect(4, 4, Pal.eye), 28, 18)
        if arms_up:
            # Jump: small arm bumps at sides
            paste(p, rect(6, 10, Pal.skin), 6, 10)
            paste(p, rect(6, 10, Pal.skin), 36, 10)
        paste(p, rect(24, 14, Pal.overalls), 12, 36)
        paste(p, rect(6, 14, Pal.overalls_stripe), 21, 36)
        paste(p, rect(4, 14, Pal.overalls_shadow), 12, 36)
        paste(p, rect(12, 12, Pal.shoe), 6 + leg_left_dx, 36)
        paste(p, rect(6, 4, Pal.shoe_dark), 6 + leg_left_dx, 44)
        paste(p, rect(12, 12, Pal.shoe), 30 + leg_right_dx, 36)
        paste(p, rect(6, 4, Pal.shoe_dark), 30 + leg_right_dx, 44)
        return p

    player_idle = player_frame(0, 0)
    player_run_frames = [
        player_frame(-2, 2, 0),
        player_frame(0, 0, 1),
        player_frame(2, -2, 0),
    ]
    player_run_sheet = horizontal_strip(player_run_frames, 48, 48)
    write_png(os.path.join(chars, "player_run.png"), 48 * 3, 48, player_run_sheet)
    player_jump = player_frame(0, 0, -1, arms_up=True)
    write_png(os.path.join(chars, "player_jump.png"), 48, 48, player_jump)
    player_crouch = player_frame(0, 0, 4)  # cap down for pipe crouch / duck
    write_png(os.path.join(chars, "player_crouch.png"), 48, 48, player_crouch)
    # Idle as single frame (same as player_small) for SpriteFrames
    write_png(os.path.join(chars, "player_idle.png"), 48, 48, player_idle)

    # --- Player big (2x size, 96x96): taller Mario, same palette (spec 02 §1.2)
    def player_big_frame(leg_left_dx: int, leg_right_dx: int, cap_dy: int = 0, arms_up: bool = False) -> list[bytes]:
        """One 96x96 frame for big state. Double scale of small; taller body/legs."""
        p = fill(96, 96, rgba(0, 0, 0, 0))
        # Cap (2x)
        paste(p, rect(60, 24, Pal.cap_dark), 18, 0 + cap_dy)
        paste(p, rect(60, 20, Pal.cap), 18, 4 + cap_dy)
        paste(p, rect(24, 8, Pal.cap_highlight), 36, 4 + cap_dy)
        # Face (2x)
        paste(p, rect(48, 48, Pal.skin), 24, 24)
        paste(p, rect(16, 12, Pal.skin_highlight), 40, 28)
        paste(p, rect(8, 8, Pal.eye), 32, 36)
        paste(p, rect(8, 8, Pal.eye), 56, 36)
        if arms_up:
            paste(p, rect(12, 20, Pal.skin), 12, 20)
            paste(p, rect(12, 20, Pal.skin), 72, 20)
        # Body overalls (2x)
        paste(p, rect(48, 28, Pal.overalls), 24, 72)
        paste(p, rect(12, 28, Pal.overalls_stripe), 42, 72)
        paste(p, rect(8, 28, Pal.overalls_shadow), 24, 72)
        # Legs/shoes (2x)
        paste(p, rect(24, 24, Pal.shoe), 12 + leg_left_dx, 72)
        paste(p, rect(12, 8, Pal.shoe_dark), 12 + leg_left_dx, 88)
        paste(p, rect(24, 24, Pal.shoe), 60 + leg_right_dx, 72)
        paste(p, rect(12, 8, Pal.shoe_dark), 60 + leg_right_dx, 88)
        return p

    player_big_idle = player_big_frame(0, 0)
    player_big_run_frames = [
        player_big_frame(-4, 4, 0),
        player_big_frame(0, 0, 2),
        player_big_frame(4, -4, 0),
    ]
    player_big_run_sheet = horizontal_strip(player_big_run_frames, 96, 96)
    write_png(os.path.join(chars, "player_big_run.png"), 96 * 3, 96, player_big_run_sheet)
    player_big_jump = player_big_frame(0, 0, -2, arms_up=True)
    write_png(os.path.join(chars, "player_big_jump.png"), 96, 96, player_big_jump)
    player_big_crouch = player_big_frame(0, 0, 8)  # cap down for pipe crouch
    write_png(os.path.join(chars, "player_big_crouch.png"), 96, 96, player_big_crouch)
    write_png(os.path.join(chars, "player_big_idle.png"), 96, 96, player_big_idle)

    # --- Player fire/flower (2x size, 96x96): white cap + red trim, flower accent (spec 02 §3.2)
    fire_cap_white = rgba(255, 255, 255)
    fire_cap_red = rgba(220, 60, 60)
    fire_cap_highlight = rgba(255, 255, 255)
    fire_flower_center_small = rgba(255, 100, 30)

    def player_fire_frame(leg_left_dx: int, leg_right_dx: int, cap_dy: int = 0, arms_up: bool = False) -> list[bytes]:
        """One 96x96 frame for fire state. White/red cap, flower accent on cap."""
        p = fill(96, 96, rgba(0, 0, 0, 0))
        paste(p, rect(60, 24, fire_cap_red), 18, 0 + cap_dy)
        paste(p, rect(60, 20, fire_cap_white), 18, 4 + cap_dy)
        paste(p, rect(24, 8, fire_cap_highlight), 36, 4 + cap_dy)
        # Flower center on cap
        paste(p, rect(16, 16, fire_flower_center_small), 40, 8 + cap_dy)
        paste(p, rect(48, 48, Pal.skin), 24, 24)
        paste(p, rect(16, 12, Pal.skin_highlight), 40, 28)
        paste(p, rect(8, 8, Pal.eye), 32, 36)
        paste(p, rect(8, 8, Pal.eye), 56, 36)
        if arms_up:
            paste(p, rect(12, 20, Pal.skin), 12, 20)
            paste(p, rect(12, 20, Pal.skin), 72, 20)
        paste(p, rect(48, 28, Pal.overalls), 24, 72)
        paste(p, rect(12, 28, Pal.overalls_stripe), 42, 72)
        paste(p, rect(8, 28, Pal.overalls_shadow), 24, 72)
        paste(p, rect(24, 24, Pal.shoe), 12 + leg_left_dx, 72)
        paste(p, rect(12, 8, Pal.shoe_dark), 12 + leg_left_dx, 88)
        paste(p, rect(24, 24, Pal.shoe), 60 + leg_right_dx, 72)
        paste(p, rect(12, 8, Pal.shoe_dark), 60 + leg_right_dx, 88)
        return p

    player_fire_idle = player_fire_frame(0, 0)
    player_fire_run_frames = [
        player_fire_frame(-4, 4, 0),
        player_fire_frame(0, 0, 2),
        player_fire_frame(4, -4, 0),
    ]
    player_fire_run_sheet = horizontal_strip(player_fire_run_frames, 96, 96)
    write_png(os.path.join(chars, "player_fire_run.png"), 96 * 3, 96, player_fire_run_sheet)
    player_fire_jump = player_fire_frame(0, 0, -2, arms_up=True)
    write_png(os.path.join(chars, "player_fire_jump.png"), 96, 96, player_fire_jump)
    player_fire_crouch = player_fire_frame(0, 0, 8)  # cap down for pipe crouch
    write_png(os.path.join(chars, "player_fire_crouch.png"), 96, 96, player_fire_crouch)
    write_png(os.path.join(chars, "player_fire_idle.png"), 96, 96, player_fire_idle)

    # --- Tiles: 96x96 / 96x192 / 1536x384; used by scenes/blocks/, scenes/world/
    # question_block.png 96x96 — blocks; inner highlight and shadow, bold ?
    qblock = rect(96, 96, Pal.qblock_fill, Pal.qblock_border)
    for i in range(12, 84, 24):
        for j in range(12, 84, 24):
            paste(qblock, rect(18, 18, Pal.qblock_shadow), i, j)
    paste(qblock, rect(18, 18, Pal.qblock_highlight), 14, 14)
    paste(qblock, rect(36, 30, Pal.qblock_highlight), 30, 33)  # ? shape
    write_png(os.path.join(tiles, "question_block.png"), 96, 96, qblock)
    # question_block animation: normal, hit (slight squash highlight), empty/used
    qblock_hit = rect(96, 96, Pal.qblock_fill, Pal.qblock_border)
    for i in range(12, 84, 24):
        for j in range(12, 84, 24):
            paste(qblock_hit, rect(18, 18, Pal.qblock_shadow), i, j)
    paste(qblock_hit, rect(24, 24, Pal.qblock_highlight), 12, 14)
    paste(qblock_hit, rect(36, 30, Pal.qblock_highlight), 30, 35)
    qblock_used = rect(96, 96, darken(Pal.qblock_fill, 0.75), darken(Pal.qblock_border, 0.75))
    for i in range(12, 84, 24):
        for j in range(12, 84, 24):
            paste(qblock_used, rect(18, 18, darken(Pal.qblock_shadow, 0.8)), i, j)
    qblock_sheet = horizontal_strip([qblock, qblock_hit, qblock_used], 96, 96)
    write_png(os.path.join(tiles, "question_block_anim.png"), 96 * 3, 96, qblock_sheet)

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
    # brick animation: normal, cracked (2-frame sheet for AnimatedSprite2D)
    brick_anim_sheet = horizontal_strip([brick_img, brick_cracked_img], 96, 96)
    write_png(os.path.join(tiles, "brick_anim.png"), 96 * 2, 96, brick_anim_sheet)

    # brick_underground.png 96x96 — cave brick; same layout as brick
    brick_underground_img = rect(96, 96, Pal.underground_brick_fill, Pal.underground_brick_border)
    for y in range(24, 72, 24):
        paste(brick_underground_img, rect(84, 12, Pal.underground_brick_mortar), 6, y)
    paste(brick_underground_img, rect(84, 4, Pal.underground_brick_highlight), 6, 24)
    write_png(os.path.join(tiles, "brick_underground.png"), 96, 96, brick_underground_img)

    # brick_cloud.png 96x96 — cloud world brick; same layout as brick
    brick_cloud_img = rect(96, 96, Pal.cloud_brick_fill, Pal.cloud_brick_border)
    for y in range(24, 72, 24):
        paste(brick_cloud_img, rect(84, 12, Pal.cloud_brick_mortar), 6, y)
    paste(brick_cloud_img, rect(84, 4, Pal.cloud_brick_highlight), 6, 24)
    write_png(os.path.join(tiles, "brick_cloud.png"), 96, 96, brick_cloud_img)

    # Helpers for cloud shapes (used by ground_cloud, cloud.png, hills_cloud)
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
        e = ellipse(min(56, w), min(28, h), color)
        paste(out, e, (w - 56) // 2 if w >= 56 else 0, (h - 28) // 2 if h >= 28 else 0)
        e2 = ellipse(min(36, w), min(22, h), color)
        paste(out, e2, max(0, (w - 56) // 2 - 20), min((h - 22) // 2 + 2, h - 22) if h >= 22 else 0)
        paste(out, e2, min(w - 36, (w - 56) // 2 + 24) if w >= 36 else 0, min((h - 22) // 2 + 2, h - 22) if h >= 22 else 0)
        e3 = ellipse(min(28, w), min(18, h), color)
        paste(out, e3, (w - 28) // 2 if w >= 28 else 0, max(0, (h - 28) // 2 - 6) if h >= 28 else 0)
        return out

    # ground.png 96x96 — grass top, dirt below, dark line
    ground = rect(96, 96, Pal.ground_grass, Pal.ground_grass_dark)
    paste(ground, rect(96, 24, Pal.ground_dirt), 0, 0)
    paste(ground, rect(96, 4, Pal.ground_line), 0, 22)
    write_png(os.path.join(tiles, "ground.png"), 96, 96, ground)

    # ground_underground.png 96x96 — cave floor (Super Mario underground: rocky, bumpy top)
    ground_underground = fill(96, 96, Pal.cave_rock)
    paste(ground_underground, rect(96, 72, Pal.cave_dirt), 0, 24)
    # Bumpy cave top: irregular row of rock (step every 8px with small height variation)
    for x in range(0, 96, 8):
        bump_h = 12 + (x * 7) % 9
        paste(ground_underground, rect(8, bump_h, Pal.cave_rock_highlight), x, 24 - bump_h)
    paste(ground_underground, rect(96, 8, Pal.cave_rock_dark), 0, 0)
    write_png(os.path.join(tiles, "ground_underground.png"), 96, 96, ground_underground)

    # ground_cloud.png 96x96 — cloud world floor (Super Mario: clear platform with soft shadow)
    # Solid base so the floor is easy to see: filled rect with rounded top edge
    ground_cloud = fill(96, 96, rgba(0, 0, 0, 0))
    # Shadow band under the cloud (makes platform read clearly)
    paste(ground_cloud, rect(96, 24, Pal.cloud_platform_shadow), 0, 72)
    paste(ground_cloud, rect(96, 48, darken(Pal.cloud_platform_soft, 0.85)), 0, 48)
    # Main cloud body: opaque so it reads as solid floor
    paste(ground_cloud, cloud_blob(96, 56, Pal.cloud_platform_soft), 0, 20)
    paste(ground_cloud, cloud_blob(88, 48, Pal.cloud_platform_light), 4, 24)
    paste(ground_cloud, cloud_blob(80, 40, Pal.cloud_platform_white), 8, 28)
    # Top highlight band so the platform edge is obvious
    paste(ground_cloud, rect(96, 12, Pal.cloud_platform_white), 0, 16)
    write_png(os.path.join(tiles, "ground_cloud.png"), 96, 96, ground_cloud)

    # platform_moving.png 192x48 — Super Mario–style moving platform (brown wooden ledge)
    platform_moving = rect(192, 48, Pal.platform_wood, Pal.platform_wood_edge)
    paste(platform_moving, rect(192, 8, Pal.platform_wood_highlight), 0, 0)
    paste(platform_moving, rect(180, 12, Pal.platform_wood_dark), 6, 36)
    write_png(os.path.join(tiles, "platform_moving.png"), 192, 48, platform_moving)

    # platform_flaky.png 192x48 — crumbling platform (collapses after step; cracked look)
    platform_flaky_img = rect(192, 48, Pal.platform_flaky, Pal.platform_flaky_dark)
    paste(platform_flaky_img, rect(192, 8, Pal.platform_flaky_highlight), 0, 0)
    paste(platform_flaky_img, rect(180, 12, Pal.platform_flaky_dark), 6, 36)
    # Crack lines (unstable look)
    paste(platform_flaky_img, rect(4, 36, Pal.platform_flaky_crack), 48, 8)
    paste(platform_flaky_img, rect(4, 28, Pal.platform_flaky_crack), 96, 12)
    paste(platform_flaky_img, rect(32, 4, Pal.platform_flaky_crack), 72, 24)
    paste(platform_flaky_img, rect(4, 24, Pal.platform_flaky_crack), 140, 16)
    write_png(os.path.join(tiles, "platform_flaky.png"), 192, 48, platform_flaky_img)

    # stair.png 192x192 — 4-step stair (climb left to right); foundation at bottom; brick-style
    step_h = 48  # 3x of 16 px
    stair_img = fill(192, 192, rgba(0, 0, 0, 0))
    # Bottom step: full width 192, height 48 at y 144..192
    paste(stair_img, rect(192, step_h, Pal.brick_fill, Pal.brick_border), 0, 144)
    paste(stair_img, rect(188, 4, Pal.brick_highlight), 2, 144)
    # Step 2: width 144 at x 48..192, y 96..144
    paste(stair_img, rect(144, step_h, Pal.brick_fill, Pal.brick_border), 48, 96)
    paste(stair_img, rect(140, 4, Pal.brick_highlight), 50, 96)
    # Step 3: width 96 at x 96..192, y 48..96
    paste(stair_img, rect(96, step_h, Pal.brick_fill, Pal.brick_border), 96, 48)
    paste(stair_img, rect(92, 4, Pal.brick_highlight), 98, 48)
    # Top step: width 48 at x 144..192, y 0..48
    paste(stair_img, rect(48, step_h, Pal.brick_fill, Pal.brick_border), 144, 0)
    paste(stair_img, rect(44, 4, Pal.brick_highlight), 146, 0)
    write_png(os.path.join(tiles, "stair.png"), 192, 192, stair_img)

    # layered_block.png 192x192 — 4 horizontal layers (building style), equal width left-to-right; brick-style, same look as stair
    layer_h = 48
    layered_block_img = fill(192, 192, rgba(0, 0, 0, 0))
    for i in range(4):
        y = i * layer_h  # top layer 0..48, then 48..96, 96..144, 144..192
        paste(layered_block_img, rect(192, layer_h, Pal.brick_fill, Pal.brick_border), 0, y)
        paste(layered_block_img, rect(188, 4, Pal.brick_highlight), 2, y)
    write_png(os.path.join(tiles, "layered_block.png"), 192, 192, layered_block_img)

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

    # coin_spin.png — 4-frame animation (highlight position shifts for spin effect)
    def coin_frame(highlight_dx: int, highlight_dy: int) -> list[bytes]:
        c = fill(48, 48, rgba(0, 0, 0, 0))
        paste(c, circle_n(48, Pal.coin_shadow[0], Pal.coin_shadow[1], Pal.coin_shadow[2]), 0, 2)
        paste(c, circle_n(48, Pal.coin_gold[0], Pal.coin_gold[1], Pal.coin_gold[2]), 0, 0)
        paste(c, rect(16, 16, Pal.coin_highlight), 8 + highlight_dx, 8 + highlight_dy)
        return c
    coin_spin_frames = [
        coin_frame(0, 0),
        coin_frame(4, -2),
        coin_frame(0, -4),
        coin_frame(-4, -2),
    ]
    coin_spin_sheet = horizontal_strip(coin_spin_frames, 48, 48)
    write_png(os.path.join(items, "coin_spin.png"), 48 * 4, 48, coin_spin_sheet)

    # mushroom.png 48x48 — power-up; cap spot, stem shadow
    mushroom = fill(48, 48, rgba(0, 0, 0, 0))
    paste(mushroom, rect(42, 18, Pal.mushroom_cap, Pal.mushroom_cap_dark), 3, 0)
    paste(mushroom, rect(12, 12, Pal.mushroom_cap_spot), 18, 6)
    paste(mushroom, rect(36, 30, Pal.mushroom_stem), 6, 18)
    paste(mushroom, rect(12, 30, Pal.mushroom_stem_shadow), 6, 18)
    paste(mushroom, rect(12, 12, Pal.shoe), 6, 42)
    paste(mushroom, rect(12, 12, Pal.shoe), 30, 42)
    write_png(os.path.join(items, "mushroom.png"), 48, 48, mushroom)
    # mushroom idle wobble (2 frames — cap shift)
    mushroom_w0 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(mushroom_w0, rect(42, 18, Pal.mushroom_cap, Pal.mushroom_cap_dark), 3, 0)
    paste(mushroom_w0, rect(12, 12, Pal.mushroom_cap_spot), 18, 6)
    paste(mushroom_w0, rect(36, 30, Pal.mushroom_stem), 6, 18)
    paste(mushroom_w0, rect(12, 30, Pal.mushroom_stem_shadow), 6, 18)
    paste(mushroom_w0, rect(12, 12, Pal.shoe), 6, 42)
    paste(mushroom_w0, rect(12, 12, Pal.shoe), 30, 42)
    mushroom_w1 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(mushroom_w1, rect(42, 18, Pal.mushroom_cap, Pal.mushroom_cap_dark), 3, 2)
    paste(mushroom_w1, rect(12, 12, Pal.mushroom_cap_spot), 18, 8)
    paste(mushroom_w1, rect(36, 30, Pal.mushroom_stem), 6, 18)
    paste(mushroom_w1, rect(12, 30, Pal.mushroom_stem_shadow), 6, 18)
    paste(mushroom_w1, rect(12, 12, Pal.shoe), 6, 42)
    paste(mushroom_w1, rect(12, 12, Pal.shoe), 30, 42)
    mushroom_idle_sheet = horizontal_strip([mushroom_w0, mushroom_w1], 48, 48)
    write_png(os.path.join(items, "mushroom_idle.png"), 48 * 2, 48, mushroom_idle_sheet)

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
    # star idle (2 frames — highlight shift)
    star_s0 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(star_s0, rect(12, 12, Pal.star_highlight), 18, 6)
    for _x, _y in [(6, 18), (30, 18), (6, 30), (30, 30), (18, 18)]:
        paste(star_s0, rect(12, 12, Pal.star_yellow), _x, _y)
    star_s1 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(star_s1, rect(12, 12, Pal.star_highlight), 20, 8)
    for _x, _y in [(6, 18), (30, 18), (6, 30), (30, 30), (18, 18)]:
        paste(star_s1, rect(12, 12, Pal.star_yellow), _x, _y)
    star_idle_sheet = horizontal_strip([star_s0, star_s1], 48, 48)
    write_png(os.path.join(items, "star_idle.png"), 48 * 2, 48, star_idle_sheet)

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

    # Goomba animation sheets (walk 2 frames, squished 1 frame; spec 02 §2.2)
    goomba_walk_0 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(goomba_walk_0, rect(48, 30, Pal.goomba_brown, Pal.goomba_brown_dark), 0, 6)
    paste(goomba_walk_0, rect(24, 12, Pal.goomba_belly), 12, 18)
    paste(goomba_walk_0, rect(18, 12, Pal.goomba_eye), 6, 12)
    paste(goomba_walk_0, rect(18, 12, Pal.goomba_eye), 24, 12)
    paste(goomba_walk_0, rect(12, 8, Pal.shoe_dark), 4, 40)
    paste(goomba_walk_0, rect(12, 8, Pal.shoe_dark), 32, 40)
    goomba_walk_1 = fill(48, 48, rgba(0, 0, 0, 0))
    paste(goomba_walk_1, rect(48, 30, Pal.goomba_brown, Pal.goomba_brown_dark), 0, 6)
    paste(goomba_walk_1, rect(24, 12, Pal.goomba_belly), 12, 18)
    paste(goomba_walk_1, rect(18, 12, Pal.goomba_eye), 6, 12)
    paste(goomba_walk_1, rect(18, 12, Pal.goomba_eye), 24, 12)
    paste(goomba_walk_1, rect(12, 8, Pal.shoe_dark), 8, 40)
    paste(goomba_walk_1, rect(12, 8, Pal.shoe_dark), 28, 40)
    goomba_walk_sheet = horizontal_strip([goomba_walk_0, goomba_walk_1], 48, 48)
    write_png(os.path.join(chars, "goomba_walk.png"), 48 * 2, 48, goomba_walk_sheet)
    # Squished: flat oval (death frame)
    goomba_squished = fill(48, 24, rgba(0, 0, 0, 0))
    paste(goomba_squished, rect(44, 20, Pal.goomba_brown_dark, Pal.goomba_brown), 2, 2)
    paste(goomba_squished, rect(40, 16, Pal.goomba_belly), 4, 4)
    write_png(os.path.join(chars, "goomba_squished.png"), 48, 24, goomba_squished)

    # koopa.png 48x60 — shell enemy; shell highlight/shadow, head, legs
    koopa = fill(48, 60, rgba(0, 0, 0, 0))
    paste(koopa, rect(42, 18, Pal.koopa_shell, Pal.koopa_shell_dark), 3, 0)
    paste(koopa, rect(18, 12, Pal.koopa_shell_light), 15, 6)
    paste(koopa, rect(36, 36, Pal.koopa_body), 6, 18)
    paste(koopa, rect(12, 18, Pal.koopa_leg), 6, 42)
    paste(koopa, rect(12, 18, Pal.koopa_leg), 30, 42)
    write_png(os.path.join(chars, "koopa.png"), 48, 60, koopa)
    # Koopa animation sheets: walk (2 frames), shell (1 frame 48x48)
    def koopa_frame(leg_left_dx: int, leg_right_dx: int) -> list[bytes]:
        k = fill(48, 60, rgba(0, 0, 0, 0))
        paste(k, rect(42, 18, Pal.koopa_shell, Pal.koopa_shell_dark), 3, 0)
        paste(k, rect(18, 12, Pal.koopa_shell_light), 15, 6)
        paste(k, rect(36, 36, Pal.koopa_body), 6, 18)
        paste(k, rect(12, 18, Pal.koopa_leg), 6 + leg_left_dx, 42)
        paste(k, rect(12, 18, Pal.koopa_leg), 30 + leg_right_dx, 42)
        return k
    koopa_walk_sheet = horizontal_strip([koopa_frame(-2, 2), koopa_frame(2, -2)], 48, 60)
    write_png(os.path.join(chars, "koopa_walk.png"), 48 * 2, 60, koopa_walk_sheet)
    koopa_shell_img = fill(48, 48, rgba(0, 0, 0, 0))
    paste(koopa_shell_img, rect(42, 42, Pal.koopa_shell, Pal.koopa_shell_dark), 3, 3)
    paste(koopa_shell_img, rect(24, 24, Pal.koopa_shell_light), 12, 12)
    write_png(os.path.join(chars, "koopa_shell.png"), 48, 48, koopa_shell_img)

    # spiny.png 48x42 — stomp-proof enemy; spines, shell highlight
    spiny = fill(48, 42, rgba(0, 0, 0, 0))
    paste(spiny, rect(42, 30, Pal.spiny_shell, Pal.spiny_shell_dark), 3, 6)
    paste(spiny, rect(12, 12, Pal.spiny_shell_light), 18, 6)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 6, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 18, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 30, 0)
    paste(spiny, rect(6, 6, Pal.spiny_spine), 36, 0)
    write_png(os.path.join(chars, "spiny.png"), 48, 42, spiny)
    # Spiny walk (2 frames — foot shift)
    spiny_0 = fill(48, 42, rgba(0, 0, 0, 0))
    paste(spiny_0, rect(42, 30, Pal.spiny_shell, Pal.spiny_shell_dark), 3, 6)
    paste(spiny_0, rect(12, 12, Pal.spiny_shell_light), 18, 6)
    for dx, dy in [(6, 0), (18, 0), (30, 0), (36, 0)]:
        paste(spiny_0, rect(6, 6, Pal.spiny_spine), dx, dy)
    paste(spiny_0, rect(12, 8, Pal.shoe_dark), 6, 34)
    paste(spiny_0, rect(12, 8, Pal.shoe_dark), 30, 34)
    spiny_1 = fill(48, 42, rgba(0, 0, 0, 0))
    paste(spiny_1, rect(42, 30, Pal.spiny_shell, Pal.spiny_shell_dark), 3, 6)
    paste(spiny_1, rect(12, 12, Pal.spiny_shell_light), 18, 6)
    for dx, dy in [(6, 0), (18, 0), (30, 0), (36, 0)]:
        paste(spiny_1, rect(6, 6, Pal.spiny_spine), dx, dy)
    paste(spiny_1, rect(12, 8, Pal.shoe_dark), 4, 34)
    paste(spiny_1, rect(12, 8, Pal.shoe_dark), 32, 34)
    spiny_walk_sheet = horizontal_strip([spiny_0, spiny_1], 48, 42)
    write_png(os.path.join(chars, "spiny_walk.png"), 48 * 2, 42, spiny_walk_sheet)

    # piranha_plant.png 48x96 — stem, head with mouth
    piranha_plant = fill(48, 96, rgba(0, 0, 0, 0))
    paste(piranha_plant, rect(30, 60, Pal.piranha_stem, Pal.piranha_stem_dark), 9, 36)
    paste(piranha_plant, rect(42, 30, Pal.piranha_head), 3, 6)
    paste(piranha_plant, rect(36, 12, Pal.piranha_mouth, Pal.piranha_mouth_dark), 6, 12)
    write_png(os.path.join(chars, "piranha_plant.png"), 48, 96, piranha_plant)
    # Piranha idle: open mouth / closed mouth (2 frames)
    piranha_open = fill(48, 96, rgba(0, 0, 0, 0))
    paste(piranha_open, rect(30, 60, Pal.piranha_stem, Pal.piranha_stem_dark), 9, 36)
    paste(piranha_open, rect(42, 30, Pal.piranha_head), 3, 6)
    paste(piranha_open, rect(36, 12, Pal.piranha_mouth, Pal.piranha_mouth_dark), 6, 12)
    piranha_closed = fill(48, 96, rgba(0, 0, 0, 0))
    paste(piranha_closed, rect(30, 60, Pal.piranha_stem, Pal.piranha_stem_dark), 9, 36)
    paste(piranha_closed, rect(42, 30, Pal.piranha_head), 3, 6)
    paste(piranha_closed, rect(36, 6, darken(Pal.piranha_mouth, 0.7)), 6, 15)
    piranha_idle_sheet = horizontal_strip([piranha_open, piranha_closed], 48, 96)
    write_png(os.path.join(chars, "piranha_idle.png"), 48 * 2, 96, piranha_idle_sheet)

    # lakitu_idle.png 48x48 x2 — cloud enemy; cloud puff, small character with glasses (spec 02 §2.4)
    def lakitu_frame(cloud_dy: int = 0, glasses_highlight: bool = True) -> list[bytes]:
        """One 48x48 frame: cloud at bottom, Lakitu (head + glasses, body, shell) on top."""
        out = fill(48, 48, rgba(0, 0, 0, 0))
        # Cloud (rounded blob at bottom)
        paste(out, rect(44, 22, Pal.lakitu_cloud_dark), 2, 26 + cloud_dy)
        paste(out, rect(40, 18, Pal.lakitu_cloud), 4, 28 + cloud_dy)
        # Body (small torso)
        paste(out, rect(24, 14, Pal.lakitu_body), 12, 20)
        paste(out, rect(18, 10, Pal.lakitu_shell, Pal.lakitu_shell_dark), 15, 16)
        # Head
        paste(out, rect(20, 18, Pal.skin), 14, 6)
        paste(out, rect(6, 6, Pal.skin_highlight), 18, 8)
        # Glasses (round frames)
        paste(out, rect(22, 10, Pal.lakitu_glasses), 13, 10)
        paste(out, rect(8, 6, Pal.lakitu_glasses_highlight if glasses_highlight else darken(Pal.lakitu_glasses_highlight, 0.7)), 15, 11)
        paste(out, rect(8, 6, Pal.lakitu_glasses_highlight if glasses_highlight else darken(Pal.lakitu_glasses_highlight, 0.7)), 27, 11)
        return out
    lakitu_idle_0 = lakitu_frame(0, True)
    lakitu_idle_1 = lakitu_frame(1, False)
    lakitu_idle_sheet = horizontal_strip([lakitu_idle_0, lakitu_idle_1], 48, 48)
    write_png(os.path.join(chars, "lakitu_idle.png"), 48 * 2, 48, lakitu_idle_sheet)

    # pipe.png 96x192 — terrain; vertical stripe shading, rim
    pipe = rect(96, 192, Pal.pipe_green, Pal.pipe_green_dark)
    for x in range(12, 84, 24):
        paste(pipe, rect(12, 168, Pal.pipe_stripe), x, 12)
    paste(pipe, rect(96, 12, Pal.pipe_green_dark), 0, 0)
    write_png(os.path.join(tiles, "pipe.png"), 96, 192, pipe)

    # cloud.png 96x48 — parallax background; single fluffy cloud, transparent bg
    cloud_img = fill(96, 48, rgba(0, 0, 0, 0))
    paste(cloud_img, cloud_blob(96, 48, Pal.cloud_soft), 0, 0)
    paste(cloud_img, cloud_blob(88, 44, Pal.cloud_light), 4, 2)
    paste(cloud_img, cloud_blob(80, 40, Pal.cloud_white), 8, 4)
    write_png(os.path.join(tiles, "cloud.png"), 96, 48, cloud_img)

    # cloud_underground.png 96x48 — dark parallax blob for underworld clouds layer
    cloud_underground_img = fill(96, 48, rgba(0, 0, 0, 0))
    paste(cloud_underground_img, cloud_blob(96, 48, Pal.underground_cloud_light), 0, 0)
    paste(cloud_underground_img, cloud_blob(88, 44, Pal.underground_cloud_dark), 4, 2)
    write_png(os.path.join(tiles, "cloud_underground.png"), 96, 48, cloud_underground_img)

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

    # hills_underground.png 1536x384 — cave background (simple dark cave, no clouds)
    # Solid dark ceiling and upper wall; simple cave feel without busy stalactites
    hills_underground = fill(1536, 384, Pal.cave_rock_dark)
    paste(hills_underground, rect(1536, 200, Pal.cave_rock), 0, 0)
    # Single row of simple rock variation (horizontal bands) for cave wall texture
    for x in range(0, 1536, 24):
        paste(hills_underground, rect(20, 184, Pal.cave_rock_highlight), x, 200)
    for x in range(12, 1536, 24):
        paste(hills_underground, rect(20, 184, Pal.cave_rock), x, 200)
    write_png(os.path.join(tiles, "hills_underground.png"), 1536, 384, hills_underground)

    # hills_cloud.png 1536x384 — cloud world background (distant clouds only; sun in scene sky if needed)
    hills_cloud = fill(1536, 384, rgba(0, 0, 0, 0))
    # Simple small sun: one clean circle (not oversized)
    sun_r = 36
    sun_cx, sun_cy = 280, 100
    paste(hills_cloud, ellipse(sun_r * 2, sun_r * 2, Pal.sun_core), sun_cx - sun_r, sun_cy - sun_r)
    paste(hills_cloud, ellipse(sun_r * 2 - 8, sun_r * 2 - 8, Pal.sun_highlight), sun_cx - sun_r + 4, sun_cy - sun_r + 4)
    # Distant clouds (fluffy, readable)
    for cx, cy, bw, bh in [(80, 90, 100, 50), (380, 110, 120, 55), (720, 75, 110, 50), (1050, 95, 100, 48)]:
        paste(hills_cloud, cloud_blob(bw, bh, Pal.cloud_platform_soft), cx, cy)
        paste(hills_cloud, cloud_blob(max(40, bw - 16), max(28, bh - 12), Pal.cloud_platform_white), cx + 8, cy + 4)
    write_png(os.path.join(tiles, "hills_cloud.png"), 1536, 384, hills_cloud)

    # goal_flag.png 96x192 — goal visual; pole shine, flag fold
    goal_pole = fill(96, 192, rgba(0, 0, 0, 0))
    paste(goal_pole, rect(18, 192, Pal.goal_pole), 39, 0)
    paste(goal_pole, rect(12, 192, Pal.goal_pole_shine), 42, 0)
    paste(goal_pole, rect(72, 48, Pal.goal_flag), 0, 0)
    paste(goal_pole, rect(24, 48, Pal.goal_flag_shadow), 48, 12)
    write_png(os.path.join(tiles, "goal_flag.png"), 96, 192, goal_pole)
    # goal_flag wave (2 frames — flag offset)
    goal_f2 = fill(96, 192, rgba(0, 0, 0, 0))
    paste(goal_f2, rect(18, 192, Pal.goal_pole), 39, 0)
    paste(goal_f2, rect(12, 192, Pal.goal_pole_shine), 42, 0)
    paste(goal_f2, rect(72, 48, Pal.goal_flag), -8, 4)
    paste(goal_f2, rect(24, 48, Pal.goal_flag_shadow), 40, 16)
    goal_wave_sheet = horizontal_strip([goal_pole, goal_f2], 96, 192)
    write_png(os.path.join(tiles, "goal_flag_wave.png"), 96 * 2, 192, goal_wave_sheet)

    # --- UI: HUD/menus; coin_icon stays 16x16
    def circle_16(r: int, g: int, b: int) -> list[bytes]:
        return circle_n(16, r, g, b)
    write_png(os.path.join(ui, "coin_icon.png"), 16, 16, circle_16(255, 210, 50))

    # --- SpriteFrames .tres for Godot AnimatedSprite2D (so game can use animations without manual setup)
    _write_player_sprite_frames(root, chars)
    _write_goomba_sprite_frames(root, chars)

    print("Placeholder art written:")
    for folder, label in [(chars, "characters"), (tiles, "tiles"), (items, "items"), (ui, "ui")]:
        files = [f for f in os.listdir(folder) if f.endswith(".png")]
        tres = [f for f in os.listdir(folder) if f.endswith(".tres")]
        if files or tres:
            print(f"  assets/art/{label}/: {', '.join(sorted(files + tres))}")


def _write_player_sprite_frames(root: str, chars_dir: str) -> None:
    """Write player_frames.tres: idle (1), run (3), jump (1)."""
    path_idle = "res://assets/art/characters/player_idle.png"
    path_run = "res://assets/art/characters/player_run.png"
    path_jump = "res://assets/art/characters/player_jump.png"
    w, h = 48, 48
    content = '''[gd_resource type="SpriteFrames" load_steps=6 format=3]

[ext_resource type="Texture2D" path="%s" id="1_idle"]
[ext_resource type="Texture2D" path="%s" id="2_run"]
[ext_resource type="Texture2D" path="%s" id="3_jump"]

[sub_resource type="AtlasTexture" id="4"]
atlas = ExtResource("1_idle")
region = Rect2(0, 0, %d, %d)

[sub_resource type="AtlasTexture" id="5"]
atlas = ExtResource("2_run")
region = Rect2(0, 0, %d, %d)
[sub_resource type="AtlasTexture" id="6"]
atlas = ExtResource("2_run")
region = Rect2(48, 0, %d, %d)
[sub_resource type="AtlasTexture" id="7"]
atlas = ExtResource("2_run")
region = Rect2(96, 0, %d, %d)

[sub_resource type="AtlasTexture" id="8"]
atlas = ExtResource("3_jump")
region = Rect2(0, 0, %d, %d)

[resource]
animations = {
"idle": {
"frames": [
{ "duration": 1.0, "texture": SubResource("4") }
],
"loop": true,
"speed": 5.0
},
"run": {
"frames": [
{ "duration": 1.0, "texture": SubResource("5") },
{ "duration": 1.0, "texture": SubResource("6") },
{ "duration": 1.0, "texture": SubResource("7") }
],
"loop": true,
"speed": 10.0
},
"jump": {
"frames": [
{ "duration": 1.0, "texture": SubResource("8") }
],
"loop": false,
"speed": 5.0
}
}
''' % (path_idle, path_run, path_jump, w, h, w, h, w, h, w, h, w, h)
    out = os.path.join(chars_dir, "player_frames.tres")
    with open(out, "w") as f:
        f.write(content)


def _write_goomba_sprite_frames(root: str, chars_dir: str) -> None:
    """Write goomba_frames.tres: walk (2), squished (1)."""
    path_walk = "res://assets/art/characters/goomba_walk.png"
    path_squished = "res://assets/art/characters/goomba_squished.png"
    content = '''[gd_resource type="SpriteFrames" load_steps=5 format=3]

[ext_resource type="Texture2D" path="%s" id="1_walk"]
[ext_resource type="Texture2D" path="%s" id="2_squished"]

[sub_resource type="AtlasTexture" id="3"]
atlas = ExtResource("1_walk")
region = Rect2(0, 0, 48, 48)
[sub_resource type="AtlasTexture" id="4"]
atlas = ExtResource("1_walk")
region = Rect2(48, 0, 48, 48)

[sub_resource type="AtlasTexture" id="5"]
atlas = ExtResource("2_squished")
region = Rect2(0, 0, 48, 24)

[resource]
animations = {
"walk": {
"frames": [
{ "duration": 1.0, "texture": SubResource("3") },
{ "duration": 1.0, "texture": SubResource("4") }
],
"loop": true,
"speed": 6.0
},
"squished": {
"frames": [
{ "duration": 1.0, "texture": SubResource("5") }
],
"loop": false,
"speed": 5.0
}
}
''' % (path_walk, path_squished)
    out = os.path.join(chars_dir, "goomba_frames.tres")
    with open(out, "w") as f:
        f.write(content)


if __name__ == "__main__":
    main()
