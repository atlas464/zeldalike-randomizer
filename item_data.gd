class_name ItemData
extends Resource
## One row of the item data table.
##
## Fields match DESIGN.md: name, what it enables, starting location on the
## fixed (seed-zero) playthrough, and dependency notes. Combat items also carry
## the data for a sword-like swing. Callers must use these fields and must not
## branch on item_name.

@export var item_name: String = ""
@export var unlocks: String = ""
@export var starting_location: String = ""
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
@export var projectile_speed: float = 160.0
@export var projectile_texture: Texture2D
## Played when the item is used, if set. Melee swings keep their own swing sounds.
@export var use_sound: AudioStream
