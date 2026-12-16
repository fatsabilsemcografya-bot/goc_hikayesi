extends Control
## "İki Yerde Birden": öykü dışı masa üstü harita etkinliği (öğretim etkinliği).
## Veriler TAMAMEN KURGUSALDIR; ekranda "Örnek veri" ibaresi her adımda görünür.
## Seçimler puanlanmaz; yalnızca Yol Defteri'ne not ve yardım kaydı olarak düşer.

signal finished

const DATA_PATH := "res://data/activities/iki_yerde_birden.json"

var d: Dictionary = {}
var step := 0
var _body: VBoxContainer
var _picked := {}   # "firsat"/"gucluk" -> kart adı
var _levels := {}   # kart adı -> kanıt düzeyi


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d = StoryDB.read_json(DATA_PATH)
	_render()


func _page(title: String) -> VBoxContainer:
	for c in get_children():
		c.queue_free()
	_body = UIKit.page(self, "%s · Adım %d / 5" % [str(d.get("title", "")), step + 1])
	var badge := UIKit.label(str(d.get("badge", "Örnek veri")), -1, UIKit.TILE)
	_body.add_child(badge)
	if title != "":
		_body.add_child(UIKit.label(title, 2, UIKit.PETROL))
	return _body


func _render() -> void:
	match step:
		0: _step_village()
		1: _step_city()
		2: _step_cards()
		3: _step_condition()
		_: _step_summary()
	UIKit.focus_first(_body)


func _next() -> void:
	step += 1
	_render()


func _table(t: Dictionary) -> Control:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 14)
	var cell := func(text: String, head: bool):
		var l := UIKit.label(text, 0, UIKit.PETROL if head else UIKit.INK)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		g.add_child(l)
	cell.call(str(t.name), true)
	cell.call("Önce", true)
	cell.call("Sonra", true)
	for r in t.rows:
		cell.call(str(r[0]), false)
		cell.call(str(int(r[1])), false)
		cell.call(str(int(r[2])), false)
	return g


## Kasa simgeleri: her kişiye düşen kasa sayısını çubuklarla gösterir (sayma desteği).
func _crate_bars(workers: int, crates: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(560, 18 + workers * 0)
	var per := crates / workers
	c.custom_minimum_size = Vector2(560, 26)
	c.draw.connect(func():
		var x := 0.0
		for w in workers:
			var hgt := per * 1.0
			c.draw_rect(Rect2(x, 24 - hgt, 30, hgt), UIKit.YELLOW)
			c.draw_rect(Rect2(x, 24 - hgt, 30, hgt), UIKit.TILE, false, 1.0)
			x += 36.0)
	return c


func _step_village() -> void:
	var v := _page("Köyde iş kartlarını yeniden paylaştır")
	v.add_child(UIKit.label(str(d.intro), -1))
	v.add_child(_table(d.village))
	var vil: Dictionary = d.village
	var before := int(vil.workers_before)
	var after := int(vil.workers_after)
	var crates := int(vil.crates)
	v.add_child(UIKit.label("Önce: %d kişi. Her çubuk bir kişinin topladığı kasa." % before, -1))
	v.add_child(_crate_bars(before, crates))
	var after_box := VBoxContainer.new()
	v.add_child(after_box)
	var show_after := func(ready_calc: bool):
		for c in after_box.get_children():
			c.queue_free()
		after_box.add_child(UIKit.label("Sonra: %d kişi aynı %d kasayı topluyor." % [after, crates], -1))
		after_box.add_child(_crate_bars(after, crates))
		if ready_calc:
			after_box.add_child(UIKit.label("Hazır hesap: %d ÷ %d = %d kasa; %d ÷ %d = %d kasa." % [crates, before, crates / before, crates, after, crates / after], -1, UIKit.PETROL))
		after_box.add_child(UIKit.label("Herkes eşit iş alırsa kişi başına iş %d kasadan %d kasaya çıkar." % [crates / before, crates / after], 0, UIKit.TILE))
	var r := UIKit.row()
	r.add_child(UIKit.button("Kartları 9 kişiye paylaştır", func(): show_after.call(false)))
	r.add_child(UIKit.button("Hazır hesabı göster", func(): show_after.call(true)))
	v.add_child(r)
	_question(v, d.q1, "iki_yerde_q1")


## Seçenekli soru; her seçenek kabul edilir, deftere yazılır. Puanlanmaz.
func _question(v: VBoxContainer, q: Dictionary, log_id: String) -> void:
	v.add_child(UIKit.label(str(q.text), 1, UIKit.PETROL))
	var fb := UIKit.label("", -1, UIKit.PETROL)
	var next := UIKit.button("Devam", _next)
	next.disabled = true
	for o in q.options:
		var opt = o
		var lbl: String = str(opt.label) if opt is Dictionary else str(opt)
		v.add_child(UIKit.button(lbl, func():
			GameState.log_helped("etkinlik/" + log_id, lbl)
			if opt is Dictionary and opt.has("feedback"):
				fb.text = str(opt.feedback)
			elif opt is Dictionary and opt.has("ok"):
				fb.text = str(q.feedback_ok if opt.ok else q.feedback_no)
			else:
				fb.text = "Seçimin deftere yazılabilir. Başka olasılıkları da düşün: her köyde durum aynı olmayabilir."
			next.disabled = false
			next.grab_focus()))
	v.add_child(fb)
	v.add_child(next)


func _step_city() -> void:
	var v := _page("Kentte başvuruları yataklarla eşleştir")
	v.add_child(_table(d.city))
	var city: Dictionary = d.city
	var apps := int(city.applications_after)
	var beds := int(city.beds)
	var grid := Control.new()
	grid.custom_minimum_size = Vector2(560, 50)
	grid.draw.connect(func():
		for i in apps:
			var x := (i % 60) * 9.0
			var y := (i / 60) * 12.0
			var col := UIKit.PETROL if i < beds else UIKit.TILE
			grid.draw_rect(Rect2(x, y, 7, 10), col))
	v.add_child(grid)
	v.add_child(UIKit.label("Yeşil: yatağı olan başvuru (%d). Kiremit: yatak kalmayan başvuru (%d). Tüm başvurular uygun ve ayrı kişilere aitse bu yurtta %d kişilik kapasite açığı olur." % [beds, apps - beds, apps - beds], -1))
	v.add_child(UIKit.label("Bu iki tablo farklı ölçeklerdedir. Kentteki ek başvuruları köyden ayrılan üç gence bağlayamayız.", -1, UIKit.TILE))
	_question(v, d.q2, "iki_yerde_q2")


func _step_cards() -> void:
	var v := _page("Bir fırsat ve bir güçlük kartı seç")
	v.add_child(UIKit.label("Her seçtiğin kart için kanıt düzeyini işaretle: tabloda görüyorum / olabilir / ek bilgi gerekli.", -1))
	var fb := VBoxContainer.new()
	var next := UIKit.button("Devam", _next)
	next.disabled = true
	var refresh := func(): next.disabled = not (_picked.has("firsat") and _picked.has("gucluk") and _levels.has(_picked.firsat) and _levels.has(_picked.gucluk))
	for kind in ["firsat", "gucluk"]:
		var k: String = kind
		v.add_child(UIKit.label("Fırsat kartları:" if k == "firsat" else "Güçlük kartları:", 0, UIKit.PETROL))
		var r := UIKit.row()
		v.add_child(r)
		for card in d.cards[k]:
			var name: String = str(card)
			r.add_child(UIKit.button(name, func():
				_picked[k] = name
				_show_levels(fb, refresh)
				refresh.call()))
	v.add_child(fb)
	v.add_child(next)


func _show_levels(fb: VBoxContainer, refresh: Callable) -> void:
	for c in fb.get_children():
		c.queue_free()
	for k in ["firsat", "gucluk"]:
		if not _picked.has(k):
			continue
		var name: String = _picked[k]
		fb.add_child(UIKit.label("%s: %s" % ["Fırsat" if k == "firsat" else "Güçlük", name], 0, UIKit.TILE))
		var r := UIKit.row()
		fb.add_child(r)
		for lvl in d.evidence_levels:
			var L: String = str(lvl)
			r.add_child(UIKit.button(L + (" (seçili)" if _levels.get(name, "") == L else ""), func():
				_levels[name] = L
				GameState.log_helped("etkinlik/iki_yerde_kart", name, {"duzey": L})
				_show_levels(fb, refresh)
				refresh.call()))
		if _levels.has(name):
			fb.add_child(UIKit.label(str(d.card_feedback.get(name, "")), -1, UIKit.PETROL))


func _step_condition() -> void:
	var v := _page("Sonuç yerel koşullara bağlı")
	_question(v, d.q4, "iki_yerde_q4")


func _step_summary() -> void:
	var v := _page("Deftere bir cümle yaz")
	v.add_child(UIKit.label("Göç veren köyde ve göç alan kentte neler değişebilir? Kendi cümlenle yaz. (İstersen boş bırakabilirsin; puanlanmaz.)", -1))
	var e := LineEdit.new()
	e.placeholder_text = "Bence…"
	v.add_child(e)
	v.add_child(UIKit.button("Deftere yaz ve bitir", func():
		var t := e.text.strip_edges()
		if t != "":
			GameState.add_note("iki_yerde_ozet", "dusundum", t, "ogretim_etkinligi")
		finished.emit()))
	v.add_child(UIKit.label("Sonraki ekran öyküye dönmez; doğrudan değerlendirmeye ya da menüye geçer.", -2, UIKit.PETROL))
