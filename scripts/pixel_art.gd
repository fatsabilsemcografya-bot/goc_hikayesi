class_name PixelArt
extends RefCounted
## Özgün piksel sanat: karakter kareleri ve konuşma portreleri metin ızgaralarından üretilir.
## Her harf bir renk rolüdür; renkler karakterin görünüş sözlüğünden (saç, ten, giysi) gelir.
## Böylece tek bir çizim şablonu bütün karakterlere farklı renklerle uygulanır.
## Harfler: . boş · o kontur · h saç · H koyu saç · s ten · S gölgeli ten · e göz · w göz beyazı
##          m ağız · t üst giysi · T koyu üst · p pantolon · P koyu pantolon · k ayakkabı · b çanta askısı

const OUTLINE := "#16110e"

# --- Karakter şablonları (16 x 24) -------------------------------------------

const HEAD_DOWN := [
	".....oooooo.....",
	"....ohhhhhho....",
	"...ohhhhhhhho...",
	"..ohhhhhhhhhho..",
	"..ohHhhhhhhHho..",
	"..ohsHhhhhHsho..",
	"..ossessssesso..",
	"..osssssssssso..",
	"..ossssSSssss o..",
	"...ossssssso....",
]

const BODY_DOWN := [
	"..oottSssSttoo..",
	".otttttttttttto.",
	".ottTttttttTtto.",
	".otTttttttttTto.",
	".otTttttttttTto.",
	".osTttttttttTso.",
	".oSottttttttoSo.",
	"..oTTTTTTTTTTo..",
]

const LEGS_DOWN := [
	["...opppoopppo...", "...opppoopppo...", "...oPPPooPPPo...", "...okkkookkko...", "...oooo..oooo..."],
	["...opppoopppo...", "...oPPPoopppo...", "...okkkooPPPo...", "...oooo.okkko...", "........ooooo..."],
	["...opppoopppo...", "...opppooPPPo...", "...oPPPookkko...", "...okkko.oooo...", "...ooooo........"],
]

const HEAD_UP := [
	".....oooooo.....",
	"....ohhhhhho....",
	"...ohhhhhhhho...",
	"..ohhhhhhhhhho..",
	"..ohhhhhhhhhho..",
	"..ohhhhhhhhhho..",
	"..ohhhhhhhhhho..",
	"..oHhhhhhhhhHo..",
	"..oHHhhhhhhHHo..",
	"...oHHHHHHHHo...",
]

const BODY_UP := [
	"..oottSssSttoo..",
	".otttttttttttto.",
	".ottTttttttTtto.",
	".otTttttttttTto.",
	".otTttttttttTto.",
	".osTttttttttTso.",
	".oSottttttttoSo.",
	"..oTTTTTTTTTTo..",
]

const HEAD_SIDE := [
	".....oooooo.....",
	"....ohhhhhhoo...",
	"...ohhhhhhhhho..",
	"...ohhhhhhhhhho.",
	"...ohhhhhhhhsso.",
	"...ohhhhhhsssso.",
	"...ohhhhhsssesso",
	"...ohhhhssssssso",
	"...ohhhsssssSSo.",
	"....ohhssssssso.",
]

const BODY_SIDE := [
	"....ootssttoo...",
	"...ottttttttto..",
	"...otttTttttto..",
	"...ottTTttttto..",
	"...ottTsttttto..",
	"...ottTsttttto..",
	"...oTTTTTTTTTo..",
	"....oppppppo....",
]

const LEGS_SIDE := [
	["....opppPppo....", "....opppPppo....", "....oPPPPPPo....", "....okkkkkkko...", "....ooooooooo..."],
	["...opppoopppo...", "..opppo..opppo..", "..oPPPo..oPPPo..", ".okkkko..okkkko.", ".oooooo..oooooo."],
	["....opppPppo....", "....oppPPPpo....", "....oPPPPPPo....", "....okkkkkkko...", "....ooooooooo..."],
]

# --- Portre şablonu (24 x 24) --------------------------------------------------

const PORTRAIT := [
	"........oooooooo........",
	"......oohhhhhhhhoo......",
	".....ohhhhhhhhhhhho.....",
	"....ohhhhhhhhhhhhhho....",
	"...ohhhhhhhhhhhhhhhho...",
	"...ohhhHhhhhhhhhHhhho...",
	"...ohhHssshhhhsssHhho...",
	"...ohHssssssssssssHho...",
	"...oHssssssssssssssHo...",
	"...ossHHHssssssHHHsso...",
	"...ossweesssssseewsso...",
	"...ossweesssssseewsso...",
	"...osssssssSsssssssso...",
	"...osssssssSSssssssso...",
	"...oSssssssssssssssSo...",
	"....ossssmmmmmmsssso....",
	".....osssssssssssso.....",
	"......osssssssssso......",
	".......oossssssoo.......",
	"........osssssso........",
	"....oooottssssttoooo....",
	"..oottttttttttttttttoo..",
	".otttttttttTTttttttttto.",
	".otttttttttTTttttttttto.",
]

static var _cache := {}


static func col(hex) -> Color:
	if hex is Color:
		return hex
	return Color.from_string(str(hex), Color.MAGENTA)


static func _pal(look: Dictionary) -> Dictionary:
	var hair := col(look.get("hair", "#2a1d14"))
	var skin := col(look.get("skin", "#d9a67e"))
	var shirt := col(look.get("shirt", "#888888"))
	var pants := col(look.get("pants", shirt.darkened(0.6).to_html()))
	return {
		"o": col(OUTLINE), "h": hair, "H": hair.darkened(0.35) if hair.v > 0.15 else hair.lightened(0.18),
		"s": skin, "S": skin.darkened(0.16), "e": col(look.get("eye", "#2a1d14")), "w": Color("#f4f1ea"),
		"m": skin.darkened(0.38), "t": shirt, "T": shirt.darkened(0.25), "p": pants, "P": pants.darkened(0.3),
		"k": Color("#2b2424"), "b": col(look.get("bag", "#6b4a2b")),
	}


static func _key(prefix: String, look: Dictionary) -> String:
	return "%s|%s|%s|%s|%s|%s|%s|%s" % [prefix, look.get("hair", ""), look.get("skin", ""), look.get("shirt", ""), look.get("pants", ""), look.get("eye", ""), look.get("long_hair", false), look.get("hair_style", "")]


## Satır dizisini (eşit uzunluğa tamamlayarak) görüntüye çevirir.
static func image_from_rows(rows: Array, pal: Dictionary, width: int = -1) -> Image:
	var w := width
	if w < 0:
		for r in rows:
			w = maxi(w, str(r).length())
	var img := Image.create(w, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var line := str(rows[y])
		for x in mini(line.length(), w):
			var ch := line[x]
			if pal.has(ch):
				img.set_pixel(x, y, pal[ch])
	return img


static func _fix(rows: Array, w: int) -> Array:
	# Yazım kolaylığı için boşluklar silinir ve satırlar sabit genişliğe getirilir.
	var out: Array = []
	for r in rows:
		var s := str(r).replace(" ", "")
		while s.length() < w:
			s += "."
		out.append(s.substr(0, w))
	return out


static func _put(rows: Array, x: int, y: int, ch: String) -> void:
	if y < 0 or y >= rows.size():
		return
	var s: String = rows[y]
	if x < 0 or x >= s.length():
		return
	rows[y] = s.substr(0, x) + ch + s.substr(x + 1)


static func _frame_rows(dir: String, frame: int, look: Dictionary) -> Array:
	var rows: Array = []
	var long := bool(look.get("long_hair", false)) or str(look.get("hair_style", "")) == "long"
	var style := str(look.get("hair_style", ""))
	match dir:
		"up":
			rows = _fix(HEAD_UP, 16) + _fix(BODY_UP, 16) + _fix(LEGS_DOWN[frame], 16)
			if long:
				for y in range(9, 15):
					for x in range(4, 12):
						_put(rows, x, y, "h")
					_put(rows, 3, y, "o")
					_put(rows, 12, y, "o")
		"side":
			rows = _fix(HEAD_SIDE, 16) + _fix(BODY_SIDE, 16) + _fix(LEGS_SIDE[frame], 16)
			if long:
				for y in range(8, 15):
					_put(rows, 4, y, "h")
					_put(rows, 5, y, "H")
					_put(rows, 3, y, "o")
		_:
			rows = _fix(HEAD_DOWN, 16) + _fix(BODY_DOWN, 16) + _fix(LEGS_DOWN[frame], 16)
			if long:
				for y in range(5, 15):
					_put(rows, 1, y, "o")
					_put(rows, 2, y, "h")
					_put(rows, 13, y, "h")
					_put(rows, 14, y, "o")
	if style == "bald":
		for y in range(1, 5):
			for x in 16:
				if rows[y][x] == "h" or rows[y][x] == "H":
					_put(rows, x, y, "s")
	rows.append("................")  # 24. satır: ayak altı boşluk
	if look.has("bag") and dir == "down":
		for i in 6:
			_put(rows, 11 - i, 11 + i, "b")
	return rows


## Yön: "down", "up", "side" (sola bakış "side" görüntüsünün aynalanmış hâlidir).
static func char_texture(look: Dictionary, dir: String, frame: int, mirrored: bool = false) -> Texture2D:
	var key := _key("ch_%s_%d_%s" % [dir, frame, mirrored], look)
	if _cache.has(key):
		return _cache[key]
	var img := image_from_rows(_frame_rows(dir, frame, look), _pal(look), 16)
	if mirrored:
		img.flip_x()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func portrait(look: Dictionary) -> Texture2D:
	var key := _key("portre", look)
	if _cache.has(key):
		return _cache[key]
	var rows := _fix(PORTRAIT, 24)
	var long := bool(look.get("long_hair", false)) or str(look.get("hair_style", "")) == "long"
	if long:
		for y in range(6, 22):
			_put(rows, 2, y, "o")
			_put(rows, 3, y, "h")
			_put(rows, 4, y, "H")
			_put(rows, 19, y, "H")
			_put(rows, 20, y, "h")
			_put(rows, 21, y, "o")
	if str(look.get("hair_style", "")) == "bald":
		for y in range(1, 6):
			for x in 24:
				if rows[y][x] == "h" or rows[y][x] == "H":
					_put(rows, x, y, "s")
	var tex := ImageTexture.create_from_image(image_from_rows(rows, _pal(look), 24))
	_cache[key] = tex
	return tex


## Küçük ızgaralar (köpek, araba vb.) için genel önbellekli doku.
static func sprite(name: String, rows: Array, pal: Dictionary) -> Texture2D:
	if _cache.has(name):
		return _cache[name]
	var p := {}
	for k in pal.keys():
		p[k] = col(pal[k])
	var tex := ImageTexture.create_from_image(image_from_rows(rows, p))
	_cache[name] = tex
	return tex


static func clear_cache() -> void:
	_cache.clear()
