#!/usr/bin/env python3
"""Draw hitbox templates for the art handoff (docs/HITBOXES.md, art handoff).

Reads data/hitboxes.json (the source of truth) and the hero frames json, and
writes, for each hero animation:
  - <anim>_boxes.png        every frame with its boxes outlined
  - <anim>_boxes_4x.png     the same, scaled 4x nearest-neighbour for viewing
  - <anim>_template.png     blank cells with the same boxes and a feet cross,
                            for drawing new frames to the boxes
Each animation uses its own sprite sheet, cell size and feet anchor. The thin
grey rectangle marks the sprite cell: 192x192 for walks and 336x336 for slashes
in the v4 hero. Separate left-facing slash art is drawn without mirroring.
Colours: blue = implemented body, yellow = implemented hurtbox, magenta =
implemented sword box (active frames only), grey dashed = previous boxes
(before the hitbox fixes), white cross = feet anchor.
Usage: python3 tools/gen_hitbox_templates.py [--out docs/art/hitboxes]
"""
import argparse
import json
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAD_X = 60
PAD_TOP = 24
PAD_BOTTOM = 96


def hexcol(s, a=255):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def rect_from(box):
    w, h = box["size"]
    ox, oy = box["offset"]
    return (ox - w / 2, oy - h / 2, ox + w / 2, oy + h / 2)


def draw_box(d, fx, fy, box, colour, width=2, dash=False):
    if box is None:
        return
    x0, y0, x1, y1 = rect_from(box)
    x0, x1 = fx + x0, fx + x1 - 1
    y0, y1 = fy + y0, fy + y1 - 1
    if not dash:
        for i in range(width):
            d.rectangle([x0 - i, y0 - i, x1 + i, y1 + i], outline=colour)
        return
    step = 6
    x = x0
    while x < x1:
        d.line([x, y0, min(x + step / 2, x1), y0], fill=colour, width=width)
        d.line([x, y1, min(x + step / 2, x1), y1], fill=colour, width=width)
        x += step
    y = y0
    while y < y1:
        d.line([x0, y, x0, min(y + step / 2, y1)], fill=colour, width=width)
        d.line([x1, y, x1, min(y + step / 2, y1)], fill=colour, width=width)
        y += step


PREV = (170, 170, 180, 255)


def frame_boxes(owner, anim, i):
    """Return list of (box, colour, dashed) for frame i."""
    out = []
    prev = owner.get("previous", {})
    impl = owner.get("implemented", {})
    if prev.get("body"):
        out.append((prev["body"], PREV, True))
    if "previous" in anim and i in anim["previous"].get("active_frames", []):
        out.append((anim["previous"]["attack"], PREV, True))
    if impl.get("body"):
        out.append((impl["body"], "body", False))
    if impl.get("hurtbox"):
        out.append((impl["hurtbox"], "hurtbox", False))
    for f in anim.get("implemented", {}).get("frames", []):
        if f["i"] == i and f.get("attack"):
            out.append((f["attack"], "attack", False))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", default=os.path.join(ROOT, "data", "hitboxes.json"))
    ap.add_argument("--out", default=os.path.join(ROOT, "docs", "art", "hitboxes"))
    args = ap.parse_args()

    data = json.load(open(args.data))
    owner = data["owners"]["hero"]
    frames = json.load(open(os.path.join(ROOT, owner["frames_json"].replace("res://", ""))))
    sheet = Image.open(os.path.join(ROOT, owner["sheet"].replace("res://", ""))).convert("RGBA")
    sheets = {}
    colours = {k: hexcol(v) for k, v in data["colors"].items()}
    os.makedirs(args.out, exist_ok=True)

    anims = owner["animations"]
    for name, anim in anims.items():
        src = anim.get("mirror_of", name)
        if src not in frames["animations"]:
            continue
        # Hitboxes may be mirrored even when the animation has its own artwork.
        own_art = "mirror_of" in anim and name in frames["animations"] and "sheets" in frames
        art_name = name if own_art else src
        art = frames["animations"][art_name]
        cells = art["frames"]
        mirror = "mirror_of" in anim
        art_sheet = sheet
        cw, ch = owner["cell"]
        ax, ay = owner["feet_anchor_cell"]
        pad_x, pad_top, pad_bottom = PAD_X, PAD_TOP, PAD_BOTTOM
        if "sheets" in frames:
            spec = frames["sheets"][art["sheet"]]
            if art["sheet"] == "walk":
                path = owner["sheet"].replace("res://", "")
            elif art["sheet"] == "slash":
                path = owner["slash_sheet"].replace("res://", "")
            else:
                directory = os.path.dirname(owner["frames_json"].replace("res://", ""))
                path = os.path.join(directory, spec["image"])
            if path not in sheets:
                sheets[path] = Image.open(os.path.join(ROOT, path)).convert("RGBA")
            art_sheet = sheets[path]
            cw, ch = spec["cell_size"]
            ax, ay = spec["feet_anchor"]
            if art["sheet"] == "slash":
                cw, ch = owner.get("slash_cell", [cw, ch])
                ax, ay = owner.get("slash_feet_anchor_cell", [ax, ay])
                pad_x, pad_top, pad_bottom = 0, PAD_TOP, 0
        fw, fh = cw + 2 * pad_x, ch + pad_top + pad_bottom
        strip = Image.new("RGBA", (fw * len(cells), fh), (24, 22, 32, 255))
        template = Image.new("RGBA", (fw * len(cells), fh), (0, 0, 0, 0))
        ref = anims[src] if mirror else anim
        timing = ref.get("implemented", {}).get("timing_ms")
        for n, cell in enumerate(cells):
            img = art_sheet.crop((cell["x"], cell["y"], cell["x"] + cw, cell["y"] + ch))
            if mirror and not own_art:
                img = img.transpose(Image.FLIP_LEFT_RIGHT)
            strip.paste(img, (n * fw + pad_x, pad_top), img)
            for target in (strip, template):
                d = ImageDraw.Draw(target)
                ox = n * fw + pad_x
                oy = pad_top
                d.rectangle([ox, oy, ox + cw - 1, oy + ch - 1], outline=(90, 90, 110, 255))
                for box, key, dashed in frame_boxes(owner, ref, cell["index"]):
                    b = dict(box)
                    if mirror:
                        b["offset"] = [-box["offset"][0], box["offset"][1]]
                    colour = key if isinstance(key, tuple) else colours[key]
                    draw_box(d, ox + ax, oy + ay, b, colour, 2, dashed)
                fx, fy = ox + ax, oy + ay
                d.line([fx - 6, fy, fx + 6, fy], fill=colours["anchor"], width=1)
                d.line([fx, fy - 6, fx, fy + 6], fill=colours["anchor"], width=1)
                ms = timing[cell["index"]] if timing else cell["duration_ms"]
                d.text((n * fw + 4, 4), f"{name} f{cell['index'] + 1} {ms}ms", fill=(255, 255, 255, 255))
        strip.save(os.path.join(args.out, f"{name}_boxes.png"))
        strip.resize((strip.width * 4, strip.height * 4), Image.NEAREST).save(os.path.join(args.out, f"{name}_boxes_4x.png"))
        template.save(os.path.join(args.out, f"{name}_template.png"))
        template.resize((template.width * 4, template.height * 4), Image.NEAREST).save(os.path.join(args.out, f"{name}_template_4x.png"))
        print("wrote", name)
    legend = (
        "Hitbox templates generated by tools/gen_hitbox_templates.py from data/hitboxes.json.\n"
        "Each frame has padding around its 192x192 cell (thin grey rectangle) so boxes past the cell are fully shown.\n"
        "blue = implemented body, yellow = implemented hurtbox, magenta = implemented sword box (active frames only),\n"
        "grey dashed = previous boxes before the hitbox fixes, white cross = feet anchor.\n"
        "Frames are numbered from 1. *_template*.png are blank cells with the same guides.\n"
        "The downward sword reaches one tile below the feet, past the cell, so its art needs a separate slash effect.\n"
    )
    if "sheets" in frames:
        legend = (
            "Hitbox templates generated by tools/gen_hitbox_templates.py from data/hitboxes.json.\n"
            f"Walk cells: {owner['cell'][0]}x{owner['cell'][1]}, feet anchor {owner['feet_anchor_cell']}.\n"
            + (f"Slash cells: {owner['slash_cell'][0]}x{owner['slash_cell'][1]}, feet anchor {owner['slash_feet_anchor_cell']}.\n"
               if "slash_cell" in owner else "")
            + "The thin grey rectangle marks each sprite cell.\n"
            "blue = implemented body, yellow = implemented hurtbox, magenta = implemented sword box (active frames only),\n"
            "grey dashed = previous boxes before the hitbox fixes, white cross = feet anchor.\n"
            "Frames are numbered from 1. *_template*.png are blank cells with the same guides.\n"
            "The downward sword reaches one tile below the feet; its hitbox may extend beyond the current art.\n"
        )
    open(os.path.join(args.out, "README.txt"), "w").write(legend)


if __name__ == "__main__":
    main()
