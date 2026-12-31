class_name PlaceholderTiles
extends RefCounted
## Upscales leftover 16 px tiled TextureRects so they fill the 96 px world.
## Nearest-neighbour keeps the placeholder pixels crisp.

const FACTOR := 6
static var _cache: Dictionary = {}


static func apply(root: Node) -> void:
	if root == null:
		return
	_walk(root)


static func _walk(node: Node) -> void:
	var rect := node as TextureRect
	if rect != null and rect.stretch_mode == TextureRect.STRETCH_TILE and rect.texture != null:
		rect.texture = _upscaled(rect.texture)
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for child in node.get_children():
		_walk(child)


static func _upscaled(tex: Texture2D) -> Texture2D:
	var key := tex.resource_path if tex.resource_path != "" else str(tex.get_instance_id())
	if _cache.has(key):
		return _cache[key]
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.resize(img.get_width() * FACTOR, img.get_height() * FACTOR, Image.INTERPOLATE_NEAREST)
	var out := ImageTexture.create_from_image(img)
	_cache[key] = out
	return out
