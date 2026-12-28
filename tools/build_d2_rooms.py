#!/usr/bin/env python3
"""Write the 18 Hanging Canopy room scenes. Layout only; enemies and chests land later."""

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
            lines.append('dungeon_id = "dungeon_2"')
        elif extra.get("boss"):
            item = self.res("Resource", "res://items/d2_boss_key.tres")
            lines.append('required_item = ExtResource("%s")' % item)
            lines.append('dungeon_id = "dungeon_2"')
        else:
            lines.append("show_sprite = false")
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
        # room.gd and floor were added after other resources; keep them first for readability.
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
        out.append('dungeon_id = "dungeon_2"\n\n')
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
    """North or south wall. open_door leaves a 32px gap in the middle."""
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


def gap(room, name, x, y, w, h):
    room.instance(
        name,
        "res://thorn_gap.tscn",
        x,
        y,
        ["size = %s" % vec(w, h)],
    )


def swing(room, name, x, y, near, far, timed=False):
    props = [
        "near_landing = %s" % vec(*near),
        "far_landing = %s" % vec(*far),
    ]
    if timed:
        props.append("timed = true")
    room.instance(name, "res://swing_anchor.tscn", x, y, props)


def build():
    # Entrance (1,0). South sealed; overworld link is not built.
    r = Room("d2_entrance")
    split_h(r, "N", True)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_root_guard.tscn", "FromEast", (-1, 0))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_branch_ledge.tscn", "FromWest", (1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d2_canopy_hub.tscn", "FromSouth", (0, -1))
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromEast", 260, 90)
    r.marker("FromWest", 60, 90)
    pods(r, [(48, 48), (272, 48)])
    r.player(160, 128)
    r.write("d2_entrance.tscn")

    # Root Guard (0,0)
    r = Room("d2_root_guard")
    split_h(r, "N", True)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_entrance.tscn", "FromWest", (1, 0))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_map_alcove.tscn", "FromEast", (-1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d2_west_walkway.tscn", "FromSouth", (0, -1))
    r.marker("FromEast", 260, 90)
    r.marker("FromWest", 60, 90)
    r.marker("FromNorth", 160, 56)
    pods(r, [(48, 48), (272, 48), (48, 132), (272, 132)])
    r.chest("ChestKey", 160, 110, "res://items/d2_small_key.tres", "d2_guard_key1")
    r.enemy("BeetleA", "res://beetle.tscn", 120, 70)
    r.enemy("BeetleB", "res://beetle.tscn", 200, 110)
    r.enemy("Bat", "res://bat.tscn", 160, 50)
    r.player(160, 90)
    r.write("d2_root_guard.tscn")

    # Map Alcove (-1,0). Emberseed curtain blocks the west pocket.
    r = Room("d2_map_alcove")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.wall("CorkTop", 96, 45, 16, 58)
    r.wall("CorkBottom", 96, 135, 16, 58)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_root_guard.tscn", "FromWest", (1, 0))
    r.marker("FromEast", 260, 90)
    r.instance(
        "EmberCurtain",
        "res://vine_curtain.tscn",
        96,
        90,
        ['flag_id = "d2_c2_emberseed_vines"', "width_tiles = 1", "height_tiles = 2"],
    )
    r.chest("ChestMap", 160, 70, "res://items/d2_dungeon_map.tres", "d2_map_dungeon_map")
    r.chest("ChestEmber", 48, 90, "res://items/currency_shard.tres", "d2_c2_emberseed")
    r.enemy("Beetle", "res://beetle.tscn", 190, 110)
    r.player(230, 90)
    r.write("d2_map_alcove.tscn")

    # Branch Ledge (2,0). Gap and swing preview; far ledge behind Vine Whip.
    r = Room("d2_branch_ledge")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_entrance.tscn", "FromEast", (-1, 0))
    r.marker("FromWest", 48, 90)
    gap(r, "Gap", 176, 90, 48, 148)
    swing(r, "Swing", 176, 90, (-40, 0), (40, 0))
    pods(r, [(48, 48)])
    r.chest("ChestNear", 56, 56, "res://items/currency_shard.tres", "d2_branch_optional")
    r.chest("ChestFar", 250, 56, "res://items/currency_shard.tres", "d2_branch_far_ledge")
    r.enemy("Lashvine", "res://lashvine.tscn", 250, 90)
    r.player(48, 90)
    r.write("d2_branch_ledge.tscn")

    # Canopy Hub (1,1). East door behind a Vine Whip swing.
    r = Room("d2_canopy_hub")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d2_entrance.tscn", "FromNorth", (0, 1))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_west_walkway.tscn", "FromEast", (-1, 0))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d2_upper_hall.tscn", "FromSouth", (0, -1))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_bridge_walk.tscn", "FromWest", (1, 0))
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromWest", 60, 90)
    r.marker("FromEast", 276, 90)
    gap(r, "EastGap", 248, 90, 32, 148)
    swing(r, "EastSwing", 248, 90, (-32, 0), (28, 0))
    pods(r, [(48, 132)])
    r.chest("ChestHub", 80, 70, "res://items/currency_shard.tres", "d2_hub_optional")
    r.enemy("Barkguard", "res://barkguard.tscn", 140, 70)
    r.enemy("Beetle", "res://beetle.tscn", 180, 120)
    r.player(160, 90)
    r.write("d2_canopy_hub.tscn")

    # West Walkway (0,1). West swing, north Lock 1, Galeleaf fog alcove.
    r = Room("d2_west_walkway")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.wall("FogCorkS", 248, 52, 80, 16)
    r.wall("FogCorkW", 208, 32, 16, 40)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_canopy_hub.tscn", "FromWest", (1, 0))
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d2_root_guard.tscn", "FromNorth", (0, 1))
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_swing_nook.tscn", "FromEast", (-1, 0))
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d2_miniboss.tscn",
        "FromSouth",
        (0, -1),
        key="d2_lock_1",
    )
    r.marker("FromEast", 260, 90)
    r.marker("FromSouth", 160, 128)
    r.marker("FromWest", 44, 90)
    r.marker("FromNorth", 160, 56)
    gap(r, "WestGap", 72, 90, 32, 148)
    swing(r, "WestSwing", 72, 90, (32, 0), (-28, 0))
    r.chest("ChestFog", 260, 28, "res://items/currency_shard.tres", "d2_c2_galeleaf")
    r.instance("FogAlcove", "res://c2_canopy_fog.tscn", 248, 32)
    r.enemy("Bat", "res://bat.tscn", 200, 60)
    r.enemy("Beetle", "res://beetle.tscn", 220, 120)
    r.player(200, 100)
    r.write("d2_west_walkway.tscn")

    # Mini-boss (0,2). Fight seal and Snapper land in the enemy batch.
    r = Room("d2_miniboss")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d2_west_walkway.tscn",
        "FromNorth",
        (0, 1),
        key="d2_lock_1",
    )
    r.marker("FromSouth", 160, 128)
    pods(r, [(48, 130), (272, 130)])
    r.chest("ChestWhip", 160, 112, "res://items/vine_whip.tres", "d2_miniboss_vine_whip", hidden=True)
    r.enemy("Snapper", "res://canopy_snapper.tscn", 160, 72)
    r.fight("Snapper", ["DoorSouth"], "ChestWhip")
    r.player(160, 128)
    r.write("d2_miniboss.tscn")

    # Swing Nook (-1,1). Safe intro: one short gap.
    r = Room("d2_swing_nook")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_west_walkway.tscn", "FromWest", (1, 0))
    r.marker("FromEast", 276, 90)
    gap(r, "Gap", 248, 90, 32, 148)
    swing(r, "Swing", 248, 90, (-32, 0), (28, 0))
    pods(r, [(48, 48), (48, 132)])
    r.chest("ChestKey", 80, 90, "res://items/d2_small_key.tres", "d2_swingnook_key2")
    r.player(276, 90)
    r.write("d2_swing_nook.tscn")

    # Upper Hall (1,2)
    r = Room("d2_upper_hall")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d2_canopy_hub.tscn", "FromNorth", (0, 1))
    r.door("DoorNorth", 160, 8, 0, "res://rooms/d2_boss_antechamber.tscn", "FromSouth", (0, -1))
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    pods(r, [(48, 48)])
    r.enemy("Barkguard", "res://barkguard.tscn", 160, 80)
    r.player(160, 90)
    r.write("d2_upper_hall.tscn")

    # Bridge Walk (2,1). Two-branch chain; Key 3 platform is the east side.
    r = Room("d2_bridge_walk")
    r.wall("WallNorthL", 100, 8, 200, 16)
    r.wall("WallNorthR", 276, 8, 72, 16)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", True)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_canopy_hub.tscn", "FromEast", (-1, 0))
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_wayfinder_perch.tscn", "FromWest", (1, 0))
    r.door("DoorNorth", 230, 8, 0, "res://rooms/d2_split_landing.tscn", "FromSouth", (0, -1))
    r.marker("FromWest", 44, 90)
    r.marker("FromEast", 260, 90)
    r.marker("FromNorth", 230, 56)
    gap(r, "GapA", 88, 90, 32, 148)
    gap(r, "GapB", 168, 90, 32, 148)
    swing(r, "SwingA", 88, 90, (-28, 0), (28, 0))
    swing(r, "SwingB", 168, 90, (-28, 0), (32, 0))
    pods(r, [(260, 132)])
    r.chest("ChestKey", 250, 90, "res://items/d2_small_key.tres", "d2_bridge_key3")
    r.enemy("Barkguard", "res://barkguard.tscn", 128, 70)
    r.enemy("Lashvine", "res://lashvine.tscn", 128, 120)
    r.player(44, 90)
    r.write("d2_bridge_walk.tscn")

    # Wayfinder Perch (3,1)
    r = Room("d2_wayfinder_perch")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_bridge_walk.tscn", "FromEast", (-1, 0))
    r.marker("FromWest", 60, 90)
    r.chest("ChestWayfinder", 200, 56, "res://items/d2_wayfinder.tres", "d2_wayfinder_wayfinder")
    r.enemy("Lashvine", "res://lashvine.tscn", 200, 90)
    r.player(60, 90)
    r.write("d2_wayfinder_perch.tscn")

    # Split Landing (2,2). Lock 2 north, Lock 3 east.
    r = Room("d2_split_landing")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d2_bridge_walk.tscn", "FromNorth", (0, 1))
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d2_boss_key_loft.tscn",
        "FromSouth",
        (0, -1),
        key="d2_lock_2",
    )
    r.door(
        "DoorEast",
        312,
        90,
        1.570796,
        "res://rooms/d2_switch_bough.tscn",
        "FromWest",
        (1, 0),
        key="d2_lock_3",
    )
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 56)
    r.marker("FromEast", 260, 90)
    pods(r, [(48, 132)])
    r.enemy("Barkguard", "res://barkguard.tscn", 140, 80)
    r.enemy("Bat", "res://bat.tscn", 200, 60)
    r.player(160, 90)
    r.write("d2_split_landing.tscn")

    # Boss Key Loft (2,3). Timed branch, west one-way slide.
    r = Room("d2_boss_key_loft")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d2_split_landing.tscn",
        "FromNorth",
        (0, 1),
        key="d2_lock_2",
    )
    r.marker("FromSouth", 160, 128)
    gap(r, "Gap", 160, 78, 288, 40)
    swing(r, "TimedSwing", 160, 78, (0, 36), (0, -32), timed=True)
    r.instance(
        "VineSlide",
        "res://vine_slide.tscn",
        28,
        128,
        [
            "slide_direction = Vector2(-1, 0)",
            'target_scene_path = "res://rooms/d2_boss_antechamber.tscn"',
            'arrival_marker = "FromEast"',
            "arrival_facing = Vector2(-1, 0)",
        ],
    )
    pods(r, [(48, 132)])
    r.chest("ChestBossKey", 160, 40, "res://items/d2_boss_key.tres", "d2_bosskey_boss_key")
    r.enemy("Barkguard", "res://barkguard.tscn", 200, 128)
    r.enemy("Lashvine", "res://lashvine.tscn", 220, 40)
    r.player(160, 128)
    r.write("d2_boss_key_loft.tscn")

    # Switch Bough (3,2). Switch across the gap; ladder north.
    r = Room("d2_switch_bough")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door(
        "DoorWest",
        8,
        90,
        -1.570796,
        "res://rooms/d2_split_landing.tscn",
        "FromEast",
        (-1, 0),
        key="d2_lock_3",
    )
    r.marker("FromWest", 48, 90)
    r.marker("FromNorth", 48, 56)
    gap(r, "Gap", 168, 90, 40, 148)
    r.instance("CanopySwitch", "res://canopy_switch.tscn", 196, 90)
    r.instance(
        "Ladder",
        "res://whip_ladder.tscn",
        48,
        28,
        [
            'target_scene_path = "res://rooms/d2_crown_perch.tscn"',
            'arrival_marker = "FromSouth"',
            "arrival_facing = Vector2(0, -1)",
            'flag_id = "d2_ladder_down"',
        ],
    )
    pods(r, [(48, 132)])
    r.enemy("BeetleA", "res://beetle.tscn", 80, 70)
    r.enemy("BeetleB", "res://beetle.tscn", 100, 120)
    r.enemy("Lashvine", "res://lashvine.tscn", 230, 70)
    r.player(48, 90)
    r.write("d2_switch_bough.tscn")

    # Crown Perch (3,3) U. West chain uses the same swing-gated doorway as the other Vine Whip gates.
    r = Room("d2_crown_perch")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", True)
    split_v(r, "E", False)
    r.door("DoorWest", 8, 90, -1.570796, "res://rooms/d2_high_bough.tscn", "FromEast", (-1, 0))
    r.marker("FromSouth", 160, 128)
    r.marker("FromWest", 44, 90)
    r.instance(
        "Ladder",
        "res://whip_ladder.tscn",
        160,
        148,
        [
            'target_scene_path = "res://rooms/d2_switch_bough.tscn"',
            'arrival_marker = "FromNorth"',
            "arrival_facing = Vector2(0, 1)",
            'flag_id = "d2_ladder_down"',
        ],
    )
    gap(r, "Gap", 72, 90, 32, 148)
    swing(r, "Swing", 72, 90, (32, 0), (-28, 0))
    r.wall("PoolCorkN", 248, 48, 16, 48)
    r.wall("PoolCorkS", 248, 112, 16, 48)
    r.chest("ChestPool", 272, 110, "res://items/currency_shard.tres", "d2_c2_tidepearl")
    r.instance("DeepPool", "res://c2_deep_pool.tscn", 272, 80)
    r.enemy("Barkguard", "res://barkguard.tscn", 180, 80)
    r.player(160, 128)
    r.write("d2_crown_perch.tscn")

    # High Bough (2,3) U
    r = Room("d2_high_bough")
    split_h(r, "N", False)
    split_h(r, "S", False)
    split_v(r, "W", False)
    split_v(r, "E", True)
    r.door("DoorEast", 312, 90, 1.570796, "res://rooms/d2_crown_perch.tscn", "FromWest", (1, 0))
    r.marker("FromEast", 276, 90)
    gap(r, "Gap", 232, 90, 32, 148)
    swing(r, "Swing", 232, 90, (-32, 0), (28, 0))
    r.wall("ShutterCorkN", 80, 48, 16, 48)
    r.wall("ShutterCorkS", 80, 112, 16, 48)
    r.chest("ChestBonus", 160, 56, "res://items/currency_shard.tres", "d2_highbough_bonus")
    r.chest("ChestShutter", 40, 80, "res://items/currency_shard.tres", "d2_c2_thornbloom")
    r.instance("WoodShutter", "res://c2_wood_shutter.tscn", 80, 80)
    r.enemy("Lashvine", "res://lashvine.tscn", 160, 90)
    r.player(276, 90)
    r.write("d2_high_bough.tscn")

    # Boss Antechamber (1,3). Bridge starts lowered.
    r = Room("d2_boss_antechamber")
    split_h(r, "N", True)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door("DoorSouth", 160, 172, 3.141593, "res://rooms/d2_upper_hall.tscn", "FromNorth", (0, 1))
    r.door(
        "DoorNorth",
        160,
        8,
        0,
        "res://rooms/d2_boss_room.tscn",
        "FromSouth",
        (0, -1),
        boss=True,
    )
    r.marker("FromSouth", 160, 128)
    r.marker("FromNorth", 160, 40)
    r.marker("FromEast", 260, 128)
    gap(r, "BridgeGap", 160, 78, 288, 36)
    r.instance(
        "HangingBridge",
        "res://hanging_bridge.tscn",
        160,
        78,
        ['gap_path = NodePath("../BridgeGap")'],
    )
    pods(r, [(48, 140), (272, 140)])
    r.player(160, 128)
    r.write("d2_boss_antechamber.tscn")

    # Boss room (1,4). Island and side platforms; Boughmother lands later.
    r = Room("d2_boss_room")
    split_h(r, "N", False)
    split_h(r, "S", True)
    split_v(r, "W", False)
    split_v(r, "E", False)
    r.door(
        "DoorSouth",
        160,
        172,
        3.141593,
        "res://rooms/d2_boss_antechamber.tscn",
        "FromNorth",
        (0, 1),
        boss=True,
    )
    r.marker("FromSouth", 160, 128)
    gap(r, "GapWest", 100, 78, 32, 100)
    gap(r, "GapEast", 220, 78, 32, 100)
    swing(r, "SwingWest", 100, 70, (32, 0), (-32, 0))
    swing(r, "SwingEast", 220, 70, (-32, 0), (32, 0))
    r.instance("SeedPodWest", "res://seed_pod.tscn", 48, 70, ['boss_path = NodePath("../Boughmother")'])
    r.instance("SeedPodEast", "res://seed_pod.tscn", 272, 70, ['boss_path = NodePath("../Boughmother")'])
    r.chest("ChestHeart", 160, 118, "res://items/heart_container.tres", "d2_boss_heart", hidden=True)
    r.enemy("Boughmother", "res://boughmother.tscn", 160, 78)
    r.fight("Boughmother", ["DoorSouth"], "ChestHeart")
    r.player(160, 128)
    r.write("d2_boss_room.tscn")


if __name__ == "__main__":
    build()
    print("wrote 18 d2 rooms")
