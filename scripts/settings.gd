extends Node
## Oyuncu ayarları ve tuş atamaları. Araştırma kaydı varsayılan olarak KAPALIDIR.

signal changed

const PATH := "user://ayarlar.cfg"

## Eylem adı -> varsayılan tuşlar. Fare zorunlu değildir.
const DEFAULT_KEYS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"interact": [KEY_E, KEY_ENTER],
	"back": [KEY_ESCAPE],
	"notebook": [KEY_TAB],
}

const ACTION_NAMES := {
	"move_up": "Yukarı", "move_down": "Aşağı", "move_left": "Sol", "move_right": "Sağ",
	"interact": "Etkileşim / devam", "back": "Geri", "notebook": "Yol Defteri",
}

var instant_text := false
var muted := false
var font_step := 1  # 0 küçük, 1 normal, 2 büyük
var research_mode := false
var keys := {}  # action -> Array[int] (keycode)


func _ready() -> void:
	load_settings()
	apply_input_map()


func font_size(base: int = 11) -> int:
	return base + (font_step - 1) * 2


func load_settings() -> void:
	keys = DEFAULT_KEYS.duplicate(true)
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	instant_text = bool(cfg.get_value("oyun", "instant_text", false))
	muted = bool(cfg.get_value("oyun", "muted", false))
	font_step = clampi(int(cfg.get_value("oyun", "font_step", 1)), 0, 2)
	research_mode = bool(cfg.get_value("arastirma", "research_mode", false))
	for action in DEFAULT_KEYS.keys():
		var saved = cfg.get_value("tuslar", action, null)
		if saved is Array and not saved.is_empty():
			keys[action] = saved


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("oyun", "instant_text", instant_text)
	cfg.set_value("oyun", "muted", muted)
	cfg.set_value("oyun", "font_step", font_step)
	cfg.set_value("arastirma", "research_mode", research_mode)
	for action in keys.keys():
		cfg.set_value("tuslar", action, keys[action])
	cfg.save(PATH)
	changed.emit()


func apply_input_map() -> void:
	for action in keys.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		for code in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = int(code)
			InputMap.action_add_event(action, ev)
	# Oyun kolu desteği (isteğe bağlı)
	_add_joy("interact", JOY_BUTTON_A)
	_add_joy("back", JOY_BUTTON_B)
	_add_joy("notebook", JOY_BUTTON_Y)
	_add_joy("move_up", JOY_BUTTON_DPAD_UP)
	_add_joy("move_down", JOY_BUTTON_DPAD_DOWN)
	_add_joy("move_left", JOY_BUTTON_DPAD_LEFT)
	_add_joy("move_right", JOY_BUTTON_DPAD_RIGHT)


func _add_joy(action: String, button: JoyButton) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


## Bir eylemin ilk tuşunu değiştirir; ikinci tuş korunur.
func rebind(action: String, keycode: int) -> void:
	var list: Array = keys.get(action, []).duplicate()
	if list.is_empty():
		list.append(keycode)
	else:
		list[0] = keycode
	keys[action] = list
	apply_input_map()
	save_settings()


func reset_keys() -> void:
	keys = DEFAULT_KEYS.duplicate(true)
	apply_input_map()
	save_settings()


func key_label(action: String) -> String:
	var parts: Array[String] = []
	for code in keys.get(action, []):
		parts.append(OS.get_keycode_string(int(code)))
	return " / ".join(parts)
