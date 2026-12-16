class_name UIKit
extends RefCounted
## Arayüz yardımcıları ve özgün renk paleti.
## Kırık beyaz kâğıt, petrol yeşili, kiremit, sarı, açık mavi.

const PAPER := Color("#f2ebdd")
const PETROL := Color("#1f5e5b")
const TILE := Color("#b5523b")
const YELLOW := Color("#e3b23c")
const SKY := Color("#8cc3e0")
const INK := Color("#2a2420")
const ASSESS_BG := Color("#eef1f4")  # ölçme ekranları öyküden ayrı görünür


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = Settings.font_size(11)
	var panel := _box(PAPER, PETROL, 2)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_stylebox("normal", "Button", _box(PETROL, PETROL.darkened(0.3), 1))
	t.set_stylebox("hover", "Button", _box(PETROL.lightened(0.15), YELLOW, 1))
	t.set_stylebox("pressed", "Button", _box(PETROL.darkened(0.2), YELLOW, 2))
	t.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), YELLOW, 3))
	t.set_stylebox("disabled", "Button", _box(Color("#8a8a8a"), Color("#6a6a6a"), 1))
	t.set_color("font_color", "Button", PAPER)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", YELLOW)
	t.set_color("font_disabled_color", "Button", Color("#dddddd"))
	t.set_stylebox("normal", "LineEdit", _box(Color.WHITE, PETROL, 1))
	t.set_stylebox("focus", "LineEdit", _box(Color.WHITE, YELLOW, 2))
	t.set_color("font_color", "LineEdit", INK)
	t.set_stylebox("normal", "TextEdit", _box(Color.WHITE, PETROL, 1))
	t.set_stylebox("focus", "TextEdit", _box(Color.WHITE, YELLOW, 2))
	t.set_color("font_color", "TextEdit", INK)
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", INK)
	t.set_color("font_focus_color", "CheckBox", INK)
	t.set_color("font_pressed_color", "CheckBox", INK)
	t.set_stylebox("focus", "CheckBox", _box(Color(0, 0, 0, 0), YELLOW, 2))
	t.set_stylebox("tab_selected", "TabContainer", _box(PAPER, PETROL, 2))
	t.set_stylebox("tab_unselected", "TabContainer", _box(Color("#d8cfbf"), PETROL, 1))
	t.set_stylebox("tab_hovered", "TabContainer", _box(Color("#e8dfcf"), YELLOW, 1))
	t.set_stylebox("tab_focus", "TabContainer", _box(Color(0, 0, 0, 0), YELLOW, 2))
	t.set_stylebox("panel", "TabContainer", _box(PAPER, PETROL, 2))
	t.set_color("font_selected_color", "TabContainer", INK)
	t.set_color("font_unselected_color", "TabContainer", INK)
	t.set_color("font_hovered_color", "TabContainer", INK)
	return t


static func _box(bg: Color, border: Color, w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_content_margin_all(5)
	# küçük "dikiş" hissi için köşeler keskin bırakıldı
	return s


## Odaklanınca başına ▶ simgesi ekleyen düğme (seçili öğe: çerçeve + simge).
static func button(text: String, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = "  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # yatay sırada sıfır genişliğe düşmesin
	b.focus_entered.connect(func(): b.text = "> " + text)
	b.focus_exited.connect(func(): b.text = "  " + text)
	b.mouse_entered.connect(func(): b.grab_focus())
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


static func label(text: String, size_delta: int = 0, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", color)
	if size_delta != 0:
		l.add_theme_font_size_override("font_size", Settings.font_size(11) + size_delta)
	return l


## Tam ekran kâğıt paneli: içine VBoxContainer döndürür.
static func page(parent: Control, title: String, bg: Color = PAPER, margin: int = 16) -> VBoxContainer:
	var root := PanelContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_stylebox_override("panel", _box(bg, PETROL, 3))
	parent.add_child(root)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, margin)
	root.add_child(m)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	m.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	scroll.add_child(v)
	if title != "":
		v.add_child(label(title, 4, PETROL))
	return v


static func row() -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	return h


static func focus_first(container: Node) -> void:
	for c in container.find_children("*", "BaseButton", true, false):
		if c.is_visible_in_tree() and not c.disabled:
			c.grab_focus.call_deferred()
			return
