extends Control
## Öğretmen ekranı (PIN korumalı): araştırma modunu açma/kapama, puanlama,
## eksik yanıt kodları, CSV dışa aktarma, tüm verileri silme.
## Puanlar yalnızca öğretmen tarafından girilir; otomatik anahtar kelime puanlaması yoktur.

signal closed

const ITEM_IDS := ["K1", "K2", "K3", "K4", "K5"]

var _body: VBoxContainer
var _rubric: Dictionary = {}
var _forms := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rubric = StoryDB.read_json("res://data/assessment/rubric.json")
	for f in ["A", "B"]:
		var d = StoryDB.read_json("res://data/assessment/form_%s.json" % f)
		var m := {}
		for it in d.get("items", []):
			m[str(it.id)] = str(it.text)
		_forms[f] = m
	if AssessmentStore.has_pin():
		_login()
	else:
		_create_pin()


func _page(title: String) -> VBoxContainer:
	for c in get_children():
		c.queue_free()
	_body = UIKit.page(self, title, UIKit.ASSESS_BG)
	return _body


func _pin_edit() -> LineEdit:
	var e := LineEdit.new()
	e.secret = true
	e.max_length = 12
	e.placeholder_text = "PIN"
	return e


func _create_pin() -> void:
	var v := _page("Öğretmen PIN'i belirle")
	v.add_child(UIKit.label("Bu ekrana yalnızca öğretmen girmelidir. En az 4 haneli bir PIN belirle. PIN bu bilgisayarda şifrelenmiş (özet) olarak saklanır."))
	var a := _pin_edit()
	var b := _pin_edit()
	b.placeholder_text = "PIN (tekrar)"
	v.add_child(a)
	v.add_child(b)
	var msg := UIKit.label("", -1, UIKit.TILE)
	v.add_child(msg)
	v.add_child(UIKit.button("Kaydet", func():
		if a.text.length() < 4:
			msg.text = "PIN en az 4 karakter olmalı."
		elif a.text != b.text:
			msg.text = "İki PIN aynı değil."
		else:
			AssessmentStore.set_pin(a.text)
			_dashboard()))
	v.add_child(UIKit.button("Geri", func(): closed.emit()))
	a.grab_focus.call_deferred()


func _login() -> void:
	var v := _page("Öğretmen girişi")
	var a := _pin_edit()
	v.add_child(a)
	var msg := UIKit.label("", -1, UIKit.TILE)
	v.add_child(msg)
	var go := func():
		if AssessmentStore.check_pin(a.text):
			_dashboard()
		else:
			msg.text = "PIN yanlış."
			a.text = ""
	a.text_submitted.connect(func(_t): go.call())
	v.add_child(UIKit.button("Giriş", go))
	v.add_child(UIKit.button("Geri", func(): closed.emit()))
	a.grab_focus.call_deferred()


func _dashboard() -> void:
	var v := _page("Öğretmen ekranı")
	var rm := CheckBox.new()
	rm.text = "Araştırma kaydı (varsayılan: kapalı)"
	rm.button_pressed = Settings.research_mode
	rm.toggled.connect(func(on):
		Settings.research_mode = on
		Settings.save_settings())
	v.add_child(rm)
	v.add_child(UIKit.label("Açmadan önce: MEB araştırma uygulama izni, veli onamı ve öğrencinin gönüllü katılım onayı alınmış olmalı. Oyunu oynamak için araştırmaya katılmak gerekmez.", -2, UIKit.TILE))
	var sessions := AssessmentStore.list_sessions()
	v.add_child(UIKit.label("Kayıtlı oturum: %d" % sessions.size(), 1, UIKit.PETROL))
	var grid := GridContainer.new()
	grid.columns = 4
	v.add_child(grid)
	for c in sessions:
		var code: String = c
		grid.add_child(UIKit.button(code, func(): _session(code)))
	v.add_child(UIKit.button("Puanlama ölçütü ve örnekler", _rubric_screen))
	var out := UIKit.label("", -2, UIKit.PETROL)
	v.add_child(UIKit.button("CSV olarak dışa aktar", func():
		var p := AssessmentStore.export_csv()
		out.text = ("Yazıldı: %s (yanıtlar) ve aynı klasörde oyun_olculeri_*.csv (oyun içi ölçüler, puana eklenmez)" % p) if p != "" else "Dosya yazılamadı."))
	v.add_child(out)
	var out2 := UIKit.label("", -2, UIKit.PETROL)
	v.add_child(UIKit.button("Kör puanlama tablosu oluştur (iki değerlendirici için)", func():
		var ps := AssessmentStore.export_blind()
		out2.text = ("Puanlama tablosu: %s\nANAHTAR (değerlendiricilere verilmez): %s" % [ps[0], ps[1]]) if ps.size() == 2 else "Puanlanacak yanıt yok."))
	v.add_child(out2)
	v.add_child(UIKit.button("Tüm araştırma verilerini sil", _confirm_delete))
	v.add_child(UIKit.button("Ana menü", func(): closed.emit()))
	UIKit.focus_first(v)


func _confirm_delete() -> void:
	var v := _page("Tüm veriler silinsin mi?")
	v.add_child(UIKit.label("Bu işlem bu bilgisayardaki bütün oturum dosyalarını kalıcı olarak siler. Geri alınamaz. Önce CSV dışa aktarımı yaptığından emin ol. Araştırma verileri izin koşullarına göre saklanmalıdır.", 0, UIKit.TILE))
	v.add_child(UIKit.button("Vazgeç", _dashboard))
	v.add_child(UIKit.button("Evet, kalıcı olarak sil", func():
		var n := AssessmentStore.delete_all()
		var w := _page("Silindi")
		w.add_child(UIKit.label("%d oturum silindi." % n))
		w.add_child(UIKit.button("Geri", _dashboard))
		UIKit.focus_first(w)))
	UIKit.focus_first(v)


func _rubric_screen() -> void:
	var v := _page("Puanlama ölçütü (0–2)")
	v.add_child(UIKit.label(str(_rubric.get("_not", "")), -1))
	var sc: Dictionary = _rubric.get("scale", {})
	for k in ["2", "1", "0"]:
		v.add_child(UIKit.label("%s puan: %s" % [k, str(sc.get(k, ""))]))
	var its: Dictionary = _rubric.get("items", {})
	for id in ITEM_IDS:
		var it: Dictionary = its.get(id, {})
		v.add_child(UIKit.label("%s · %s" % [id, str(it.get("skill", ""))], 1, UIKit.PETROL))
		v.add_child(UIKit.label("Tam puan için kanıt: " + str(it.get("evidence", "")), -1))
		var ex: Dictionary = it.get("examples", {})
		for k in ["0", "1", "2"]:
			if ex.has(k):
				v.add_child(UIKit.label("  %s puan örneği: “%s”" % [k, str(ex[k])], -1, UIKit.TILE))
	v.add_child(UIKit.label("Formların benzer güçlükte olduğu henüz doğrulanmamıştır. Pilotta iki değerlendirici ayrı puanlamalı, görüş ayrılıkları kaydedilmelidir.", -2, UIKit.PETROL))
	v.add_child(UIKit.button("Geri", _dashboard))
	UIKit.focus_first(v)


func _session(code: String) -> void:
	var rec := AssessmentStore.load_session(code)
	var v := _page("Oturum " + code)
	v.add_child(UIKit.label("Form sırası: %s→%s" % [str(rec.order)[0], str(rec.order)[1]], -1))
	var g := str(rec.get("grup", ""))
	var next_g := {"": "deney", "deney": "kontrol", "kontrol": ""}
	v.add_child(UIKit.button("Grup: %s (değiştirmek için bas)" % ("—" if g == "" else g), func():
		AssessmentStore.set_group(code, next_g.get(g, ""))
		_session(code)))
	for ph in ["on", "son"]:
		var f := AssessmentStore.form_for(str(rec.order), ph)
		var total = AssessmentStore.phase_total(code, ph, ITEM_IDS)
		v.add_child(UIKit.label("%s ölçüm · Form %s · Toplam: %s" % ["Ön" if ph == "on" else "Son", f, "—  (eksik ya da puanlanmamış madde var)" if total == null else "%d / 10" % total], 1, UIKit.PETROL))
		var items: Dictionary = rec.phases.get(ph, {})
		for id in ITEM_IDS:
			var item_id: String = id
			var it: Dictionary = items.get(item_id, {})
			v.add_child(UIKit.label("%s: %s" % [item_id, str(_forms.get(f, {}).get(item_id, ""))], -2, UIKit.PETROL))
			var reason := str(it.get("missing_reason", ""))
			var resp := str(it.get("response", ""))
			if it.is_empty():
				v.add_child(UIKit.label("  (henüz yanıt yok)", -1))
				continue
			v.add_child(UIKit.label("  Yanıt: " + (resp if resp != "" else "—"), -1))
			var r := UIKit.row()
			var cur = it.get("rubric_score", null)
			r.add_child(UIKit.label("  Puan:", -1))
			for s in [0, 1, 2]:
				var sv: int = s
				r.add_child(UIKit.button(str(sv) + (" *" if cur != null and int(cur) == sv else ""), func():
					AssessmentStore.set_score(code, ph, item_id, sv)
					_session(code)))
			r.add_child(UIKit.button("Puanı temizle", func():
				AssessmentStore.set_score(code, ph, item_id, null)
				_session(code)))
			var next_reason := {"": "yanitsiz", "yanitsiz": "teknik", "teknik": "ayrildi", "ayrildi": ""}
			r.add_child(UIKit.button("Eksik kodu: " + str(AssessmentStore.MISSING_REASONS.get(reason, reason)), func():
				AssessmentStore.set_missing_reason(code, ph, item_id, next_reason.get(reason, ""))
				_session(code)))
			v.add_child(r)
	v.add_child(UIKit.button("Geri", _dashboard))
	UIKit.focus_first(v)
