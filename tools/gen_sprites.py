#!/usr/bin/env python3
"""Generate the placeholder 16-bit style pixel art for the test arena.

Run from the repo root:  python3 tools/gen_sprites.py
Requires Pillow (pip install pillow). Writes PNGs and SpriteFrames .tres files
into art/. Everything is deterministic, so re-running gives identical output.
"""
import os
import random

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art")
T = 16  # tile / frame size in pixels

PALETTE = {
    ".": (0, 0, 0, 0),
    "K": (32, 24, 24, 255),      # outline
    "G": (56, 168, 64, 255),     # tunic / cap green
    "g": (24, 104, 40, 255),     # dark green
    "S": (248, 200, 144, 255),   # skin
    "s": (208, 144, 96, 255),    # skin shadow
    "H": (152, 96, 40, 255),     # hair brown
    "B": (104, 64, 32, 255),     # boots brown
    "W": (248, 248, 248, 255),   # white
    "E": (32, 32, 72, 255),      # eye
    "Y": (216, 176, 48, 255),    # belt gold
    "R": (200, 48, 88, 255),     # slime body
    "r": (128, 24, 56, 255),     # slime shade
    "h": (248, 152, 184, 255),   # slime highlight
}


def from_rows(rows):
    assert len(rows) == T, "sprite must have %d rows, got %d" % (T, len(rows))
    img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        assert len(row) == T, "row %d is %d wide: %r" % (y, len(row), row)
        for x, ch in enumerate(row):
            img.putpixel((x, y), PALETTE[ch])
    return img


def shifted(img, dx, dy):
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (dx, dy))
    return out


# --- Player (Link-like hero) ------------------------------------------------

BODY_DOWN = [
    "......KKKK......",
    ".....KGGGGK.....",
    "....KGGGGGGK....",
    "...KGGGGGGGgK...",
    "...KHHHHHHHHK...",
    "..KHSSSSSSSSHK..",
    "..KSSESSSSESSK..",
    "..KSSESSSSESSK..",
    "...KSSSssSSSK...",
    "..KGGKSSSSKGGK..",
    ".KSGGGGGGGGGGSK.",
    ".KSKgYYYYYYgKSK.",
    "..K.KGGGGGGK.K..",
    "....KGGggGGK....",
]
BODY_UP = [
    "......KKKK......",
    ".....KGGGGK.....",
    "....KGGGGGGK....",
    "...KgGGGGGGGK...",
    "...KHHHHHHHHK...",
    "..KHHHHHHHHHHK..",
    "..KHHHHHHHHHHK..",
    "..KHHHHHHHHHHK..",
    "...KHHgggHHHK...",
    "..KGGKggGGKGGK..",
    ".KSGGGGGGGGGGSK.",
    ".KSKgYYYYYYgKSK.",
    "..K.KGGGGGGK.K..",
    "....KGGggGGK....",
]
LEGS_FRONT = [
    ["....KBBKKBBK....", "....KKK..KKK...."],  # standing
    ["....KBBKKKK.....", "....KKK........."],  # step
]
BODY_RIGHT = [
    ".....KKKK.......",
    "....KGGGGK......",
    "...KGGGGGGK.....",
    "..KgGGGGGGGK....",
    "..KgHHHHHHHK....",
    "..KHHHSSSSSK....",
    "..KHHSSSSESK....",
    "..KHHSSSSESKK...",
    "...KHSSSsSSSK...",
    "....KGGSSSKK....",
    "...KGGGGGSK.....",
    "...KgYYYYSK.....",
    "...KGGGGGK......",
    "...KGGggGK......",
]
LEGS_SIDE = [
    ["...KBBKBBK......", "...KKK.KKK......"],
    ["..KBBK.KBBK.....", "..KKK...KKK....."],
]


def hero_frames():
    """Returns {dir: [idle, walk, attack]} 16x16 images."""
    frames = {}
    for name, body, legs in (
        ("down", BODY_DOWN, LEGS_FRONT),
        ("up", BODY_UP, LEGS_FRONT),
        ("right", BODY_RIGHT, LEGS_SIDE),
    ):
        idle = from_rows(body + legs[0])
        # Walk frame: body bobs down a pixel and the legs swap.
        walk = from_rows(["." * T] + body[:-1] + legs[1])
        frames[name] = [idle, walk]
    for name, (dx, dy) in (("down", (0, 1)), ("up", (0, -1)), ("right", (1, 0))):
        frames[name].append(shifted(frames[name][0], dx, dy))  # lunge for attack
    frames["left"] = [f.transpose(Image.FLIP_LEFT_RIGHT) for f in frames["right"]]
    return frames


# --- Enemy (slime blob) -----------------------------------------------------

SLIME = [
    "................",
    "................",
    "................",
    "......KKKK......",
    "....KKRRRRKK....",
    "...KRRhhRRRRK...",
    "..KRRhRRRRRRRK..",
    "..KRWWRRRRWWRK..",
    ".KRRWERRRRWERRK.",
    ".KRRRRRRRRRRRRK.",
    ".KRRRRKKKKRRRrK.",
    ".KRRRRRRRRRRrrK.",
    ".KrRRRRRRRRrrrK.",
    "..KrrrrrrrrrrK..",
    "...KKKKKKKKKK...",
    "................",
]
SLIME_SQUISH = [
    "................",
    "................",
    "................",
    "................",
    "......KKKK......",
    "...KKKRRRRKKK...",
    "..KRRhhRRRRRRK..",
    ".KRRhRRRRRRRRRK.",
    ".KRWWRRRRRRWWRK.",
    "KRRWERRRRRRWERRK",
    "KRRRRRKKKKRRRRrK",
    "KRRRRRRRRRRRRrrK",
    "KrRRRRRRRRRRrrrK",
    ".KrrrrrrrrrrrrK.",
    "..KKKKKKKKKKKK..",
    "................",
]


# --- Sword slash (drawn facing right; the game rotates it) -----------------

SLASH = 24  # slash frames are 24x24 so the arc fits


def slash_frames():
    import math
    frames = []
    pivot = (2.0, 12.0)
    angles = [-60, 0, 60]
    for i, end_deg in enumerate(angles):
        img = Image.new("RGBA", (SLASH, SLASH), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        # Trail arc from the start angle to the current blade angle.
        for deg in range(-70, end_deg + 1, 3):
            a = math.radians(deg)
            for r, col in ((13, (200, 232, 255, 200)), (12, (255, 255, 255, 230))):
                x = pivot[0] + math.cos(a) * r
                y = pivot[1] + math.sin(a) * r
                if 0 <= round(x) < SLASH and 0 <= round(y) < SLASH:
                    img.putpixel((round(x), round(y)), col)
        a = math.radians(end_deg)
        tip = (pivot[0] + math.cos(a) * 12, pivot[1] + math.sin(a) * 12)
        base = (pivot[0] + math.cos(a) * 3, pivot[1] + math.sin(a) * 3)
        d.line([base, tip], fill=(232, 240, 255, 255), width=2)
        d.line([pivot, base], fill=(104, 64, 32, 255), width=2)  # hilt
        guard = (pivot[0] + math.cos(a) * 3, pivot[1] + math.sin(a) * 3)
        perp = (-math.sin(a) * 2, math.cos(a) * 2)
        d.line([(guard[0] - perp[0], guard[1] - perp[1]), (guard[0] + perp[0], guard[1] + perp[1])],
               fill=(216, 176, 48, 255), width=1)
        frames.append(img)
    return frames


# --- Arena tiles ------------------------------------------------------------

def grass_tile():
    rng = random.Random(1)
    base, dark, light = (72, 160, 72, 255), (48, 120, 56, 255), (112, 192, 96, 255)
    img = Image.new("RGBA", (T, T), base)
    for _ in range(6):  # little grass tufts: a "v" of dark pixels
        x, y = rng.randrange(1, T - 1), rng.randrange(1, T - 1)
        img.putpixel((x, y), dark)
        img.putpixel((x - 1, y - 1), dark)
        img.putpixel((x + 1, y - 1), dark)
    for _ in range(5):
        img.putpixel((rng.randrange(T), rng.randrange(T)), light)
    return img


def brick_tile():
    mortar, face, hi, lo = (56, 48, 56, 255), (128, 120, 136, 255), (176, 168, 184, 255), (88, 80, 96, 255)
    img = Image.new("RGBA", (T, T), mortar)
    d = ImageDraw.Draw(img)
    # Two courses of bricks, 8px tall, offset by half a brick.
    for row, off in ((0, 0), (1, 4)):
        y0 = row * 8
        for bx in range(-8 + off, T, 8):
            x0, x1 = bx, bx + 6
            d.rectangle([x0, y0, x1, y0 + 6], fill=face)
            d.line([(x0, y0), (x1, y0)], fill=hi)
            d.line([(x0, y0), (x0, y0 + 6)], fill=hi)
            d.line([(x0, y0 + 6), (x1, y0 + 6)], fill=lo)
            d.line([(x1, y0), (x1, y0 + 6)], fill=lo)
    return img


def block_tile():
    """A heavy stone block, LttP style bevel."""
    out, face, hi, lo, top = (40, 32, 32, 255), (152, 112, 72, 255), (200, 160, 104, 255), (96, 64, 40, 255), (176, 136, 88, 255)
    img = Image.new("RGBA", (T, T), out)
    d = ImageDraw.Draw(img)
    d.rectangle([1, 1, 14, 14], fill=lo)
    d.rectangle([1, 1, 13, 13], fill=hi)
    d.rectangle([2, 2, 13, 13], fill=face)
    d.rectangle([4, 4, 11, 11], fill=top)
    d.line([(4, 4), (11, 4)], fill=hi)
    d.line([(4, 11), (11, 11)], fill=lo)
    d.line([(11, 4), (11, 11)], fill=lo)
    return img


def sheet(frames):
    w, h = frames[0].size
    img = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        img.paste(f, (i * w, 0))
    return img


def write_sprite_frames(path, png_res_path, animations):
    """animations: list of (name, [frame_index...], speed, loop). Frames are columns in a 1-row sheet."""
    used = sorted({i for _, idx, _, _ in animations for i in idx})
    lines = ['[gd_resource type="SpriteFrames" load_steps=%d format=3]' % (len(used) + 2), ""]
    lines += ['[ext_resource type="Texture2D" path="%s" id="1_sheet"]' % png_res_path, ""]
    for i in used:
        lines += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i,
                  'atlas = ExtResource("1_sheet")',
                  "region = Rect2(%d, 0, %d, %d)" % (i * T, T, T), ""]
    anims = []
    for name, idx, speed, loop in animations:
        frames = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in idx)
        anims.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}'
                     % (frames, "true" if loop else "false", name, repr(float(speed))))
    lines += ["[resource]", "animations = [%s]" % ", ".join(anims), ""]
    with open(path, "w", newline="\n") as fh:
        fh.write("\n".join(lines))


def main():
    os.makedirs(ART, exist_ok=True)
    hero = hero_frames()
    order = ["down", "up", "left", "right"]
    # player.png: one row, per direction [idle, walk, attack] -> 12 columns.
    sheet([f for d in order for f in hero[d]]).save(os.path.join(ART, "player.png"))
    anims = []
    for di, d in enumerate(order):
        c = di * 3
        anims += [("idle_" + d, [c], 5, True), ("walk_" + d, [c, c + 1], 6, True),
                  ("attack_" + d, [c + 2], 5, False)]
    write_sprite_frames(os.path.join(ART, "player_frames.tres"), "res://art/player.png", anims)

    sheet([from_rows(SLIME), from_rows(SLIME_SQUISH)]).save(os.path.join(ART, "slime.png"))
    write_sprite_frames(os.path.join(ART, "slime_frames.tres"), "res://art/slime.png", [("idle", [0, 1], 3, True)])

    sheet(slash_frames()).save(os.path.join(ART, "sword_slash.png"))
    grass_tile().save(os.path.join(ART, "grass.png"))
    brick_tile().save(os.path.join(ART, "wall_brick.png"))
    block_tile().save(os.path.join(ART, "stone_block.png"))
    print("wrote art to", ART)


if __name__ == "__main__":
    main()
