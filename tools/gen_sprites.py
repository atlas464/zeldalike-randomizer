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
    "N": (176, 176, 184, 255),   # metal
    "n": (232, 232, 240, 255),   # metal highlight
    "D": (48, 32, 24, 255),      # chest interior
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


# --- Player (squat rust-coated scout, 24x24) -------------------------------
# Drawn with shapes, not the old 16x16 row font. Attack frames include the
# weapon. The up-swing sits in the empty pixels above the head, so it stays
# visible without relying on draw order.

PW, PH = 24, 24
INK = (32, 20, 28, 255)
SKIN = (255, 214, 176, 255)
HAIR = (48, 32, 40, 255)
COAT = (196, 72, 56, 255)
COAT_SHADE = (132, 40, 40, 255)
BELT = (232, 184, 72, 255)
PANTS = (52, 58, 104, 255)
BOOT = (72, 48, 36, 255)
BLADE = (248, 252, 255, 255)
EDGE = (255, 220, 96, 255)
WOOD = (148, 88, 48, 255)
METAL = (176, 186, 204, 255)


def _box(d, x0, y0, x1, y1, fill):
    d.rectangle([x0, y0, x1, y1], fill=fill)


def _panel(d, x0, y0, x1, y1, fill):
    d.rectangle([x0, y0, x1, y1], fill=INK)
    if x1 > x0 + 1 and y1 > y0 + 1:
        d.rectangle([x0 + 1, y0 + 1, x1 - 1, y1 - 1], fill=fill)


def _sword(d, x0, y0, x1, y1):
    _panel(d, x0, y0, x1, y1, BLADE)
    if y1 - y0 > x1 - x0:
        mid = (x0 + x1) // 2
        d.line([(mid, y0 + 1), (mid, y1 - 1)], fill=EDGE)
    else:
        mid = (y0 + y1) // 2
        d.line([(x0 + 1, mid), (x1 - 1, mid)], fill=EDGE)


def _hammer(d, hx0, hy0, hx1, hy1, handle):
    x0, y0, x1, y1 = handle
    _panel(d, x0, y0, x1, y1, WOOD)
    _panel(d, hx0, hy0, hx1, hy1, METAL)


def _legs(d, y, step, x0, x1):
    gap = 2
    w = (x1 - x0 - gap) // 2
    lx1 = x0 + w
    rx0 = lx1 + gap
    if step:
        _panel(d, x0, y, lx1, y + 3, PANTS)
        _box(d, x0, y + 3, lx1, y + 4, BOOT)
        _panel(d, rx0, y + 1, x1, y + 4, PANTS)
        _box(d, rx0, y + 4, x1, y + 5, BOOT)
    else:
        _panel(d, x0, y, lx1, y + 4, PANTS)
        _box(d, x0, y + 3, lx1, y + 4, BOOT)
        _panel(d, rx0, y, x1, y + 4, PANTS)
        _box(d, rx0, y + 3, x1, y + 4, BOOT)


def _paint_front(d, y, pose, back):
    _panel(d, 8, y, 15, y + 8, SKIN)
    _box(d, 9, y + 1, 14, y + 3, HAIR)
    if not back:
        _box(d, 10, y + 5, 11, y + 6, INK)
        _box(d, 13, y + 5, 14, y + 6, INK)
    else:
        _box(d, 9, y + 1, 14, y + 6, HAIR)
    _panel(d, 6, y + 7, 17, y + 13, COAT)
    _box(d, 7, y + 8, 8, y + 12, COAT_SHADE)
    _box(d, 7, y + 11, 16, y + 12, BELT)
    _legs(d, y + 12, pose == "walk", 7, 16)
    if pose == "attack":
        if back:
            # Overhead blade, entirely above the hair.
            _sword(d, 9, 0, 14, y + 1)
            _box(d, 8, y, 15, y + 2, BELT)
        else:
            _sword(d, 17, y + 4, 22, y + 15)
            _box(d, 16, y + 12, 22, y + 14, BELT)
    elif pose == "hammer":
        if back:
            _hammer(d, 3, 0, 20, 4, (10, 3, 13, y + 2))
        else:
            _hammer(d, 15, y + 12, 23, 23, (18, y + 6, 21, y + 14))


def _paint_side(d, y, pose):
    _panel(d, 6, y, 13, y + 8, SKIN)
    _box(d, 7, y + 1, 12, y + 3, HAIR)
    _box(d, 11, y + 5, 12, y + 6, INK)
    _panel(d, 5, y + 7, 14, y + 13, COAT)
    _box(d, 6, y + 11, 13, y + 12, BELT)
    _legs(d, y + 12, pose == "walk", 6, 13)
    if pose == "attack":
        _sword(d, 13, y + 6, 23, y + 10)
        _box(d, 12, y + 8, 15, y + 10, BELT)
    elif pose == "hammer":
        _hammer(d, 18, y + 4, 23, y + 12, (13, y + 7, 19, y + 10))


def paint_hero(facing, pose):
    img = Image.new("RGBA", (PW, PH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    y = 7 if pose == "walk" else 8
    if facing == "right":
        _paint_side(d, y, pose)
    else:
        _paint_front(d, y, pose, facing == "up")
    return img


def hero_frames():
    """Returns {dir: [idle, walk, attack, hammer]} 24x24 images."""
    frames = {}
    for facing in ("down", "up", "right"):
        frames[facing] = [paint_hero(facing, pose) for pose in ("idle", "walk", "attack", "hammer")]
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


def hammer_frames():
    """Overhead smash, facing right. Steeper arc than the sword slash."""
    import math
    frames = []
    pivot = (2.0, 12.0)
    # Raised, mid-smash, and the impact. Not the sword's flat cut.
    for end_deg in (-110, -35, 15):
        img = Image.new("RGBA", (SLASH, SLASH), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        a = math.radians(end_deg)
        direction = (math.cos(a), math.sin(a))
        perp = (-math.sin(a), math.cos(a))

        def at(dist, side=0.0):
            return (
                pivot[0] + direction[0] * dist + perp[0] * side,
                pivot[1] + direction[1] * dist + perp[1] * side,
            )

        d.line([at(3), at(11)], fill=(104, 64, 32, 255), width=3)
        d.line([at(12, 5), at(12, -5)], fill=(176, 176, 184, 255), width=4)
        d.line([at(12, 4), at(12, -4)], fill=(232, 232, 240, 255), width=1)
        if end_deg == 15:
            tip = at(16)
            d.ellipse([tip[0] - 2, tip[1] - 2, tip[0] + 2, tip[1] + 2], fill=(255, 220, 96, 230))
        frames.append(img)
    return frames


CHEST_CLOSED = [
    "................",
    "................",
    "................",
    ".....KKKKKK.....",
    "....KYYYYYYK....",
    "....KYYYYYYK....",
    "....KKKKKKKK....",
    "...KBBBBBBBBK...",
    "...KBBNBBBNBK...",
    "...KBBBBBBBBK...",
    "...KBBNBBBNBK...",
    "...KBBBBBBBBK...",
    "...KKKKKKKKKK...",
    "................",
    "................",
    "................",
]
CHEST_OPEN = [
    "................",
    "....KKKKKKKK....",
    "...KYYYYYYYYK...",
    "...KKKKKKKKKK...",
    "................",
    "...KKKKKKKKKK...",
    "...KDDDDDDDDK...",
    "...KDDBBBBDDK...",
    "...KBBBBBBBBK...",
    "...KBBNBBBNBK...",
    "...KBBBBBBBBK...",
    "...KKKKKKKKKK...",
    "................",
    "................",
    "................",
    "................",
]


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


def write_sprite_frames(path, png_res_path, animations, frame_size=None):
    """animations: list of (name, [frame_index...], speed, loop). Frames are columns in a 1-row sheet."""
    fw, fh = frame_size or (T, T)
    used = sorted({i for _, idx, _, _ in animations for i in idx})
    lines = ['[gd_resource type="SpriteFrames" load_steps=%d format=3]' % (len(used) + 2), ""]
    lines += ['[ext_resource type="Texture2D" path="%s" id="1_sheet"]' % png_res_path, ""]
    for i in used:
        lines += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i,
                  'atlas = ExtResource("1_sheet")',
                  "region = Rect2(%d, 0, %d, %d)" % (i * fw, fw, fh), ""]
    anims = []
    for name, idx, speed, loop in animations:
        frames = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in idx)
        anims.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}'
                     % (frames, "true" if loop else "false", name, repr(float(speed))))
    lines += ["[resource]", "animations = [%s]" % ", ".join(anims), ""]
    with open(path, "w", newline="\n") as fh:
        fh.write("\n".join(lines))


def _critter_sheet(painter):
    return sheet([painter(0), painter(1)])


def beetle_frames():
    def one(step):
        img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        ink, shell, belly, eye = (24, 28, 16, 255), (96, 128, 40, 255), (48, 64, 24, 255), (232, 224, 96, 255)
        d.ellipse([2, 4, 13, 13], fill=ink)
        d.ellipse([3, 5, 12, 12], fill=shell)
        d.rectangle([5, 7, 10, 11], fill=belly)
        d.point((6, 7), fill=eye)
        d.point((9, 7), fill=eye)
        leg_y = 13 if step else 14
        d.line([(3, 10), (1, leg_y)], fill=ink)
        d.line([(12, 10), (14, leg_y)], fill=ink)
        d.line([(4, 12), (2, leg_y)], fill=ink)
        d.line([(11, 12), (13, leg_y)], fill=ink)
        return img
    return _critter_sheet(one)


def bat_frames():
    def one(flap):
        img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        ink, wing, body, eye = (28, 16, 40, 255), (120, 72, 168, 255), (64, 32, 88, 255), (255, 220, 96, 255)
        wy = 6 if flap else 3
        d.polygon([(8, 8), (1, wy), (4, 9), (8, 7)], fill=wing)
        d.polygon([(8, 8), (14, wy), (11, 9), (8, 7)], fill=wing)
        d.ellipse([5, 6, 11, 13], fill=ink)
        d.ellipse([6, 7, 10, 12], fill=body)
        d.point((7, 8), fill=eye)
        d.point((9, 8), fill=eye)
        return img
    return _critter_sheet(one)


def boss_frames():
    def one(bite):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        ink = (20, 16, 28, 255)
        iron = (88, 92, 112, 255)
        cape = (92, 28, 64, 255)
        horn = (200, 184, 120, 255)
        eye = (255, 64, 48, 255)
        d.polygon([(6, 14), (2, 28), (12, 26)], fill=cape)
        d.polygon([(26, 14), (30, 28), (20, 26)], fill=cape)
        d.rectangle([8, 12, 24, 28], fill=ink)
        d.rectangle([9, 13, 23, 27], fill=iron)
        d.polygon([(10, 12), (8, 4), (14, 10)], fill=horn)
        d.polygon([(22, 12), (24, 4), (18, 10)], fill=horn)
        d.rectangle([11, 8, 21, 16], fill=ink)
        d.rectangle([12, 9, 20, 15], fill=(140, 144, 160, 255))
        d.point((14, 12), fill=eye)
        d.point((18, 12), fill=eye)
        mouth_h = 4 if bite else 2
        d.rectangle([13, 18, 19, 18 + mouth_h], fill=(32, 8, 16, 255))
        return img
    return sheet([one(0), one(1)])


def door_sheet():
    def one(opened):
        img = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        d.rectangle([0, 0, 31, 15], fill=(36, 32, 44, 255))
        d.rectangle([3, 0, 28, 15], fill=(104, 100, 120, 255))
        if opened:
            d.rectangle([7, 2, 24, 15], fill=(10, 8, 16, 255))
        else:
            d.rectangle([7, 2, 24, 15], fill=(64, 42, 32, 255))
            for x in range(9, 24, 4):
                d.line([(x, 2), (x, 15)], fill=(212, 176, 72, 255))
        return img
    return sheet([one(False), one(True)])


def switch_sheet():
    def one(pressed):
        img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        d.rectangle([1, 6, 14, 14], fill=(48, 44, 56, 255))
        top = 8 if pressed else 4
        d.rectangle([3, top, 12, 12], fill=(168, 72, 64, 255) if not pressed else (96, 40, 40, 255))
        d.rectangle([5, top + 1, 10, top + 3], fill=(232, 180, 96, 255))
        return img
    return sheet([one(False), one(True)])


def bow_sprite():
    img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.arc([2, 1, 13, 14], 300, 60, fill=(92, 58, 32, 255), width=2)
    d.line([(8, 1), (8, 14)], fill=(210, 206, 190, 255))
    d.line([(8, 3), (12, 8)], fill=(210, 206, 190, 255))
    return img


def arrow_sprite():
    img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line([(2, 8), (12, 8)], fill=(196, 164, 96, 255))
    d.polygon([(11, 8), (15, 8), (12, 5)], fill=(220, 220, 230, 255))
    d.polygon([(11, 8), (15, 8), (12, 11)], fill=(180, 184, 196, 255))
    d.line([(3, 6), (3, 10)], fill=(230, 230, 236, 255))
    return img


def hammer_icon_sprite():
    img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([7, 4, 9, 14], fill=(120, 78, 40, 255))
    d.rectangle([2, 2, 13, 6], fill=(168, 172, 184, 255))
    d.rectangle([2, 2, 13, 3], fill=(210, 214, 224, 255))
    return img


def boss_key_sprite():
    img = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2, 2, 9, 9], outline=(96, 64, 16, 255), width=2)
    d.rectangle([8, 5, 14, 7], fill=(232, 184, 64, 255))
    d.rectangle([12, 7, 14, 10], fill=(232, 184, 64, 255))
    d.rectangle([10, 9, 12, 11], fill=(232, 184, 64, 255))
    return img


def castle_sprite():
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    stone, dark, door, banner = (120, 116, 132, 255), (48, 44, 56, 255), (12, 10, 18, 255), (168, 40, 48, 255)
    d.rectangle([4, 16, 43, 46], fill=dark)
    d.rectangle([6, 18, 41, 44], fill=stone)
    d.rectangle([4, 10, 14, 20], fill=stone)
    d.rectangle([34, 10, 44, 20], fill=stone)
    d.polygon([(9, 10), (9, 4), (13, 8)], fill=banner)
    d.polygon([(39, 10), (39, 4), (43, 8)], fill=banner)
    d.rectangle([18, 26, 30, 46], fill=door)
    d.rectangle([16, 24, 32, 28], fill=dark)
    return img


def dungeon_floor():
    rng = random.Random(7)
    img = Image.new("RGBA", (T, T), (52, 56, 72, 255))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 15, 15], outline=(32, 34, 48, 255))
    d.line([(0, 0), (15, 0)], fill=(88, 92, 112, 255))
    for _ in range(3):
        img.putpixel((rng.randrange(T), rng.randrange(T)), (40, 42, 56, 255))
    return img



# --- Dungeon 1 systems: fire item, fire obstacles, pods, drops, ledges -----

EMBER = (240, 112, 40, 255)
EMBER_HOT = (255, 214, 96, 255)
EMBER_DARK = (152, 48, 24, 255)
VINE = (56, 132, 56, 255)
VINE_DARK = (28, 76, 36, 255)
VINE_LIGHT = (120, 184, 72, 255)
STONE = (120, 116, 132, 255)
STONE_DARK = (64, 60, 76, 255)
GOLD = (232, 184, 64, 255)
GOLD_DARK = (148, 104, 24, 255)
HEART = (224, 48, 64, 255)
HEART_DARK = (128, 20, 40, 255)
GEM = (72, 200, 216, 255)
GEM_DARK = (24, 104, 136, 255)
PAPER = (232, 216, 168, 255)
PAPER_DARK = (168, 140, 88, 255)


def _img(w=T, h=T):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def emberseed_icon():
    img, d = _img()
    d.ellipse([4, 5, 11, 13], fill=EMBER_DARK)
    d.ellipse([5, 5, 11, 12], fill=EMBER)
    d.ellipse([6, 6, 8, 8], fill=EMBER_HOT)
    d.line([(8, 2), (8, 5)], fill=VINE_DARK)
    d.line([(8, 3), (10, 2)], fill=VINE)
    return img


def ember_burst_sheet():
    frames = []
    for r in (3, 5, 7):
        img, d = _img()
        d.ellipse([8 - r, 8 - r, 7 + r, 7 + r], fill=EMBER)
        d.ellipse([8 - r + 2, 8 - r + 2, 7 + r - 2, 7 + r - 2], fill=EMBER_HOT)
        if r == 7:
            d.ellipse([5, 5, 10, 10], fill=(0, 0, 0, 0))
        frames.append(img)
    return sheet(frames)


def vine_curtain_tile():
    img, d = _img()
    for x in (1, 5, 9, 13):
        d.line([(x, 0), (x + 1, 7), (x, 15)], fill=VINE_DARK, width=2)
        d.line([(x + 1, 0), (x + 2, 8), (x + 1, 15)], fill=VINE)
    for x, y in ((3, 3), (11, 6), (7, 10), (14, 13), (2, 12)):
        d.rectangle([x, y, x + 1, y + 1], fill=VINE_LIGHT)
    d.point((6, 5), fill=(200, 72, 120, 255))
    d.point((12, 11), fill=(200, 72, 120, 255))
    return img


def brazier_sheet():
    def one(lit, flick):
        img, d = _img()
        d.rectangle([3, 9, 12, 14], fill=STONE_DARK)
        d.rectangle([4, 9, 11, 13], fill=STONE)
        d.rectangle([2, 8, 13, 9], fill=STONE_DARK)
        d.rectangle([5, 14, 10, 15], fill=STONE_DARK)
        if lit:
            top = 1 if flick else 2
            d.polygon([(4, 8), (8, top), (11, 8)], fill=EMBER)
            d.polygon([(6, 8), (8 if flick else 7, top + 3), (10, 8)], fill=EMBER_HOT)
        else:
            d.rectangle([5, 7, 10, 8], fill=(40, 36, 40, 255))
        return img
    return sheet([one(False, False), one(True, False), one(True, True)])


def pod_sheet():
    def one(broken):
        img, d = _img()
        if broken:
            for x, y in ((3, 12), (7, 13), (11, 12), (5, 14), (10, 14)):
                d.rectangle([x, y, x + 1, y + 1], fill=(140, 92, 60, 255))
            return img
        d.ellipse([3, 4, 12, 15], fill=(96, 56, 36, 255))
        d.ellipse([4, 5, 11, 14], fill=(168, 108, 68, 255))
        d.rectangle([5, 2, 10, 5], fill=(96, 56, 36, 255))
        d.rectangle([6, 3, 9, 4], fill=(40, 24, 20, 255))
        d.line([(5, 8), (10, 8)], fill=(120, 72, 44, 255))
        d.point((6, 7), fill=(216, 160, 112, 255))
        return img
    return sheet([one(False), one(True)])


def heart_drop_icon():
    img, d = _img()
    d.ellipse([2, 3, 8, 9], fill=HEART)
    d.ellipse([7, 3, 13, 9], fill=HEART)
    d.polygon([(2, 7), (13, 7), (8, 13)], fill=HEART)
    d.rectangle([4, 5, 5, 6], fill=(255, 168, 176, 255))
    return img


def currency_shard_icon():
    img, d = _img()
    d.polygon([(8, 2), (12, 7), (8, 14), (4, 7)], fill=GEM_DARK)
    d.polygon([(8, 3), (11, 7), (8, 12), (5, 7)], fill=GEM)
    d.line([(7, 5), (6, 7)], fill=(220, 252, 255, 255))
    return img


def small_key_icon():
    img, d = _img()
    d.ellipse([3, 1, 9, 7], fill=(196, 200, 212, 255))
    d.ellipse([5, 3, 7, 5], fill=(0, 0, 0, 0))
    d.rectangle([5, 7, 7, 14], fill=(196, 200, 212, 255))
    d.rectangle([8, 10, 10, 11], fill=(196, 200, 212, 255))
    d.rectangle([8, 13, 10, 14], fill=(196, 200, 212, 255))
    return img


def dungeon_map_icon():
    img, d = _img()
    d.rectangle([2, 3, 13, 13], fill=PAPER_DARK)
    d.rectangle([3, 3, 12, 12], fill=PAPER)
    for x0, y0 in ((4, 5), (8, 5), (8, 9)):
        d.rectangle([x0, y0, x0 + 2, y0 + 2], outline=(96, 72, 40, 255))
    d.line([(7, 6), (7, 6)], fill=(96, 72, 40, 255))
    d.point((10, 8), fill=HEART)
    return img


def wayfinder_icon():
    img, d = _img()
    d.ellipse([2, 2, 13, 13], fill=GOLD_DARK)
    d.ellipse([3, 3, 12, 12], fill=(248, 240, 216, 255))
    d.polygon([(8, 3), (9, 8), (7, 8)], fill=HEART)
    d.polygon([(7, 8), (9, 8), (8, 12)], fill=(72, 72, 88, 255))
    d.point((8, 8), fill=GOLD)
    return img


def keyhole_lock():
    img, d = _img()
    d.rectangle([3, 3, 12, 13], fill=GOLD_DARK)
    d.rectangle([4, 4, 11, 12], fill=GOLD)
    d.ellipse([6, 5, 9, 8], fill=(24, 16, 16, 255))
    d.rectangle([7, 8, 8, 11], fill=(24, 16, 16, 255))
    return img


def ledge_tile():
    # Drawn for a drop that faces down: the lip is on top, the cliff face below.
    img, d = _img()
    d.rectangle([0, 0, 15, 15], fill=(44, 46, 60, 255))
    d.rectangle([0, 0, 15, 4], fill=(96, 100, 120, 255))
    d.line([(0, 5), (15, 5)], fill=(24, 24, 32, 255))
    for x in (2, 7, 12):
        d.line([(x, 7), (x + 1, 14)], fill=(32, 34, 44, 255))
    return img


def c2_burrow_soil():
    rng = random.Random(11)
    img, d = _img()
    d.ellipse([1, 3, 14, 14], fill=(88, 60, 36, 255))
    d.ellipse([3, 5, 12, 12], fill=(120, 84, 52, 255))
    for _ in range(9):
        x, y = rng.randrange(4, 12), rng.randrange(6, 12)
        img.putpixel((x, y), (72, 48, 28, 255))
    d.line([(6, 7), (9, 9)], fill=(64, 40, 24, 255))
    return img


def c2_fog():
    rng = random.Random(5)
    img, d = _img()
    d.rectangle([0, 0, 15, 15], fill=(168, 176, 196, 200))
    for _ in range(6):
        x, y, r = rng.randrange(0, 14), rng.randrange(0, 14), rng.randrange(2, 5)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(216, 222, 236, 220))
    return img


def c2_vine_post_sheet():
    gap, dg = _img()
    dg.rectangle([0, 0, 15, 15], fill=(8, 8, 14, 255))
    dg.line([(0, 0), (15, 0)], fill=(72, 72, 88, 255))
    dg.line([(0, 15), (15, 15)], fill=(72, 72, 88, 255))
    post, dp = _img()
    dp.rectangle([6, 3, 9, 14], fill=(104, 64, 36, 255))
    dp.rectangle([7, 3, 8, 14], fill=(148, 96, 52, 255))
    dp.ellipse([4, 1, 11, 6], fill=VINE_DARK)
    dp.ellipse([5, 2, 10, 5], fill=VINE)
    dp.rectangle([5, 14, 10, 15], fill=STONE_DARK)
    return sheet([gap, post])


# UI icons for the top bar and pause map (8x8).

def ui_hearts_sheet():
    def one(fill):
        img, d = _img(8, 8)
        d.polygon([(0, 2), (2, 0), (4, 2), (6, 0), (8, 2), (8, 3), (4, 7), (0, 3)], fill=HEART_DARK)
        inner = HEART if fill > 0 else (64, 40, 48, 255)
        d.polygon([(1, 2), (2, 1), (4, 3), (6, 1), (7, 2), (7, 3), (4, 6), (1, 3)], fill=inner)
        if fill == 1:
            d.polygon([(4, 3), (6, 1), (7, 2), (7, 3), (4, 6)], fill=(64, 40, 48, 255))
        if fill > 0:
            img.putpixel((2, 2), (255, 176, 184, 255))
        return img
    return sheet([one(2), one(1), one(0)])


def ui_icon(kind):
    img, d = _img(8, 8)
    if kind == "key":
        d.ellipse([1, 0, 5, 4], fill=(196, 200, 212, 255))
        img.putpixel((3, 2), (0, 0, 0, 0))
        d.rectangle([3, 4, 4, 7], fill=(196, 200, 212, 255))
        d.rectangle([5, 6, 6, 6], fill=(196, 200, 212, 255))
    elif kind == "boss_key":
        d.ellipse([0, 0, 4, 4], fill=GOLD)
        img.putpixel((2, 2), (0, 0, 0, 0))
        d.rectangle([3, 3, 7, 4], fill=GOLD)
        d.rectangle([6, 5, 7, 6], fill=GOLD)
    elif kind == "currency":
        d.polygon([(3, 0), (6, 3), (3, 7), (0, 3)], fill=GEM)
        img.putpixel((2, 2), (220, 252, 255, 255))
    elif kind == "chest":
        d.rectangle([0, 2, 7, 7], fill=(112, 64, 32, 255))
        d.rectangle([1, 3, 6, 6], fill=GOLD)
        d.line([(0, 4), (7, 4)], fill=(112, 64, 32, 255))
    elif kind == "skull":
        d.ellipse([1, 0, 6, 5], fill=(236, 232, 220, 255))
        d.rectangle([2, 5, 5, 7], fill=(236, 232, 220, 255))
        img.putpixel((2, 3), (24, 16, 16, 255))
        img.putpixel((5, 3), (24, 16, 16, 255))
        img.putpixel((3, 6), (24, 16, 16, 255))
    return img


def write_dungeon_one_art():
    emberseed_icon().save(os.path.join(ART, "emberseed.png"))
    ember_burst_sheet().save(os.path.join(ART, "ember_burst.png"))
    vine_curtain_tile().save(os.path.join(ART, "vine_curtain.png"))
    brazier_sheet().save(os.path.join(ART, "brazier.png"))
    pod_sheet().save(os.path.join(ART, "breakable_pod.png"))
    heart_drop_icon().save(os.path.join(ART, "heart_drop.png"))
    currency_shard_icon().save(os.path.join(ART, "currency_shard.png"))
    small_key_icon().save(os.path.join(ART, "small_key.png"))
    dungeon_map_icon().save(os.path.join(ART, "dungeon_map.png"))
    wayfinder_icon().save(os.path.join(ART, "wayfinder.png"))
    keyhole_lock().save(os.path.join(ART, "keyhole_lock.png"))
    ledge_tile().save(os.path.join(ART, "ledge.png"))
    c2_burrow_soil().save(os.path.join(ART, "c2_burrow_soil.png"))
    c2_fog().save(os.path.join(ART, "c2_fog.png"))
    c2_vine_post_sheet().save(os.path.join(ART, "c2_vine_post.png"))
    ui_hearts_sheet().save(os.path.join(ART, "ui_hearts.png"))
    for kind in ("key", "boss_key", "currency", "chest", "skull"):
        ui_icon(kind).save(os.path.join(ART, "ui_%s.png" % kind))


def main():
    os.makedirs(ART, exist_ok=True)
    hero = hero_frames()
    order = ["down", "up", "left", "right"]
    # player.png: one row, per direction [idle, walk, attack, hammer], each frame 24x24.
    sheet([f for d in order for f in hero[d]]).save(os.path.join(ART, "player.png"))
    anims = []
    for di, d in enumerate(order):
        c = di * 4
        anims += [("idle_" + d, [c], 5, True), ("walk_" + d, [c, c + 1], 6, True),
                  ("attack_" + d, [c + 2], 5, False), ("hammer_" + d, [c + 3], 5, False)]
    write_sprite_frames(
        os.path.join(ART, "player_frames.tres"),
        "res://art/player.png",
        anims,
        (PW, PH),
    )

    sheet([from_rows(SLIME), from_rows(SLIME_SQUISH)]).save(os.path.join(ART, "slime.png"))
    write_sprite_frames(os.path.join(ART, "slime_frames.tres"), "res://art/slime.png", [("idle", [0, 1], 3, True)])

    sheet(slash_frames()).save(os.path.join(ART, "sword_slash.png"))
    sheet(hammer_frames()).save(os.path.join(ART, "hammer_swing.png"))
    sheet([from_rows(CHEST_CLOSED), from_rows(CHEST_OPEN)]).save(os.path.join(ART, "chest.png"))
    grass_tile().save(os.path.join(ART, "grass.png"))
    brick_tile().save(os.path.join(ART, "wall_brick.png"))
    block_tile().save(os.path.join(ART, "stone_block.png"))
    dungeon_floor().save(os.path.join(ART, "dungeon_floor.png"))
    castle_sprite().save(os.path.join(ART, "castle.png"))
    boss_key_sprite().save(os.path.join(ART, "boss_key.png"))
    bow_sprite().save(os.path.join(ART, "bow.png"))
    arrow_sprite().save(os.path.join(ART, "arrow.png"))
    hammer_icon_sprite().save(os.path.join(ART, "hammer_icon.png"))
    door_sheet().save(os.path.join(ART, "door.png"))
    switch_sheet().save(os.path.join(ART, "switch.png"))
    beetle_frames().save(os.path.join(ART, "beetle.png"))
    write_sprite_frames(os.path.join(ART, "beetle_frames.tres"), "res://art/beetle.png", [("idle", [0, 1], 4, True)])
    bat_frames().save(os.path.join(ART, "bat.png"))
    write_sprite_frames(os.path.join(ART, "bat_frames.tres"), "res://art/bat.png", [("idle", [0, 1], 6, True)])
    boss_frames().save(os.path.join(ART, "boss.png"))
    write_sprite_frames(os.path.join(ART, "boss_frames.tres"), "res://art/boss.png", [("idle", [0, 1], 3, True)], (32, 32))
    write_dungeon_one_art()
    print("wrote art to", ART)


if __name__ == "__main__":
    main()
