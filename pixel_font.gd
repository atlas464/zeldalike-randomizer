class_name PixelFont
extends RefCounted
## Tiny 3x5 pixel font drawn with rectangles, so HUD and menu text stays crisp
## at the 1920x1080 viewport without a font asset (UI rule U1). Letters are
## uppercase only; lowercase input is converted. Unknown characters draw blank.
## Default scale 6 keeps each font pixel an integer block on the 1080p canvas.

const GLYPH_W := 3
const GLYPH_H := 5
const ADVANCE := 4

## Each glyph is 15 bits, read row by row from the top-left pixel.
const GLYPHS := {
	"0": 31599,
	"1": 11415,
	"2": 25255,
	"3": 25230,
	"4": 23497,
	"5": 31118,
	"6": 14831,
	"7": 29330,
	"8": 31727,
	"9": 31694,
	"A": 11245,
	"B": 27566,
	"C": 14627,
	"D": 27502,
	"E": 31143,
	"F": 31140,
	"G": 14699,
	"H": 23533,
	"I": 29847,
	"J": 4714,
	"K": 23469,
	"L": 18727,
	"M": 24557,
	"N": 27501,
	"O": 11114,
	"P": 27556,
	"Q": 11123,
	"R": 27565,
	"S": 14478,
	"T": 29842,
	"U": 23407,
	"V": 23402,
	"W": 23549,
	"X": 23213,
	"Y": 23186,
	"Z": 29351,
	"-": 448,
	".": 2,
	",": 20,
	":": 1040,
	"/": 4772,
	"(": 10530,
	")": 8778,
	"?": 25218,
	"!": 9346,
	"+": 1488,
	"'": 9216,
}


const DEFAULT_SCALE := 6


## Width in pixels of text drawn at the given scale.
static func text_width(text: String, scale: int = DEFAULT_SCALE) -> int:
	if text.is_empty():
		return 0
	return (text.length() * ADVANCE - 1) * scale


## Draws text with its top-left corner at pos. Call only from a draw callback.
static func draw_text(canvas: CanvasItem, pos: Vector2, text: String, color: Color, scale: int = DEFAULT_SCALE, shadow: bool = true) -> void:
	var x := pos.x
	for ch in text.to_upper():
		var bits: int = GLYPHS.get(ch, 0)
		if bits != 0:
			if shadow:
				_draw_glyph(canvas, Vector2(x + scale, pos.y + scale), bits, Color(0.0, 0.0, 0.0, 0.75), scale)
			_draw_glyph(canvas, Vector2(x, pos.y), bits, color, scale)
		x += ADVANCE * scale


static func _draw_glyph(canvas: CanvasItem, origin: Vector2, bits: int, color: Color, scale: int) -> void:
	for row in GLYPH_H:
		for col in GLYPH_W:
			var bit := 14 - (row * GLYPH_W + col)
			if bits & (1 << bit):
				canvas.draw_rect(Rect2(origin.x + col * scale, origin.y + row * scale, scale, scale), color)
