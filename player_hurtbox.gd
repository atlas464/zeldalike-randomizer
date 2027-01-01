class_name PlayerHurtbox
extends RefCounted
## Helpers for the hero's hurtbox (docs/HITBOXES.md HB1, HB2).
## The hurtbox is the Player/Hurtbox Area2D on physics layer 6 (bit 32).

## Physics layer bit of the player hurtbox.
const LAYER := 32


## The hero that owns a hurtbox area, or null for any other area.
static func player_of(area: Area2D) -> Player:
	if area == null or area.name != "Hurtbox":
		return null
	return area.get_parent() as Player
