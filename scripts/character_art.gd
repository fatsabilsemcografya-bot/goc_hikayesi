class_name CharacterArt
extends RefCounted
## Karakter tanımları ve çizim yardımcıları. Kareler PixelArt şablonlarından üretilir (özgün çizim).
## İstenirse assets/characters/<kiz|erkek>_frames.tres ile elle çizilmiş kareler kullanılabilir.

## Ana karakter seçenekleri. İki seçenek de aynı beceri, görev ve seçeneklere sahiptir.
const PLAYERS := {
	"kiz": {
		"label": "Kız karakter",
		"desc": "Kumral, kahverengi gözlü, uzun boylu, yapılı ve güçlü.",
		"hair": "#8a6a45", "eye": "#4a2e1a", "skin": "#e2b791", "shirt": "#8cc3e0", "bag": "#b5523b", "long_hair": true,
	},
	"erkek": {
		"label": "Erkek karakter",
		"desc": "Esmer, yeşil gözlü, uzun boylu, yapılı ve güçlü.",
		"hair": "#1f1712", "eye": "#3f8f4f", "skin": "#b07a55", "shirt": "#1f5e5b", "bag": "#e3b23c", "long_hair": false,
	},
}


static func col(hex: String) -> Color:
	return Color.from_string(hex, Color.MAGENTA)


## feet: ayak ortası. facing: yön vektörü. frame: 0..2 yürüyüş karesi.
## Çizim PixelArt şablonlarından gelir (16 x 24 piksel, renkler görünüş sözlüğünden).
static func draw_figure(ci: CanvasItem, feet: Vector2, look: Dictionary, facing: Vector2 = Vector2.DOWN, frame: int = 0, tall: bool = false) -> void:
	var dir := "down"
	var mirrored := false
	if facing.y < -0.5:
		dir = "up"
	elif facing.x > 0.5:
		dir = "side"
	elif facing.x < -0.5:
		dir = "side"
		mirrored = true
	var f := clampi(frame, 0, 2)
	var tex := PixelArt.char_texture(look, dir, f, mirrored)
	PixelPainter.shadow(ci, feet.x, feet.y, 12)
	var lift := 1 if tall else 0
	ci.draw_texture(tex, Vector2(roundi(feet.x - 8), roundi(feet.y - 23 - lift)))


static func draw_dog(ci: CanvasItem, p: Vector2, t: float = 0.0) -> void:
	PixelPainter.draw_dog(ci, p, t)


## Etkileşim simgesi: küçük katlanmış harita.
static func draw_map_icon(ci: CanvasItem, center: Vector2) -> void:
	var paper := col("#f2ebdd")
	var fold := col("#1f5e5b")
	var r := Rect2(center.x - 6, center.y - 5, 12, 9)
	ci.draw_rect(r.grow(1), Color(0, 0, 0, 0.6))
	ci.draw_rect(r, paper)
	ci.draw_line(Vector2(r.position.x + 4, r.position.y), Vector2(r.position.x + 4, r.end.y), fold, 1.0)
	ci.draw_line(Vector2(r.position.x + 8, r.position.y), Vector2(r.position.x + 8, r.end.y), fold, 1.0)
	ci.draw_rect(Rect2(r.position.x + 9, r.position.y + 2, 2, 2), col("#b5523b"))
