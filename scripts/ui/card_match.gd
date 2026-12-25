extends Control
## Oyuna özgü karşılaşma: iki küçük harita kartını yan yana getir.
## Soldaki gözlem kartını sağdaki açıklama kartlarından biriyle eşleştir.
## Kaybetme yoktur. "Henüz bilmiyorum" her zaman seçilebilir.
## Seçimler Yol Defteri'ne yazılır ve yardım kaydına düşer; kavram puanına EKLENMEZ.

signal finished

var card_id := ""
var card: Dictionary = {}
var _body: VBoxContainer
var _attempts: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func open(id: String) -> void:
	card_id = id
	card = StoryDB.cards().get(id, {})
	_attempts.clear()
	show()
	_render_options()


func _clear() -> void:
	for c in get_children():
		c.queue_free()


func _render_options() -> void:
	_clear()
	_body = UIKit.page(self, str(card.get("title", "Yol Defteri")))
	var h := UIKit.row()
	_body.add_child(h)
	var left := _map_card(str(card.get("observation", "")), UIKit.SKY)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(right)
	right.add_child(UIKit.label(str(card.get("question", ""))))
	for opt in card.get("options", []):
		var o: Dictionary = opt
		right.add_child(UIKit.button(str(o.label), func(): _pick(o)))
	right.add_child(UIKit.button("Henüz bilmiyorum.", func(): _pick({"id": "bilmiyorum", "accept": true, "feedback": card.get("unknown_feedback", ""), "notes": card.get("unknown_notes", [])})))
	UIKit.focus_first(right)


func _map_card(text: String, color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = UIKit.PAPER
	s.border_color = color.darkened(0.3)
	s.set_border_width_all(3)
	s.border_width_left = 8  # katlanmış harita kenarı
	s.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size = Vector2(180, 90)
	p.add_child(UIKit.label(text, 1))
	return p


func _pick(opt: Dictionary) -> void:
	_attempts.append(str(opt.id))
	_clear()
	_body = UIKit.page(self, str(card.get("title", "")))
	var h := UIKit.row()
	_body.add_child(h)
	var left := _map_card(str(card.get("observation", "")), UIKit.SKY)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	var chosen := _map_card(str(opt.get("label", "Henüz bilmiyorum.")), UIKit.YELLOW)
	chosen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(chosen)
	_body.add_child(UIKit.label(str(opt.get("feedback", "")), 0, UIKit.PETROL))
	if opt.get("accept", false):
		_body.add_child(UIKit.button("Deftere yaz ve devam et", func(): _finish(opt)))
	else:
		if opt.has("hint"):
			_body.add_child(UIKit.label(str(opt.hint), 1, UIKit.TILE))
		_body.add_child(UIKit.button("Kartlara geri dön", _render_options))
	UIKit.focus_first(_body)


func _finish(opt: Dictionary) -> void:
	for n in opt.get("notes", []):
		GameState.add_note(str(n.id), str(n.tab), str(n.text), str(card.get("origin", "")))
	for e in opt.get("effects", []):
		GameState.add_effect(e, str(card.get("origin", "")))
	if card.has("done_flag"):
		GameState.set_flag(str(card.done_flag), "evet")
	GameState.log_helped("kart/" + card_id, str(opt.id), {"denemeler": _attempts.duplicate()})
	hide()
	_clear()
	finished.emit()
