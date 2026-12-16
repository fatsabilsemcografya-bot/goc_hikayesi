extends Control
## Yol Defteri: Gördüm / Düşündüm / Merak ettim.
## Düşündüm notları sonradan değiştirilebilir. Defter puanlanmaz.

signal closed

const TABS := [["gordum", "Gördüm"], ["dusundum", "Düşündüm"], ["merak", "Merak ettim"]]

var tabs: TabContainer
var _lists := {}
var _own_counter := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root := PanelContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 30
	root.offset_right = -30
	root.offset_top = 16
	root.offset_bottom = -16
	add_child(root)
	var v := VBoxContainer.new()
	root.add_child(v)
	var head := UIKit.row()
	v.add_child(head)
	var title := UIKit.label("Yol Defteri", 4, UIKit.PETROL)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(UIKit.button("Kapat (%s)" % Settings.key_label("notebook"), func(): closed.emit()))
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(tabs)
	for t in TABS:
		var scroll := ScrollContainer.new()
		scroll.name = t[1]
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		_lists[t[0]] = list
	GameState.notebook_changed.connect(refresh)
	refresh()


func open() -> void:
	show()
	refresh()
	tabs.get_tab_bar().grab_focus.call_deferred()


func refresh() -> void:
	for key in _lists.keys():
		var list: VBoxContainer = _lists[key]
		for c in list.get_children():
			c.queue_free()
		var notes := GameState.notes_in(key)
		if notes.is_empty():
			list.add_child(UIKit.label("Henüz not yok.", -1, UIKit.PETROL))
		for n in notes:
			list.add_child(_note_row(n, key))
		list.add_child(_add_row(key))


func _note_row(n: Dictionary, key: String) -> Control:
	var h := UIKit.row()
	var l := UIKit.label("• " + str(n.text) + ("  (değiştirildi)" if n.get("edited", false) else ""))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if key == "dusundum":
		var edit := LineEdit.new()
		edit.visible = false
		edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		edit.text = str(n.text)
		h.add_child(edit)
		var b := UIKit.button("Değiştir")
		b.pressed.connect(func():
			if edit.visible:
				if edit.text.strip_edges() != "":
					GameState.edit_note(str(n.id), edit.text.strip_edges())
			else:
				l.visible = false
				edit.visible = true
				b.text = "  Kaydet"
				edit.grab_focus())
		edit.text_submitted.connect(func(_t): b.pressed.emit())
		h.add_child(b)
	return h


func _add_row(key: String) -> Control:
	var h := UIKit.row()
	var e := LineEdit.new()
	e.placeholder_text = "Kendi notunu yaz…"
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.max_length = 160
	h.add_child(e)
	var add := func():
		var t := e.text.strip_edges()
		if t != "":
			_own_counter += 1
			GameState.add_note("kendi_%s_%d_%d" % [key, Time.get_ticks_msec(), _own_counter], key, t, "ogrenci_notu")
	e.text_submitted.connect(func(_t): add.call())
	h.add_child(UIKit.button("Ekle", add))
	return h


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("notebook") or event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		closed.emit()
