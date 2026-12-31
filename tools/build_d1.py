#!/usr/bin/env python3
"""Write the 13 redesigned Dungeon 1 room scenes from docs/DUNGEON_1.md."""

from build_rooms import build_from_spec, room_path

D = "dungeon_1"
BEETLE = "res://beetle.tscn"
BAT = "res://bat.tscn"
POD = "res://breakable_pod.tscn"
CHEST = "res://chest.tscn"
BRAZIER = "res://brazier.tscn"
VINE = "res://vine_curtain.tscn"
GATE = "res://lit_gate.tscn"
DROP = "res://ledge_drop.tscn"
SHORT = "res://shortcut_gate.tscn"
WHIP = "res://c2_vine_post.tscn"
FOG = "res://c2_fog_alcove.tscn"
STALKER = "res://bramble_stalker.tscn"
BOSS = "res://briarheart.tscn"
KEY = "res://items/boss_key.tres"
EMBER = "res://items/emberseed.tres"
VINE_WHIP = "res://items/vine_whip.tres"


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
        "id": "d1_entrance",
        "dungeon_id": D,
        "doors": {
            "N": {"target": room_path("d1_central_hub")},
            "S": {
                "target": "res://overworld.tscn",
                "marker": "FromCave",
                "facing": (0, 1),
            },
        },
        "props": [p("PodA", POD, 48, 48), p("PodB", POD, 272, 48)],
    },
    {
        "id": "d1_central_hub",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d1_entrance")},
            "W": {"target": room_path("d1_west_brazier")},
            "N": {"target": room_path("d1_item_vault")},
            "E": {
                "target": room_path("d1_east_entry"),
                "lock": True,
                "door_id": "d1_lock_1",
                "paired": "d1_lock_1_east",
            },
        },
        "props": [
            p("BeetleA", BEETLE, 80, 70),
            p("BeetleB", BEETLE, 240, 110),
            p("HubBrazier", BRAZIER, 160, 90, flag_id="d1_hub_brazier", interact_ignites=True),
            p(
                "NorthGate",
                GATE,
                160,
                24,
                flag_id="d1_hub_north_gate",
                braziers=["../HubBrazier"],
                width_tiles=2,
                height_tiles=1,
            ),
            p("ChestMap", CHEST, 200, 60, chest_id="d1_hub_chest"),
            p("WhipPost", WHIP, 48, 140, flag_id="d1_c2_vinewhip", required_item=VINE_WHIP, block=True),
            p("ChestWhip", CHEST, 36, 154, chest_id="d1_hub_c2_whip"),
        ],
        "nodes": [
            {
                "name": "ChannelLink",
                "script": "res://channel_link.gd",
                "extra": {
                    "source_path": 'NodePath("../HubBrazier")',
                    "flag_id": "d1_channel_hub",
                    "gate_paths": ["../NorthGate"],
                },
            },
            {
                "name": "WestChannel",
                "script": "res://channel_receiver.gd",
                "extra": {
                    "flag_id": "d1_channel_west",
                    "gate_paths": ["../NorthGate"],
                    "brazier_paths": ["../HubBrazier"],
                },
            },
        ],
    },
    {
        "id": "d1_west_brazier",
        "dungeon_id": D,
        "doors": {
            "E": {"target": room_path("d1_central_hub")},
            "S": {"target": room_path("d1_sw_alcove")},
            "N": {"target": room_path("d1_west_key")},
        },
        "props": [
            p("BeetleA", BEETLE, 90, 70),
            p("BeetleB", BEETLE, 220, 110),
            p("ChannelBrazier", BRAZIER, 160, 90, flag_id="d1_west_channel_brazier", interact_ignites=True),
            p("PodA", POD, 48, 48),
        ],
        "nodes": [
            {
                "name": "ChannelLink",
                "script": "res://channel_link.gd",
                "extra": {
                    "source_path": 'NodePath("../ChannelBrazier")',
                    "flag_id": "d1_channel_west",
                },
            },
            {
                "name": "HubChannel",
                "script": "res://channel_receiver.gd",
                "extra": {
                    "flag_id": "d1_channel_hub",
                    "brazier_paths": ["../ChannelBrazier"],
                },
            },
        ],
    },
    {
        "id": "d1_west_key",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d1_west_brazier")},
            "E": {"target": room_path("d1_item_vault"), "item": EMBER},
        },
        "props": [
            p("Beetle", BEETLE, 90, 70),
            p("Bat", BAT, 220, 60),
            p("VineEast", VINE, 292, 90, flag_id="d1_vine_west_key", width_tiles=1, height_tiles=2),
            p("ChestKey", CHEST, 160, 90, chest_id="d1_west_key_chest"),
            p("FanFog", FOG, 48, 40, flag_id="d1_c2_galeleaf", required_item="res://items/galeleaf_fan.tres"),
            p("ChestFan", CHEST, 48, 56, chest_id="d1_west_c2_fan"),
        ],
    },
    {
        "id": "d1_sw_alcove",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d1_west_brazier")}},
        "props": [
            p("Bat", BAT, 160, 70),
            p("Chest", CHEST, 160, 100, chest_id="d1_sw_alcove_chest"),
            p("PodA", POD, 48, 130),
        ],
    },
    {
        "id": "d1_item_vault",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d1_central_hub")},
            "W": {"target": room_path("d1_west_key"), "item": EMBER},
            "N": {"target": room_path("d1_boss_antechamber"), "item": EMBER},
        },
        "markers": {"FromDrop": (260, 90)},
        "open_dirs": ["E"],
        "props": [
            p("ChestItem", CHEST, 160, 90, chest_id="d1_item_vault_chest"),
            p("IntroBrazier", BRAZIER, 200, 70, flag_id="d1_item_intro_brazier"),
            p("VineNorth", VINE, 160, 24, flag_id="d1_vine_item_north", width_tiles=2, height_tiles=1),
            p("VineWest", VINE, 28, 90, flag_id="d1_vine_item_west", width_tiles=1, height_tiles=2),
            p("PodA", POD, 48, 140),
            p("PodB", POD, 272, 140),
        ],
    },
    {
        "id": "d1_east_entry",
        "dungeon_id": D,
        "doors": {
            "W": {
                "target": room_path("d1_central_hub"),
                "lock": True,
                "door_id": "d1_lock_1_east",
                "paired": "d1_lock_1",
            },
            "E": {"target": room_path("d1_miniboss"), "item": EMBER},
            "N": {"target": room_path("d1_boss_key")},
        },
        "props": [
            p("BeetleA", BEETLE, 80, 70),
            p("BeetleB", BEETLE, 230, 110),
            p("ShotBrazier", BRAZIER, 200, 70, flag_id="d1_east_shot_brazier"),
            p("VineEast", VINE, 292, 90, flag_id="d1_vine_east_entry", width_tiles=1, height_tiles=2),
            p(
                "ShortcutGate",
                SHORT,
                160,
                24,
                flag_id="d1_shortcut_boss_key",
                width_tiles=2,
                height_tiles=1,
            ),
            p("ChestKey", CHEST, 160, 100, chest_id="d1_east_entry_chest"),
        ],
    },
    {
        "id": "d1_miniboss",
        "dungeon_id": D,
        "doors": {
            "W": {"target": room_path("d1_east_entry"), "item": EMBER},
            "S": {"target": room_path("d1_se_vault")},
            "N": {"target": room_path("d1_east_channel")},
        },
        "props": [
            p("VineWest", VINE, 28, 90, flag_id="d1_vine_miniboss_west", width_tiles=1, height_tiles=2),
            p("ThornA", VINE, 120, 70, flag_id="d1_miniboss_thorn_a", width_tiles=2, height_tiles=1),
            p("ThornB", VINE, 200, 110, flag_id="d1_miniboss_thorn_b", width_tiles=2, height_tiles=1),
            p("PodA", POD, 48, 140),
            p("PodB", POD, 272, 140),
            p("ChestReward", CHEST, 160, 112, chest_id="d1_miniboss_chest", hidden=True),
            p("Stalker", STALKER, 160, 72),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Stalker")',
                    "door_paths": ["../DoorWest", "../DoorSouth", "../DoorNorth"],
                    "reward_path": 'NodePath("../ChestReward")',
                },
            }
        ],
    },
    {
        "id": "d1_se_vault",
        "dungeon_id": D,
        "doors": {"N": {"target": room_path("d1_miniboss")}},
        "props": [
            p("BatA", BAT, 100, 70),
            p("BatB", BAT, 220, 70),
            p("TimedBrazier", BRAZIER, 160, 80, flag_id="d1_se_timed", timer_seconds=6.0, persistent=False),
            p(
                "TimedGate",
                GATE,
                160,
                110,
                flag_id="d1_se_gate",
                braziers=["../TimedBrazier"],
            ),
            p("Chest", CHEST, 160, 130, chest_id="d1_se_vault_chest"),
        ],
    },
    {
        "id": "d1_east_channel",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d1_miniboss")},
            "W": {
                "target": room_path("d1_boss_key"),
                "lock": True,
                "door_id": "d1_lock_2",
                "paired": "d1_lock_2_vault",
            },
        },
        "props": [
            p("BeetleA", BEETLE, 80, 70),
            p("BeetleB", BEETLE, 200, 110),
            p("Bat", BAT, 240, 60),
            p("ChannelBrazier", BRAZIER, 160, 90, flag_id="d1_east_channel_brazier"),
            p(
                "LockBarrier",
                GATE,
                28,
                90,
                flag_id="d1_lock_2_barrier",
                braziers=["../ChannelBrazier"],
                width_tiles=1,
                height_tiles=2,
            ),
            p("PodA", POD, 272, 140),
        ],
        "nodes": [
            {
                "name": "ChannelLink",
                "script": "res://channel_link.gd",
                "extra": {
                    "source_path": 'NodePath("../ChannelBrazier")',
                    "flag_id": "d1_channel_east",
                    "gate_paths": ["../LockBarrier"],
                },
            }
        ],
    },
    {
        "id": "d1_boss_key",
        "dungeon_id": D,
        "doors": {
            "E": {
                "target": room_path("d1_east_channel"),
                "lock": True,
                "door_id": "d1_lock_2_vault",
                "paired": "d1_lock_2",
            },
            "S": {"target": room_path("d1_east_entry")},
        },
        "open_dirs": ["W"],
        "props": [
            p("Beetle", BEETLE, 200, 70),
            p("ChestBossKey", CHEST, 160, 90, chest_id="d1_boss_key_chest"),
            p(
                "DropWest",
                DROP,
                24,
                90,
                drop_direction=(-1, 0),
                target_scene_path=room_path("d1_item_vault"),
                arrival_marker="FromDrop",
                arrival_facing=(-1, 0),
            ),
            p(
                "ShortcutGate",
                SHORT,
                160,
                156,
                flag_id="d1_shortcut_boss_key",
                unlock_on_touch=True,
                width_tiles=2,
                height_tiles=1,
            ),
        ],
        "nodes": [
            {
                "name": "UnlockShortcut",
                "script": "res://room_unlock.gd",
                "extra": {"flag_id": "d1_shortcut_boss_key"},
            }
        ],
    },
    {
        "id": "d1_boss_antechamber",
        "dungeon_id": D,
        "doors": {
            "S": {"target": room_path("d1_item_vault"), "item": EMBER},
            "E": {
                "target": room_path("d1_boss_room"),
                "boss": True,
                "item": KEY,
            },
        },
        "props": [p("PodA", POD, 48, 48), p("PodB", POD, 272, 140)],
    },
    {
        "id": "d1_boss_room",
        "dungeon_id": D,
        "doors": {
            "W": {
                "target": room_path("d1_boss_antechamber"),
                "boss": True,
                "item": KEY,
            },
        },
        "markers": {"FromSouth": (160, 128)},
        "props": [
            p("BrazierA", BRAZIER, 80, 50, flag_id="d1_boss_brazier_a"),
            p("BrazierB", BRAZIER, 240, 50, flag_id="d1_boss_brazier_b"),
            p("ChestHeart", CHEST, 160, 112, chest_id="d1_boss_heart", hidden=True),
            p("Briarheart", BOSS, 160, 64),
        ],
        "nodes": [
            {
                "name": "FightControl",
                "script": "res://fight_room.gd",
                "extra": {
                    "fighter_path": 'NodePath("../Briarheart")',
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
