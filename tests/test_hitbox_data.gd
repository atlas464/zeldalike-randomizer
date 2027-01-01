extends "res://tests/assertions.gd"
## Draft hitbox data (data/hitboxes.json) and the debug viewer stay consistent
## with the hero frames json. The game loads the implemented hero boxes from it.

const DATA_PATH := "res://data/hitboxes.json"
const FRAMES_PATH := "res://art/hero_v4/hero_v4_frames.json"


func _ints(values: Array) -> Array:
	var out: Array = []
	for v in values:
		out.append(int(v))
	return out


func _json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}


func test_hitbox_data_loads_and_names_the_hero_anchor() -> void:
	var data := _json(DATA_PATH)
	assert_false(data.is_empty(), "data/hitboxes.json parses")
	var hero: Dictionary = data["owners"]["hero"]
	assert_eq(hero["anchor"], "feet")
	assert_eq(_ints(hero["feet_anchor_cell"]), [96, 168])
	assert_eq(_ints(hero["cell"]), [192, 192])


func test_hitbox_data_matches_hero_frame_counts_and_timings() -> void:
	var hero: Dictionary = _json(DATA_PATH)["owners"]["hero"]
	var frames: Dictionary = _json(FRAMES_PATH)["animations"]
	for dir in ["down", "right", "up"]:
		var slash: Dictionary = hero["animations"]["slash_%s" % dir]
		var src: Array = frames["slash_%s" % dir]["frames"]
		assert_eq(slash["implemented"]["frames"].size(), src.size(), "slash_%s has one implemented entry per drawn frame" % dir)
		var timing: Array = []
		for f in src:
			timing.append(int(f["duration_ms"]))
		assert_eq(_ints(slash["timing_ms"]), timing, "slash_%s implemented timing matches the frames json" % dir)
		var total := 0
		for ms in slash["implemented"]["timing_ms"]:
			total += int(ms)
		assert_eq(slash["implemented"]["timing_ms"].size(), src.size())
		assert_true(total > 0)


func test_implemented_sword_boxes_are_off_during_recovery() -> void:
	var hero: Dictionary = _json(DATA_PATH)["owners"]["hero"]
	for dir in ["down", "right", "up"]:
		for f in hero["animations"]["slash_%s" % dir]["implemented"]["frames"]:
			if f["phase"] == "recovery":
				assert_true(f["attack"] == null, "recovery frames carry no attack box")
			else:
				assert_true(typeof(f["attack"]) == TYPE_DICTIONARY, "active frames carry an attack box")


func test_hitbox_viewer_is_off_by_default() -> void:
	var dbg := tree.root.get_node_or_null("HitboxDebug")
	assert_not_null(dbg, "HitboxDebug autoload exists")
	if dbg != null:
		assert_eq(dbg.mode, 0, "viewer starts off")
