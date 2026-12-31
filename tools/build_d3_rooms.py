#!/usr/bin/env python3
"""Write the 22 Dungeon 3 room scenes from docs/DUNGEON_3.md."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROOMS = ROOT / "rooms"

FLOOR = "res://art/dungeon_floor.png"
WALL = "res://art/wall_brick.png"


def vec(x, y):
    return "Vector2(%s, %s)" % (_num(x), _num(y))


def _num(n):
    if isinstance(n, float) and n == int(n):
        return str(int(n))
    return str(n)


class Room:
    def __init__(self, room_id):
        self.room_id = room_id
        self.ext = []
        self.shapes = []
        self.nodes = []
        self._ids = {}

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

    def door(self, name, x, y, rot, target, marker, facing, **extra):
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
        if extra.get("key"):
            lines.append("requires_small_key = true")
            lines.append('door_id = "%s"' % extra["key"])
            if extra.get("pair"):
                lines.append('paired_door_id = "%s"' % extra["pair"])
            lines.append('dungeon_id = "dungeon_3"')
        elif extra.get("boss"):
            item = self.res("Resource", "res://items/d3_boss_key.tres")
            lines.append('required_item = ExtResource("%s")' % item)
            lines.append('dungeon_id = "dungeon_3"')
        else:
            lines.append("show_sprite = false")
        if extra.get("flag"):
            lines.append('required_flag = "%s"' % extra["flag"])
            lines.append("show_sprite = true")
        self.nodes.append("\n".join(lines) + "\n")

    def marker(self, name, x, y):
        self.nodes.append(
            '[node name="%s" type="Marker2D" parent="."]\nposition = %s\n' % (name, vec(x, y))
        )

    def instance(self, name, path, x, y, props=None):
        eid = self.res("PackedScene", path)
        lines = [
            '[node name="%s" parent="." instance=ExtResource("%s")]' % (name, eid),
            "position = %s" % vec(x, y),
        ]
        if props:
            lines.extend(props)
        self.nodes.append("\n".join(lines) + "\n")

    def player(self, x, y):
        self.instance("Player", "res://player.tscn", x, y)

    def enemy(self, name, path, x, y):
        self.instance(name, path, x, y)

    def fight(self, fighter, doors, reward=""):
        script = self.res("Script", "res://fight_room.gd")
        door_list = ", ".join('NodePath("../%s")' % d for d in doors)
        lines = [
            '[node name="FightControl" type="Node" parent="."]',
            'script = ExtResource("%s")' % script,
            'fighter_path = NodePath("../%s")' % fighter,
            "door_paths = Array[NodePath]([%s])" % door_list,
        ]
        if reward:
            lines.append('reward_path = NodePath("../%s")' % reward)
        self.nodes.append("\n".join(lines) + "\n")

    def plates(self, plates, reward):
        script = self.res("Script", "res://plate_lock.gd")
        plate_list = ", ".join('NodePath("../%s")' % p for p in plates)
        self.nodes.append(
            '[node name="PlateLock" type="Node" parent="."]\n'
            'script = ExtResource("%s")\n'
            "plate_paths = Array[NodePath]([%s])\n"
            'reward_path = NodePath("../%s")\n' % (script, plate_list, reward)
        )

    def chest(self, name, x, y, item_path, check_id, hidden=False):
        item = self.res("Resource", item_path)
        self.instance(
            name,
            "res://chest.tscn",
            x,
            y,
            [
                'item = ExtResource("%s")' % item,
                'chest_id = "%s"' % check_id,
            ]
            + (["visible = false"] if hidden else []),
        )
        if hidden:
            self.nodes.append(
                '[node name="CollisionShape2D" parent="%s" index="0"]\n'
                "disabled = true\n" % name
            )

    def write(self, filename):
        room_script = self.res("Script", "res://room.gd")
        floor = self.res("Texture2D", FLOOR)
        ordered = []
        for kind, path, eid in self.ext:
            if path == "res://room.gd":
                ordered.insert(0, (kind, path, eid))
            elif path == FLOOR:
                ordered.insert(1 if ordered else 0, (kind, path, eid))
            else:
                ordered.append((kind, path, eid))
        load_steps = len(self.ext) + len(self.shapes) + 1
        out = ["[gd_scene load_steps=%d format=3]\n" % load_steps]
        for kind, path, eid in ordered:
            out.append('[ext_resource type="%s" path="%s" id="%s"]\n' % (kind, path, eid))
        out.append("\n")
        for sid, w, h in self.shapes:
            out.append('[sub_resource type="RectangleShape2D" id="%s"]\nsize = %s\n\n' % (sid, vec(w, h)))
        out.append('[node name="Room" type="Node2D"]\n')
        out.append('script = ExtResource("%s")\n' % room_script)
        out.append('room_id = "%s"\n' % self.room_id)
        out.append('dungeon_id = "dungeon_3"\n\n')
        out.append('[node name="Floor" type="TextureRect" parent="."]\n')
        out.append("texture_repeat = 2\n")
        out.append("offset_right = 320.0\n")
        out.append("offset_bottom = 180.0\n")
        out.append("mouse_filter = 2\n")
        out.append('texture = ExtResource("%s")\n' % floor)
        out.append("stretch_mode = 1\n\n")
        for node in self.nodes:
            out.append(node)
            out.append("\n")
        (ROOMS / filename).write_text("".join(out))


def split_h(room, side, open_door):
    y = 8 if side == "N" else 172
    tag = "North" if side == "N" else "South"
    if open_door:
        room.wall("Wall%sL" % tag, 72, y, 144, 16)
        room.wall("Wall%sR" % tag, 248, y, 144, 16)
    else:
        room.wall("Wall%s" % tag, 160, y, 320, 16)


def split_v(room, side, open_door):
    x = 8 if side == "W" else 312
    tag = "West" if side == "W" else "East"
    if open_door:
        room.wall("Wall%sT" % tag, x, 45, 16, 58)
        room.wall("Wall%sB" % tag, x, 135, 16, 58)
    else:
        room.wall("Wall%s" % tag, x, 90, 16, 148)


def pods(room, spots):
    for i, (x, y) in enumerate(spots):
        room.instance("Pod%s" % chr(ord("A") + i), "res://breakable_pod.tscn", x, y)


FILLER = "res://items/currency_shard.tres"
KEY = "res://items/d3_small_key.tres"
MAP = "res://items/d3_dungeon_map.tres"
WAY = "res://items/d3_wayfinder.tres"
FAN = "res://items/galeleaf_fan.tres"
BOSS = "res://items/d3_boss_key.tres"
HEART = "res://items/heart_container.tres"


def build():
    r = Room("d3_entrance")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorSouth", 160, 172, 3.141593, "res://overworld.tscn", "", (0, 1))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_guard_court.tscn", "FromEast", (-1, 0))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_wheel_terrace.tscn", "FromWest", (1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d3_gale_hub.tscn", "FromSouth", (0, -1))
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromEast", 260, 90)
    r.marker("FromWest", 60, 90)
    pods(r, [(48, 48), (272, 48)])
    r.player(160, 128)
    r.write("d3_entrance.tscn")

    r = Room("d3_guard_court")
    split_h(r, "N", True)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_entrance.tscn", "FromWest", (1, 0))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_map_alcove.tscn", "FromEast", (-1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d3_west_gallery.tscn", "FromSouth", (0, -1))
    r.marker("FromEast", 260, 90)
    r.marker("FromWest", 60, 90)
    r.marker("FromNorth", 160, 56)
    pods(r, [(48, 48), (272, 48), (48, 132), (272, 132)])
    r.chest("ChestKey", 160, 110, KEY, "d3_guard_key1")
    r.enemy("Barkguard", "res://barkguard.tscn", 160, 70)
    r.enemy("BeetleA", "res://beetle.tscn", 110, 110)
    r.enemy("BeetleB", "res://beetle.tscn", 210, 110)
    r.player(160, 90)
    r.write("d3_guard_court.tscn")

    r = Room("d3_map_alcove")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.wall("CorkTop", 96, 45, 16, 58)
    r.wall("CorkBottom", 96, 135, 16, 58)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_guard_court.tscn", "FromWest", (1, 0))
    r.marker("FromEast", 260, 90)
    r.instance(
        "EmberCurtain",
        "res://vine_curtain.tscn",
        96,
        90,
        ['flag_id = "d3_c2_emberseed_vines"', "width_tiles = 1", "height_tiles = 2"],
    )
    r.chest("ChestMap", 160, 70, MAP, "d3_map_dungeon_map")
    r.chest("ChestEmber", 48, 90, FILLER, "d3_c2_emberseed")
    r.enemy("Beetle", "res://beetle.tscn", 190, 110)
    r.player(230, 90)
    r.write("d3_map_alcove.tscn")

    r = Room("d3_wheel_terrace")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_entrance.tscn", "FromEast", (-1, 0))
    r.marker("FromWest", 48, 90)
    r.instance("Fog", "res://fog_bank.tscn", 176, 90, ['flag_id = "d3_wheel_fog"', "width_tiles = 2", "height_tiles = 4"])
    r.instance("Wheel", "res://wind_wheel.tscn", 200, 70, ['flag_id = "d3_wheel_terrace_wheel"'])
    r.instance("Gap", "res://thorn_gap.tscn", 248, 90, ["size = Vector2(32, 148)"])
    r.instance("Swing", "res://swing_anchor.tscn", 248, 90, ["near_landing = Vector2(-28, 0)", "far_landing = Vector2(28, 0)"])
    r.instance("VinePost", "res://c2_d3_vine_post.tscn", 248, 90)
    pods(r, [(48, 48)])
    r.chest("ChestNear", 56, 120, FILLER, "d3_wheel_optional")
    r.chest("ChestFar", 220, 120, FILLER, "d3_wheel_far_side")
    r.chest("ChestWhip", 280, 90, FILLER, "d3_c2_vinewhip")
    r.enemy("Gustwing", "res://gustwing.tscn", 120, 70)
    r.player(48, 90)
    r.write("d3_wheel_terrace.tscn")

    r = Room("d3_gale_hub")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d3_entrance.tscn", "FromNorth", (0, 1))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_west_gallery.tscn", "FromEast", (-1, 0))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_sail_walk.tscn", "FromWest", (1, 0))
    r.instance("Fog", "res://fog_bank.tscn", 292, 90, ['flag_id = "d3_hub_fog"', "width_tiles = 2", "height_tiles = 2"])
    r.marker("FromSouth", 160, 128)
    r.marker("FromWest", 60, 90)
    r.marker("FromEast", 260, 90)
    pods(r, [(48, 132)])
    r.enemy("Barkguard", "res://barkguard.tscn", 140, 70)
    r.enemy("Gustwing", "res://gustwing.tscn", 200, 80)
    r.player(160, 90)
    r.write("d3_gale_hub.tscn")

    r = Room("d3_west_gallery")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_gale_hub.tscn", "FromWest", (1, 0))
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d3_guard_court.tscn", "FromNorth", (0, 1))
    r.door(
        "DoorWest",
        8,
        90,
        -1.570796,
        "res://rooms/d3_wheel_nook.tscn",
        "FromEast",
        (-1, 0),
        flag="d3_nook_wheel",
    )
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d3_miniboss.tscn",
        "FromSouth",
        (0, -1),
        key="d3_lock_1",
        pair="d3_lock_1b",
    )
    r.instance("Wheel", "res://wind_wheel.tscn", 40, 70, ['flag_id = "d3_nook_wheel"'])
    r.marker("FromEast", 260, 90)
    r.marker("FromSouth", 160, 128)
    r.marker("FromWest", 44, 90)
    r.marker("FromNorth", 160, 56)
    r.enemy("Lashvine", "res://lashvine.tscn", 200, 70)
    r.enemy("Bat", "res://bat.tscn", 120, 110)
    r.player(200, 100)
    r.write("d3_west_gallery.tscn")

    r = Room("d3_miniboss")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d3_west_gallery.tscn",
        "FromNorth",
        (0, 1),
        key="d3_lock_1b",
        pair="d3_lock_1",
    )
    r.marker("FromSouth", 160, 128)
    pods(r, [(48, 130), (272, 130)])
    r.chest("ChestFan", 160, 112, FAN, "d3_miniboss_galeleaf_fan", hidden=True)
    r.enemy("Sentinel", "res://vane_sentinel.tscn", 160, 72)
    r.fight("Sentinel", ["DoorSouth"], "ChestFan")
    r.player(160, 128)
    r.write("d3_miniboss.tscn")

    r = Room("d3_wheel_nook")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door(
        "DoorEast",
        312,
        90,
        1.570796,
        "res://rooms/d3_west_gallery.tscn",
        "FromWest",
        (1, 0),
        flag="d3_nook_wheel",
    )
    r.instance("Wheel", "res://wind_wheel.tscn", 280, 70, ['flag_id = "d3_nook_wheel"'])
    r.marker("FromEast", 276, 90)
    pods(r, [(48, 48), (48, 132)])
    r.chest("ChestKey", 80, 90, KEY, "d3_wheelnook_key2")
    r.player(276, 90)
    r.write("d3_wheel_nook.tscn")

    r = Room("d3_sail_walk")
    split_h(r, "N", True)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_gale_hub.tscn", "FromEast", (-1, 0))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_wayfinder_loft.tscn", "FromWest", (1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d3_split_court.tscn", "FromSouth", (0, -1))
    r.instance("Fog", "res://fog_bank.tscn", 28, 90, ['flag_id = "d3_hub_fog"', "width_tiles = 2", "height_tiles = 2"])
    r.instance("Block", "res://light_block.tscn", 160, 90)
    r.marker("FromWest", 60, 90)
    r.marker("FromEast", 260, 90)
    r.marker("FromNorth", 160, 56)
    pods(r, [(48, 132)])
    r.chest("ChestKey", 160, 120, KEY, "d3_sail_key3")
    r.enemy("Barkguard", "res://barkguard.tscn", 120, 70)
    r.enemy("Gustwing", "res://gustwing.tscn", 210, 70)
    r.player(80, 90)
    r.write("d3_sail_walk.tscn")

    r = Room("d3_wayfinder_loft")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_sail_walk.tscn", "FromEast", (-1, 0))
    r.door(
        "DoorEast",
        312,
        90,
        1.570796,
        "res://rooms/d3_block_yard.tscn",
        "FromWest",
        (1, 0),
        flag="d3_gust_block",
    )
    r.instance(
        "GustBlock",
        "res://gust_block.tscn",
        292,
        90,
        ['flag_id = "d3_gust_block"', "required_from = Vector2(1, 0)", "cleared_position = Vector2(292, 48)"],
    )
    r.marker("FromWest", 60, 90)
    r.marker("FromEast", 260, 90)
    r.chest("ChestWay", 160, 90, WAY, "d3_wayfinder_wayfinder")
    r.enemy("Lashvine", "res://lashvine.tscn", 160, 60)
    r.player(60, 90)
    r.write("d3_wayfinder_loft.tscn")

    r = Room("d3_block_yard")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door(
        "DoorWest",
        8,
        90,
        -1.570796,
        "res://rooms/d3_wayfinder_loft.tscn",
        "FromEast",
        (-1, 0),
        flag="d3_gust_block",
    )
    r.instance(
        "GustBlock",
        "res://gust_block.tscn",
        28,
        90,
        ['flag_id = "d3_gust_block"', "required_from = Vector2(1, 0)", "cleared_position = Vector2(48, 90)"],
    )
    r.instance("Lane", "res://gust_lane.tscn", 180, 90, ["push_dir = Vector2(1, 0)", "size = Vector2(80, 24)"])
    r.marker("FromWest", 60, 90)
    pods(r, [(272, 48)])
    r.chest("ChestBonus", 250, 90, FILLER, "d3_blockyard_bonus")
    r.enemy("Husk", "res://rootbound_husk.tscn", 160, 70)
    r.enemy("Beetle", "res://beetle.tscn", 200, 120)
    r.player(60, 90)
    r.write("d3_block_yard.tscn")

    r = Room("d3_split_court")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d3_sail_walk.tscn", "FromNorth", (0, 1))
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d3_boss_key_loft.tscn",
        "FromSouth",
        (0, -1),
        key="d3_lock_2",
        pair="d3_lock_2b",
    )
    r.door(
        "DoorEast",
        312,
        90,
        1.570796,
        "res://rooms/d3_switch_terrace.tscn",
        "FromWest",
        (1, 0),
        key="d3_lock_3",
        pair="d3_lock_3b",
    )
    r.door(
        "DoorWest",
        8,
        90,
        -1.570796,
        "res://rooms/d3_vane_chamber.tscn",
        "FromEast",
        (-1, 0),
        flag="d3_vane_gate",
    )
    r.instance("Wheel", "res://wind_wheel.tscn", 40, 70, ['flag_id = "d3_vane_gate"'])
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromEast", 260, 90)
    r.marker("FromWest", 60, 90)
    pods(r, [(272, 132)])
    r.enemy("Barkguard", "res://barkguard.tscn", 140, 70)
    r.enemy("Lashvine", "res://lashvine.tscn", 200, 110)
    r.player(160, 90)
    r.write("d3_split_court.tscn")

    r = Room("d3_vane_chamber")
    split_h(r, "N", True)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door(
        "DoorEast",
        312,
        90,
        1.570796,
        "res://rooms/d3_split_court.tscn",
        "FromWest",
        (1, 0),
        flag="d3_vane_gate",
    )
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d3_boss_antechamber.tscn", "FromSouth", (0, -1))
    r.instance("Wheel", "res://wind_wheel.tscn", 280, 70, ['flag_id = "d3_vane_gate"'])
    r.instance(
        "VaneWheel",
        "res://wind_wheel.tscn",
        160,
        70,
        ['flag_id = "d3_vane_wheel"', 'game_switch = "vane"'],
    )
    r.marker("FromEast", 260, 90)
    r.marker("FromNorth", 160, 56)
    pods(r, [(48, 132)])
    r.chest("ChestBonus", 80, 90, FILLER, "d3_vane_bonus")
    r.enemy("Husk", "res://rootbound_husk.tscn", 120, 110)
    r.enemy("Lashvine", "res://lashvine.tscn", 200, 110)
    r.player(260, 90)
    r.write("d3_vane_chamber.tscn")

    r = Room("d3_boss_key_loft")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d3_split_court.tscn",
        "FromNorth",
        (0, 1),
        key="d3_lock_2b",
        pair="d3_lock_2",
    )
    r.instance("BlockA", "res://light_block.tscn", 100, 90)
    r.instance("BlockB", "res://light_block.tscn", 220, 90)
    r.instance("PlateA", "res://floor_plate.tscn", 120, 70)
    r.instance("PlateB", "res://floor_plate.tscn", 200, 70)
    r.instance("LiftWheel", "res://wind_wheel.tscn", 48, 40, ['flag_id = "d3_spire_lift"'])
    r.instance(
        "Lift",
        "res://wind_lift.tscn",
        48,
        56,
        [
            'target_scene_path = "res://rooms/d3_spire_loft.tscn"',
            'arrival_marker = "FromSouth"',
            "arrival_facing = Vector2(0, -1)",
            'wheel_flag = "d3_spire_lift"',
            "going_up = true",
        ],
    )
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 48, 72)
    pods(r, [(272, 132)])
    r.chest("ChestBoss", 160, 50, BOSS, "d3_bosskey_boss_key", hidden=True)
    r.plates(["PlateA", "PlateB"], "ChestBoss")
    r.enemy("Barkguard", "res://barkguard.tscn", 160, 110)
    r.enemy("Lashvine", "res://lashvine.tscn", 250, 110)
    r.player(160, 128)
    r.write("d3_boss_key_loft.tscn")

    r = Room("d3_switch_terrace")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door(
        "DoorWest",
        8,
        90,
        -1.570796,
        "res://rooms/d3_split_court.tscn",
        "FromEast",
        (-1, 0),
        key="d3_lock_3b",
        pair="d3_lock_3",
    )
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_lookout.tscn", "FromWest", (1, 0))
    r.instance(
        "GaleSwitch",
        "res://wind_wheel.tscn",
        160,
        70,
        ['flag_id = "d3_gale_switch"', 'game_switch = "gale"'],
    )
    r.instance("LiftWheel", "res://wind_wheel.tscn", 160, 40, ['flag_id = "d3_high_lift"'])
    r.instance(
        "Lift",
        "res://wind_lift.tscn",
        160,
        28,
        [
            'target_scene_path = "res://rooms/d3_high_terrace.tscn"',
            'arrival_marker = "FromSouth"',
            "arrival_facing = Vector2(0, -1)",
            'wheel_flag = "d3_high_lift"',
            "going_up = true",
        ],
    )
    r.marker("FromWest", 48, 90)
    r.marker("FromEast", 260, 90)
    r.marker("FromNorth", 160, 48)
    pods(r, [(48, 132)])
    r.enemy("Husk", "res://rootbound_husk.tscn", 120, 110)
    r.enemy("Gustwing", "res://gustwing.tscn", 210, 80)
    r.player(48, 90)
    r.write("d3_switch_terrace.tscn")

    r = Room("d3_lookout")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_switch_terrace.tscn", "FromEast", (-1, 0))
    r.marker("FromWest", 48, 90)
    r.chest("ChestBonus", 200, 90, FILLER, "d3_lookout_bonus")
    r.enemy("Gustwing", "res://gustwing.tscn", 160, 70)
    r.player(48, 90)
    r.write("d3_lookout.tscn")

    r = Room("d3_west_loft")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_boss_antechamber.tscn", "FromWest", (1, 0))
    r.marker("FromEast", 260, 90)
    pods(r, [(48, 48)])
    r.enemy("Lashvine", "res://lashvine.tscn", 160, 90)
    r.player(260, 90)
    r.write("d3_west_loft.tscn")

    r = Room("d3_high_terrace")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d3_cloud_loft.tscn", "FromWest", (1, 0))
    r.instance(
        "Lift",
        "res://wind_lift.tscn",
        160,
        150,
        [
            'target_scene_path = "res://rooms/d3_switch_terrace.tscn"',
            'arrival_marker = "FromNorth"',
            "arrival_facing = Vector2(0, 1)",
            'wheel_flag = "d3_high_lift"',
            "going_up = false",
        ],
    )
    r.marker("FromSouth", 160, 128)
    r.marker("FromEast", 260, 90)
    r.chest("ChestBonus", 80, 90, FILLER, "d3_high_bonus")
    r.enemy("Husk", "res://rootbound_husk.tscn", 180, 80)
    r.player(160, 128)
    r.write("d3_high_terrace.tscn")

    r = Room("d3_cloud_loft")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_high_terrace.tscn", "FromEast", (-1, 0))
    r.marker("FromWest", 48, 90)
    r.instance("Pool", "res://c2_d3_deep_pool.tscn", 220, 90)
    r.chest("ChestPearl", 220, 90, FILLER, "d3_c2_tidepearl")
    r.enemy("Gustwing", "res://gustwing.tscn", 140, 70)
    r.player(48, 90)
    r.write("d3_cloud_loft.tscn")

    r = Room("d3_spire_loft")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.instance(
        "Lift",
        "res://wind_lift.tscn",
        48,
        150,
        [
            'target_scene_path = "res://rooms/d3_boss_key_loft.tscn"',
            'arrival_marker = "FromNorth"',
            "arrival_facing = Vector2(0, 1)",
            'wheel_flag = "d3_spire_lift"',
            "going_up = false",
        ],
    )
    r.instance("Shutter", "res://c2_d3_wood_shutter.tscn", 220, 70)
    r.marker("FromSouth", 48, 128)
    r.chest("ChestBow", 250, 70, FILLER, "d3_c2_thornbloom")
    r.enemy("Lashvine", "res://lashvine.tscn", 160, 90)
    r.player(48, 128)
    r.write("d3_spire_loft.tscn")

    r = Room("d3_boss_antechamber")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d3_vane_chamber.tscn", "FromNorth", (0, 1))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d3_west_loft.tscn", "FromEast", (-1, 0))
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d3_boss_room.tscn",
        "FromSouth",
        (0, -1),
        boss=True,
    )
    r.wall("BridgeBlock", 160, 70, 48, 16)
    r.instance("Bridge", "res://wind_bridge.tscn", 160, 70, ['block_path = NodePath("../BridgeBlock/CollisionShape2D")'])
    r.instance("Seal", "res://wind_seal.tscn", 160, 40)
    # Permanent sides keep the player on the central route through both gates.
    r.wall("BridgeGapL", 76, 70, 120, 16)
    r.wall("BridgeGapR", 244, 70, 120, 16)
    r.wall("SealWallL", 80, 40, 128, 16)
    r.wall("SealWallR", 240, 40, 128, 16)
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromWest", 60, 90)
    pods(r, [(48, 132), (272, 132)])
    r.player(160, 128)
    r.write("d3_boss_antechamber.tscn")

    r = Room("d3_boss_room")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d3_boss_antechamber.tscn",
        "FromNorth",
        (0, 1),
        boss=True,
    )
    r.instance("WheelWest", "res://wind_wheel.tscn", 56, 70, ['flag_id = "d3_boss_wheel_w"'])
    r.instance("WheelEast", "res://wind_wheel.tscn", 264, 70, ['flag_id = "d3_boss_wheel_e"'])
    r.instance("LaneA", "res://gust_lane.tscn", 160, 100, ["push_dir = Vector2(1, 0)", "size = Vector2(96, 16)"])
    r.instance("LaneB", "res://gust_lane.tscn", 160, 120, ["push_dir = Vector2(-1, 0)", "size = Vector2(96, 16)"])
    r.marker("FromSouth", 160, 128)
    r.chest("ChestHeart", 160, 140, HEART, "d3_boss_heart", hidden=True)
    r.enemy("Roc", "res://stormcrown_roc.tscn", 160, 56)
    r.fight("Roc", ["DoorSouth"], "ChestHeart")
    r.player(160, 128)
    r.write("d3_boss_room.tscn")


if __name__ == "__main__":
    build()
    print("wrote 22 Dungeon 3 rooms")
