#!/usr/bin/env python3
"""Write the 16 redesigned Dungeon 2 room scenes from docs/DUNGEON_2.md."""

from build_rooms import build_from_spec, room_path

D = "dungeon_2"
BARK = "res://barkguard.tscn"
LASH = "res://lashvine.tscn"
BEETLE = "res://beetle.tscn"
BAT = "res://bat.tscn"
POD = "res://breakable_pod.tscn"
CHEST = "res://chest.tscn"
GAP = "res://thorn_gap.tscn"
SWING = "res://swing_anchor.tscn"
BRIDGE = "res://hanging_bridge.tscn"
SWITCH = "res://canopy_switch.tscn"
DROP = "res://ledge_drop.tscn"
SHORT = "res://shortcut_gate.tscn"
VINE = "res://vine_curtain.tscn"
FOG = "res://c2_canopy_fog.tscn"
SNAPPER = "res://canopy_snapper.tscn"
BOSS = "res://boughmother.tscn"
SEED = "res://seed_pod.tscn"
WHIP = "res://items/vine_whip.tres"
KEY = "res://items/d2_boss_key.tres"


def p(name, path, x, y, hidden=False, block=False, **extra):
    return {
        "name": name,
        "path": path,
        "x": x,
        "y": y,
        "hidden": hidden,
        "block": block,
        "extra": extra,
    }


SPECS = [
    {
        "id": "d2_entrance",
        "dungeon_id": D,
        "doors": {
            "N": {"target": room_path("d2_hub")},
            "S": {
                "target": "res://overworld.tscn",
                "marker": "FromCanopy",
                "facing": (0, 1),
            },
        },
        "props": [p("PodA", POD, 48, 48), p("PodB", POD, 272, 48)],
    },
    {
        "id": "d2_hub",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d2_entrance")},
            "W": {"target": room_path("d2_west_pit")},
            "E": {"target": room_path("d2_east_ascent")},
            "N": {"target": room_path("d2_miniboss"), "item": WHIP},
        },
        "markers": {"FromDrop": (160, 120)},
        "props": [
            p("Barkguard", BARK, 80, 110),
            p("Beetle", BEETLE, 240, 110),
            p("BridgeGap", GAP, 160, 48, size=(48, 36)),
            p(
                "HangingBridge",
                BRIDGE,
                160,
                48,
                gap_path='NodePath("../BridgeGap")',
            ),
            p(
                "HubSwing",
                SWING,
                160,
                48,
                near_landing=(0, 28),
                far_landing=(0, -28),
            ),
            p("ChestMap", CHEST, 200, 120, chest_id="d2_hub_chest"),
            p("PodA", POD, 48, 140),
        ],
    },
    {
        "id": "d2_west_pit",
        "dungeon_id": D,
        "doors": {
            "E": {"target": room_path("d2_hub")},
            "S": {"target": room_path("d2_sw_nook")},
            "N": {"target": room_path("d2_nw_ledge"), "item": WHIP},
        },
        "markers": {"FromDrop": (160, 120)},
        "props": [
            p("Lashvine", LASH, 80, 70),
            p("Bat", BAT, 240, 70),
            p("PitGap", GAP, 160, 40, size=(40, 28)),
            p(
                "NorthSwing",
                SWING,
                160,
                40,
                near_landing=(0, 24),
                far_landing=(0, -20),
            ),
            p("EmberVine", VINE, 48, 130, flag_id="d2_west_c2_ember_vines", width_tiles=2, height_tiles=1),
            p("ChestEmber", CHEST, 48, 148, chest_id="d2_west_c2_ember"),
            p("PodA", POD, 272, 140),
        ],
    },
    {
        "id": "d2_nw_ledge",
        "dungeon_id": D,
        "doors": {"S": {"target": room_path("d2_west_pit"), "item": WHIP}},
        "props": [
            p("Barkguard", BARK, 90, 80),
            p("Lashvine", LASH, 220, 80),
            p("Chest", CHEST, 160, 100, chest_id="d2_nw_ledge_chest"),
        ],
    },
    {
        "id": "d2_sw_nook",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d2_west_pit")}},
        "props": [
            p("BeetleA", BEETLE, 100, 80),
            p("BeetleB", BEETLE, 220, 80),
            p("Chest", CHEST, 160, 100, chest_id="d2_sw_nook_chest"),
            p("PodA", POD, 48, 130),
        ],
    },
    {
        "id": "d2_east_ascent",
        "dungeon_id": D,
        "doors": {
            "W": {"target": room_path("d2_hub")},
            "S": {"target": room_path("d2_se_key")},
            "E": {"target": room_path("d2_far_east"), "item": WHIP},
            "N": {"target": room_path("d2_boss_antechamber")},
        },
        "extra_doors": [
            {
                "name": "DoorUp",
                "x": 240,
                "y": 36,
                "target": room_path("d2_2f_landing"),
                "marker": "FromSouth",
                "facing": (0, -1),
                "lock": True,
                "door_id": "d2_lock_1",
                "paired": "d2_lock_1_landing",
            }
        ],
        "markers": {"FromStairs": (240, 56)},
        "props": [
            p("BarkguardA", BARK, 80, 80),
            p("BarkguardB", BARK, 200, 110),
            p("EastGap", GAP, 280, 90, size=(28, 40)),
            p(
                "EastSwing",
                SWING,
                280,
                90,
                near_landing=(-24, 0),
                far_landing=(20, 0),
            ),
            p(
                "ShortcutGate",
                SHORT,
                160,
                24,
                flag_id="d2_shortcut_antechamber",
                width_tiles=2,
                height_tiles=1,
            ),
            p("ChestKey", CHEST, 160, 100, chest_id="d2_east_ascent_chest"),
        ],
    },
    {
        "id": "d2_se_key",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d2_east_ascent")}},
        "props": [
            p("Lashvine", LASH, 90, 80),
            p("Beetle", BEETLE, 220, 90),
            p("PitGap", GAP, 160, 90, size=(36, 28)),
            p("ChestKey", CHEST, 160, 120, chest_id="d2_se_key_chest"),
        ],
    },
    {
        "id": "d2_far_east",
        "dungeon_id": D,
        "doors": {"W": {"target": room_path("d2_east_ascent"), "item": WHIP}},
        "props": [
            p("BatA", BAT, 100, 60),
            p("BatB", BAT, 220, 60),
            p("Lashvine", LASH, 160, 110),
            p("GapA", GAP, 100, 90, size=(28, 36)),
            p("GapB", GAP, 200, 90, size=(28, 36)),
            p("SwingA", SWING, 100, 90, near_landing=(-20, 0), far_landing=(20, 0)),
            p("SwingB", SWING, 200, 90, near_landing=(-20, 0), far_landing=(20, 0)),
            p("Chest", CHEST, 260, 120, chest_id="d2_far_east_chest"),
        ],
    },
    {
        "id": "d2_miniboss",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d2_hub"), "item": WHIP},
            "E": {"target": room_path("d2_boss_antechamber")},
        },
        "markers": {"FromDrop": (160, 120)},
        "props": [
            p("PodA", POD, 48, 140),
            p("PodB", POD, 272, 140),
            p("ChestReward", CHEST, 160, 112, chest_id="d2_miniboss_chest", hidden=True),
            p("Snapper", SNAPPER, 160, 72),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Snapper")',
                    "door_paths": ["../DoorSouth", "../DoorEast"],
                    "reward_path": 'NodePath("../ChestReward")',
                },
            }
        ],
    },
    {
        "id": "d2_boss_antechamber",
        "dungeon_id": D,
        "doors": {
            "W": {"target": room_path("d2_miniboss")},
            "S": {"target": room_path("d2_east_ascent")},
            "N": {
                "target": room_path("d2_boss_room"),
                "boss": True,
                "item": KEY,
            },
        },
        "props": [
            p(
                "ShortcutGate",
                SHORT,
                160,
                156,
                flag_id="d2_shortcut_antechamber",
                unlock_on_touch=True,
                width_tiles=2,
                height_tiles=1,
            ),
            p("PodA", POD, 48, 48),
            p("PodB", POD, 272, 140),
        ],
        "nodes": [
            {
                "name": "UnlockShortcut",
                "script": "res://room_unlock.gd",
                "extra": {"flag_id": "d2_shortcut_antechamber"},
            }
        ],
    },
    {
        "id": "d2_boss_room",
        "dungeon_id": D,
        "doors": {
            "S": {
                "target": room_path("d2_boss_antechamber"),
                "boss": True,
                "item": KEY,
            },
        },
        "props": [
            p("GapEast", GAP, 220, 78, size=(32, 80)),
            p("SwingWest", SWING, 100, 70, near_landing=(32, 0), far_landing=(-32, 0)),
            p("SwingEast", SWING, 220, 70, near_landing=(-32, 0), far_landing=(32, 0)),
            p("SeedPodWest", SEED, 48, 70, boss_path='NodePath("../Boughmother")'),
            p("SeedPodEast", SEED, 272, 70, boss_path='NodePath("../Boughmother")'),
            p("ChestHeart", CHEST, 160, 118, chest_id="d2_boss_heart", hidden=True),
            p("Boughmother", BOSS, 160, 78),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Boughmother")',
                    "door_paths": ["../DoorSouth"],
                    "reward_path": 'NodePath("../ChestHeart")',
                },
            }
        ],
    },
    {
        "id": "d2_2f_landing",
        "dungeon_id": D,
        "doors": {
            "S": {
                "target": room_path("d2_east_ascent"),
                "marker": "FromStairs",
                "facing": (0, 1),
                "lock": True,
                "door_id": "d2_lock_1_landing",
                "paired": "d2_lock_1",
            },
            "W": {
                "target": room_path("d2_item_chamber"),
                "lock": True,
                "door_id": "d2_lock_2",
                "paired": "d2_lock_2_item",
            },
            "N": {
                "target": room_path("d2_counterweight"),
                "lock": True,
                "door_id": "d2_lock_3",
                "paired": "d2_lock_3_switch",
            },
        },
        "props": [
            p("Barkguard", BARK, 90, 80),
            p("Bat", BAT, 220, 70),
            p("ChestKey", CHEST, 200, 110, chest_id="d2_2f_landing_chest"),
            p("FanFog", FOG, 48, 40, flag_id="d2_2f_landing_c2_fan", required_item="res://items/galeleaf_fan.tres"),
            p("ChestFan", CHEST, 48, 56, chest_id="d2_2f_landing_c2_fan"),
        ],
    },
    {
        "id": "d2_item_chamber",
        "dungeon_id": D,
        "doors": {
            "E": {
                "target": room_path("d2_2f_landing"),
                "lock": True,
                "door_id": "d2_lock_2_item",
                "paired": "d2_lock_2",
            },
            "W": {"target": room_path("d2_west_drop"), "item": WHIP},
        },
        "props": [
            p("ChestItem", CHEST, 160, 80, chest_id="d2_item_chamber_chest"),
            p(
                "DropHatch",
                DROP,
                160,
                150,
                drop_direction=(0, 1),
                target_scene_path=room_path("d2_hub"),
                arrival_marker="FromDrop",
                arrival_facing=(0, 1),
            ),
            p("PodA", POD, 48, 48),
            p("PodB", POD, 272, 48),
        ],
    },
    {
        "id": "d2_west_drop",
        "dungeon_id": D,
        "doors": {"E": {"target": room_path("d2_item_chamber"), "item": WHIP}},
        "props": [
            p("Lashvine", LASH, 160, 70),
            p("WestGap", GAP, 80, 90, size=(28, 36)),
            p("WestSwing", SWING, 80, 90, near_landing=(20, 0), far_landing=(-20, 0)),
            p(
                "DropHatch",
                DROP,
                160,
                150,
                drop_direction=(0, 1),
                target_scene_path=room_path("d2_west_pit"),
                arrival_marker="FromDrop",
                arrival_facing=(0, 1),
            ),
            p("PodA", POD, 48, 48),
            p("PodB", POD, 272, 48),
            p("PodC", POD, 272, 130),
        ],
    },
    {
        "id": "d2_counterweight",
        "dungeon_id": D,
        "doors": {
            "S": {
                "target": room_path("d2_2f_landing"),
                "lock": True,
                "door_id": "d2_lock_3_switch",
                "paired": "d2_lock_3",
            },
            "W": {"target": room_path("d2_boss_key"), "item": WHIP},
        },
        "props": [
            p("Barkguard", BARK, 90, 80),
            p("Lashvine", LASH, 220, 80),
            p("WestGap", GAP, 48, 90, size=(28, 40)),
            p("WestSwing", SWING, 48, 90, near_landing=(20, 0), far_landing=(-20, 0)),
            p("Counterweight", SWITCH, 160, 70),
            p("PodA", POD, 272, 140),
        ],
    },
    {
        "id": "d2_boss_key",
        "dungeon_id": D,
        "doors": {"E": {"target": room_path("d2_counterweight"), "item": WHIP}},
        "props": [
            p("BatA", BAT, 100, 60),
            p("BatB", BAT, 220, 60),
            p("GapA", GAP, 100, 90, size=(28, 36)),
            p("GapB", GAP, 200, 90, size=(28, 36)),
            p("SwingA", SWING, 100, 90, near_landing=(-20, 0), far_landing=(20, 0)),
            p("SwingB", SWING, 200, 90, near_landing=(-20, 0), far_landing=(20, 0)),
            p("ChestBossKey", CHEST, 160, 80, chest_id="d2_boss_key_chest"),
            p(
                "DropHatch",
                DROP,
                160,
                150,
                drop_direction=(0, 1),
                target_scene_path=room_path("d2_miniboss"),
                arrival_marker="FromDrop",
                arrival_facing=(0, 1),
            ),
        ],
    },
]


def main():
    for spec in SPECS:
        path = build_from_spec(spec)
        print("wrote", path)


if __name__ == "__main__":
    main()
