extends Node
## Run state that survives room changes: equipped item, collected keys,
## the smashed switch, and where the next doorway should place the hero.
## Items are compared by their table resource path, never by name.

const MUSIC_OVERWORLD := "res://assets/audio/music/music_overworld_dark.ogg"
const MUSIC_DUNGEON := "res://assets/audio/music/music_dungeon.ogg"
const MUSIC_BOSS := "res://assets/audio/music/music_boss.ogg"
const MUSIC_TITLE := "res://assets/audio/music/music_title.ogg"

signal equipment_changed(item: ItemData)

var arrival_marker: String = ""
var arrival_facing: Vector2 = Vector2.ZERO
var equipped_path: String = ""
var collected_paths: PackedStringArray = PackedStringArray()
var switch_smashed: bool = false
## "room scene path#node name" for enemies that have already been killed.
var _defeated: Dictionary = {}
var _music_track: String = ""
var _music_scene: String = ""
var _music: AudioStreamPlayer


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.volume_db = -10.0
	add_child(_music)


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var path := scene.scene_file_path
	if path == _music_scene:
		return
	_music_scene = path
	_play_music_for(path)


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


func mark_defeated(enemy: Node) -> void:
	var key := _enemy_key(enemy)
	if key != "":
		_defeated[key] = true


func is_defeated(enemy: Node) -> bool:
	var key := _enemy_key(enemy)
	return key != "" and _defeated.has(key)


func _enemy_key(enemy: Node) -> String:
	var room := enemy.get_parent()
	var path := room.scene_file_path if room != null else ""
	if path == "":
		var scene := enemy.get_tree().current_scene
		path = scene.scene_file_path if scene != null else ""
	if path == "" or enemy.name == "":
		return ""
	return "%s#%s" % [path, String(enemy.name)]


func remember_equipment(player: Player) -> void:
	var item := player.item_slot as ItemData
	equipped_path = item.resource_path if item != null else ""


func equip(item: ItemData) -> void:
	if item == null:
		equipped_path = ""
		_sync_player(null)
		equipment_changed.emit(null)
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


func collect(item: ItemData) -> void:
	if item == null:
		return
	var path := item.resource_path
	if path == "" or collected_paths.has(path):
		return
	collected_paths.append(path)


func has_item(item: ItemData) -> bool:
	if item == null:
		return true
	var path := item.resource_path
	return path != "" and (path == equipped_path or collected_paths.has(path))


func same_item(a: ItemData, b: ItemData) -> bool:
	if a == null or b == null:
		return false
	return a.resource_path != "" and a.resource_path == b.resource_path


func equipped_item() -> ItemData:
	if equipped_path == "":
		return null
	return load(equipped_path) as ItemData
