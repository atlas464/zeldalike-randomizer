#!/usr/bin/env python3
"""Write one-screen dungeon room scenes from a layout dictionary."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROOMS = ROOT / "rooms"

FLOOR = "res://art/dungeon_floor.png"
WALL = "res://art/wall_brick.png"

DOOR_POSE = {
    "N": (160, 8, 0.0, "FromSouth", (0, -1)),
    "S": (160, 172, 3.141593, "FromNorth", (0, 1)),
    "W": (8, 90, -1.570796, "FromEast", (-1, 0)),
    "E": (312, 90, 1.570796, "FromWest", (1, 0)),
}
ARRIVE = {
    "N": (160, 56),
    "S": (160, 128),
    "W": (60, 90),
    "E": (260, 90),
}
OPPOSITE = {"N": "S", "S": "N", "E": "W", "W": "E"}


def vec(x, y):
    return "Vector2(%s, %s)" % (_num(x), _num(y))


def _num(n):
    if isinstance(n, float) and n == int(n):
        return str(int(n))
    return str(n)


class Room:
    def __init__(self, room_id: str, dungeon_id: str):
        self.room_id = room_id
        self.dungeon_id = dungeon_id
        self.ext = []
        self.shapes = []
        self.nodes = []
        self._ids = {}
        self.open_dirs = set()

    def res(self, kind, path):
        if path in self._ids:
            return self._ids[path]
        eid = "ext_%d" % (len(self.ext) + 1)
        self.ext.append((kind, path, eid))
        self._ids[path] = eid
        return eid

    def shape(self, name, w, h):
        sid = "shape_%s" % name
        self.shapes.append((sid, w, h))
        return sid

    def wall(self, name, x, y, w, h):
        sid = self.shape(name, w, h)
        wall_tex = self.res("Texture2D", WALL)
        self.nodes.append(
            '[node name="%s" type="StaticBody2D" parent="."]\n'
            "position = %s\n"
            "collision_layer = 1\n"
            "collision_mask = 0\n" % (name, vec(x, y))
        )
        self.nodes.append(
            '[node name="CollisionShape2D" type="CollisionShape2D" parent="%s"]\n'
            'shape = SubResource("%s")\n' % (name, sid)
        )
        self.nodes.append(
            '[node name="Sprite" type="TextureRect" parent="%s"]\n'
            "texture_repeat = 2\n"
            "offset_left = %s\n"
            "offset_top = %s\n"
            "offset_right = %s\n"
            "offset_bottom = %s\n"
            "mouse_filter = 2\n"
            'texture = ExtResource("%s")\n'
            "stretch_mode = 1\n"
            % (name, _num(-w / 2), _num(-h / 2), _num(w / 2), _num(h / 2), wall_tex)
        )

    def walls_for(self, dirs):
        if "N" in dirs:
            self.wall("WallNorthL", 72, 8, 144, 16)
            self.wall("WallNorthR", 248, 8, 144, 16)
        else:
            self.wall("WallNorth", 160, 8, 320, 16)
        if "S" in dirs:
            self.wall("WallSouthL", 72, 172, 144, 16)
            self.wall("WallSouthR", 248, 172, 144, 16)
        else:
            self.wall("WallSouth", 160, 172, 320, 16)
        if "W" in dirs:
            self.wall("WallWestT", 8, 45, 16, 58)
            self.wall("WallWestB", 8, 135, 16, 58)
        else:
            self.wall("WallWest", 8, 90, 16, 148)
        if "E" in dirs:
            self.wall("WallEastT", 312, 45, 16, 58)
            self.wall("WallEastB", 312, 135, 16, 58)
        else:
            self.wall("WallEast", 312, 90, 16, 148)

    def door(self, direction, target, marker, facing, **extra):
        self.open_dirs.add(direction)
        x, y, rot, _default_marker, _default_facing = DOOR_POSE[direction]
        self.door_at(
            "Door%s" % {"N": "North", "S": "South", "W": "West", "E": "East"}[direction],
            x,
            y,
            rot,
            target,
            marker,
            facing,
            **extra,
        )

    def door_at(self, name, x, y, rot, target, marker, facing, **extra):
        door = self.res("PackedScene", "res://door.tscn")
        lines = [
            '[node name="%s" parent="." instance=ExtResource("%s")]' % (name, door),
            "position = %s" % vec(x, y),
        ]
        if rot:
            lines.append("rotation = %s" % rot)
        lines.append('target_scene_path = "%s"' % target)
        lines.append('arrival_marker = "%s"' % marker)
        lines.append("arrival_facing = %s" % vec(*facing))
        if "show_sprite" not in extra:
            lines.append("show_sprite = false")
        for key, value in extra.items():
            lines.append("%s = %s" % (key, self.fmt(value, key=key)))
        self.nodes.append("\n".join(lines) + "\n")

    def marker(self, name, x, y):
        self.nodes.append(
            '[node name="%s" type="Marker2D" parent="."]\nposition = %s\n' % (name, vec(x, y))
        )

    def instance(self, name, path, x, y, **extra):
        eid = self.res("PackedScene", path)
        lines = [
            '[node name="%s" parent="." instance=ExtResource("%s")]' % (name, eid),
            "position = %s" % vec(x, y),
        ]
        for key, value in extra.items():
            lines.append("%s = %s" % (key, self.fmt(value, node_paths=key in ("braziers",), key=key)))
        self.nodes.append("\n".join(lines) + "\n")

    def node(self, name, type_name, script_path, **extra):
        eid = self.res("Script", script_path)
        lines = [
            '[node name="%s" type="%s" parent="."]' % (name, type_name),
            'script = ExtResource("%s")' % eid,
        ]
        for key, value in extra.items():
            lines.append("%s = %s" % (key, self.fmt(value, node_paths=key.endswith("_paths"), key=key)))
        self.nodes.append("\n".join(lines) + "\n")

    def fmt(self, value, node_paths=False, key=""):
        if isinstance(value, bool):
            return "true" if value else "false"
        if isinstance(value, (int, float)):
            return _num(value)
        if isinstance(value, str):
            if value.startswith("ExtResource") or value.startswith("NodePath") or value.startswith("Vector2"):
                return value
            if value.startswith("res://") and key == "required_item":
                return 'ExtResource("%s")' % self.res("Resource", value)
            return '"%s"' % value
        if isinstance(value, (list, tuple)) and len(value) == 2 and all(isinstance(v, (int, float)) for v in value):
            return vec(value[0], value[1])
        if isinstance(value, (list, tuple)):
            inner = ", ".join('NodePath("%s")' % item for item in value)
            return "Array[NodePath]([%s])" % inner
        return str(value)

    def hide_chest(self, name):
        # Fold the hidden flag onto the instance node written just above.
        if self.nodes:
            self.nodes[-1] = self.nodes[-1].rstrip() + "\nvisible = false\n"
        self.nodes.append(
            '[node name="CollisionShape2D" parent="%s" index="0"]\ndisabled = true\n' % name
        )

    def write(self, path: Path):
        floor = self.res("Texture2D", FLOOR)
        self.res("Script", "res://room.gd")
        self.res("PackedScene", "res://player.tscn")
        load_steps = len(self.ext) + len(self.shapes) + 1
        lines = ["[gd_scene load_steps=%d format=3]\n" % load_steps]
        # room script first for readability
        ordered = []
        room_script = None
        for kind, res_path, eid in self.ext:
            if res_path == "res://room.gd":
                room_script = (kind, res_path, eid)
            else:
                ordered.append((kind, res_path, eid))
        if room_script:
            ordered.insert(0, room_script)
        for kind, res_path, eid in ordered:
            lines.append('[ext_resource type="%s" path="%s" id="%s"]\n' % (kind, res_path, eid))
        lines.append("\n")
        for sid, w, h in self.shapes:
            lines.append('[sub_resource type="RectangleShape2D" id="%s"]\n' % sid)
            lines.append("size = Vector2(%s, %s)\n\n" % (_num(w), _num(h)))
        script_id = self._ids["res://room.gd"]
        player_id = self._ids["res://player.tscn"]
        lines.append('[node name="Room" type="Node2D"]\n')
        lines.append('script = ExtResource("%s")\n' % script_id)
        lines.append('room_id = "%s"\n' % self.room_id)
        if self.dungeon_id != "dungeon_1":
            lines.append('dungeon_id = "%s"\n' % self.dungeon_id)
        lines.append("\n")
        lines.append('[node name="Floor" type="TextureRect" parent="."]\n')
        lines.append("texture_repeat = 2\n")
        lines.append("offset_right = 320.0\n")
        lines.append("offset_bottom = 180.0\n")
        lines.append("mouse_filter = 2\n")
        lines.append('texture = ExtResource("%s")\n' % floor)
        lines.append("stretch_mode = 1\n\n")
        for block in self.nodes:
            lines.append(block)
            if not block.endswith("\n"):
                lines.append("\n")
            lines.append("\n")
        lines.append('[node name="Player" parent="." instance=ExtResource("%s")]\n' % player_id)
        lines.append("position = Vector2(160, 128)\n")
        path.write_text("".join(lines), encoding="utf-8")


def room_path(room_id: str) -> str:
    return "res://rooms/%s.tscn" % room_id


def add_standard_markers(room: Room, dirs):
    for direction in dirs:
        x, y = ARRIVE[direction]
        room.marker("From%s" % {"N": "North", "S": "South", "W": "West", "E": "East"}[direction], x, y)


def build_from_spec(spec: dict):
    room = Room(spec["id"], spec["dungeon_id"])
    doors = spec.get("doors", {})
    dirs = list(doors.keys())
    extra_open = spec.get("open_dirs", [])
    for direction in extra_open:
        if direction not in dirs:
            dirs.append(direction)
    room.walls_for(set(dirs))
    # floor already written later; doors after walls in nodes list currently
    # walls_for already appended. Good.

    for direction, info in doors.items():
        extra = dict(info.get("extra", {}))
        if info.get("item"):
            extra["required_item"] = 'ExtResource("%s")' % room.res("Resource", info["item"])
        if info.get("lock"):
            extra["requires_small_key"] = True
            extra["door_id"] = info.get("door_id", "")
            extra["paired_door_id"] = info.get("paired", "")
            extra["dungeon_id"] = spec["dungeon_id"]
            extra["show_sprite"] = True
        if info.get("boss") or info.get("item"):
            extra["show_sprite"] = True
        if info.get("boss"):
            extra["required_item"] = 'ExtResource("%s")' % room.res("Resource", info["item"])
            extra["dungeon_id"] = spec["dungeon_id"]
        marker = info.get("marker") or DOOR_POSE[direction][3]
        facing = info.get("facing") or DOOR_POSE[direction][4]
        room.door(direction, info["target"], marker, facing, **extra)

    for extra_door in spec.get("extra_doors", []):
        extra = dict(extra_door.get("extra", {}))
        if extra_door.get("item"):
            extra["required_item"] = 'ExtResource("%s")' % room.res("Resource", extra_door["item"])
            extra["show_sprite"] = True
        if extra_door.get("lock"):
            extra["requires_small_key"] = True
            extra["door_id"] = extra_door.get("door_id", "")
            extra["paired_door_id"] = extra_door.get("paired", "")
            extra["dungeon_id"] = spec["dungeon_id"]
            extra["show_sprite"] = True
        if extra_door.get("boss"):
            extra["required_item"] = 'ExtResource("%s")' % room.res("Resource", extra_door["item"])
            extra["dungeon_id"] = spec["dungeon_id"]
            extra["show_sprite"] = True
        room.door_at(
            extra_door.get("name", "DoorExtra"),
            extra_door.get("x", 160),
            extra_door.get("y", 40),
            extra_door.get("rot", 0.0),
            extra_door["target"],
            extra_door.get("marker", "FromSouth"),
            extra_door.get("facing", (0, -1)),
            **extra,
        )

    add_standard_markers(room, dirs)
    for name, pos in spec.get("markers", {}).items():
        room.marker(name, pos[0], pos[1])

    for prop in spec.get("props", []):
        extra = dict(prop.get("extra", {}))
        room.instance(prop["name"], prop["path"], prop["x"], prop["y"], **extra)
        if prop.get("hidden"):
            room.hide_chest(prop["name"])
        if prop.get("block"):
            room.nodes.append(
                '[node name="CollisionShape2D" parent="%s"]\ndisabled = false\n' % prop["name"]
            )

    for extra_node in spec.get("nodes", []):
        room.node(
            extra_node["name"],
            extra_node.get("type", "Node"),
            extra_node["script"],
            **extra_node.get("extra", {}),
        )

    out = ROOMS / ("%s.tscn" % spec["id"])
    room.write(out)
    return out


def write_all(specs):
    written = []
    for spec in specs:
        written.append(str(build_from_spec(spec)))
    return written
