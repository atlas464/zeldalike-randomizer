class_name HeroV2
extends RefCounted
## Builds SpriteFrames for the v4 hero pass (v3 walks in 192x192 cells, v4
## slashes in 336x336 cells) and holds the 1:1 collision and slash-hitbox
## numbers that match that art in 1920x1080 rooms.

const WALK_SHEET_PATH := "res://art/hero_v4/hero_v4_walks_192_sheet.png"
const SLASH_SHEET_PATH := "res://art/hero_v4/hero_v4_slashes_336_sheet.png"
const JSON_PATH := "res://art/hero_v4/hero_v4_frames.json"
const FRAMES_PATH := "res://art/hero_v4/hero_v4_frames.tres"
## Native cells. The sheets are drawn at 1080p size, so they stay 1:1.
const SCALE := 1.0
## Walk/idle: 192x192 cells, feet at cell (96, 168). Centered sprite origin is
## (96, 96), so offset y = 96 - 168 puts the feet on the player origin.
const SPRITE_OFFSET := Vector2(0, -72)
## Slash: 336x336 cells, feet at cell (168, 204). Centered origin is (168, 168),
## so offset y = 168 - 204 puts the same feet anchor on the player origin.
const SLASH_SPRITE_OFFSET := Vector2(0, -36)
## Solid body and hurtbox before the hitbox fixes (kept for the legacy flag and comparison).
const LEGACY_BODY_SIZE := Vector2(84, 48)
const LEGACY_BODY_OFFSET := Vector2(0, 24)
## Hitbox source of truth. The game reads owners.hero.implemented from it.
const HITBOX_DATA_PATH := "res://data/hitboxes.json"
## Fallbacks if the data file is missing: body 60x36 on the feet, hurtbox 54x72.
const BODY_SIZE := Vector2(60, 36)
const BODY_OFFSET := Vector2(0, -18)
const HURTBOX_SIZE := Vector2(54, 72)
const HURTBOX_OFFSET := Vector2(0, -36)
## Fallback if the json is missing. slash_* total_duration_ms is 267.
const SWING_DURATION := 0.267
## Slash frames 0-3 are the immediate strike and extended blade. 4-5 recover.
const STRIKE_FRAME_LAST := 3
const ANIM_SPEED_MS := 1000.0

## Slash boxes before the hitbox fixes, kept for comparison.
const PREVIOUS_HITBOX_DOWN := {"size": Vector2(240, 132), "offset": Vector2(0, -36)}
## Fallback per-direction slash boxes if the data file is missing. Down reaches
## one tile below the feet (Bryce's decision).
const HITBOX_DOWN := {"size": Vector2(168, 132), "offset": Vector2(0, 30)}
const HITBOX_UP := {"size": Vector2(156, 96), "offset": Vector2(0, -108)}
const HITBOX_RIGHT := {"size": Vector2(132, 108), "offset": Vector2(78, -48)}
const HITBOX_LEFT := {"size": Vector2(132, 108), "offset": Vector2(-78, -48)}

static var _data: Dictionary = {}
static var _data_loaded: bool = false


static func _hero_data() -> Dictionary:
	if not _data_loaded:
		_data_loaded = true
		if FileAccess.file_exists(HITBOX_DATA_PATH):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(HITBOX_DATA_PATH))
			if typeof(parsed) == TYPE_DICTIONARY:
				var owners: Dictionary = (parsed as Dictionary).get("owners", {})
				_data = owners.get("hero", {})
		if _data.is_empty():
			push_warning("HeroV2: %s missing or unreadable; using fallback boxes" % HITBOX_DATA_PATH)
	return _data


static func _box_from(entry: Variant, fallback_size: Vector2, fallback_offset: Vector2) -> Dictionary:
	if typeof(entry) != TYPE_DICTIONARY:
		return {"size": fallback_size, "offset": fallback_offset}
	var e: Dictionary = entry
	var size: Variant = e.get("size")
	var offset: Variant = e.get("offset")
	if typeof(size) != TYPE_ARRAY or typeof(offset) != TYPE_ARRAY:
		return {"size": fallback_size, "offset": fallback_offset}
	return {
		"size": Vector2(float(size[0]), float(size[1])),
		"offset": Vector2(float(offset[0]), float(offset[1])),
	}


## Hero solid body from data/hitboxes.json (implemented.body).
static func body_box() -> Dictionary:
	var impl: Dictionary = _hero_data().get("implemented", {})
	return _box_from(impl.get("body"), BODY_SIZE, BODY_OFFSET)


## Hero hurtbox from data/hitboxes.json (implemented.hurtbox).
static func hurtbox() -> Dictionary:
	var impl: Dictionary = _hero_data().get("implemented", {})
	return _box_from(impl.get("hurtbox"), HURTBOX_SIZE, HURTBOX_OFFSET)


## Sword box for a facing and sprite frame (0-based). Returns active=false on
## recovery frames, where the data carries no attack box.
static func sword_box(facing_4: Vector2, frame: int) -> Dictionary:
	var dir := "down"
	if facing_4 == Vector2.UP:
		dir = "up"
	elif facing_4 == Vector2.LEFT:
		dir = "left"
	elif facing_4 == Vector2.RIGHT:
		dir = "right"
	var mirror := dir == "left"
	var anims: Dictionary = _hero_data().get("animations", {})
	var anim: Dictionary = anims.get("slash_%s" % dir, {})
	if anim.has("mirror_of"):
		mirror = true
		anim = anims.get(String(anim["mirror_of"]), {})
	var frames: Array = (anim.get("implemented", {}) as Dictionary).get("frames", [])
	var result: Dictionary
	if frame >= 0 and frame < frames.size() and typeof(frames[frame]) == TYPE_DICTIONARY:
		var entry: Dictionary = frames[frame]
		if typeof(entry.get("attack")) != TYPE_DICTIONARY:
			result = hitbox_for(facing_4).duplicate()
			result["active"] = false
			if mirror:
				var ro: Vector2 = result["offset"]
				result["offset"] = Vector2(-ro.x, ro.y)
			return result
		result = _box_from(entry["attack"], Vector2.ZERO, Vector2.ZERO)
		result["active"] = is_strike_frame(frame)
	else:
		result = hitbox_for(facing_4).duplicate()
		result["active"] = is_strike_frame(frame)
	if mirror and dir == "left":
		var off: Vector2 = result["offset"]
		result["offset"] = Vector2(-off.x, off.y)
	return result


## Fallback per-direction hammer boxes (feet-anchor coords, active on impact frame 1).
const HAMMER_DOWN := {"size": Vector2(108, 108), "offset": Vector2(0, 42)}
const HAMMER_UP := {"size": Vector2(108, 96), "offset": Vector2(0, -96)}
const HAMMER_RIGHT := {"size": Vector2(108, 96), "offset": Vector2(66, -42)}
const HAMMER_LEFT := {"size": Vector2(108, 96), "offset": Vector2(-66, -42)}


## Hammer box for a facing and swing frame (0-based, 0..2). Active only on impact.
static func hammer_box(facing_4: Vector2, frame: int) -> Dictionary:
	var dir := "down"
	if facing_4 == Vector2.UP:
		dir = "up"
	elif facing_4 == Vector2.LEFT:
		dir = "left"
	elif facing_4 == Vector2.RIGHT:
		dir = "right"
	var items: Dictionary = _hero_data().get("melee_items", {})
	var impl: Dictionary = (items.get("hammer", {}) as Dictionary).get("implemented", {})
	var active_frames: Array = impl.get("active_frames", [1])
	var is_active := false
	for af in active_frames:
		if int(af) == frame:
			is_active = true
			break
	var dirs: Dictionary = impl.get("directions", {})
	var entry: Variant = dirs.get(dir)
	var mirror := false
	if typeof(entry) == TYPE_DICTIONARY and (entry as Dictionary).has("mirror_of"):
		mirror = true
		entry = dirs.get(String((entry as Dictionary)["mirror_of"]))
	var fallback := HAMMER_DOWN
	if dir == "up":
		fallback = HAMMER_UP
	elif dir == "right":
		fallback = HAMMER_RIGHT
	elif dir == "left":
		fallback = HAMMER_LEFT
	var result := _box_from(entry, fallback["size"], fallback["offset"])
	if mirror:
		var off: Vector2 = result["offset"]
		result["offset"] = Vector2(-off.x, off.y)
	result["active"] = is_active
	return result


## Sprite offset that puts the feet anchor of the current animation's cell on
## the player origin: 336 px slash cells use (0, -36), 192 px walk/idle cells (0, -72).
static func sprite_offset_for(anim_name: StringName) -> Vector2:
	return SLASH_SPRITE_OFFSET if String(anim_name).begins_with("attack_") else SPRITE_OFFSET


## Left-facing walk/idle reuse the right-facing art and are mirrored. The left
## slash is drawn separately (right-handed), so attack_left is never flipped.
static func sprite_flip_for(anim_name: StringName, facing_4: Vector2) -> bool:
	return facing_4 == Vector2.LEFT and not String(anim_name).begins_with("attack_")


static func build_sprite_frames() -> SpriteFrames:
	var walk_sheet := load(WALK_SHEET_PATH) as Texture2D
	var slash_sheet := load(SLASH_SHEET_PATH) as Texture2D
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	if walk_sheet == null or slash_sheet == null or typeof(parsed) != TYPE_DICTIONARY:
		push_error("HeroV2: missing sheet or frames json")
		return frames
	var data: Dictionary = parsed
	var animations: Dictionary = data.get("animations", {})
	_add_walk_and_idle(frames, walk_sheet, animations, "walk_down", "down")
	_add_walk_and_idle(frames, walk_sheet, animations, "walk_right", "right")
	_add_walk_and_idle(frames, walk_sheet, animations, "walk_up", "up")
	_add_slash(frames, slash_sheet, animations, "slash_down", "down")
	_add_slash(frames, slash_sheet, animations, "slash_right", "right")
	_add_slash(frames, slash_sheet, animations, "slash_up", "up")
	# Left walk/idle reuse the right-facing strips; player.gd mirrors them.
	for base in ["idle", "walk"]:
		_copy_animation(frames, "%s_right" % base, "%s_left" % base)
	# Left slash is its own drawn row, not a mirror of the right slash.
	_add_slash(frames, slash_sheet, animations, "slash_left", "left")
	return frames


static func hitbox_for(facing_4: Vector2) -> Dictionary:
	if facing_4 == Vector2.UP:
		return HITBOX_UP
	if facing_4 == Vector2.LEFT:
		return HITBOX_LEFT
	if facing_4 == Vector2.RIGHT:
		return HITBOX_RIGHT
	return HITBOX_DOWN


static func is_strike_frame(frame: int) -> bool:
	return frame >= 0 and frame <= STRIKE_FRAME_LAST


## Full slash length from the json totals (267 ms). Used so ATTACK is not cut off.
static func slash_duration_seconds() -> float:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return SWING_DURATION
	var animations: Dictionary = (parsed as Dictionary).get("animations", {})
	var total_ms := 0.0
	for key in ["slash_down", "slash_right", "slash_up"]:
		var info: Variant = animations.get(key, {})
		if typeof(info) != TYPE_DICTIONARY:
			continue
		total_ms = maxf(total_ms, float((info as Dictionary).get("total_duration_ms", 0)))
		if total_ms <= 0.0:
			var frames: Array = (info as Dictionary).get("frames", [])
			var sum_ms := 0.0
			for entry in frames:
				if typeof(entry) == TYPE_DICTIONARY:
					sum_ms += float((entry as Dictionary).get("duration_ms", 0))
			total_ms = maxf(total_ms, sum_ms)
	if total_ms <= 0.0:
		return SWING_DURATION
	return total_ms / 1000.0


static func _add_walk_and_idle(frames: SpriteFrames, sheet: Texture2D, animations: Dictionary, json_name: String, dir: String) -> void:
	var walk_name := "walk_%s" % dir
	var idle_name := "idle_%s" % dir
	_add_json_animation(frames, sheet, animations.get(json_name, {}), walk_name, true)
	if not frames.has_animation(walk_name) or frames.get_frame_count(walk_name) == 0:
		return
	frames.add_animation(idle_name)
	frames.set_animation_loop(idle_name, true)
	frames.set_animation_speed(idle_name, ANIM_SPEED_MS)
	frames.add_frame(idle_name, frames.get_frame_texture(walk_name, 0), 100.0)


static func _add_slash(frames: SpriteFrames, sheet: Texture2D, animations: Dictionary, json_name: String, dir: String) -> void:
	# player.gd still asks for attack_<dir>.
	_add_json_animation(frames, sheet, animations.get(json_name, {}), "attack_%s" % dir, false)


static func _add_json_animation(frames: SpriteFrames, sheet: Texture2D, anim_data: Variant, anim_name: String, loop: bool) -> void:
	if typeof(anim_data) != TYPE_DICTIONARY:
		push_error("HeroV2: missing animation %s" % anim_name)
		return
	var info: Dictionary = anim_data
	frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, loop)
	frames.set_animation_speed(anim_name, ANIM_SPEED_MS)
	var json_frames: Array = info.get("frames", [])
	for entry in json_frames:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var frame: Dictionary = entry
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(
			float(frame.get("x", 0)),
			float(frame.get("y", 0)),
			float(frame.get("w", 192)),
			float(frame.get("h", 192))
		)
		atlas.filter_clip = true
		frames.add_frame(anim_name, atlas, float(frame.get("duration_ms", 100)))


static func _copy_animation(frames: SpriteFrames, src: String, dst: String) -> void:
	if not frames.has_animation(src):
		return
	frames.add_animation(dst)
	frames.set_animation_loop(dst, frames.get_animation_loop(src))
	frames.set_animation_speed(dst, frames.get_animation_speed(src))
	for i in frames.get_frame_count(src):
		frames.add_frame(dst, frames.get_frame_texture(src, i), frames.get_frame_duration(src, i))
