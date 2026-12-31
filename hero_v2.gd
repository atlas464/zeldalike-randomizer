class_name HeroV2
extends RefCounted
## Builds SpriteFrames for the v2 hero pass and holds the 1:1 collision
## and slash-hitbox numbers that match that art in 1920x1080 rooms.

const SHEET_PATH := "res://art/hero_v2/hero_v2_sheet.png"
const JSON_PATH := "res://art/hero_v2/hero_v2_frames.json"
## Native 192 px cells. The v2 sheet is drawn at 1080p size, so it stays 1:1.
const SCALE := 1.0
## Feet sit at cell (96, 168). Centered sprite origin is (96, 96), so offset
## y = 96 - 168 puts the feet on the player origin.
const SPRITE_OFFSET := Vector2(0, -72)
const BODY_SIZE := Vector2(84, 48)
const BODY_OFFSET := Vector2(0, 24)
## Fallback if the json is missing. slash_* total_duration_ms is 400.
const SWING_DURATION := 0.4
## Slash frames 0-3 are the immediate strike and extended blade. 4-5 recover.
const STRIKE_FRAME_LAST := 3
const ANIM_SPEED_MS := 1000.0

## Axis-aligned slash boxes in player space, sized to the drawn arcs at 1:1
## and then matched to the 6x world so reach stays the same in tiles.
const HITBOX_DOWN := {"size": Vector2(240, 132), "offset": Vector2(0, -36)}
const HITBOX_UP := {"size": Vector2(228, 96), "offset": Vector2(0, -114)}
const HITBOX_RIGHT := {"size": Vector2(144, 156), "offset": Vector2(78, -54)}
const HITBOX_LEFT := {"size": Vector2(144, 156), "offset": Vector2(-78, -54)}


static func build_sprite_frames() -> SpriteFrames:
	var sheet := load(SHEET_PATH) as Texture2D
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	if sheet == null or typeof(parsed) != TYPE_DICTIONARY:
		push_error("HeroV2: missing sheet or frames json")
		return frames
	var data: Dictionary = parsed
	var animations: Dictionary = data.get("animations", {})
	_add_walk_and_idle(frames, sheet, animations, "walk_down", "down")
	_add_walk_and_idle(frames, sheet, animations, "walk_right", "right")
	_add_walk_and_idle(frames, sheet, animations, "walk_up", "up")
	_add_slash(frames, sheet, animations, "slash_down", "down")
	_add_slash(frames, sheet, animations, "slash_right", "right")
	_add_slash(frames, sheet, animations, "slash_up", "up")
	# No left-facing art yet: reuse the right-facing strips. player.gd mirrors them.
	_copy_direction(frames, "right", "left")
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


## Full slash length from the json totals (400 ms). Used so ATTACK is not cut off.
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


static func _copy_direction(frames: SpriteFrames, from_dir: String, to_dir: String) -> void:
	for base in ["idle", "walk", "attack"]:
		var src := "%s_%s" % [base, from_dir]
		var dst := "%s_%s" % [base, to_dir]
		if not frames.has_animation(src):
			continue
		frames.add_animation(dst)
		frames.set_animation_loop(dst, frames.get_animation_loop(src))
		frames.set_animation_speed(dst, frames.get_animation_speed(src))
		for i in frames.get_frame_count(src):
			frames.add_frame(dst, frames.get_frame_texture(src, i), frames.get_frame_duration(src, i))
