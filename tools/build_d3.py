#!/usr/bin/env python3
"""Write the 18 redesigned Dungeon 3 room scenes from docs/DUNGEON_3.md."""

from build_rooms import build_from_spec, room_path

D = "dungeon_3"
GUST = "res://gustwing.tscn"
HUSK = "res://rootbound_husk.tscn"
BARK = "res://barkguard.tscn"
LASH = "res://lashvine.tscn"
BEETLE = "res://beetle.tscn"
BAT = "res://bat.tscn"
POD = "res://breakable_pod.tscn"
CHEST = "res://chest.tscn"
WHEEL = "res://wind_wheel.tscn"
FOG = "res://fog_bank.tscn"
LANE = "res://gust_lane.tscn"
BLOCK = "res://gust_block.tscn"
LIFT = "res://wind_lift.tscn"
SEAL = "res://wind_seal.tscn"
DROP = "res://ledge_drop.tscn"
SHORT = "res://shortcut_gate.tscn"
BRAZIER = "res://brazier.tscn"
VINE = "res://vine_curtain.tscn"
PEARL = "res://c2_d3_deep_pool.tscn"
WHIP_POST = "res://c2_d3_vine_post.tscn"
SENTINEL = "res://vane_sentinel.tscn"
BOSS = "res://stormcrown_roc.tscn"
FAN = "res://items/galeleaf_fan.tres"
KEY = "res://items/d3_boss_key.tres"
WHIP = "res://items/vine_whip.tres"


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
        "id": "d3_entrance",
        "dungeon_id": D,
        "doors": {
            "N": {"target": room_path("d3_hub")},
            "S": {
                "target": "res://overworld.tscn",
                "marker": "FromShrine",
                "facing": (0, 1),
            },
        },
        "props": [p("PodA", POD, 48, 48), p("PodB", POD, 272, 48)],
    },
    {
        "id": "d3_hub",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d3_entrance")},
            "W": {"target": room_path("d3_west_wind")},
            "E": {
                "target": room_path("d3_east_lock"),
                "lock": True,
                "door_id": "d3_lock_1",
                "paired": "d3_lock_1_east",
            },
            "N": {
                "target": room_path("d3_north_fog"),
                "lock": True,
                "door_id": "d3_lock_2",
                "paired": "d3_lock_2_fog",
            },
        },
        "markers": {"FromWarp": (160, 120)},
        "props": [
            p("Gustwing", GUST, 80, 70),
            p("Beetle", BEETLE, 240, 110),
            p("HubVane", WHEEL, 160, 70, flag_id="d3_hub_vane"),
            p("ChestMap", CHEST, 200, 120, chest_id="d3_hub_chest"),
            p("PodA", POD, 48, 140),
        ],
    },
    {
        "id": "d3_west_wind",
        "dungeon_id": D,
        "doors": {
            "E": {"target": room_path("d3_hub")},
            "S": {"target": room_path("d3_sw_basin")},
            "N": {"target": room_path("d3_item_vault")},
        },
        "props": [
            p("Barkguard", BARK, 80, 70),
            p("Bat", BAT, 240, 70),
            p("WindLane", LANE, 160, 90, push_dir=(1, 0), size=(64, 16)),
            p("ChestKey", CHEST, 160, 120, chest_id="d3_west_key_chest"),
        ],
    },
    {
        "id": "d3_item_vault",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d3_west_wind")},
            "E": {"target": room_path("d3_north_fog"), "item": FAN},
        },
        "props": [
            p("PushBlock", BLOCK, 200, 90, flag_id="d3_item_block", required_from=(0, 0)),
            p("TargetWheel", WHEEL, 240, 70, flag_id="d3_item_wheel"),
            p("FogEast", FOG, 292, 90, flag_id="d3_fog_item_east", width_tiles=1, height_tiles=2),
            p(
                "ShortcutGate",
                SHORT,
                292,
                90,
                flag_id="d3_shortcut_fog",
                width_tiles=1,
                height_tiles=2,
            ),
            p("ChestItem", CHEST, 160, 100, chest_id="d3_item_vault_chest"),
            p("PodA", POD, 48, 48),
        ],
    },
    {
        "id": "d3_sw_basin",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d3_west_wind")}},
        "props": [
            p("Lashvine", LASH, 90, 70),
            p("Beetle", BEETLE, 220, 80),
            p("Chest", CHEST, 160, 100, chest_id="d3_sw_basin_chest"),
            p("PearlPool", PEARL, 48, 130, flag_id="d3_sw_c2_pearl"),
            p("ChestPearl", CHEST, 48, 148, chest_id="d3_sw_c2_pearl"),
        ],
    },
    {
        "id": "d3_east_lock",
        "dungeon_id": D,
        "doors": {
            "W": {
                "target": room_path("d3_hub"),
                "lock": True,
                "door_id": "d3_lock_1_east",
                "paired": "d3_lock_1",
            },
            "S": {"target": room_path("d3_se_chamber")},
            "N": {"target": room_path("d3_ne_vault")},
            "E": {"target": room_path("d3_miniboss"), "item": FAN},
        },
        "props": [
            p("Husk", HUSK, 80, 80),
            p("Gustwing", GUST, 200, 70),
            p("EastWheel", WHEEL, 280, 90, flag_id="d3_east_wheel"),
            p(
                "ShortcutGate",
                SHORT,
                160,
                24,
                flag_id="d3_shortcut_ne_vault",
                width_tiles=2,
                height_tiles=1,
            ),
            p("ChestKey", CHEST, 160, 110, chest_id="d3_east_lock_chest"),
        ],
    },
    {
        "id": "d3_miniboss",
        "dungeon_id": D,
        "doors": {
            "W": {"target": room_path("d3_east_lock"), "item": FAN},
            "N": {"target": room_path("d3_ne_turbine")},
        },
        "props": [
            p("PodA", POD, 48, 140),
            p("PodB", POD, 272, 140),
            p("ChestReward", CHEST, 160, 112, chest_id="d3_miniboss_chest", hidden=True),
            p("Sentinel", SENTINEL, 160, 72),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Sentinel")',
                    "door_paths": ["../DoorWest", "../DoorNorth"],
                    "reward_path": 'NodePath("../ChestReward")',
                },
            }
        ],
    },
    {
        "id": "d3_se_chamber",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d3_east_lock")}},
        "props": [
            p("Barkguard", BARK, 90, 70),
            p("Lashvine", LASH, 220, 80),
            p("CacheBrazier", BRAZIER, 160, 70, flag_id="d3_se_brazier"),
            p("EmberVine", VINE, 48, 130, flag_id="d3_se_c2_ember_vines", width_tiles=2, height_tiles=1),
            p("ChestEmber", CHEST, 48, 148, chest_id="d3_se_c2_ember"),
        ],
    },
    {
        "id": "d3_ne_turbine",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d3_miniboss")},
            "W": {
                "target": room_path("d3_ne_vault"),
                "lock": True,
                "door_id": "d3_lock_3",
                "paired": "d3_lock_3_vault",
            },
        },
        "props": [
            p("GustwingA", GUST, 80, 60),
            p("GustwingB", GUST, 220, 60),
            p("Beetle", BEETLE, 160, 120),
            p("WheelA", WHEEL, 100, 90, flag_id="d3_turbine_wheel_a"),
            p("WheelB", WHEEL, 200, 90, flag_id="d3_turbine_wheel_b"),
            p("WindLane", LANE, 160, 90, push_dir=(0, -1), size=(16, 64)),
        ],
    },
    {
        "id": "d3_ne_vault",
        "dungeon_id": D,
        "doors": {
            "E": {
                "target": room_path("d3_ne_turbine"),
                "lock": True,
                "door_id": "d3_lock_3_vault",
                "paired": "d3_lock_3",
            },
            "S": {"target": room_path("d3_east_lock")},
        },
        "props": [
            p("Husk", HUSK, 200, 80),
            p(
                "ShortcutGate",
                SHORT,
                160,
                156,
                flag_id="d3_shortcut_ne_vault",
                unlock_on_touch=True,
                width_tiles=2,
                height_tiles=1,
            ),
            p("Chest", CHEST, 160, 90, chest_id="d3_ne_vault_chest"),
        ],
        "nodes": [
            {
                "name": "UnlockShortcut",
                "script": "res://room_unlock.gd",
                "extra": {"flag_id": "d3_shortcut_ne_vault"},
            }
        ],
    },
    {
        "id": "d3_north_fog",
        "dungeon_id": D,
        "doors": {
            "S": {
                "target": room_path("d3_hub"),
                "lock": True,
                "door_id": "d3_lock_2_fog",
                "paired": "d3_lock_2",
            },
            "W": {"target": room_path("d3_item_vault"), "item": FAN},
            "N": {"target": room_path("d3_updraft"), "item": FAN},
        },
        "markers": {"FromDrop": (160, 120)},
        "props": [
            p("Gustwing", GUST, 80, 70),
            p("Lashvine", LASH, 240, 80),
            p("FogWest", FOG, 28, 90, flag_id="d3_fog_north_west", width_tiles=1, height_tiles=2),
            p(
                "ShortcutGate",
                SHORT,
                28,
                90,
                flag_id="d3_shortcut_fog",
                unlock_on_touch=True,
                width_tiles=1,
                height_tiles=2,
            ),
            p("FogNorth", FOG, 160, 24, flag_id="d3_fog_north_up", width_tiles=2, height_tiles=1),
            p("NorthWheel", WHEEL, 160, 50, flag_id="d3_north_wheel"),
            p("ChestKey", CHEST, 200, 120, chest_id="d3_north_fog_chest"),
        ],
        "nodes": [
            {
                "name": "UnlockShortcut",
                "script": "res://room_unlock.gd",
                "extra": {"flag_id": "d3_shortcut_fog"},
            }
        ],
    },
    {
        "id": "d3_updraft",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d3_north_fog"), "item": FAN},
            "W": {"target": room_path("d3_nw_cache"), "item": FAN},
        },
        "markers": {"FromLift": (160, 120)},
        "props": [
            p("Husk", HUSK, 80, 80),
            p("Bat", BAT, 240, 70),
            p("LiftWheel", WHEEL, 160, 70, flag_id="d3_lift_wheel"),
            p(
                "UpdraftLift",
                LIFT,
                160,
                40,
                target_scene_path=room_path("d3_2f_landing"),
                arrival_marker="FromLift",
                arrival_facing=(0, -1),
                wheel_flag="d3_lift_wheel",
                going_up=True,
            ),
            p("WestFog", FOG, 28, 90, flag_id="d3_fog_updraft_west", width_tiles=1, height_tiles=2),
        ],
    },
    {
        "id": "d3_nw_cache",
        "dungeon_id": D,
        "doors": {"E": {"target": room_path("d3_updraft"), "item": FAN}},
        "props": [
            p("GustwingA", GUST, 90, 60),
            p("GustwingB", GUST, 220, 60),
            p("FogChest", FOG, 160, 90, flag_id="d3_fog_nw_cache", width_tiles=2, height_tiles=2),
            p("Chest", CHEST, 160, 120, chest_id="d3_nw_cache_chest"),
        ],
    },
    {
        "id": "d3_2f_landing",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d3_2f_vane")},
            "E": {
                "target": room_path("d3_boss_key"),
                "lock": True,
                "door_id": "d3_lock_4",
                "paired": "d3_lock_4_terrace",
            },
        },
        "markers": {"FromLift": (160, 120)},
        "extra_doors": [
            {
                "name": "DoorWarp",
                "x": 80,
                "y": 140,
                "target": room_path("d3_hub"),
                "marker": "FromWarp",
                "facing": (0, 1),
            }
        ],
        "props": [
            p("Barkguard", BARK, 90, 70),
            p("Gustwing", GUST, 220, 70),
            p(
                "DownLift",
                LIFT,
                160,
                40,
                target_scene_path=room_path("d3_updraft"),
                arrival_marker="FromLift",
                arrival_facing=(0, 1),
                wheel_flag="d3_lift_wheel",
                going_up=False,
            ),
            p("WhipPost", WHIP_POST, 48, 130, flag_id="d3_2f_terrace_c2_whip", required_item=WHIP),
            p("ChestWhip", CHEST, 48, 148, chest_id="d3_2f_terrace_c2_whip"),
        ],
    },
    {
        "id": "d3_2f_vane",
        "dungeon_id": D,
        "doors": {
            "N": {"target": room_path("d3_2f_landing")},
            "E": {"target": room_path("d3_sanctum")},
        },
        "props": [
            p("Husk", HUSK, 80, 80),
            p("Lashvine", LASH, 220, 80),
            p(
                "UpperVane",
                WHEEL,
                160,
                70,
                flag_id="d3_upper_vane",
                game_switch="vane",
            ),
            p("SanctumSeal", SEAL, 292, 90),
            p("Chest", CHEST, 160, 120, chest_id="d3_2f_vane_chest"),
            p(
                "DropHatch",
                DROP,
                160,
                150,
                drop_direction=(0, 1),
                target_scene_path=room_path("d3_north_fog"),
                arrival_marker="FromDrop",
                arrival_facing=(0, 1),
            ),
        ],
    },
    {
        "id": "d3_sanctum",
        "dungeon_id": D,
        "doors": {
            "W": {"target": room_path("d3_2f_vane")},
            "N": {"target": room_path("d3_boss_key")},
            "E": {
                "target": room_path("d3_boss_room"),
                "boss": True,
                "item": KEY,
            },
        },
        "props": [
            p("WestSeal", SEAL, 28, 90),
            p(
                "ShortcutGate",
                SHORT,
                160,
                24,
                flag_id="d3_shortcut_boss_key",
                width_tiles=2,
                height_tiles=1,
            ),
            p("PodA", POD, 48, 140),
            p("PodB", POD, 272, 140),
        ],
    },
    {
        "id": "d3_boss_key",
        "dungeon_id": D,
        "doors": {
            "W": {
                "target": room_path("d3_2f_landing"),
                "lock": True,
                "door_id": "d3_lock_4_terrace",
                "paired": "d3_lock_4",
            },
            "S": {"target": room_path("d3_sanctum")},
        },
        "props": [
            p("Gustwing", GUST, 90, 70),
            p("Barkguard", BARK, 220, 80),
            p("WindLane", LANE, 160, 90, push_dir=(-1, 0), size=(64, 16)),
            p(
                "ShortcutGate",
                SHORT,
                160,
                156,
                flag_id="d3_shortcut_boss_key",
                unlock_on_touch=True,
                width_tiles=2,
                height_tiles=1,
            ),
            p("ChestBossKey", CHEST, 160, 100, chest_id="d3_boss_key_chest"),
        ],
        "nodes": [
            {
                "name": "UnlockShortcut",
                "script": "res://room_unlock.gd",
                "extra": {"flag_id": "d3_shortcut_boss_key"},
            }
        ],
    },
    {
        "id": "d3_boss_room",
        "dungeon_id": D,
        "doors": {
            "W": {
                "target": room_path("d3_sanctum"),
                "boss": True,
                "item": KEY,
            },
        },
        "props": [
            p("WheelWest", WHEEL, 48, 70, flag_id="d3_boss_wheel_west"),
            p("WheelEast", WHEEL, 272, 70, flag_id="d3_boss_wheel_east"),
            p("ChestHeart", CHEST, 160, 118, chest_id="d3_boss_heart", hidden=True),
            p("Roc", BOSS, 160, 64),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Roc")',
                    "door_paths": ["../DoorWest"],
                    "reward_path": 'NodePath("../ChestHeart")',
                },
            }
        ],
    },
]


def main():
    for spec in SPECS:
        path = build_from_spec(spec)
        print("wrote", path)


if __name__ == "__main__":
    main()
