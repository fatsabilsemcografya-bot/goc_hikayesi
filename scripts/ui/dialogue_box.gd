extends Control
## Konuşma paneli. Metni harf harf gösterir (ayarlardan anında gösterilebilir).
## Seçimi açan tuşa basılı tutmak ilk seçeneği yanlışlıkla seçmez:
## seçenekler, tuş bırakıldıktan ve kısa bir süre geçtikten sonra etkinleşir.

signal advance_requested
signal choice_made(index: int)

const CHARS_PER_SEC := 45.0
const CHOICE_DELAY := 0.25

var panel: PanelContainer
var speaker_label: Label
var text_label: Label
var origin_label: Label
var choice_box: VBoxContainer
var hint_label: Label
var _typing := false
var _shown := 0.0
var _choices_ready := false
var _choice_timer := 0.0
var _waiting_release := false
var show_origin := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_bottom = -6
	panel.offset_top = -78
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var top := UIKit.row()
	v.add_child(top)
	speaker_label = UIKit.label("", 1, UIKit.TILE)
	speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(speaker_label)
	origin_label = UIKit.label("", -3, UIKit.PETROL)
	top.add_child(origin_label)
	text_label = UIKit.label("")
	text_label.custom_minimum_size = Vector2(0, 30)
	v.add_child(text_label)
	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 2)
	v.add_child(choice_box)
	hint_label = UIKit.label("", -3, UIKit.PETROL)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint_label)
	hide()


func show_node(speaker: String, text: String, origin: String, choices: Array) -> void:
	show()
	speaker_label.text = speaker
	speaker_label.visible = speaker != ""
	text_label.text = text
	text_label.add_theme_font_size_override("font_size", Settings.font_size(11))
	origin_label.text = ("[%s]" % origin) if show_origin else ""
	for c in choice_box.get_children():
		c.queue_free()
	_choices_ready = false
	_choice_timer = 0.0
	_waiting_release = Input.is_action_pressed("interact")
	if Settings.instant_text:
		text_label.visible_characters = -1
		_typing = false
	else:
		text_label.visible_characters = 0
		_shown = 0.0
		_typing = true
	for i in choices.size():
		var idx := i
		var b := UIKit.button(str(choices[i].label), func(): _on_choice(idx))
		b.disabled = true
		choice_box.add_child(b)
	hint_label.text = "" if not choices.is_empty() else "%s ile devam" % Settings.key_label("interact")


func _on_choice(index: int) -> void:
	if not _choices_ready:
		return
	_choices_ready = false
	choice_made.emit(index)


func _process(delta: float) -> void:
	if not visible:
		return
	if _typing:
		_shown += delta * CHARS_PER_SEC
		text_label.visible_characters = int(_shown)
		if text_label.visible_characters >= text_label.text.length():
			_finish_typing()
	if _waiting_release and not Input.is_action_pressed("interact"):
		_waiting_release = false
	if not _typing and not _choices_ready and choice_box.get_child_count() > 0:
		_choice_timer += delta
		if _choice_timer >= CHOICE_DELAY and not _waiting_release:
			_choices_ready = true
			for b in choice_box.get_children():
				b.disabled = false
			UIKit.focus_first(choice_box)


func _finish_typing() -> void:
	_typing = false
	text_label.visible_characters = -1


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		show_origin = not show_origin
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if _typing:
			_finish_typing()
			_waiting_release = true
		elif choice_box.get_child_count() == 0:
			advance_requested.emit()
		elif _choices_ready:
			var f := get_viewport().gui_get_focus_owner()
			if f is Button and f.get_parent() == choice_box:
				f.pressed.emit()
