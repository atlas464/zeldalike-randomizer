class_name ItemData
extends Resource
## One row of the item data table.
##
## Fields match DESIGN.md: name, what it enables, and dependency notes.
## Seed-zero location lives on the check in placements/vanilla.tres, not here.
## Combat items also carry the data for a sword-like swing. Callers must use
## these fields and must not branch on item_name.

@export var item_name: String = ""
@export var unlocks: String = ""
@export var dependency_notes: String = ""

## When true, use_item() plays a swing with the same pattern as the sword.
@export var melee_swing: bool = false
@export var melee_damage: int = 1
## How long the swing lasts, in seconds. The player stands still meanwhile.
@export var swing_duration: float = 0.28
## Body animation base. "hammer" plays hammer_down, hammer_left, and so on.
@export var swing_animation: String = ""
@export var swing_texture: Texture2D
@export var swing_hframes: int = 3

## Icon shown in the pause menu and the HUD slot.
@export var icon: Texture2D
## When true, use_item() fires a projectile instead of swinging.
@export var ranged: bool = false
@export var ranged_damage: int = 1
@export var projectile_speed: float = 960.0
@export var projectile_texture: Texture2D
## Played when the item is used, if set. Melee swings keep their own swing sounds.
@export var use_sound: AudioStream

@export_group("Collection")
## False for things that are counted or flagged on pickup (keys, maps, currency,
## health) instead of going into the use_item slot and the pause-menu grid.
@export var equippable: bool = true
## Dungeon this dungeon item belongs to ("dungeon_1", "dungeon_2", ...).
## Empty means the dungeon it is picked up in (Game.current_dungeon_id).
## Set an explicit id when a dungeon item can be found in another dungeon.
@export var dungeon_id: String = ""
## Each pickup adds one small key to its dungeon's small-key count.
@export var is_small_key: bool = false
## Owning this entry for its dungeon opens that dungeon's boss doors.
@export var is_boss_key: bool = false
## Reveals every room of the dungeon map on the pause screen.
@export var is_dungeon_map: bool = false
## Marks unopened chests and the boss room on the dungeon map.
@export var is_wayfinder: bool = false
## Currency added on pickup.
@export var grants_currency: int = 0
## Max health added on pickup, in half-heart units (2 = one full heart).
@export var grants_max_health: int = 0
## Health restored on pickup, in half-heart units.
@export var grants_health: int = 0

@export_group("Vine Whip")
## When true, use_item() swings from a nearby branch, pulls a pullable, or
## lashes. Callers read this flag and must not branch on item_name.
@export var vine_whip: bool = false
## Mid-range lash damage.
@export var whip_damage: int = 1
## How far the lash reaches, in pixels.
@export var whip_range: float = 288.0

@export_group("Fire")
## When true, use_item() fires a straight fire shot that ignites what it hits.
## The shot uses projectile_speed and projectile_texture from above.
@export var fire_projectile: bool = false
## When true, the shot's burst calls ignite() on vines, braziers, and pods.
@export var ignites_fire: bool = false
## Damage dealt to enemies caught by the shot or its burst.
@export var fire_damage: int = 1
## How far the shot flies before it bursts on its own, in pixels.
@export var fire_range: float = 576.0
## Radius of the burst where the shot stops, in pixels.
@export var burst_radius: float = 72.0
## Seconds before the item can be used again.
@export var use_cooldown: float = 0.0

@export_group("Galeleaf Fan")
## When true, use_item() blows a gust in the facing direction. Callers read
## this flag and must not branch on item_name.
@export var galeleaf_fan: bool = false
## How far the gust reaches, in pixels.
@export var gust_range: float = 384.0
## Half-width of the gust cone, in pixels.
@export var gust_half_width: float = 96.0
