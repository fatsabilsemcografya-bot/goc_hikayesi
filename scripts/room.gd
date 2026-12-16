extends Node2D
## Bir sahneyi data/rooms/Sxx.json dosyasından kurar.
## Duvarlar StaticBody2D, etkileşim alanları Area2D, oyuncu CharacterBody2D'dir.
## Çizimler GEÇİCİDİR (kodla çizilen dikdörtgenler); nihai piksel sanat assets/ altına eklenecek.

signal exit_touched(exit_data: Dictionary)

const PlayerScene := preload("res://scenes/player.tscn")

var data: Dictionary = {}
var player: CharacterBody2D
var _targets: Array[Area2D] = []
var _cars: Array = []
var _exit_armed := true
var _font: Font
var _time := 0.0


func build(d: Dictionary, character_id: String) -> void:
	data = d
	_font = ThemeDB.fallback_font
	var b := _rect(d.get("bounds", [0, 0, 640, 360]))
	_add_wall(Rect2(b.position.x - 40, b.position.y - 40, b.size.x + 80, 40))
	_add_wall(Rect2(b.position.x - 40, b.end.y, b.size.x + 80, 40))
	_add_wall(Rect2(b.position.x - 40, b.position.y, 40, b.size.y))
	_add_wall(Rect2(b.end.x, b.position.y, 40, b.size.y))
	for p in d.get("props", []):
		if p.get("solid", false):
			_add_wall(_rect(p.rect))
	for npc in d.get("npcs", []):
		var pos := _vec(npc.pos)
		_add_wall(Rect2(pos.x - 5, pos.y - 6, 10, 6))
		if npc.has("node"):
			_add_area({"kind": "npc", "data": npc, "id": "npc_" + str(npc.id)}, Rect2(pos.x - 18, pos.y - 30, 36, 40))
	for it in d.get("interactables", []):
		var c := _vec(it.pos)
		var s := _vec(it.size)
		_add_area({"kind": "item", "data": it, "id": str(it.id)}, Rect2(c - s / 2.0, s))
	var ex = d.get("exit", null)
	if ex is Dictionary:
		var area := _make_area(_rect(ex.rect))
		area.body_entered.connect(func(body):
			if body == player and _exit_armed:
				_exit_armed = false
				exit_touched.emit(ex))
		area.body_exited.connect(func(body):
			if body == player:
				_exit_armed = true)
	player = PlayerScene.instantiate()
	player.position = _vec(d.get("player_start", [320, 200]))
	player.z_index = 2
	add_child(player)
	player.setup(character_id)
	var cars = d.get("cars", null)
	if cars is Dictionary:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in 6:
			var lane: float = cars.lanes[i % cars.lanes.size()]
			_cars.append({
				"x": rng.randf_range(0, 640), "y": lane,
				"v": (70.0 + rng.randf_range(0, 50)) * (1 if i % 2 == 0 else -1),
				"c": CharacterArt.col(cars.colors[i % cars.colors.size()]),
			})
	queue_redraw()


## Oyuncunun en yakınındaki etkileşim hedefi (yoksa boş sözlük).
func current_target() -> Dictionary:
	if player == null:
		return {}
	var best: Area2D = null
	var best_d := INF
	for a in _targets:
		var dd: float = a.get_meta("center").distance_to(player.global_position)
		if dd < best_d:
			best_d = dd
			best = a
	return best.get_meta("entry") if best else {}


func _add_wall(r: Rect2) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.get_center()
	body.add_child(shape)
	add_child(body)


func _make_area(r: Rect2) -> Area2D:
	var area := Area2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.get_center()
	area.add_child(shape)
	area.set_meta("center", r.get_center())
	area.set_meta("rect", r)
	add_child(area)
	return area


func _add_area(entry: Dictionary, r: Rect2) -> void:
	var area := _make_area(r)
	area.set_meta("entry", entry)
	area.body_entered.connect(func(body):
		if body == player and not _targets.has(area):
			_targets.append(area))
	area.body_exited.connect(func(body):
		if body == player:
			_targets.erase(area))


func _process(delta: float) -> void:
	_time += delta
	for c in _cars:
		c.x += c.v * delta
		if c.x > 680:
			c.x = -40.0
		elif c.x < -40:
			c.x = 680.0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), CharacterArt.col(data.get("bg", "#222222")))
	for f in data.get("floor", []):
		draw_rect(Rect2(f[0], f[1], f[2], f[3]), CharacterArt.col(f[4]))
	if data.has("cars"):
		for i in 16:
			draw_rect(Rect2(i * 44, 264, 22, 3), CharacterArt.col("#f2ebdd"))
		for c in _cars:
			draw_rect(Rect2(c.x, c.y - 10, 32, 14), c.c)
			draw_rect(Rect2(c.x + 6, c.y - 8, 20, 5), Color(0.75, 0.88, 0.95))
	for p in data.get("props", []):
		_draw_prop(p)
	for dp in data.get("decor_people", []):
		CharacterArt.draw_figure(self, Vector2(dp[0], dp[1]), {"shirt": dp[2], "hair": dp[3]}, Vector2.DOWN, int(_time * 2 + dp[0]) % 3 if data.has("cars") else 0)
	for dog in data.get("dogs", []):
		CharacterArt.draw_dog(self, Vector2(dog[0], dog[1]))
	for npc in data.get("npcs", []):
		CharacterArt.draw_figure(self, _vec(npc.pos), npc, Vector2.DOWN)
	_draw_followers()
	_draw_exit()
	_draw_highlight()
	if data.has("tint"):
		draw_rect(Rect2(0, 0, 640, 360), CharacterArt.col(data.tint))


func _draw_prop(p: Dictionary) -> void:
	var r := _rect(p.rect)
	var c := CharacterArt.col(p.get("color", "#888888"))
	var style := str(p.get("style", "box"))
	match style:
		"building":
			draw_rect(r, c)
			for wy in range(int(r.position.y) + 8, int(r.end.y) - 8, 14):
				for wx in range(int(r.position.x) + 6, int(r.end.x) - 8, 14):
					draw_rect(Rect2(wx, wy, 6, 7), c.lightened(0.35))
		"screen":
			draw_rect(r.grow(3), CharacterArt.col("#1a1a1a"))
			draw_rect(r, c.lerp(Color.WHITE, 0.25 + 0.15 * sin(_time * 2.0)))
			draw_rect(Rect2(r.get_center() - Vector2(14, 6), Vector2(28, 12)), CharacterArt.col("#b5523b"))
		"bed":
			draw_rect(r, c)
			draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, r.size.y / 2 - 4)), CharacterArt.col("#f2ebdd"))
			draw_rect(Rect2(r.position + Vector2(3, r.size.y / 2 + 1), Vector2(r.size.x - 6, r.size.y / 2 - 4)), CharacterArt.col("#8cc3e0"))
		"machine":
			draw_rect(r, c)
			draw_circle(r.get_center() + Vector2(0, 2), 8, CharacterArt.col("#5b6770"))
			draw_circle(r.get_center() + Vector2(0, 2), 5, CharacterArt.col("#8cc3e0"))
		"clock":
			draw_circle(r.get_center(), r.size.x / 2, c)
			draw_line(r.get_center(), r.get_center() + Vector2(0, -7), Color.BLACK, 1.0)
			draw_line(r.get_center(), r.get_center() + Vector2(5, 0), Color.BLACK, 1.0)
		"tree":
			draw_rect(Rect2(r.get_center().x - 2, r.end.y - 4, 4, 8), CharacterArt.col("#6b4a2b"))
			draw_circle(r.get_center(), r.size.x / 2 + 3, c)
		"lawn":
			draw_rect(r, c)
		"window":
			draw_rect(r, c)
			draw_rect(r, CharacterArt.col("#f2ebdd"), false, 1.0)
		_:
			draw_rect(r, c)
			draw_rect(r, c.darkened(0.4), false, 1.0)
	var label := str(p.get("label", ""))
	if label != "":
		label = label.replace("{campus_name}", str(data.get("campus_name", "")))
		var fs := 8
		var tw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2(r.get_center().x - tw / 2.0, r.position.y + min(r.size.y, 14) - 3)
		if style == "sign" and r.size.x < 30:
			pos = Vector2(r.get_center().x - tw / 2.0, r.position.y - 3)
		draw_string(_font, pos + Vector2(1, 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.7))
		draw_string(_font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CharacterArt.col("#f2ebdd"))


func _draw_followers() -> void:
	var fl: Array = data.get("followers", [])
	if fl.is_empty() or player == null:
		return
	var trail: Array[Vector2] = player.trail
	for i in fl.size():
		var back := 10 * (i + 1)
		var p: Vector2 = player.position + Vector2(-14 * (i + 1), 4)
		if trail.size() > back:
			p = trail[trail.size() - 1 - back]
		CharacterArt.draw_figure(self, p, fl[i], Vector2.DOWN)


func _draw_exit() -> void:
	var ex = data.get("exit", null)
	if not (ex is Dictionary):
		return
	var r := _rect(ex.rect)
	var open := true
	for f in ex.get("requires", []):
		if not GameState.has_flag(f):
			open = false
	var c := CharacterArt.col("#e3b23c") if open else Color(1, 1, 1, 0.25)
	draw_rect(r, Color(c, 0.35))
	draw_rect(r, c, false, 1.0)
	var label := str(ex.get("label", ""))
	if label != "":
		var lw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var lx := clampf(r.position.x - 4, 2.0, 638.0 - lw)
		var ly := r.position.y - 3 if r.position.y > 12 else r.end.y + 9
		draw_string(_font, Vector2(lx, ly), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, c)


func _draw_highlight() -> void:
	var entry := current_target()
	if entry.is_empty() or GameState.mode != GameState.Mode.EXPLORE:
		return
	for a in _targets:
		if a.get_meta("entry") == entry:
			var r: Rect2 = a.get_meta("rect")
			# Seçili öğe hem çerçeve hem simgeyle gösterilir.
			draw_rect(r, CharacterArt.col("#e3b23c"), false, 1.0)
			CharacterArt.draw_map_icon(self, Vector2(r.get_center().x, r.position.y - 8 + sin(_time * 4.0)))
			var nm := str(entry.data.get("name", ""))
			if nm != "":
				var tw := _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
				draw_string(_font, Vector2(r.get_center().x - tw / 2.0, r.position.y - 16), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)


static func _rect(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])


static func _vec(a: Array) -> Vector2:
	return Vector2(a[0], a[1])
