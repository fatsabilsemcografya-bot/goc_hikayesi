class_name CharacterArt
extends RefCounted
## GEÇİCİ ÇİZİM: Nihai piksel sanat gelene kadar karakterleri kodla çizer.
## Gerçek sprite eklendiğinde assets/characters/ altına konur (bkz. docs/gorsel_kayitlari.md).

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


## feet: ayak ortası. facing: yön vektörü. frame: 0..2 yürüyüş karesi. tall: ana karakter biraz daha uzun.
static func draw_figure(ci: CanvasItem, feet: Vector2, look: Dictionary, facing: Vector2 = Vector2.DOWN, frame: int = 0, tall: bool = false) -> void:
	var h := 26.0 if tall else 22.0
	var w := 12.0 if tall else 10.0
	var skin := col(look.get("skin", "#d9a67e"))
	var shirt := col(look.get("shirt", "#888888"))
	var hair := col(look.get("hair", "#2a1d14"))
	var eye := col(look.get("eye", "#2a1d14"))
	var pants := shirt.darkened(0.55)
	var x := feet.x - w / 2.0
	var top := feet.y - h
	# gölge
	ci.draw_rect(Rect2(feet.x - w / 2.0 - 1, feet.y - 2, w + 2, 3), Color(0, 0, 0, 0.25))
	# bacaklar (yürüyüş karesi)
	var step := 0.0
	if frame == 1:
		step = 1.5
	elif frame == 2:
		step = -1.5
	var leg_h := h * 0.32
	ci.draw_rect(Rect2(x + 1, feet.y - leg_h + max(step, 0.0), w / 2.0 - 1.5, leg_h - max(step, 0.0)), pants)
	ci.draw_rect(Rect2(x + w / 2.0 + 0.5, feet.y - leg_h + max(-step, 0.0), w / 2.0 - 1.5, leg_h - max(-step, 0.0)), pants)
	# gövde
	var body_top := top + h * 0.34
	ci.draw_rect(Rect2(x, body_top, w, h * 0.36), shirt)
	ci.draw_rect(Rect2(x - 2, body_top + 1, 2, h * 0.3), shirt.darkened(0.15))
	ci.draw_rect(Rect2(x + w, body_top + 1, 2, h * 0.3), shirt.darkened(0.15))
	# baş
	var head := Rect2(x + 1, top, w - 2, h * 0.34)
	ci.draw_rect(head, skin)
	# saç
	if facing.y < -0.5:
		ci.draw_rect(Rect2(head.position.x, head.position.y, head.size.x, head.size.y * 0.9), hair)
	else:
		ci.draw_rect(Rect2(head.position.x, head.position.y, head.size.x, 2.5), hair)
	if look.get("long_hair", false):
		ci.draw_rect(Rect2(head.position.x - 1, head.position.y + 1, 2, head.size.y + 3), hair)
		ci.draw_rect(Rect2(head.end.x - 1, head.position.y + 1, 2, head.size.y + 3), hair)
	# gözler
	if facing.y > 0.5 or (absf(facing.x) < 0.1 and facing.y >= 0.0):
		ci.draw_rect(Rect2(head.position.x + 2, head.position.y + 4, 1.5, 1.5), eye)
		ci.draw_rect(Rect2(head.end.x - 3.5, head.position.y + 4, 1.5, 1.5), eye)
	elif facing.x > 0.5:
		ci.draw_rect(Rect2(head.end.x - 3, head.position.y + 4, 1.5, 1.5), eye)
	elif facing.x < -0.5:
		ci.draw_rect(Rect2(head.position.x + 1.5, head.position.y + 4, 1.5, 1.5), eye)
	# ana karakterde valiz etiketi motifi: küçük renkli şerit
	if look.has("bag"):
		ci.draw_rect(Rect2(x + w - 3, body_top + 2, 2, 4), col(look.bag))


static func draw_dog(ci: CanvasItem, p: Vector2) -> void:
	var c := col("#8a6a45")
	ci.draw_rect(Rect2(p.x - 6, p.y - 6, 12, 5), c)
	ci.draw_rect(Rect2(p.x + 4, p.y - 9, 5, 5), c)
	ci.draw_rect(Rect2(p.x - 5, p.y - 1, 2, 3), c.darkened(0.3))
	ci.draw_rect(Rect2(p.x + 3, p.y - 1, 2, 3), c.darkened(0.3))
	ci.draw_line(Vector2(p.x + 6, p.y - 6), Vector2(p.x + 14, p.y - 16), col("#b5523b"), 1.0)  # tasma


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
