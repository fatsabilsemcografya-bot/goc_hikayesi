extends Control
## Ayarlar: anında metin, ses kapatma, yazı boyutu, tuş atama.
## Araştırma modu burada DEĞİL, öğretmen ekranında (PIN ile) açılır.

signal closed

var _body: VBoxContainer
var _waiting_action := ""
var _key_buttons := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_render()


func _render() -> void:
	for c in get_children():
		c.queue_free()
	_key_buttons.clear()
	_body = UIKit.page(self, "Ayarlar")
	var instant := CheckBox.new()
	instant.text = "Metin anında görünsün (harf harf yazılmasın)"
	instant.button_pressed = Settings.instant_text
	instant.toggled.connect(func(on): Settings.instant_text = on; Settings.save_settings())
	_body.add_child(instant)
	var mute := CheckBox.new()
	mute.text = "Sesi kapat (ses olayları yine yazıyla gösterilir)"
	mute.button_pressed = Settings.muted
	mute.toggled.connect(func(on):
		Settings.muted = on
		AudioServer.set_bus_mute(0, on)
		Settings.save_settings())
	_body.add_child(mute)
	var fr := UIKit.row()
	fr.add_child(UIKit.label("Yazı boyutu:"))
	for i in 3:
		var step := i
		var names := ["Küçük", "Normal", "Büyük"]
		var b := UIKit.button(names[i] + (" (seçili)" if Settings.font_step == i else ""), func():
			Settings.font_step = step
			Settings.save_settings()
			_render())
		fr.add_child(b)
	_body.add_child(fr)
	_body.add_child(UIKit.label("Tuşlar (değiştirmek için düğmeye bas, sonra yeni tuşa bas):", 0, UIKit.PETROL))
	for action in Settings.ACTION_NAMES.keys():
		var r := UIKit.row()
		var l := UIKit.label(str(Settings.ACTION_NAMES[action]))
		l.custom_minimum_size = Vector2(150, 0)
		r.add_child(l)
		var a: String = action
		var b := UIKit.button(Settings.key_label(action), func(): _wait_key(a))
		b.custom_minimum_size = Vector2(200, 0)
		_key_buttons[action] = b
		r.add_child(b)
		_body.add_child(r)
	_body.add_child(UIKit.button("Tuşları varsayılana döndür", func():
		Settings.reset_keys()
		_render()))
	_body.add_child(UIKit.label("Fare zorunlu değildir. Oyun kolu: A etkileşim, B geri, Y Yol Defteri, yön tuşları hareket.", -2, UIKit.PETROL))
	_body.add_child(UIKit.button("Geri", func(): closed.emit()))
	UIKit.focus_first(_body)


func _wait_key(action: String) -> void:
	_waiting_action = action
	var b: Button = _key_buttons[action]
	b.text = "  Yeni tuşa bas…"


func _input(event: InputEvent) -> void:
	if _waiting_action == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		Settings.rebind(_waiting_action, code)
		_waiting_action = ""
		_render()
