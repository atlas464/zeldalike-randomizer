class_name PlacementTable
extends Resource
## Maps check IDs to item-table entries. Seed zero loads the vanilla table.
## Item name, unlocks, seed-zero location, and dependency notes stay on the
## ItemData row (AGENTS.md). This table only says which row a check holds.
## Chests look up contents by check ID. Callers never branch on item names.

## check id (String) -> ItemData
@export var placements: Dictionary = {}


## The item this check holds, or null when the table has no entry.
func item_for(check_id: String) -> ItemData:
	if check_id == "" or not placements.has(check_id):
		return null
	return placements[check_id] as ItemData


func has_check(check_id: String) -> bool:
	return check_id != "" and placements.has(check_id)


func check_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for key in placements.keys():
		ids.append(String(key))
	ids.sort()
	return ids
