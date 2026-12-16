extends Control
## Ön ve son ölçüm ekranı. Öyküden ayrı görünür (gri-mavi zemin).
## Araştırma kaydı kapalıyken hiçbir dosya oluşturulmaz; ekran yalnız alıştırmadır.
## Cevap anahtarı gösterilmez, otomatik puanlama yapılmaz. Ad, sınıf, okul sorulmaz.

signal closed

var code := ""
var phase := ""        # "on" / "son" / "" (alıştırma)
var form := ""         # "A" / "B"
var items: Array = []
var index := 0
var _body: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func open(phase_hint: String) -> void:
	if phase_hint == "son" and AssessmentStore.is_enabled():
		_ask_code()
	else:
		_start_screen()


func _page(title: String) -> VBoxContainer:
	for c in get_children():
		c.queue_free()
	_body = UIKit.page(self, title, UIKit.ASSESS_BG)
	return _body


func _start_screen() -> void:
	var v := _page("Değerlendirme")
	v.add_child(UIKit.label("Bu bölüm oyunun öyküsünden ayrıdır. Beş kısa soru var. Her soruda kısa bir gerekçe yaz. Doğru ya da yanlış cevap gösterilmez. Adını, sınıfını ya da okulunu yazma."))
	if AssessmentStore.is_enabled():
		v.add_child(UIKit.label("Araştırma kaydı AÇIK. Yanıtlar yalnızca bu bilgisayarda, kodla saklanır.", 0, UIKit.TILE))
		var sug := AssessmentStore.suggested_order()
		v.add_child(UIKit.label("Ön ölçüm: yeni kod al. Önerilen form sırası %s→%s (öğretmen değiştirebilir)." % [sug[0], sug[1]], -1))
		var r := UIKit.row()
		r.add_child(UIKit.button("Ön ölçüm: A→B", func(): _begin_pre("AB")))
		r.add_child(UIKit.button("Ön ölçüm: B→A", func(): _begin_pre("BA")))
		v.add_child(r)
		v.add_child(UIKit.button("Son ölçüm: kodumu gireceğim", _ask_code))
	else:
		v.add_child(UIKit.label("Araştırma kaydı kapalı. Bu ekran yalnızca alıştırmadır; yanıtlar hiçbir yere kaydedilmez.", 0, UIKit.PETROL))
		var r2 := UIKit.row()
		r2.add_child(UIKit.button("Form A ile dene", func(): _begin_form("", "", "A")))
		r2.add_child(UIKit.button("Form B ile dene", func(): _begin_form("", "", "B")))
		v.add_child(r2)
	v.add_child(UIKit.button("Ana menü", func(): closed.emit()))
	UIKit.focus_first(v)


func _begin_pre(order: String) -> void:
	var c := AssessmentStore.start_session(order)
	if c == "":
		_start_screen()
		return
	var v := _page("Kodun")
	var big := UIKit.label(c, 14, UIKit.PETROL)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(big)
	v.add_child(UIKit.label("Bu kodu öğretmeninin verdiği kâğıda yaz. Son ölçümde bu kodu gireceksin. Kod adını içermez."))
	v.add_child(UIKit.button("Sorulara başla", func(): _begin_form(c, "on", AssessmentStore.form_for(order, "on"))))
	UIKit.focus_first(v)


func _ask_code() -> void:
	var v := _page("Son ölçüm")
	v.add_child(UIKit.label("Ön ölçümde aldığın kodu yaz (ör. GY-K7MP)."))
	var e := LineEdit.new()
	e.placeholder_text = "GY-…"
	v.add_child(e)
	var msg := UIKit.label("", -1, UIKit.TILE)
	v.add_child(msg)
	var go := func():
		var c := e.text.strip_edges().to_upper()
		var rec := AssessmentStore.load_session(c)
		if rec.is_empty():
			msg.text = "Bu kod bulunamadı. Harfleri kontrol et ya da öğretmenine sor."
			return
		_begin_form(c, "son", AssessmentStore.form_for(str(rec.order), "son"))
	e.text_submitted.connect(func(_t): go.call())
	v.add_child(UIKit.button("Devam", go))
	v.add_child(UIKit.button("Geri", _start_screen))
	e.grab_focus.call_deferred()


func _begin_form(c: String, p: String, f: String) -> void:
	code = c
	phase = p
	form = f
	var data = StoryDB.read_json("res://data/assessment/form_%s.json" % f)
	items = data.get("items", []) if data is Dictionary else []
	index = 0
	_show_item()


func _show_item() -> void:
	if index >= items.size():
		_done()
		return
	var it: Dictionary = items[index]
	var title := "Soru %d / %d" % [index + 1, items.size()]
	if phase == "":
		title += " · alıştırma (kaydedilmez)"
	var v := _page(title)
	v.add_child(UIKit.label(str(it.text), 1))
	var t := TextEdit.new()
	t.custom_minimum_size = Vector2(0, 90)
	t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	t.placeholder_text = "Cevabın ve kısa gerekçen…"
	v.add_child(t)
	var r := UIKit.row()
	r.add_child(UIKit.button("Kaydet ve sonraki", func():
		var txt := t.text.strip_edges()
		_record(str(it.id), txt, "" if txt != "" else "yanitsiz")
		index += 1
		_show_item()))
	r.add_child(UIKit.button("Bu soruyu boş bırak", func():
		_record(str(it.id), "", "yanitsiz")
		index += 1
		_show_item()))
	v.add_child(r)
	v.add_child(UIKit.button("Ölçümden ayrıl", _leave))
	v.add_child(UIKit.label("Boş bırakılan soru sıfır puan sayılmaz; 'yanıtsız' olarak ayrı işaretlenir.", -2, UIKit.PETROL))
	t.grab_focus.call_deferred()


func _record(item_id: String, text: String, reason: String) -> void:
	if phase == "" or code == "":
		return  # alıştırma: hiçbir şey yazılmaz
	AssessmentStore.record_response(code, phase, item_id, text, reason)


func _leave() -> void:
	for i in range(index, items.size()):
		_record(str(items[i].id), "", "ayrildi")
	index = items.size()
	_done()


func _done() -> void:
	var v := _page("Teşekkürler")
	if phase == "":
		v.add_child(UIKit.label("Alıştırma bitti. Yanıtların kaydedilmedi."))
	else:
		v.add_child(UIKit.label("Yanıtların %s koduyla kaydedildi. Puanları öğretmenin verecek." % code))
	v.add_child(UIKit.button("Ana menü", func(): closed.emit()))
	UIKit.focus_first(v)
