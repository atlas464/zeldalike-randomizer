extends Node
## Run state that survives room changes: equipped item, collected items, small
## keys, opened doors and chests, room flags, health, currency, and where the
## next doorway should place the hero. Items are compared by their table
## resource path and handled by their data flags, never by name.

const MUSIC_OVERWORLD := "res://assets/audio/music/music_overworld_dark.ogg"
const MUSIC_DUNGEON := "res://assets/audio/music/music_dungeon.ogg"
const MUSIC_BOSS := "res://assets/audio/music/music_boss.ogg"
const MUSIC_TITLE := "res://assets/audio/music/music_title.ogg"

## Where the hero restarts after losing all health inside a dungeon room.
const DUNGEON_RESPAWN_SCENE := "res://rooms/d1_entrance.tscn"
const DUNGEON_RESPAWN_MARKER := "FromSouth"
## Upper limit for the currency counter.
const MAX_CURRENCY := 999
## Upper limit for max health, in half-heart units (20 full hearts).
const MAX_HEALTH_CAP := 40
## Seed-zero check contents. Later shuffles replace placement_table.
const VANILLA_PLACEMENT_PATH := "res://placements/vanilla.tres"
## First scene of a new run.
const START_SCENE := "res://overworld.tscn"
const TITLE_SCENE := "res://title_screen.tscn"

signal equipment_changed(item: ItemData)
## Emitted when the small-key count changes.
signal keys_changed(count: int)
## Emitted when the dungeon map, wayfinder, boss key, or key count changes.
signal dungeon_items_changed
## Emitted when health or max health changes. Values are half-heart units.
signal health_changed(current: int, maximum: int)
signal currency_changed(amount: int)
## Emitted after collect_item() has applied an entry.
signal item_collected(item: ItemData)
## Emitted when health reaches 0, before the respawn.
signal player_defeated

var arrival_marker: String = ""
var arrival_facing: Vector2 = Vector2.ZERO
var equipped_path: String = ""
## Equippable entries the player owns, in pickup order. Drives the item grid.
var collected_paths: PackedStringArray = PackedStringArray()
## Non-equippable entries the player owns (boss key, map, wayfinder). path -> true.
var owned_paths: Dictionary = {}
var switch_smashed: bool = false
## Dungeon 2 Canopy Switch. Saved with room_flags under d2_canopy_switch.
var canopy_switch_pulled: bool:
	get:
		return has_flag("d2_canopy_switch")
	set(value):
		set_flag("d2_canopy_switch", value)

## Dungeon 3 Gale Switch. Saved with room_flags under d3_gale_switch.
var gale_switch_spun: bool:
	get:
		return has_flag("d3_gale_switch")
	set(value):
		set_flag("d3_gale_switch", value)

## Dungeon 3 Vane Wheel. Saved with room_flags under d3_vane_wheel.
var vane_wheel_spun: bool:
	get:
		return has_flag("d3_vane_wheel")
	set(value):
		set_flag("d3_vane_wheel", value)

## Dungeon the hero is in now. Rooms set it through their dungeon_id (room.gd).
var current_dungeon_id: String = "dungeon_1"
## Dungeon items are kept per dungeon, keyed by dungeon id.
## dungeon id -> small keys held for that dungeon.
var small_keys_by_dungeon: Dictionary = {}
## dungeon id -> true when that dungeon's map is owned.
var dungeon_maps: Dictionary = {}
## dungeon id -> true when that dungeon's wayfinder is owned.
var wayfinders: Dictionary = {}
## dungeon id -> true when that dungeon's boss key is owned.
var boss_keys: Dictionary = {}
## owned_paths values: entries that are dungeon items are stored as
## "path@dungeon_id" so the same entry can be owned for one dungeon only.
## door id -> true for small-key doors that have been opened.
var unlocked_doors: Dictionary = {}
## chest id -> true for chests that have been opened.
var opened_chests: Dictionary = {}
## flag id -> value for burned vines, lit braziers, cleared hooks, and so on.
var room_flags: Dictionary = {}
## room id -> true for every room the hero has entered.
var visited_rooms: Dictionary = {}
## Room id of the room the hero is in now (see room.gd).
var current_room_id: String = ""

var player_max_health: int = 6
var player_health: int = 6
var currency: int = 0
## Active check-id -> item map. Seed zero uses the vanilla table.
var placement_table: PlacementTable

## "room scene path#node name" for enemies that have already been killed.
var _defeated: Dictionary = {}
var _music_track: String = ""
var _music_scene: String = ""
var _music: AudioStreamPlayer

## Active save slot, or -1 when no run is in progress.
var current_slot: int = -1
## Randomizer seed for this run. Seed zero is the fixed first playthrough.
var save_seed: int = SaveData.DEFAULT_SEED
## Shuffle mode for this run. "fixed" is the seed-zero layout.
var shuffle_mode: String = SaveData.DEFAULT_SHUFFLE_MODE
## Scene the hero should resume in. Updated when a play scene loads.
var current_scene_path: String = START_SCENE
## Overworld grid id such as "D4" (docs/OVERWORLD.md). Empty on the current
## single-screen overworld; later screens can set it without a format break.
var overworld_screen: String = ""
## Last saved hero position. Negative means the scene default spawn.
var player_x: float = -1.0
var player_y: float = -1.0
## Unknown save keys kept across load and save for later systems.
var save_extras: Dictionary = {}
## When false, room changes do not write the current slot (used by tests).
var autosave_enabled: bool = true
var _saves: SaveData = SaveData.new()
var _skip_next_autosave: bool = false


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.volume_db = -10.0
	add_child(_music)
	load_vanilla_placements()
	if OS.get_cmdline_user_args().has("--verify-placements"):
		call_deferred("_run_headless_placement_verify")
	if OS.get_cmdline_user_args().has("--dungeon2"):
		call_deferred("_start_dungeon2_debug")
	if OS.get_cmdline_user_args().has("--dungeon3"):
		call_deferred("_start_dungeon3_debug")


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var path := scene.scene_file_path
	if path == _music_scene:
		return
	_music_scene = path
	_play_music_for(path)
	_on_scene_changed(path)


func _play_music_for(scene_path: String) -> void:
	var track := ""
	if scene_path.ends_with("title_screen.tscn"):
		track = MUSIC_TITLE
	elif scene_path.ends_with("overworld.tscn"):
		track = MUSIC_OVERWORLD
	elif scene_path.ends_with("boss_room.tscn"):
		track = MUSIC_BOSS
	elif scene_path.contains("/rooms/"):
		track = MUSIC_DUNGEON
	if track == "" or track == _music_track:
		return
	_music_track = track
	_music.stream = load(track)
	_music.play()


func play_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


# --- Enemies ---------------------------------------------------------------

func mark_defeated(enemy: Node) -> void:
	var key := node_key(enemy)
	if key != "":
		_defeated[key] = true


func is_defeated(enemy: Node) -> bool:
	var key := node_key(enemy)
	return key != "" and _defeated.has(key)


## Stable "room scene path#node name" id for a node placed in a room scene.
## Used as the fallback id for enemies, chests, doors, and flags.
func node_key(node: Node) -> String:
	if node == null:
		return ""
	var room := node.get_parent()
	var path := room.scene_file_path if room != null else ""
	if path == "" and node.is_inside_tree():
		var scene := node.get_tree().current_scene
		path = scene.scene_file_path if scene != null else ""
	if path == "" or node.name == "":
		return ""
	return "%s#%s" % [path, String(node.name)]


# --- Equipment -------------------------------------------------------------

func remember_equipment(player: Player) -> void:
	var item := player.item_slot as ItemData
	equipped_path = item.resource_path if item != null else ""


func equip(item: ItemData) -> void:
	if item == null:
		equipped_path = ""
		_sync_player(null)
		equipment_changed.emit(null)
		return
	if not item.equippable:
		return
	equipped_path = item.resource_path
	collect(item)
	_sync_player(item)
	equipment_changed.emit(item)


func cycle_equipped(step: int) -> void:
	if collected_paths.is_empty():
		return
	var current := collected_paths.find(equipped_path)
	var index := 0
	if current < 0:
		index = 0 if step >= 0 else collected_paths.size() - 1
	else:
		index = posmod(current + step, collected_paths.size())
	equip(load(collected_paths[index]) as ItemData)


func _sync_player(item: ItemData) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var player := scene.get_node_or_null("Player") as Player
	if player != null:
		player.item_slot = item


## Records ownership of an entry without applying its pickup effects.
## Equippable entries join the item grid; others are only marked as owned.
func collect(item: ItemData) -> void:
	if item == null:
		return
	var path := item.resource_path
	if path == "":
		return
	if not item.equippable:
		owned_paths[path] = true
		return
	if collected_paths.has(path):
		return
	collected_paths.append(path)


## Applies everything an entry grants when it is picked up from a chest, a
## pickup, or a drop. Reads only data flags. Auto-equips an equippable entry
## when the hero's slot is empty.
func collect_item(item: ItemData, player: Player = null) -> void:
	if item == null:
		return
	var dungeon_changed := false
	if item.is_small_key:
		add_small_key(item.dungeon_id, 1)
	if item.is_boss_key and not has_boss_key(item.dungeon_id):
		grant_boss_key(item.dungeon_id)
		dungeon_changed = true
	if item.is_dungeon_map and not has_dungeon_map(item.dungeon_id):
		grant_dungeon_map(item.dungeon_id)
		dungeon_changed = true
	if item.is_wayfinder and not has_wayfinder(item.dungeon_id):
		grant_wayfinder(item.dungeon_id)
		dungeon_changed = true
	if item.grants_max_health > 0:
		add_max_health(item.grants_max_health)
	if item.grants_health > 0:
		heal_player(item.grants_health)
	if item.grants_currency != 0:
		add_currency(item.grants_currency)
	if item.equippable:
		collect(item)
		if player != null and player.item_slot == null:
			player.item_slot = item
			equip(item)
		elif player == null and equipped_path == "":
			equip(item)
		else:
			equipment_changed.emit(equipped_item())
	elif item.is_boss_key or item.is_dungeon_map or item.is_wayfinder:
		owned_paths[_owned_key(item)] = true
	if dungeon_changed:
		dungeon_items_changed.emit()
	item_collected.emit(item)


func has_item(item: ItemData) -> bool:
	if item == null:
		return true
	var path := item.resource_path
	if path == "":
		return false
	return path == equipped_path or collected_paths.has(path) or owned_paths.has(_owned_key(item))


## Ownership key for an entry: dungeon items are keyed by their dungeon.
func _owned_key(item: ItemData) -> String:
	if item.is_boss_key or item.is_dungeon_map or item.is_wayfinder:
		return "%s@%s" % [item.resource_path, resolve_dungeon_id(item.dungeon_id)]
	return item.resource_path


func same_item(a: ItemData, b: ItemData) -> bool:
	if a == null or b == null:
		return false
	return a.resource_path != "" and a.resource_path == b.resource_path


func equipped_item() -> ItemData:
	if equipped_path == "":
		return null
	return load(equipped_path) as ItemData


# --- Dungeon items (per dungeon) ---------------------------------------------

## Empty dungeon ids mean the dungeon the hero is in now.
func resolve_dungeon_id(dungeon_id: String = "") -> String:
	return current_dungeon_id if dungeon_id == "" else dungeon_id


func get_small_keys(dungeon_id: String = "") -> int:
	return int(small_keys_by_dungeon.get(resolve_dungeon_id(dungeon_id), 0))


func add_small_key(dungeon_id: String = "", amount: int = 1) -> void:
	if amount <= 0:
		return
	var id := resolve_dungeon_id(dungeon_id)
	small_keys_by_dungeon[id] = get_small_keys(id) + amount
	keys_changed.emit(get_small_keys())
	dungeon_items_changed.emit()


## Spends one small key of a dungeon. Returns false, and changes nothing,
## when none are held for that dungeon.
func spend_small_key(dungeon_id: String = "") -> bool:
	var id := resolve_dungeon_id(dungeon_id)
	if get_small_keys(id) <= 0:
		return false
	small_keys_by_dungeon[id] = get_small_keys(id) - 1
	keys_changed.emit(get_small_keys())
	dungeon_items_changed.emit()
	return true


func has_dungeon_map(dungeon_id: String = "") -> bool:
	return dungeon_maps.has(resolve_dungeon_id(dungeon_id))


func grant_dungeon_map(dungeon_id: String = "") -> void:
	dungeon_maps[resolve_dungeon_id(dungeon_id)] = true
	dungeon_items_changed.emit()


func has_wayfinder(dungeon_id: String = "") -> bool:
	return wayfinders.has(resolve_dungeon_id(dungeon_id))


func grant_wayfinder(dungeon_id: String = "") -> void:
	wayfinders[resolve_dungeon_id(dungeon_id)] = true
	dungeon_items_changed.emit()


func has_boss_key(dungeon_id: String = "") -> bool:
	return boss_keys.has(resolve_dungeon_id(dungeon_id))


func grant_boss_key(dungeon_id: String = "") -> void:
	boss_keys[resolve_dungeon_id(dungeon_id)] = true
	dungeon_items_changed.emit()


## True when the hero may pass a door that requires this entry. Boss-key
## entries are checked per dungeon; every other entry by ownership.
func meets_requirement(item: ItemData, dungeon_id: String = "") -> bool:
	if item == null:
		return true
	if item.is_boss_key:
		return has_boss_key(dungeon_id if dungeon_id != "" else item.dungeon_id)
	return has_item(item)


# --- Doors -------------------------------------------------------------------


func is_door_unlocked(door_id: String) -> bool:
	return door_id != "" and unlocked_doors.has(door_id)


func unlock_door(door_id: String) -> void:
	if door_id != "":
		unlocked_doors[door_id] = true


# --- Placements --------------------------------------------------------------

func load_vanilla_placements() -> void:
	placement_table = load(VANILLA_PLACEMENT_PATH) as PlacementTable


## Debug/test entry. Dungeon 2 is not linked to the overworld yet.
## godot --path . -- --dungeon2
func _start_dungeon2_debug() -> void:
	reset_run()
	current_dungeon_id = "dungeon_2"
	arrival_marker = "FromSouth"
	arrival_facing = Vector2.UP
	get_tree().change_scene_to_file("res://rooms/d2_entrance.tscn")


## Debug/test entry. Dungeon 3 is not linked to the overworld yet.
## godot --path . -- --dungeon3
func _start_dungeon3_debug() -> void:
	reset_run()
	current_dungeon_id = "dungeon_3"
	arrival_marker = "FromSouth"
	arrival_facing = Vector2.UP
	get_tree().change_scene_to_file("res://rooms/d3_entrance.tscn")


## Headless/debug: godot --headless --path . -- --verify-placements
func _run_headless_placement_verify() -> void:
	var problems := PlacementVerify.vanilla_mismatches(placement_table)
	problems.append_array(PlacementVerify.runtime_mismatches())
	get_tree().quit(PlacementVerify.report(problems))


func set_placement_table(table: PlacementTable) -> void:
	placement_table = table


## Item this check holds. Lookup is by check ID against the placement table.
## Callers must not branch on item names. A missing check returns null.
func placed_item(check_id: String) -> ItemData:
	if placement_table != null:
		return placement_table.item_for(check_id)
	return null


# --- Chests, flags, rooms ----------------------------------------------------

func is_chest_opened(chest_id: String) -> bool:
	return chest_id != "" and opened_chests.has(chest_id)


func mark_chest_opened(chest_id: String) -> void:
	if chest_id != "":
		opened_chests[chest_id] = true


func set_flag(flag_id: String, value: bool = true) -> void:
	if flag_id == "":
		return
	if value:
		room_flags[flag_id] = true
	else:
		room_flags.erase(flag_id)


func has_flag(flag_id: String) -> bool:
	return flag_id != "" and room_flags.has(flag_id)


func mark_room_visited(room_id: String) -> void:
	if room_id == "":
		return
	current_room_id = room_id
	if not visited_rooms.has(room_id):
		visited_rooms[room_id] = true
		dungeon_items_changed.emit()


func is_room_visited(room_id: String) -> bool:
	return visited_rooms.has(room_id)


# --- Health and currency -----------------------------------------------------

## Removes health in half-heart units. Returns the health left.
func damage_player(amount: int) -> int:
	if DebugMode.infinite_health:
		return player_health
	if amount <= 0 or player_health <= 0:
		return player_health
	player_health = maxi(player_health - amount, 0)
	health_changed.emit(player_health, player_max_health)
	return player_health


func heal_player(amount: int) -> void:
	if amount <= 0:
		return
	var before := player_health
	player_health = mini(player_health + amount, player_max_health)
	if player_health != before:
		health_changed.emit(player_health, player_max_health)


func restore_full_health() -> void:
	player_health = player_max_health
	health_changed.emit(player_health, player_max_health)


## Raises max health (half-heart units) and fills the new space.
func add_max_health(amount: int) -> void:
	if amount <= 0:
		return
	var grown := mini(player_max_health + amount, MAX_HEALTH_CAP) - player_max_health
	player_max_health += grown
	player_health = mini(player_health + amount, player_max_health)
	health_changed.emit(player_health, player_max_health)


func add_currency(amount: int) -> void:
	var before := currency
	currency = clampi(currency + amount, 0, MAX_CURRENCY)
	if currency != before:
		currency_changed.emit(currency)


## Spends currency. Returns false, and changes nothing, when there is not enough.
func spend_currency(amount: int) -> bool:
	if amount < 0 or currency < amount:
		return false
	add_currency(-amount)
	return true


## Restarts the hero after health reaches 0: full health, equipment kept.
## Inside a dungeon room the hero returns to the dungeon entrance; elsewhere
## the current scene reloads with its default start point.
func respawn_after_defeat(player: Player) -> void:
	player_defeated.emit()
	if player != null:
		remember_equipment(player)
	restore_full_health()
	var scene := get_tree().current_scene
	var path := scene.scene_file_path if scene != null else ""
	if path.contains("/rooms/"):
		var respawn := DUNGEON_RESPAWN_SCENE
		if current_dungeon_id == "dungeon_2":
			respawn = "res://rooms/d2_entrance.tscn"
		elif current_dungeon_id == "dungeon_3":
			respawn = "res://rooms/d3_entrance.tscn"
		if ResourceLoader.exists(respawn):
			arrival_marker = DUNGEON_RESPAWN_MARKER
			arrival_facing = Vector2.UP
			path = respawn
	else:
		arrival_marker = ""
		arrival_facing = Vector2.ZERO
	if path == "":
		path = "res://overworld.tscn"
	get_tree().call_deferred("change_scene_to_file", path)


# --- Save and load -----------------------------------------------------------

func saves() -> SaveData:
	return _saves


## Point saves at another folder. Tests use this so they never touch real slots.
func use_save_dir(dir: String) -> void:
	_saves = SaveData.new(dir)


func reset_run() -> void:
	arrival_marker = ""
	arrival_facing = Vector2.ZERO
	equipped_path = ""
	collected_paths = PackedStringArray()
	owned_paths = {}
	switch_smashed = false
	current_dungeon_id = "dungeon_1"
	small_keys_by_dungeon = {}
	dungeon_maps = {}
	wayfinders = {}
	boss_keys = {}
	unlocked_doors = {}
	opened_chests = {}
	room_flags = {}
	visited_rooms = {}
	current_room_id = ""
	player_max_health = 6
	player_health = 6
	currency = 0
	_defeated = {}
	load_vanilla_placements()
	save_seed = SaveData.DEFAULT_SEED
	shuffle_mode = SaveData.DEFAULT_SHUFFLE_MODE
	current_scene_path = START_SCENE
	overworld_screen = ""
	player_x = -1.0
	player_y = -1.0
	save_extras = {}
	_emit_state_signals()


func capture_save() -> Dictionary:
	_remember_live_player()
	return _saves.make_record({
		"seed": save_seed,
		"shuffle_mode": shuffle_mode,
		"saved_at": int(Time.get_unix_time_from_system()),
		"scene_path": current_scene_path,
		"current_room_id": current_room_id,
		"overworld_screen": overworld_screen,
		"player_x": player_x,
		"player_y": player_y,
		"current_dungeon_id": current_dungeon_id,
		"equipped_path": equipped_path,
		"collected_paths": Array(collected_paths),
		"owned_paths": owned_paths.duplicate(),
		"switch_smashed": switch_smashed,
		"small_keys_by_dungeon": small_keys_by_dungeon.duplicate(),
		"dungeon_maps": dungeon_maps.duplicate(),
		"wayfinders": wayfinders.duplicate(),
		"boss_keys": boss_keys.duplicate(),
		"unlocked_doors": unlocked_doors.duplicate(),
		"opened_chests": opened_chests.duplicate(),
		"room_flags": room_flags.duplicate(),
		"visited_rooms": visited_rooms.duplicate(),
		"player_max_health": player_max_health,
		"player_health": player_health,
		"currency": currency,
		"defeated": _defeated.duplicate(),
		"extras": save_extras.duplicate(true),
	})


## Restores run state from a validated save record. Returns false when the
## record cannot be applied. Does not change scenes.
func apply_save(record: Dictionary) -> bool:
	var checked := _saves.validate(record)
	if not checked["ok"]:
		return false
	var data: Dictionary = checked["data"]
	save_seed = int(data["seed"])
	shuffle_mode = str(data["shuffle_mode"])
	current_scene_path = str(data["scene_path"])
	current_room_id = str(data["current_room_id"])
	overworld_screen = str(data.get("overworld_screen", ""))
	player_x = float(data.get("player_x", -1.0))
	player_y = float(data.get("player_y", -1.0))
	save_extras = (data.get("extras", {}) as Dictionary).duplicate(true)
	current_dungeon_id = str(data["current_dungeon_id"])
	equipped_path = str(data["equipped_path"])
	collected_paths = PackedStringArray(data["collected_paths"])
	owned_paths = (data["owned_paths"] as Dictionary).duplicate()
	switch_smashed = bool(data["switch_smashed"])
	small_keys_by_dungeon = (data["small_keys_by_dungeon"] as Dictionary).duplicate()
	dungeon_maps = (data["dungeon_maps"] as Dictionary).duplicate()
	wayfinders = (data["wayfinders"] as Dictionary).duplicate()
	boss_keys = (data["boss_keys"] as Dictionary).duplicate()
	unlocked_doors = (data["unlocked_doors"] as Dictionary).duplicate()
	opened_chests = (data["opened_chests"] as Dictionary).duplicate()
	room_flags = (data["room_flags"] as Dictionary).duplicate()
	visited_rooms = (data["visited_rooms"] as Dictionary).duplicate()
	player_max_health = int(data["player_max_health"])
	player_health = int(data["player_health"])
	currency = int(data["currency"])
	_defeated = (data["defeated"] as Dictionary).duplicate()
	arrival_marker = ""
	arrival_facing = Vector2.ZERO
	_emit_state_signals()
	return true


func save_slot(slot: int) -> bool:
	if not _saves.is_valid_slot(slot):
		return false
	if not _saves.write_slot(slot, capture_save()):
		return false
	current_slot = slot
	_saves.remember_last_slot(slot)
	return true


func save_current_slot() -> bool:
	if current_slot < 0:
		return false
	return save_slot(current_slot)


## Loads a slot into memory. Does not change scenes. Missing or corrupt files
## leave the current run untouched and return false.
func load_slot(slot: int) -> bool:
	var result := _saves.read_slot(slot)
	if int(result["status"]) != SaveData.Status.OK:
		return false
	if not apply_save(result["data"] as Dictionary):
		return false
	current_slot = slot
	_saves.remember_last_slot(slot)
	return true


func continue_slot() -> int:
	return _saves.last_slot()


func has_continue() -> bool:
	return continue_slot() >= 0


## Starts a fresh run in a slot and writes the opening save.
func begin_new_game(slot: int) -> bool:
	if not _saves.is_valid_slot(slot):
		return false
	reset_run()
	current_slot = slot
	current_scene_path = START_SCENE
	_skip_next_autosave = true
	return save_slot(slot)


## Loads a slot and returns the scene path to start. Continue and Load Game
## restore run state, then start at the default overworld spawn. Saved
## scene_path, player_x, and player_y stay in the save format and in memory
## after load_slot(), but they are not used to resume play.
func begin_load_game(slot: int) -> String:
	if not load_slot(slot):
		return ""
	_skip_next_autosave = true
	current_scene_path = START_SCENE
	current_room_id = ""
	arrival_marker = ""
	arrival_facing = Vector2.ZERO
	overworld_screen = "D4"
	return START_SCENE


func quit_to_title() -> void:
	save_current_slot()
	current_slot = -1
	reset_run()
	if get_tree() != null:
		get_tree().paused = false
		get_tree().call_deferred("change_scene_to_file", TITLE_SCENE)


func _on_scene_changed(path: String) -> void:
	if path.ends_with("title_screen.tscn"):
		return
	if path == "":
		return
	current_scene_path = path
	if _skip_next_autosave:
		_skip_next_autosave = false
		return
	if autosave_enabled and current_slot >= 0:
		save_current_slot()


func _remember_live_player() -> void:
	if not is_inside_tree():
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	var player := scene.get_node_or_null("Player") as Player
	if player != null:
		remember_equipment(player)
		player_x = player.global_position.x
		player_y = player.global_position.y


func _emit_state_signals() -> void:
	equipment_changed.emit(equipped_item())
	keys_changed.emit(get_small_keys())
	dungeon_items_changed.emit()
	health_changed.emit(player_health, player_max_health)
	currency_changed.emit(currency)
