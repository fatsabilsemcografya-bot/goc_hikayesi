extends Control
## Konuşma paneli: siyah zemin, kalın beyaz çerçeve, solda konuşanın piksel portresi.
## Metin harf harf akar; her birkaç harfte kısa bir "bip" sesi çalar (konuşana göre perde değişir).
## Noktalama işaretlerinde kısa bir duraklama olur. Ayarlardan metin anında gösterilebilir, ses kapatılabilir.
## Seçimi açan tuşa basılı tutmak ilk seçeneği yanlışlıkla seçmez:
## seçenekler, tuş bırakıldıktan ve kısa bir süre geçtikten sonra etkinleşir.

signal advance_requested
signal choice_made(index: int)

const CHARS_PER_SEC := 40.0
const CHOICE_DELAY := 0.25
const PUNCT_PAUSE := {".": 0.22, "!": 0.22, "?": 0.22, ",": 0.1, "…": 0.3, ":": 0.12}
const TEXT_COLOR := Color("#f4f1ea")
const NAME_COLOR := Color("#e3b23c")

var panel: PanelContainer
var portrait: TextureRect
var speaker_label: Label
var text_label: Label
var origin_label: Label
var choice_box: VBoxContainer
var hint_label: Label
var _typing := false
var _shown := 0.0
var _hold := 0.0
var _last_count := 0
var _choices_ready := false
var _choice_timer := 0.0
var _waiting_release := false
var show_origin := false
var _blip: AudioStreamPlayer
var _pitch := 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 10
	panel.offset_right = -10
	panel.offset_bottom = -8
	panel.offset_top = -84
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color.BLACK
	sb.border_color = Color.WHITE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(0)
	sb.set_content_margin_all(8)
	sb.anti_aliasing = false
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	panel.add_child(h)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(48, 48)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(portrait)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var top := UIKit.row()
	v.add_child(top)
	speaker_label = UIKit.label("", 0, NAME_COLOR)
	speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(speaker_label)
	origin_label = UIKit.label("", -3, Color("#8a8f93"))
	top.add_child(origin_label)
	text_label = UIKit.label("", 0, TEXT_COLOR)
	text_label.custom_minimum_size = Vector2(0, 30)
	v.add_child(text_label)
	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 1)
	v.add_child(choice_box)
	hint_label = UIKit.label("", -3, Color("#8a8f93"))
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint_label)
	_blip = AudioStreamPlayer.new()
	_blip.stream = make_blip()
	_blip.volume_db = -14.0
	add_child(_blip)
	hide()


## Kısa kare dalga sesi (dosya gerekmez).
static func make_blip() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 0.035)
	var data := PackedByteArray()
	data.resize(n)
	for i in n:
		var env := 1.0 - float(i) / n
		var v := 1.0 if int(i * 440.0 * 2.0 / rate) % 2 == 0 else -1.0
		data[i] = int(128 + v * 50.0 * env) & 0xFF
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_8_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	return s


func show_node(speaker: String, text: String, origin: String, choices: Array, look: Dictionary = {}) -> void:
	show()
	speaker_label.text = speaker
	speaker_label.visible = speaker != ""
	if look.is_empty():
		portrait.texture = null
		portrait.visible = false
	else:
		portrait.texture = PixelArt.portrait(look)
		portrait.visible = true
	_pitch = (0.8 + float(absi(hash(speaker)) % 60) / 100.0) if speaker != "" else 1.0
	text_label.text = text
	text_label.add_theme_font_size_override("font_size", Settings.font_size(11))
	origin_label.text = ("[%s]" % origin) if show_origin else ""
	for c in choice_box.get_children():
		c.queue_free()
	_choices_ready = false
	_choice_timer = 0.0
	_hold = 0.0
	_last_count = 0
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
		var b := _choice_button(str(choices[i].label), func(): _on_choice(idx))
		b.disabled = true
		choice_box.add_child(b)
	hint_label.text = "" if not choices.is_empty() else "%s ile devam" % Settings.key_label("interact")


## Seçenek düğmesi: siyah zeminde beyaz yazı; seçili olan sarı ve önünde ok işareti.
func _choice_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "   " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	b.add_theme_color_override("font_color", TEXT_COLOR)
	b.add_theme_color_override("font_hover_color", NAME_COLOR)
	b.add_theme_color_override("font_focus_color", NAME_COLOR)
	b.add_theme_color_override("font_pressed_color", NAME_COLOR)
	b.add_theme_color_override("font_disabled_color", Color("#7a7a7a"))
	b.add_theme_font_size_override("font_size", Settings.font_size(11))
	b.focus_entered.connect(func(): b.text = "> " + text)
	b.focus_exited.connect(func(): b.text = "   " + text)
	b.mouse_entered.connect(func():
		if not b.disabled:
			b.grab_focus())
	b.pressed.connect(cb)
	return b


func _on_choice(index: int) -> void:
	if not _choices_ready:
		return
	_choices_ready = false
	choice_made.emit(index)


func _process(delta: float) -> void:
	if not visible:
		return
	if _typing:
		if _hold > 0.0:
			_hold -= delta
		else:
			_shown += delta * CHARS_PER_SEC
			var count := mini(int(_shown), text_label.text.length())
			if count > _last_count:
				for i in range(_last_count, count):
					if PUNCT_PAUSE.has(text_label.text[i]):
						_hold = PUNCT_PAUSE[text_label.text[i]]
						count = i + 1
						_shown = count
						break
				if count % 2 == 0 and text_label.text[count - 1] != " ":
					_play_blip()
				_last_count = count
				text_label.visible_characters = count
			if count >= text_label.text.length():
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


func _play_blip() -> void:
	if Settings.muted or not is_inside_tree():
		return
	_blip.pitch_scale = _pitch
	_blip.play()


func _finish_typing() -> void:
	_typing = false
	_hold = 0.0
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
