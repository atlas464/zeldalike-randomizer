#!/usr/bin/env python3
"""Draw hitbox templates for the art handoff (docs/HITBOXES.md, art handoff).

Reads data/hitboxes.json (the draft source of truth) and the hero frames json,
and writes, for each hero animation:
  - <anim>_boxes.png        every frame's 192x192 cell with its boxes outlined
  - <anim>_boxes_4x.png     the same, scaled 4x nearest-neighbour for viewing
  - <anim>_template.png     blank cells with the same boxes and a feet cross,
                            for drawing new frames to the boxes
Colours come from the json. Solid outline = current build, cyan = proposed.
Usage: python3 tools/gen_hitbox_templates.py [--out docs/art/hitboxes]
"""
import argparse
import json
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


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


def frame_boxes(owner, anim_name, anim, i):
    """Return list of (box, colour_key, dashed) for frame i."""
    out = []
    cur = owner.get("current", {})
    prop = owner.get("proposed", {})
    if cur.get("body"):
        out.append((cur["body"], "body", False))
    if prop.get("body"):
        out.append((prop["body"], "proposed", True))
    if prop.get("hurtbox"):
        out.append((prop["hurtbox"], "hurtbox", True))
    if "current" in anim:
        if i in anim["current"].get("active_frames", []):
            out.append((anim["current"]["attack"], "attack", False))
    pframes = anim.get("proposed", {}).get("frames", [])
    for f in pframes:
        if f["i"] == i and f.get("attack"):
            out.append((f["attack"], "proposed", True))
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
    cw, ch = owner["cell"]
    ax, ay = owner["feet_anchor_cell"]
    colours = {k: hexcol(v) for k, v in data["colors"].items()}
    os.makedirs(args.out, exist_ok=True)

    anims = owner["animations"]
    for name, anim in anims.items():
        src = anim.get("mirror_of", name)
        if src not in frames["animations"]:
            continue
        cells = frames["animations"][src]["frames"]
        mirror = "mirror_of" in anim
        strip = Image.new("RGBA", (cw * len(cells), ch), (24, 22, 32, 255))
        template = Image.new("RGBA", (cw * len(cells), ch), (0, 0, 0, 0))
        ref = anims[src] if mirror else anim
        for n, cell in enumerate(cells):
            img = sheet.crop((cell["x"], cell["y"], cell["x"] + cw, cell["y"] + ch))
            if mirror:
                img = img.transpose(Image.FLIP_LEFT_RIGHT)
            strip.paste(img, (n * cw, 0), img)
            for target in (strip, template):
                d = ImageDraw.Draw(target)
                ox = n * cw
                d.rectangle([ox, 0, ox + cw - 1, ch - 1], outline=(90, 90, 110, 255))
                for box, key, dashed in frame_boxes(owner, name, ref, cell["index"]):
                    b = dict(box)
                    if mirror:
                        b["offset"] = [-box["offset"][0], box["offset"][1]]
                    draw_box(d, ox + ax, ay, b, colours[key], 2, dashed)
                fx, fy = ox + ax, ay
                d.line([fx - 6, fy, fx + 6, fy], fill=colours["anchor"], width=1)
                d.line([fx, fy - 6, fx, fy + 6], fill=colours["anchor"], width=1)
                d.text((ox + 4, 4), f"{name} f{cell['index'] + 1} {cell['duration_ms']}ms", fill=(255, 255, 255, 255))
        strip.save(os.path.join(args.out, f"{name}_boxes.png"))
        strip.resize((strip.width * 4, strip.height * 4), Image.NEAREST).save(os.path.join(args.out, f"{name}_boxes_4x.png"))
        template.save(os.path.join(args.out, f"{name}_template.png"))
        template.resize((template.width * 4, template.height * 4), Image.NEAREST).save(os.path.join(args.out, f"{name}_template_4x.png"))
        print("wrote", name)
    legend = (
        "Hitbox templates generated by tools/gen_hitbox_templates.py from data/hitboxes.json.\n"
        "blue solid = current body, magenta solid = current sword box (drawn only on active frames),\n"
        "cyan dashed = proposed body / sword box, yellow dashed = proposed hurtbox, white cross = feet anchor.\n"
        "Frames are numbered from 1. *_template*.png are blank cells with the same guides.\n"
    )
    open(os.path.join(args.out, "README.txt"), "w").write(legend)


if __name__ == "__main__":
    main()
