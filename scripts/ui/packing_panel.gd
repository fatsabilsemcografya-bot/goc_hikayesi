extends Control
## S02 valiz yerleştirme. Fareyle sürükle-bırak YA DA klavye:
## bir eşyaya odaklan ve Enter/E ile yerini değiştir (Valiz <-> Dolap ya da Masa).
## Kıyafetler dolaba, kitaplar masaya gider. İkisi sığar, biri valizde kalır. Puanlanmaz.

signal finished

const ITEMS := {
	"books": ["Ders kitabı", "Kalın sözlük", "Defter ve dosya"],
	"clothes": ["Ceket", "Kazak", "Pantolon"],
}
var ZONES: Array = ["Valiz", "Masa"]
const CAPACITY := 2

var place := {}  # eşya -> alan
var _zone_boxes := {}
var _done_btn: Button
var _info: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func open() -> void:
	show()
	place.clear()
	var cat := str(GameState.get_flag("packed_first", "books"))
	ZONES = ["Valiz", "Dolap" if cat == "clothes" else "Masa"]
	for it in ITEMS.get(str(GameState.get_flag("packed_first", "books")), ITEMS.books):
		place[it] = "Valiz"
	_render()


func _render() -> void:
	for c in get_children():
		c.queue_free()
	_zone_boxes.clear()
	var v := UIKit.page(self, "Eşyaları yerleştir")
	v.add_child(UIKit.label("Fareyle sürükle ya da bir eşyaya gelip %s ile yerini değiştir. Her yere en çok %d eşya sığar." % [Settings.key_label("interact"), CAPACITY], -1))
	var h := UIKit.row()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	for z in ZONES:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.custom_minimum_size = Vector2(0, 120)
		var zone: String = z
		panel.set_drag_forwarding(Callable(), func(_p, d): return d is String and _can_place(d, zone), func(_p, d): _move(d, zone))
		h.add_child(panel)
		var box := VBoxContainer.new()
		panel.add_child(box)
		var count := place.values().count(zone)
		var cap_text := "" if zone == "Valiz" else " (%d/%d)" % [count, CAPACITY]
		box.add_child(UIKit.label(zone + cap_text, 1, UIKit.PETROL))
		_zone_boxes[zone] = box
	for it in place.keys():
		var item: String = it
		var b := UIKit.button(item, func(): _cycle(item))
		b.set_drag_forwarding(func(_p): return _start_drag(item), Callable(), Callable())
		_zone_boxes[place[item]].add_child(b)
	_info = UIKit.label("", 0, UIKit.TILE)
	v.add_child(_info)
	var out := place.values().count("Dolap") + place.values().count("Masa")
	if out >= CAPACITY:
		_info.text = "Bir eşya sığmadı; valizde kalacak."
	_done_btn = UIKit.button("Tamam", _finish)
	_done_btn.disabled = out < CAPACITY
	v.add_child(_done_btn)
	UIKit.focus_first(v)


func _start_drag(item: String) -> String:
	var prev := Label.new()
	prev.text = item
	set_drag_preview(prev)
	return item


func _can_place(item: String, zone: String) -> bool:
	if not place.has(item):
		return false
	return zone == "Valiz" or place.values().count(zone) < CAPACITY or place[item] == zone


func _move(item: String, zone: String) -> void:
	if _can_place(item, zone):
		place[item] = zone
		_render.call_deferred()


func _cycle(item: String) -> void:
	var i := ZONES.find(place[item])
	for step in range(1, ZONES.size() + 1):
		var z: String = ZONES[(i + step) % ZONES.size()]
		if _can_place(item, z):
			_move(item, z)
			return


func _finish() -> void:
	GameState.log_helped("S02/yerlestirme", str(place))
	hide()
	for c in get_children():
		c.queue_free()
	finished.emit()
