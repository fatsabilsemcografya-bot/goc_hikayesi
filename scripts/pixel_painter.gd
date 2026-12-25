class_name PixelPainter
extends RefCounted
## Oda zeminlerini ve eşyaları özgün piksel sanatla çizer.
## Bütün çizimler tam sayı piksel koordinatlarında, 1 piksel koyu konturla yapılır.
## Eşyalar üzerlerinde yazı olmadan tanınacak biçimde çizilir; yalnızca gerçek hayatta
## üzerinde yazı bulunan nesneler (tabela, pano, gişe) yazı taşır.
## Her eşya stili data/rooms/*.json içindeki "style" alanıyla seçilir (bkz. STYLES).

const OUT := Color("#16110e")
const WHITE := Color("#f4f1ea")
const SHADOW := Color(0, 0, 0, 0.28)

const STYLES := [
	"box", "wall", "bed", "wardrobe", "desk", "suitcase", "chair", "clock", "machine", "basket",
	"counter", "table", "tray", "building", "screen", "window", "pot", "booth", "sign", "tree",
	"lawn", "door", "bus", "board", "bench", "corkboard", "turnstile", "metro_map", "platform_edge",
	"train_wall", "seat", "pole", "train_door", "lamp", "traffic_light", "crosswalk", "phone",
	"plant", "mirror", "shelf", "rug", "poster", "wall_window", "stairs", "fence", "kiosk_screen",
	"house", "fountain", "field", "hazel", "tractor", "stove", "divan", "tv", "crane", "motorbike",
	"frames", "samovar", "chart", "sack", "notice",
]

const SHOE := [
	"......oooo......",
	".....oyyyyo.....",
	"....oyyyyyyoooo.",
	"...oyyyyyyyyyyyo",
	"..oyyywwwwyyyyyo",
	".oyyyyyyyyyyyyyo",
	"owwwwwwwwwwwwwwo",
	"oooooooooooooooo",
]

const DOG := [
	"...........oo.",
	"..........obbo",
	"o.........obeb",
	"ob.......obbbo",
	".obbbbbbbbbbo.",
	".obbbbbbbbbo..",
	".obBBBBBBbbo..",
	".ob.o..ob.o...",
	".oo.o..oo.o...",
]

const TURKEY := [
	Vector2(0.00, 0.30), Vector2(0.06, 0.14), Vector2(0.14, 0.22), Vector2(0.20, 0.12),
	Vector2(0.32, 0.10), Vector2(0.44, 0.02), Vector2(0.58, 0.10), Vector2(0.76, 0.08),
	Vector2(0.90, 0.14), Vector2(1.00, 0.30), Vector2(0.96, 0.52), Vector2(1.00, 0.74),
	Vector2(0.82, 0.86), Vector2(0.64, 0.84), Vector2(0.57, 1.00), Vector2(0.51, 0.82),
	Vector2(0.40, 0.86), Vector2(0.30, 0.98), Vector2(0.17, 0.88), Vector2(0.06, 0.74),
	Vector2(0.09, 0.54), Vector2(0.02, 0.44),
]


static func col(v) -> Color:
	return PixelArt.col(v)


static func ri(r: Rect2) -> Rect2:
	return Rect2(roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y))


static func px(ci: CanvasItem, x: float, y: float, w: float, h: float, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	ci.draw_rect(Rect2(roundi(x), roundi(y), roundi(w), roundi(h)), c)


## Konturlu kutu: üstte ışık, altta gölge çizgisi.
static func box(ci: CanvasItem, r: Rect2, fill: Color, shade: bool = true) -> void:
	r = ri(r)
	px(ci, r.position.x, r.position.y, r.size.x, r.size.y, OUT)
	px(ci, r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 2, fill)
	if shade and r.size.y > 4:
		px(ci, r.position.x + 1, r.position.y + 1, r.size.x - 2, 1, fill.lightened(0.22))
		px(ci, r.position.x + 1, r.end.y - 2, r.size.x - 2, 1, fill.darkened(0.28))


static func rbox(ci: CanvasItem, r: Rect2, fill: Color) -> void:
	# Köşeleri yuvarlatılmış kutu.
	r = ri(r)
	px(ci, r.position.x + 1, r.position.y, r.size.x - 2, r.size.y, OUT)
	px(ci, r.position.x, r.position.y + 1, r.size.x, r.size.y - 2, OUT)
	px(ci, r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 2, fill)
	px(ci, r.position.x + 2, r.position.y + 1, r.size.x - 4, 1, fill.lightened(0.22))
	px(ci, r.position.x + 2, r.end.y - 2, r.size.x - 4, 1, fill.darkened(0.28))


static func shadow(ci: CanvasItem, cx: float, y: float, w: float) -> void:
	px(ci, cx - w / 2.0 + 1, y - 1, w - 2, 3, SHADOW)
	px(ci, cx - w / 2.0, y, w, 1, SHADOW)


## Basit, tekrar üretilebilir sözde rastgele sayı (aynı odada aynı desen).
static func hash01(a: int, b: int) -> float:
	var h := (a * 73856093) ^ (b * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float(absi(h) % 1000) / 1000.0


# --- Zemin -----------------------------------------------------------------

static func floor_rect(ci: CanvasItem, r: Rect2, c: Color, pattern: String) -> void:
	r = ri(r)
	px(ci, r.position.x, r.position.y, r.size.x, r.size.y, c)
	var x0 := int(r.position.x)
	var y0 := int(r.position.y)
	var x1 := int(r.end.x)
	var y1 := int(r.end.y)
	match pattern:
		"wood":
			var row := 0
			for y in range(y0 + 6, y1, 6):
				px(ci, x0, y, r.size.x, 1, c.darkened(0.2))
				row += 1
			row = 0
			for y in range(y0, y1, 6):
				var off := 0 if row % 2 == 0 else 12
				for x in range(x0 + off, x1, 24):
					px(ci, x, y + 1, 1, 5, c.darkened(0.14))
				row += 1
		"tile":
			for y in range(y0, y1, 16):
				px(ci, x0, y, r.size.x, 1, c.darkened(0.12))
			for x in range(x0, x1, 16):
				px(ci, x, y0, 1, r.size.y, c.darkened(0.12))
			for y in range(y0 + 1, y1, 16):
				for x in range(x0 + 1, x1, 16):
					px(ci, x, y, 3, 1, c.lightened(0.15))
		"checker":
			for y in range(y0, y1, 16):
				for x in range(x0, x1, 16):
					if ((x - x0) / 16 + (y - y0) / 16) % 2 == 1:
						px(ci, x, y, mini(16, x1 - x), mini(16, y1 - y), c.darkened(0.14))
		"carpet":
			for y in range(y0 + 1, y1, 4):
				for x in range(x0 + 1 + (2 if (y / 4) % 2 == 0 else 0), x1, 4):
					px(ci, x, y, 1, 1, c.lightened(0.1))
		"asphalt", "concrete":
			var n := int(r.size.x * r.size.y / (70 if pattern == "asphalt" else 140))
			for i in n:
				var x := x0 + int(hash01(i, x0 + y0) * r.size.x)
				var y := y0 + int(hash01(i + 911, y0 - x0) * r.size.y)
				px(ci, x, y, 1, 1, c.lightened(0.12) if i % 2 == 0 else c.darkened(0.15))
		"sidewalk":
			var row := 0
			for y in range(y0, y1, 12):
				px(ci, x0, y, r.size.x, 1, c.darkened(0.18))
				var off := 0 if row % 2 == 0 else 12
				for x in range(x0 + off, x1, 24):
					px(ci, x, y, 1, mini(12, y1 - y), c.darkened(0.18))
				px(ci, x0, y + 1, r.size.x, 1, c.lightened(0.08))
				row += 1
		"grass":
			var n := int(r.size.x * r.size.y / 55)
			for i in n:
				var x := x0 + int(hash01(i, x0 * 3 + y0) * (r.size.x - 3))
				var y := y0 + 2 + int(hash01(i + 77, y0 * 5 - x0) * (r.size.y - 3))
				var cc := c.darkened(0.18) if i % 3 else c.lightened(0.14)
				px(ci, x, y, 1, 1, cc)
				px(ci, x + 2, y, 1, 1, cc)
				px(ci, x + 1, y + 1, 1, 1, cc)
		"platform":
			for x in range(x0, x1, 32):
				px(ci, x, y0, 1, r.size.y, c.darkened(0.1))
			var n := int(r.size.x * r.size.y / 120)
			for i in n:
				px(ci, x0 + int(hash01(i, 5) * r.size.x), y0 + int(hash01(i, 9) * r.size.y), 1, 1, c.darkened(0.12))
		"stripes":
			for x in range(x0, x1, 8):
				px(ci, x, y0, 3, r.size.y, c.darkened(0.08))
		_:
			pass


# --- Eşyalar ------------------------------------------------------------------

static func draw_prop(ci: CanvasItem, p: Dictionary, t: float, font: Font) -> void:
	var r := ri(Rect2(p.rect[0], p.rect[1], p.rect[2], p.rect[3]))
	var c := col(p.get("color", "#888888"))
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	match str(p.get("style", "box")):
		"wall":
			px(ci, x, y, w, h, c)
			for wx in range(int(x) + 16, int(r.end.x), 32):
				px(ci, wx, y + 4, 1, h - 8, c.darkened(0.1))
			px(ci, x, y, w, 3, c.darkened(0.45))
			px(ci, x, y + 3, w, 1, c.lightened(0.12))
			px(ci, x, r.end.y - 4, w, 4, c.darkened(0.3))
			px(ci, x, r.end.y - 5, w, 1, c.darkened(0.12))
		"bed":
			box(ci, r, c)
			var m := Rect2(x + 3, y + 3, w - 9, h - 6)
			px(ci, m.position.x, m.position.y, m.size.x, m.size.y, Color("#e9e2d3"))
			box(ci, Rect2(m.position.x + 1, m.position.y + 1, minf(14, m.size.x / 3), m.size.y / 2 - 1), WHITE, false)
			var bl := col(p.get("blanket", "#4f6f9a"))
			var bx := m.position.x + minf(16, m.size.x / 3) + 1
			px(ci, bx, m.position.y, m.end.x - bx, m.size.y, bl)
			px(ci, bx, m.position.y, m.end.x - bx, 2, bl.lightened(0.35))
			for i in range(int(bx) + 3, int(m.end.x), 6):
				px(ci, i, m.position.y + 3, 1, m.size.y - 4, bl.darkened(0.15))
			# merdiven (ranza)
			px(ci, r.end.x - 5, y + 1, 1, h - 2, c.darkened(0.4))
			px(ci, r.end.x - 2, y + 1, 1, h - 2, c.darkened(0.4))
			for ly in range(int(y) + 4, int(r.end.y) - 2, 5):
				px(ci, r.end.x - 5, ly, 4, 1, c.lightened(0.2))
		"wardrobe":
			box(ci, r, c)
			px(ci, x + 1, y + 1, w - 2, 2, c.darkened(0.3))
			if h > w:
				px(ci, x + 1, y + h / 2, w - 2, 1, OUT)
				px(ci, x + w / 2 - 1, y + h / 4, 2, 2, Color("#d8c07a"))
				px(ci, x + w / 2 - 1, y + 3 * h / 4, 2, 2, Color("#d8c07a"))
			else:
				px(ci, x + w / 2, y + 2, 1, h - 3, OUT)
				px(ci, x + w / 2 - 3, y + h / 2, 2, 2, Color("#d8c07a"))
				px(ci, x + w / 2 + 2, y + h / 2, 2, 2, Color("#d8c07a"))
		"desk":
			box(ci, r, c.lightened(0.05))
			if h >= w:
				for gy in range(int(y) + 6, int(r.end.y) - 2, 6):
					px(ci, x + 2, gy, w - 4, 1, c.darkened(0.12))
				# kitaplar
				var bcols := [Color("#b5523b"), Color("#3f6f8f"), Color("#e3b23c"), Color("#4f7f4a")]
				for i in 4:
					box(ci, Rect2(x + 4, y + 6 + i * 6, w - 12, 6), bcols[i], false)
				box(ci, Rect2(x + 6, y + h / 2 + 4, w - 12, 14), WHITE, false)
				px(ci, x + 8, y + h / 2 + 8, w - 16, 1, Color("#9aa4b0"))
				px(ci, x + 8, y + h / 2 + 11, w - 18, 1, Color("#9aa4b0"))
				# priz
				box(ci, Rect2(r.end.x - 8, r.end.y - 12, 6, 8), WHITE, false)
				px(ci, r.end.x - 6, r.end.y - 9, 1, 2, OUT)
				px(ci, r.end.x - 4, r.end.y - 9, 1, 2, OUT)
			else:
				px(ci, x + 1, y + h / 2, w - 2, h / 2 - 1, c.darkened(0.3))
				px(ci, x + w / 2 - 3, y + h * 3 / 4, 6, 1, OUT)
		"suitcase":
			rbox(ci, r, c)
			px(ci, x + w / 2 - 3, y - 2, 6, 1, OUT)
			px(ci, x + w / 2 - 3, y - 2, 1, 3, OUT)
			px(ci, x + w / 2 + 2, y - 2, 1, 3, OUT)
			px(ci, x + w / 3, y + 1, 2, h - 2, c.darkened(0.35))
			px(ci, x + 2 * w / 3 - 1, y + 1, 2, h - 2, c.darkened(0.35))
			px(ci, x + 3, y + 3, 3, 4, Color("#e3b23c"))
			px(ci, x + 2, r.end.y, 2, 1, OUT)
			px(ci, r.end.x - 4, r.end.y, 2, 1, OUT)
		"chair":
			box(ci, Rect2(x, y, w, h * 0.45), c)
			box(ci, Rect2(x, y + h * 0.4, w, h * 0.35), c.lightened(0.1))
			px(ci, x + 1, y + h * 0.75, 2, h * 0.25, OUT)
			px(ci, r.end.x - 3, y + h * 0.75, 2, h * 0.25, OUT)
		"clock":
			var cc := r.get_center()
			var rad := w / 2.0
			ci.draw_circle(cc, rad + 1, OUT)
			ci.draw_circle(cc, rad, c)
			ci.draw_circle(cc + Vector2(-1, -1), rad - 3, c.lightened(0.1))
			for a in 4:
				var d := Vector2.from_angle(a * PI / 2) * (rad - 2)
				px(ci, cc.x + d.x - 0.5, cc.y + d.y - 0.5, 1, 1, OUT)
			px(ci, cc.x, cc.y - rad + 3, 1, rad - 3, OUT)
			px(ci, cc.x, cc.y, rad - 4, 1, OUT)
		"machine":
			box(ci, r, c)
			px(ci, x + 1, y + 1, w - 2, 6, c.darkened(0.12))
			px(ci, x + 3, y + 3, 2, 2, OUT)
			px(ci, x + 7, y + 3, 2, 2, Color("#b5523b"))
			px(ci, r.end.x - 9, y + 2, 6, 3, Color("#2e4a3a"))
			px(ci, r.end.x - 8, y + 3, 2, 1, Color("#8fe39a"))
			var dc := Vector2(x + w / 2.0, y + 7 + (h - 7) / 2.0)
			var dr := minf(w, h - 8) / 2.0 - 1
			ci.draw_circle(dc, dr + 1, OUT)
			ci.draw_circle(dc, dr, Color("#9aa4ac"))
			ci.draw_circle(dc, dr - 2, Color("#5f86a8"))
			var spin := float(p.get("spin", 1.0))
			for i in 3:
				var a := t * 4.0 * spin + i * TAU / 3.0
				var d := Vector2.from_angle(a) * (dr - 4)
				px(ci, dc.x + d.x - 1, dc.y + d.y - 1, 2, 2, [Color("#e3b23c"), Color("#b5523b"), WHITE][i])
			px(ci, dc.x - dr + 3, dc.y - dr + 3, 2, 1, Color(1, 1, 1, 0.6))
		"basket":
			rbox(ci, r, c)
			for yy in range(int(y) + 3, int(r.end.y) - 1, 3):
				for xx in range(int(x) + 2 + (yy / 3) % 2 * 2, int(r.end.x) - 2, 4):
					px(ci, xx, yy, 2, 1, c.darkened(0.3))
			px(ci, x + w / 2, y + 2, 3, 2, Color("#e9e2d3"))
		"counter":
			box(ci, r, Color("#9aa3a8"))
			px(ci, x + 1, y + 1, w - 2, h / 2, Color("#c7ced2"))
			px(ci, x + 1, y + h / 2, w - 2, 1, Color(1, 1, 1, 0.5))
			var stations := int(p.get("stations", 4))
			var open: Array = p.get("open", [0, 2])
			var sw := (w - 4) / float(stations)
			for i in stations:
				var sx := x + 2 + i * sw
				px(ci, sx + 2, y + 3, sw - 5, h / 2 - 4, Color("#7d878d"))
				if i in open:
					var foods := [Color("#d9a441"), Color("#7aa35a"), Color("#b5523b")]
					for f in 3:
						ci.draw_circle(Vector2(sx + 6 + f * (sw - 10) / 3.0, y + h / 4.0 + 1), 2, foods[f])
					px(ci, sx + sw / 2 - 2, r.end.y - 5, 4, 3, Color("#8fe39a"))
				else:
					px(ci, sx + 4, y + h / 4.0, sw - 9, 1, Color("#5b6770"))
					px(ci, sx + sw / 2 - 2, r.end.y - 5, 4, 3, Color("#7a2f2a"))
				px(ci, sx + sw - 1, y + 1, 1, h - 2, OUT)
		"table":
			box(ci, r, c)
			for gx in range(int(x) + 8, int(r.end.x) - 2, 10):
				px(ci, gx, y + 2, 1, h - 4, c.darkened(0.1))
			px(ci, x + 2, r.end.y, 2, 3, OUT)
			px(ci, r.end.x - 4, r.end.y, 2, 3, OUT)
		"tray":
			rbox(ci, r, Color("#c9cdd0"))
			ci.draw_circle(Vector2(x + w / 2.0 - 2, y + h / 2.0), minf(w, h) / 2.0 - 2, WHITE)
			ci.draw_circle(Vector2(x + w / 2.0 - 3, y + h / 2.0), 2, Color("#c2873b"))
			px(ci, r.end.x - 4, y + 2, 2, h - 4, Color("#8a8f93"))
		"building":
			box(ci, r, c)
			px(ci, x + 1, y + 1, w - 2, 3, c.darkened(0.35))
			px(ci, x + 1, y + 4, w - 2, 1, c.lightened(0.18))
			var lit := col(p.get("lit", "#f2d27a"))
			for wy in range(int(y) + 9, int(r.end.y) - 10, 14):
				for wx in range(int(x) + 6, int(r.end.x) - 8, 13):
					var on := hash01(wx, wy) > 0.55
					box(ci, Rect2(wx, wy, 7, 8), lit if on else c.darkened(0.45), false)
					if on:
						px(ci, wx + 1, wy + 1, 2, 1, lit.lightened(0.4))
			if p.get("door", false):
				box(ci, Rect2(x + w / 2 - 7, r.end.y - 14, 14, 14), c.darkened(0.5), false)
		"screen":
			box(ci, r.grow(3), Color("#20232a"))
			var g := c.lerp(Color.WHITE, 0.15 + 0.1 * sin(t * 2.0))
			px(ci, x, y, w, h, g)
			for sy in range(int(y), int(r.end.y), 3):
				px(ci, x, sy, w, 1, Color(0, 0, 0, 0.08))
			var phase := int(t * 2.0) % 4
			var shoe := PixelArt.sprite("ayakkabi", SHOE, {"o": OUT, "y": "#b5523b", "w": WHITE})
			var sw2 := 32.0 if phase % 2 == 0 else 16.0
			var flip := phase >= 2
			var dst := Rect2(r.get_center().x - sw2 / 2.0, r.get_center().y - 8, sw2, 16)
			if flip:
				dst = Rect2(dst.end.x, dst.position.y, -dst.size.x, dst.size.y)
			ci.draw_texture_rect(shoe, dst, false)
			px(ci, x + w / 2 - 1, r.end.y + 3, 2, 10, Color("#20232a"))
		"window":
			box(ci, r, c.darkened(0.1))
			for i in range(0, int(w), 14):
				for k in 6:
					px(ci, x + 2 + i + k, y + h - 3 - k * 2, 1, 1, Color(1, 1, 1, 0.45))
			for m in 2:
				var mx := x + w * (0.3 + m * 0.4)
				px(ci, mx - 2, y + 3, 4, 3, Color("#d9cdb4"))
				px(ci, mx - 3, y + 6, 6, h - 8, [Color("#b5523b"), Color("#2b2b3a")][m])
		"pot":
			px(ci, x, y, w, 3, OUT)
			px(ci, x + 1, y + 1, w - 2, 1, Color("#3b2a1a"))
			for i in range(3, int(h)):
				var inset := (i - 3) / 3
				px(ci, x + inset, y + i, w - inset * 2, 1, OUT)
				px(ci, x + inset + 1, y + i, w - inset * 2 - 2, 1, Color("#b5623b").darkened(0.12 if i > h - 4 else 0.0))
			px(ci, x + 2, y + 4, 1, h - 6, Color("#d98a5c"))
		"booth":
			box(ci, Rect2(x, y + 6, w, h - 6), c)
			for sx in range(int(x), int(r.end.x), 8):
				px(ci, sx, y, 4, 6, Color("#e9e2d3"))
				px(ci, sx + 4, y, 4, 6, c.lightened(0.15))
			px(ci, x, y + 5, w, 1, OUT)
			_label(ci, font, str(p.get("label", "")), Vector2(x + w / 2.0, y + 6 + (h - 6) / 2.0 + 3), WHITE)
		"sign":
			var postx := x + w / 2.0 - 1
			px(ci, postx, y + 4, 2, h - 4, Color("#4a4a4a"))
			var lab := str(p.get("label", ""))
			var tw := font.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x if lab != "" else w
			var bw := maxf(w, tw + 8)
			box(ci, Rect2(x + w / 2.0 - bw / 2.0, y - 4, bw, 12), c)
			if p.has("arrows"):
				_label(ci, font, lab, Vector2(x + w / 2.0, y + 5), WHITE)
			else:
				_label(ci, font, lab, Vector2(x + w / 2.0, y + 5), WHITE)
		"tree":
			var cx := x + w / 2.0
			shadow(ci, cx, r.end.y + 6, w + 6)
			px(ci, cx - 2, r.end.y - 4, 4, 10, OUT)
			px(ci, cx - 1, r.end.y - 4, 2, 9, Color("#6b4a2b"))
			var cc := r.get_center()
			var rad := w / 2.0 + 3
			for o in [Vector2(-4, 2), Vector2(4, 2), Vector2(0, -3)]:
				ci.draw_circle(cc + o, rad + 1, OUT)
			for o in [Vector2(-4, 2), Vector2(4, 2), Vector2(0, -3)]:
				ci.draw_circle(cc + o, rad, c)
			ci.draw_circle(cc + Vector2(-2, -4), rad * 0.5, c.lightened(0.18))
			for i in 8:
				px(ci, cc.x - rad + hash01(i, int(x)) * rad * 2, cc.y + hash01(i, int(y)) * rad, 1, 1, c.darkened(0.25))
		"lawn":
			floor_rect(ci, r, c, "grass")
			px(ci, x, y, w, 2, c.darkened(0.3))
			px(ci, x, r.end.y - 2, w, 2, c.darkened(0.3))
			px(ci, x, y, 2, h, c.darkened(0.3))
			px(ci, r.end.x - 2, y, 2, h, c.darkened(0.3))
		"door":
			box(ci, r, c)
			px(ci, x + 2, y + 2, w - 4, h / 2 - 3, c.lightened(0.1))
			px(ci, x + 2, y + h / 2 + 1, w - 4, h / 2 - 3, c.darkened(0.12))
			px(ci, r.end.x - 5, y + h / 2, 2, 2, Color("#e3b23c"))
		"bus":
			rbox(ci, r, c)
			px(ci, x + 2, y + 4, w - 4, h * 0.38, Color("#2c3e4f"))
			for wx in range(int(x) + 14, int(r.end.x) - 4, 16):
				px(ci, wx, y + 4, 2, h * 0.38, c)
			for i in range(int(x) + 4, int(r.end.x) - 4, 16):
				px(ci, i + 2, y + 5, 3, 1, Color(1, 1, 1, 0.35))
			px(ci, x + 1, y + h * 0.62, w - 2, 2, Color("#e3b23c"))
			box(ci, Rect2(r.end.x - 16, y + 4, 10, h - 8), c.darkened(0.2), false)
			px(ci, r.end.x - 3, y + h - 10, 2, 3, Color("#f2e08a"))
			for wx2 in [x + 18, r.end.x - 26]:
				ci.draw_circle(Vector2(wx2, r.end.y), 6, OUT)
				ci.draw_circle(Vector2(wx2, r.end.y), 3, Color("#9aa4ac"))
		"board":
			box(ci, r, Color("#20232a"))
			px(ci, x + 2, y + 2, w - 4, h - 4, Color("#0c0d10"))
			var lines: Array = p.get("lines", [])
			var amber := Color("#f0b04a")
			for i in lines.size():
				var ly := y + 10 + i * 10
				if ly > r.end.y - 3:
					break
				var txt := str(lines[i])
				var blink := i == int(t) % maxi(lines.size(), 1) and int(t * 3.0) % 2 == 0
				ci.draw_string(font, Vector2(x + 5, ly), txt, HORIZONTAL_ALIGNMENT_LEFT, w - 8, 8, amber.darkened(0.45) if blink else amber)
		"bench":
			box(ci, Rect2(x, y, w, h / 2), c)
			box(ci, Rect2(x, y + h / 2 - 1, w, h / 2 - 1), c.lightened(0.12))
			px(ci, x + 2, r.end.y - 1, 2, 3, OUT)
			px(ci, r.end.x - 4, r.end.y - 1, 2, 3, OUT)
		"corkboard":
			box(ci, r, Color("#7a5232"))
			var cork := Rect2(x + 3, y + 3, w - 6, h - 6)
			px(ci, cork.position.x, cork.position.y, cork.size.x, cork.size.y, Color("#c09060"))
			for i in int(cork.size.x * cork.size.y / 18):
				px(ci, cork.position.x + hash01(i, 3) * cork.size.x, cork.position.y + hash01(i, 8) * cork.size.y, 1, 1, Color("#a87a4c"))
			var mw := cork.size.x * 0.62
			var mh := mw * 0.42
			var mo := cork.position + Vector2(4, cork.size.y / 2.0 - mh / 2.0)
			var poly := PackedVector2Array()
			for v in TURKEY:
				poly.append(Vector2(roundi(mo.x + v.x * mw), roundi(mo.y + v.y * mh)))
			box(ci, Rect2(mo.x - 2, mo.y - 3, mw + 4, mh + 6), Color("#dfe8ee"), false)
			ci.draw_colored_polygon(poly, Color("#9cc28a"))
			ci.draw_polyline(poly + PackedVector2Array([poly[0]]), Color("#4f6f45"), 1.0)
			for pin in p.get("pins", []):
				var pp := mo + Vector2(pin[0] * mw, pin[1] * mh)
				px(ci, pp.x - 1, pp.y - 1, 3, 3, OUT)
				px(ci, pp.x, pp.y, 1, 1, col(pin[2]) if pin.size() > 2 else Color("#b5523b"))
			var paper_x := mo.x + mw + 6
			for i in 3:
				var py := cork.position.y + 4 + i * (cork.size.y - 8) / 3.0
				box(ci, Rect2(paper_x, py, cork.end.x - paper_x - 3, (cork.size.y - 8) / 3.0 - 3), [WHITE, Color("#f2e08a"), Color("#cfe3f0")][i], false)
				px(ci, paper_x + 3, py + 3, cork.end.x - paper_x - 10, 1, Color("#8a8f93"))
				px(ci, paper_x + 3, py + 6, cork.end.x - paper_x - 14, 1, Color("#8a8f93"))
				px(ci, paper_x + (cork.end.x - paper_x) / 2.0 - 2, py - 1, 2, 2, Color("#b5523b"))
		"turnstile":
			var n := maxi(1, int(w / 16))
			for i in n + 1:
				box(ci, Rect2(x + i * (w - 6) / n, y, 6, h), Color("#9aa4ac"))
				px(ci, x + i * (w - 6) / n + 2, y + 3, 2, 2, Color("#8fe39a") if i % 2 == 0 else Color("#e3b23c"))
			for i in n:
				px(ci, x + i * (w - 6) / n + 6, y + h / 2, (w - 6) / n - 6, 2, Color("#c7ced2"))
		"metro_map":
			box(ci, r, WHITE)
			var stops: Array = p.get("stops", ["Yurt", "Çarşı", "Aktarma", "Kampüs"])
			var ly2 := y + h / 2.0 - 2
			var lc := col(p.get("line", "#b5523b"))
			px(ci, x + 8, ly2, w - 16, 3, lc)
			for i in stops.size():
				var sx := x + 8 + i * (w - 16) / float(maxi(stops.size() - 1, 1))
				ci.draw_circle(Vector2(sx, ly2 + 1), 4, OUT)
				ci.draw_circle(Vector2(sx, ly2 + 1), 3, WHITE if i != stops.size() - 1 else Color("#e3b23c"))
				var tw := font.get_string_size(str(stops[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
				ci.draw_string(font, Vector2(clampf(sx - tw / 2.0, x + 2, r.end.x - tw - 2), ly2 + (-6 if i % 2 == 0 else 15)), str(stops[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, OUT)
		"platform_edge":
			px(ci, x, y, w, 4, Color("#e3b23c"))
			for i in range(int(x) + 1, int(r.end.x), 4):
				px(ci, i, y + 1, 1, 1, Color("#a8801f"))
				px(ci, i + 2, y + 2, 1, 1, Color("#a8801f"))
			px(ci, x, y + 4, w, h - 4, Color("#14161a"))
			for i in range(int(x), int(r.end.x), 10):
				px(ci, i, y + 8, 4, h - 10, Color("#2a2420"))
			px(ci, x, y + 9, w, 2, Color("#8a8f93"))
			px(ci, x, r.end.y - 5, w, 2, Color("#8a8f93"))
		"train_wall":
			px(ci, x, y, w, h, c)
			px(ci, x, y, w, 2, c.darkened(0.3))
			px(ci, x, r.end.y - 3, w, 3, c.darkened(0.25))
			var ww := float(p.get("window", 46))
			var wx3 := x + 10.0
			while wx3 + ww < r.end.x - 6:
				box(ci, Rect2(wx3, y + 6, ww, h - 14), Color("#1a1e26"), false)
				var off := fmod(t * 160.0 + wx3, ww + 40)
				px(ci, wx3 + ww - off, y + 10, 18, 1, Color(1, 0.9, 0.6, 0.6))
				px(ci, wx3 + ww - fmod(off * 1.7, ww + 30), y + h - 12, 10, 1, Color(1, 1, 1, 0.35))
				# pencereyi kenarlardan kırp
				px(ci, wx3 - 30, y + 6, 30, h - 14, c)
				wx3 += ww + 20
			px(ci, x, y + 6, 10, h - 14, c)
			px(ci, wx3 - 20, y + 6, r.end.x - wx3 + 20, h - 14, c)
		"seat":
			box(ci, Rect2(x, y, w, h * 0.45), c.darkened(0.15))
			box(ci, Rect2(x, y + h * 0.42, w, h * 0.58), c)
			for sx in range(int(x) + 12, int(r.end.x) - 2, 12):
				px(ci, sx, y + 1, 1, h - 2, OUT)
		"pole":
			px(ci, x, y, w, h, OUT)
			px(ci, x + 1, y, w - 2, h, Color("#c7ced2"))
			px(ci, x + 1, y, 1, h, WHITE)
		"train_door":
			box(ci, r, Color("#aab3b8"))
			px(ci, x + w / 2, y + 1, 1, h - 2, OUT)
			box(ci, Rect2(x + 3, y + 4, w / 2 - 6, h / 2 - 4), Color("#1a1e26"), false)
			box(ci, Rect2(x + w / 2 + 3, y + 4, w / 2 - 6, h / 2 - 4), Color("#1a1e26"), false)
			if p.get("lit", false) and int(t * 2.0) % 2 == 0:
				px(ci, x + w / 2 - 2, y - 4, 5, 3, Color("#8fe39a"))
		"lamp":
			px(ci, x + w / 2 - 1, y + 4, 3, h - 4, OUT)
			px(ci, x + w / 2, y + 4, 1, h - 4, Color("#5b6770"))
			box(ci, Rect2(x, y, w, 5), Color("#5b6770"))
			px(ci, x + 1, y + 4, w - 2, 1, Color("#f2e08a"))
		"traffic_light":
			px(ci, x + w / 2 - 1, y + 16, 2, h - 16, OUT)
			box(ci, Rect2(x, y, w, 17), Color("#20232a"))
			var phase2 := int(t / 2.5) % 2
			ci.draw_circle(Vector2(x + w / 2.0, y + 5), 2, Color("#e0503a") if phase2 == 0 else Color("#4a1e1a"))
			ci.draw_circle(Vector2(x + w / 2.0, y + 12), 2, Color("#4fd06a") if phase2 == 1 else Color("#183a20"))
		"crosswalk":
			for sx in range(int(x), int(r.end.x), 8):
				px(ci, sx, y, 4, h, Color(0.95, 0.93, 0.88, 0.85))
		"phone":
			box(ci, r, Color("#2a2d33"))
			px(ci, x + 2, y + 2, w - 4, h / 3, Color("#9fc4a0"))
			for ky in 3:
				for kx in 3:
					px(ci, x + 2 + kx * (w - 4) / 3.0, y + h / 2.0 + ky * 2, 1, 1, Color("#c7ced2"))
		"plant":
			box(ci, Rect2(x + w * 0.2, y + h * 0.55, w * 0.6, h * 0.45), Color("#b5623b"))
			var lc2 := col(p.get("color", "#4f7f4a"))
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.5
				var d := Vector2.from_angle(a) * h * 0.45
				var base := Vector2(x + w / 2.0, y + h * 0.58)
				ci.draw_line(base, base + d, OUT, 3.0)
				ci.draw_line(base, base + d, lc2, 1.0)
		"mirror":
			box(ci, r, Color("#b9a27a"))
			px(ci, x + 2, y + 2, w - 4, h - 4, Color("#bfd8e6"))
			for k in 4:
				px(ci, x + 3 + k, y + h - 5 - k * 2, 1, 2, WHITE)
		"shelf":
			box(ci, Rect2(x, r.end.y - 4, w, 4), c)
			var bott := [Color("#3f86c8"), Color("#e3b23c"), Color("#7fc2a8"), Color("#b5523b")]
			for i in int(w / 8):
				var bh := 6 + i % 2 * 3
				box(ci, Rect2(x + 2 + i * 8, r.end.y - 4 - bh, 6, bh), bott[i % 4], false)
		"rug":
			box(ci, r, c)
			px(ci, x + 3, y + 3, w - 6, h - 6, c.lightened(0.12))
			px(ci, x + 5, y + 5, w - 10, h - 10, c)
			for i in range(int(x) + 8, int(r.end.x) - 6, 8):
				px(ci, i, y + h / 2, 3, 1, c.lightened(0.25))
		"poster":
			box(ci, r, col(p.get("color", "#f2ebdd")))
			px(ci, x + 3, y + 3, w - 6, h / 3, Color("#8cc3e0"))
			px(ci, x + 3, y + h / 2 + 1, w - 6, 1, Color("#5b6770"))
			px(ci, x + 3, y + h / 2 + 4, w - 9, 1, Color("#5b6770"))
		"wall_window":
			box(ci, r, Color("#d9d2c2"))
			var night := bool(p.get("night", false))
			px(ci, x + 2, y + 2, w - 4, h - 4, Color("#1d2440") if night else Color("#9fd0ea"))
			if bool(p.get("village", false)):
				# Köy penceresi: tepeler ve fındık ocakları
				for i in int(w - 4):
					var hy := int(4 + 3 * sin((x + i) * 0.25))
					px(ci, x + 2 + i, r.end.y - 2 - hy - 3, 1, hy + 3, Color("#6f9a52"))
				for i in int((w - 4) / 8):
					px(ci, x + 4 + i * 8, r.end.y - 6, 4, 3, Color("#4f7f3a"))
				px(ci, x + w / 2, y + 1, 1, h - 2, Color("#d9d2c2"))
				return
			for i in int(w / 6):
				var bh2 := 4 + int(hash01(i, int(x)) * (h - 8))
				px(ci, x + 2 + i * 6, r.end.y - 2 - bh2, 5, bh2, Color("#2c3550") if night else Color("#7f9fb5"))
				if night and hash01(i, 4) > 0.4:
					px(ci, x + 4 + i * 6, r.end.y - bh2, 1, 1, Color("#f2d27a"))
			px(ci, x + w / 2, y + 1, 1, h - 2, Color("#d9d2c2"))
		"stairs":
			for i in int(h / 4):
				px(ci, x, y + i * 4, w, 4, c.darkened(0.04 * i))
				px(ci, x, y + i * 4, w, 1, c.lightened(0.15))
			px(ci, x, y, 2, h, OUT)
			px(ci, r.end.x - 2, y, 2, h, OUT)
		"fence":
			px(ci, x, y + 2, w, 2, OUT)
			px(ci, x, y + h - 4, w, 2, OUT)
			for i in range(int(x), int(r.end.x), 6):
				px(ci, i, y, 2, h, OUT)
				px(ci, i + 1, y + 1, 1, h - 2, c)
		"house":
			# Köy evi ya da gecekondu: gövde, kiremit çatı, kapı, pencere. ruin: yarı yıkık.
			var roof := col(p.get("roof", "#a5452f"))
			var rh := minf(h * 0.38, 26)
			var body := Rect2(x + 3, y + rh - 2, w - 6, h - rh + 2)
			box(ci, body, c)
			if p.get("stone", false):
				for sy in range(int(body.position.y) + 4, int(body.end.y) - 2, 6):
					var off := 0 if (sy / 6) % 2 == 0 else 5
					for sx in range(int(body.position.x) + 2 + off, int(body.end.x) - 3, 10):
						px(ci, sx, sy, 7, 1, c.darkened(0.2))
			var tri := PackedVector2Array([Vector2(x, y + rh), Vector2(x + w / 2.0, y), Vector2(x + w, y + rh)])
			ci.draw_colored_polygon(tri, OUT)
			var tri2 := PackedVector2Array([Vector2(x + 2, y + rh - 1), Vector2(x + w / 2.0, y + 2), Vector2(x + w - 2, y + rh - 1)])
			ci.draw_colored_polygon(tri2, roof)
			for ry in range(int(y) + 6, int(y + rh) - 1, 4):
				var half := (ry - y) / rh * (w / 2.0) - 2
				px(ci, x + w / 2.0 - half, ry, half * 2, 1, roof.darkened(0.2))
			var dw := minf(12, w * 0.22)
			box(ci, Rect2(x + w * 0.5 - dw / 2.0, r.end.y - 18, dw, 18), col(p.get("door_color", "#6b4a33")), false)
			var lit := bool(p.get("lit", false))
			for wx in [x + w * 0.2, x + w * 0.72]:
				box(ci, Rect2(wx - 5, body.position.y + 6, 10, 9), Color("#f2d27a") if lit else Color("#3c4a56"), false)
				px(ci, wx - 1, body.position.y + 7, 1, 7, OUT)
			if p.get("ruin", false):
				px(ci, x + w * 0.55, y + 2, w * 0.45, rh + 6, col(p.get("bg", "#8fb4c9")))
				for i in 6:
					box(ci, Rect2(x + w * 0.6 + hash01(i, 1) * w * 0.35, r.end.y - 4 - hash01(i, 2) * 8, 5, 4), c.darkened(0.15), false)
			if p.get("closed", false):
				px(ci, x + w * 0.5 - dw / 2.0 - 2, r.end.y - 11, dw + 4, 2, Color("#9aa4ac"))
				px(ci, x + w * 0.5 - 2, r.end.y - 13, 4, 5, Color("#c9a45a"))
		"fountain":
			# Köy çeşmesi: taş ayna, musluk, yalak.
			box(ci, Rect2(x + w * 0.2, y, w * 0.6, h * 0.65), Color("#b9b1a1"))
			px(ci, x + w * 0.3, y + 3, w * 0.4, 2, Color("#8a8478"))
			px(ci, x + w / 2.0 - 1, y + h * 0.35, 3, 3, Color("#7a7f85"))
			var drop := int(t * 6.0) % 4
			px(ci, x + w / 2.0, y + h * 0.35 + 3 + drop, 1, 2, Color("#8cc3e0"))
			box(ci, Rect2(x, y + h * 0.62, w, h * 0.38), Color("#a09886"))
			px(ci, x + 2, y + h * 0.62 + 2, w - 4, 2, Color("#6fa0c0"))
		"field":
			# Sürülmüş tarla sıraları; crop rengi ekin, boşsa yalnız toprak.
			px(ci, x, y, w, h, c)
			var crop := str(p.get("crop", ""))
			for ry in range(int(y) + 3, int(r.end.y) - 1, 6):
				px(ci, x + 1, ry, w - 2, 1, c.darkened(0.25))
				if crop != "":
					for rx in range(int(x) + 3, int(r.end.x) - 3, 6):
						px(ci, rx, ry - 2, 2, 2, col(crop))
						px(ci, rx + 1, ry - 3, 1, 1, col(crop).lightened(0.2))
		"hazel":
			# Fındık ocağı: dipten çok gövdeli çalı, sarımsı kahve fındıklar.
			var hx := x + w / 2.0
			shadow(ci, hx, r.end.y + 2, w)
			for i in 3:
				px(ci, hx - 4 + i * 3, r.end.y - 6, 2, 7, Color("#6b4a2b"))
			for o in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(-2, 3), Vector2(3, 3)]:
				ci.draw_circle(Vector2(hx, y + h * 0.45) + o, w * 0.32 + 1, OUT)
			for o in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(-2, 3), Vector2(3, 3)]:
				ci.draw_circle(Vector2(hx, y + h * 0.45) + o, w * 0.32, c)
			if p.get("ripe", true):
				for i in 7:
					px(ci, hx - w * 0.4 + hash01(i, int(x)) * w * 0.8, y + 2 + hash01(i, int(y)) * h * 0.6, 2, 2, Color("#c08a3e"))
		"tractor":
			box(ci, Rect2(x + w * 0.35, y + h * 0.35, w * 0.6, h * 0.4), c)
			box(ci, Rect2(x + w * 0.05, y, w * 0.38, h * 0.62), c.darkened(0.1))
			px(ci, x + w * 0.09, y + 3, w * 0.3, h * 0.25, Color("#9fc4d8"))
			px(ci, x + w * 0.85, y + h * 0.1, 2, h * 0.28, OUT)
			ci.draw_circle(Vector2(x + w * 0.24, r.end.y - h * 0.22), h * 0.24 + 1, OUT)
			ci.draw_circle(Vector2(x + w * 0.24, r.end.y - h * 0.22), h * 0.24, Color("#3a3a40"))
			ci.draw_circle(Vector2(x + w * 0.24, r.end.y - h * 0.22), h * 0.09, Color("#9aa4ac"))
			ci.draw_circle(Vector2(x + w * 0.8, r.end.y - h * 0.14), h * 0.15 + 1, OUT)
			ci.draw_circle(Vector2(x + w * 0.8, r.end.y - h * 0.14), h * 0.15, Color("#3a3a40"))
		"stove":
			# Odun sobası ve borusu.
			px(ci, x + w / 2.0 - 2, y, 4, h * 0.45, OUT)
			px(ci, x + w / 2.0 - 1, y, 2, h * 0.45, Color("#5b6770"))
			box(ci, Rect2(x, y + h * 0.42, w, h * 0.58), Color("#3a3a40"))
			var glow := Color("#e3762c").lerp(Color("#f2c14a"), 0.5 + 0.5 * sin(t * 5.0))
			px(ci, x + 3, y + h * 0.62, w - 6, 3, glow)
		"divan":
			box(ci, r, c)
			for i in int(w / 14):
				rbox(ci, Rect2(x + 2 + i * 14, y - 4, 12, 8), col(p.get("cushion", "#b5523b")) if i % 2 == 0 else Color("#e3b23c"))
			for xx in range(int(x) + 3, int(r.end.x) - 3, 4):
				px(ci, xx, r.end.y - 3, 2, 1, c.lightened(0.25))
		"tv":
			box(ci, Rect2(x, y, w, h - 3), Color("#20232a"))
			px(ci, x + 2, y + 2, w - 4, h - 7, Color("#4f7f9a").lerp(Color("#7aa35a"), 0.5 + 0.5 * sin(t * 1.3)))
			px(ci, x + w / 2.0 - 4, r.end.y - 3, 8, 3, OUT)
		"crane":
			# Kentsel dönüşüm vinci: kafes kule, kol, sallanan kanca.
			var tx := x + w * 0.25
			px(ci, tx, y, 6, h, OUT)
			px(ci, tx + 1, y, 4, h, c)
			for yy in range(int(y) + 2, int(r.end.y), 6):
				px(ci, tx + 1, yy, 4, 1, c.darkened(0.3))
			px(ci, x, y + 4, w, 4, OUT)
			px(ci, x + 1, y + 5, w - 2, 2, c)
			box(ci, Rect2(x, y + 8, 10, 8), Color("#5b6770"), false)
			var hook := x + w * 0.8 + sin(t * 0.8) * 3.0
			px(ci, hook, y + 8, 1, h * 0.35, OUT)
			box(ci, Rect2(hook - 5, y + 8 + h * 0.35, 11, 6), Color("#9c6b45"), false)
		"motorbike":
			# Kurye motosikleti, arkasında teslimat kutusu.
			ci.draw_circle(Vector2(x + 5, r.end.y - 4), 4, OUT)
			ci.draw_circle(Vector2(r.end.x - 5, r.end.y - 4), 4, OUT)
			ci.draw_circle(Vector2(x + 5, r.end.y - 4), 2, Color("#9aa4ac"))
			ci.draw_circle(Vector2(r.end.x - 5, r.end.y - 4), 2, Color("#9aa4ac"))
			box(ci, Rect2(x + 6, r.end.y - 10, w - 12, 5), c)
			px(ci, r.end.x - 7, r.end.y - 15, 2, 6, OUT)
			box(ci, Rect2(x + 1, y, 12, h - 10), col(p.get("box_color", "#e3b23c")))
		"frames":
			# Duvarda aile ve köy fotoğrafları.
			var n := maxi(1, int(w / 14))
			for i in n:
				var fy := y + (2 if i % 2 == 0 else 0)
				box(ci, Rect2(x + i * 14, fy, 12, h - 2), Color("#7a5232"), false)
				px(ci, x + i * 14 + 2, fy + 2, 8, h - 6, [Color("#9fc4d8"), Color("#9cc28a"), Color("#e0c9a6")][i % 3])
				px(ci, x + i * 14 + 3, fy + h - 8, 6, 2, Color("#4f7f4a"))
		"samovar":
			box(ci, Rect2(x + 2, y + h * 0.45, w - 4, h * 0.55), Color("#c7ced2"))
			box(ci, Rect2(x + w * 0.25, y, w * 0.5, h * 0.48), Color("#b5523b"))
			px(ci, x + w * 0.42, y - 2, w * 0.16, 2, OUT)
			if int(t * 2.0) % 2 == 0:
				px(ci, x + w * 0.5, y - 6, 1, 3, Color(1, 1, 1, 0.5))
		"chart":
			# Muhtarlık panosu: yıllara göre köy nüfusu sütunları (soldan sağa azalan).
			box(ci, r, Color("#f2ebdd"))
			var vals: Array = p.get("values", [1.0, 0.8, 0.6, 0.45, 0.35])
			var bw2 := (w - 10) / float(vals.size())
			px(ci, x + 4, r.end.y - 6, w - 8, 1, OUT)
			for i in vals.size():
				var bh := (h - 16) * float(vals[i])
				box(ci, Rect2(x + 5 + i * bw2, r.end.y - 6 - bh, bw2 - 3, bh), c, false)
			_label(ci, font, str(p.get("label", "")), Vector2(x + w / 2.0, y + 9), OUT)
		"sack":
			rbox(ci, r, c)
			px(ci, x + 3, y + 2, w - 6, 1, c.darkened(0.3))
			px(ci, x + w / 2.0 - 1, y - 2, 2, 3, OUT)
		"notice":
			# İlan panosu: kâğıtlar (harita yok).
			box(ci, r, Color("#7a5232"))
			px(ci, x + 3, y + 3, w - 6, h - 6, Color("#c09060"))
			var cols := maxi(1, int((w - 6) / 22))
			var rows := maxi(1, int((h - 6) / 18))
			for i in cols * rows:
				var cx2 := x + 5 + (i % cols) * 22
				var cy2 := y + 5 + (i / cols) * 18
				box(ci, Rect2(cx2, cy2, 19, 15), [WHITE, Color("#f2e08a"), Color("#cfe3f0"), Color("#f4c7b8")][i % 4], false)
				px(ci, cx2 + 3, cy2 + 4, 12, 1, Color("#8a8f93"))
				px(ci, cx2 + 3, cy2 + 7, 9, 1, Color("#8a8f93"))
				px(ci, cx2 + 3, cy2 + 10, 11, 1, Color("#8a8f93"))
				px(ci, cx2 + 9, cy2 - 1, 2, 2, Color("#b5523b"))
		"kiosk_screen":
			box(ci, r, Color("#20232a"))
			px(ci, x + 2, y + 2, w - 4, h - 4, c.lerp(Color.WHITE, 0.1 + 0.05 * sin(t * 3.0)))
			_label(ci, font, str(p.get("label", "")), Vector2(x + w / 2.0, y + h / 2.0 + 3), OUT)
		_:
			box(ci, r, c)


static func _label(ci: CanvasItem, font: Font, text: String, center: Vector2, c: Color) -> void:
	if text == "":
		return
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var pos := Vector2(roundi(center.x - tw / 2.0), roundi(center.y))
	ci.draw_string(font, pos + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.6))
	ci.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, c)


static func draw_car(ci: CanvasItem, x: float, y: float, c: Color, facing: float) -> void:
	# Yandan görünen küçük araba (32 x 14). facing < 0 ise sola gider.
	var bx := roundi(x)
	var by := roundi(y)
	rbox(ci, Rect2(bx, by - 6, 32, 9), c)
	var cab := bx + (6 if facing > 0 else 8)
	rbox(ci, Rect2(cab, by - 12, 18, 7), c.darkened(0.1))
	px(ci, cab + 2, by - 10, 6, 4, Color("#9fc4d8"))
	px(ci, cab + 10, by - 10, 6, 4, Color("#9fc4d8"))
	px(ci, bx + (30 if facing > 0 else 0), by - 4, 2, 2, Color("#f2e08a"))
	for wx in [bx + 7, bx + 25]:
		ci.draw_circle(Vector2(wx, by + 3), 3, OUT)
		ci.draw_circle(Vector2(wx, by + 3), 1, Color("#9aa4ac"))


static func draw_dog(ci: CanvasItem, p: Vector2, t: float) -> void:
	var tex := PixelArt.sprite("kopek", DOG, {"o": OUT, "b": "#8a6a45", "B": "#6b4f33", "e": OUT})
	shadow(ci, p.x, p.y + 1, 14)
	var bob := 1 if int(t * 3.0 + p.x) % 2 == 0 else 0
	ci.draw_texture(tex, Vector2(roundi(p.x - 7), roundi(p.y - 9 - bob)))
	ci.draw_line(Vector2(p.x + 4, p.y - 6), Vector2(p.x + 12, p.y - 18), Color("#b5523b"), 1.0)
