extends Node2D
## Bir sahneyi data/rooms/Sxx.json dosyasından kurar.
## Duvarlar StaticBody2D, etkileşim alanları Area2D, oyuncu CharacterBody2D'dir.
## Görünüm özgün piksel sanattır: zeminler ve eşyalar PixelPainter, kişiler PixelArt ile çizilir.
## Eşyaların üzerine yazı yazılmaz; yazı yalnızca tabela, pano ve gişelerde bulunur.
## Seçili nesnenin adı ("name" alanı) üstünde küçük bir kutuda gösterilir.

signal exit_touched(exit_data: Dictionary)
signal door_touched(door_data: Dictionary)

const LABEL_STYLES := ["sign", "booth", "kiosk_screen"]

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
	for door in d.get("doors", []):
		var dd: Dictionary = door
		var da := _make_area(_rect(dd.rect))
		da.body_entered.connect(func(body):
			if body == player and _exit_armed:
				_exit_armed = false
				door_touched.emit(dd))
		da.body_exited.connect(func(body):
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
	draw_rect(Rect2(0, 0, 640, 360), CharacterArt.col(data.get("bg", "#000000")))
	for f in data.get("floor", []):
		PixelPainter.floor_rect(self, Rect2(f[0], f[1], f[2], f[3]), CharacterArt.col(f[4]), str(f[5]) if f.size() > 5 else "")
	if data.has("cars"):
		for c in _cars:
			PixelPainter.draw_car(self, c.x, c.y, c.c, signf(c.v))
	for p in data.get("props", []):
		if not p.get("front", false):
			_draw_prop(p)
	# Kişiler derinliğe göre (y) sıralanır.
	var people: Array = []
	for dp in data.get("decor_people", []):
		var look := {"shirt": dp[2], "hair": dp[3]}
		if dp.size() > 4:
			look["skin"] = dp[4]
		if dp.size() > 5:
			look["hair_style"] = dp[5]
		var moving := data.has("cars") or data.has("walkers")
		people.append([float(dp[1]), Vector2(dp[0], dp[1]), look, Vector2.DOWN, (int(_time * 4 + dp[0]) % 3) if moving else 0])
	for dog in data.get("dogs", []):
		people.append([float(dog[1]), Vector2(dog[0], dog[1]), null, Vector2.ZERO, 0])
	for npc in data.get("npcs", []):
		var pos := _vec(npc.pos)
		var face := Vector2.DOWN
		if player and pos.distance_to(player.position) < 46:
			var dv := player.position - pos
			face = Vector2(signf(dv.x), 0) if absf(dv.x) > absf(dv.y) else Vector2(0, signf(dv.y))
		people.append([pos.y, pos, npc, face, 0])
	for fp in _follower_positions():
		people.append([fp[0].y, fp[0], fp[1], Vector2.DOWN, 0])
	people.sort_custom(func(a, b): return a[0] < b[0])
	for e in people:
		if e[2] == null:
			CharacterArt.draw_dog(self, e[1], _time)
		else:
			CharacterArt.draw_figure(self, e[1], e[2], e[3], e[4])
	for p in data.get("props", []):
		if p.get("front", false):
			_draw_prop(p)
	_draw_exit()
	_draw_doors()
	if data.has("tint"):
		draw_rect(Rect2(0, 0, 640, 360), CharacterArt.col(data.tint))
	_draw_highlight()


func _draw_prop(p: Dictionary) -> void:
	var label := str(p.get("label", ""))
	if "{campus_name}" in label:
		p = p.duplicate()
		label = label.replace("{campus_name}", str(data.get("campus_name", "")))
		p["label"] = label
	PixelPainter.draw_prop(self, p, _time, _font)
	var style := str(p.get("style", "box"))
	if label != "" and (p.get("show_label", false)) and not (style in LABEL_STYLES):
		label = label.replace("{campus_name}", str(data.get("campus_name", "")))
		var r := _rect(p.rect)
		var tw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var pos := Vector2(roundi(r.get_center().x - tw / 2.0), roundi(r.position.y + minf(r.size.y, 14) - 3))
		draw_string(_font, pos + Vector2(1, 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.7))
		draw_string(_font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, CharacterArt.col(p.get("label_color", "#f2ebdd")))


func _follower_positions() -> Array:
	var out: Array = []
	var fl: Array = data.get("followers", [])
	if fl.is_empty() or player == null:
		return out
	var trail: Array[Vector2] = player.trail
	for i in fl.size():
		var back := 10 * (i + 1)
		var p: Vector2 = player.position + Vector2(-14 * (i + 1), 4)
		if trail.size() > back:
			p = trail[trail.size() - 1 - back]
		out.append([p, fl[i]])
	return out


func _draw_exit() -> void:
	var ex = data.get("exit", null)
	if not (ex is Dictionary):
		return
	var open := true
	for f in ex.get("requires", []):
		if not GameState.has_flag(f):
			open = false
	_draw_passage(_rect(ex.rect), str(ex.get("label", "")), open)


func _draw_doors() -> void:
	for door in data.get("doors", []):
		var open := true
		for f in door.get("requires", []):
			if not GameState.has_flag(f):
				open = false
		_draw_passage(_rect(door.rect), str(door.get("label", "")), open)


## Geçiş yeri: açıksa yanıp sönen küçük oklar, kapalıysa soluk oklar ve kısa ad.
func _draw_passage(r: Rect2, label: String, open: bool) -> void:
	var c := CharacterArt.col("#e3b23c") if open else Color(1, 1, 1, 0.3)
	var cx := r.get_center()
	# Ok, geçidin odanın hangi kenarına yakın olduğuna göre yön alır.
	var b: Array = data.get("bounds", [0, 0, 640, 360])
	var room_r := Rect2(b[0], b[1], b[2], b[3])
	var d := {
		Vector2.LEFT: absf(r.position.x - room_r.position.x),
		Vector2.RIGHT: absf(room_r.end.x - r.end.x),
		Vector2.UP: absf(r.position.y - room_r.position.y),
		Vector2.DOWN: absf(room_r.end.y - r.end.y),
	}
	if r.size.y > r.size.x * 1.5:
		d[Vector2.UP] += 1000.0
		d[Vector2.DOWN] += 1000.0
	elif r.size.x > r.size.y * 1.5:
		d[Vector2.LEFT] += 1000.0
		d[Vector2.RIGHT] += 1000.0
	var dir := Vector2.DOWN
	var best := INF
	for k in d:
		if d[k] < best:
			best = d[k]
			dir = k
	var bob := (int(_time * 3.0) % 2) if open else 0
	var tip := (cx + dir * (3 + bob)).round()
	for i in 4:
		if dir.x == 0:
			PixelPainter.px(self, tip.x - i, tip.y - dir.y * i, i * 2 + 1, 1, c)
		else:
			PixelPainter.px(self, tip.x - dir.x * i, tip.y - i, 1, i * 2 + 1, c)
	if label != "":
		var lw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var lx := clampf(cx.x - lw / 2.0, 2.0, 638.0 - lw)
		var ly := r.position.y - 4 if r.position.y > 14 else r.end.y + 10
		if dir == Vector2.LEFT:
			lx = r.end.x + 3
			ly = cx.y + 3
		elif dir == Vector2.RIGHT:
			lx = r.position.x - lw - 3
			ly = cx.y + 3
		draw_string(_font, Vector2(roundi(lx) + 1, roundi(ly) + 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.8))
		draw_string(_font, Vector2(roundi(lx), roundi(ly)), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, c)


func _draw_highlight() -> void:
	var entry := current_target()
	if entry.is_empty() or GameState.mode != GameState.Mode.EXPLORE:
		return
	for a in _targets:
		if a.get_meta("entry") == entry:
			var r: Rect2 = a.get_meta("rect")
			var top := r.position.y
			if entry.kind == "npc":
				top = r.position.y + 4
			# Seçili nesne: üstünde zıplayan ok ve adı.
			var ax := roundi(r.get_center().x)
			var ay := roundi(top - 6 + (int(_time * 4.0) % 2))
			for i in 4:
				PixelPainter.px(self, ax - 3 + i, ay + i, 7 - i * 2, 1, Color.BLACK)
				PixelPainter.px(self, ax - 2 + i, ay + i, 5 - i * 2, 1, CharacterArt.col("#e3b23c"))
			var nm := str(entry.data.get("name", ""))
			if nm != "":
				var tw := _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
				var bx := clampf(ax - tw / 2.0 - 3, 1.0, 639.0 - tw - 6)
				var by := maxf(ay - 13, 1.0)
				# Ad kutusu oyuncunun başına binecekse kutuyu nesnenin altına al.
				if player != null and entry.kind != "npc":
					var head := Rect2(player.position.x - 9, player.position.y - 27, 18, 28)
					if head.intersects(Rect2(bx, by, tw + 6, 11 + 8)):
						by = minf(r.end.y + 3, 347.0)
				draw_rect(Rect2(roundi(bx), roundi(by), roundi(tw + 6), 11), Color.BLACK)
				draw_rect(Rect2(roundi(bx), roundi(by), roundi(tw + 6), 11), Color.WHITE, false, 1.0)
				draw_string(_font, Vector2(roundi(bx + 3), roundi(by + 8)), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)


static func _rect(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])


static func _vec(a: Array) -> Vector2:
	return Vector2(a[0], a[1])
