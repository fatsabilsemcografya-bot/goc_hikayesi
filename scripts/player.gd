extends CharacterBody2D
## Oyuncu: dört yönde yürür. Diyalog, seçim ve etkinlik sırasında durur.

const SPEED := 80.0

var look: Dictionary = {}
var facing := Vector2.DOWN
var frame := 0
var _anim_time := 0.0
var trail: Array[Vector2] = []  # takipçiler için iz
var sprite: AnimatedSprite2D = null


func setup(character_id: String) -> void:
	look = CharacterArt.PLAYERS.get(character_id, CharacterArt.PLAYERS.kiz)
	# Nihai piksel sanat eklenirse onu kullan; yoksa geçici çizim.
	var frames_path := "res://assets/characters/%s_frames.tres" % character_id
	if ResourceLoader.exists(frames_path):
		sprite = AnimatedSprite2D.new()
		sprite.sprite_frames = load(frames_path)
		sprite.offset = Vector2(0, -24)
		add_child(sprite)
	queue_redraw()


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if GameState.mode == GameState.Mode.EXPLORE:
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		# dört yön: baskın ekseni seç
		if absf(dir.x) > absf(dir.y):
			dir = Vector2(signf(dir.x), 0)
		elif dir != Vector2.ZERO:
			dir = Vector2(0, signf(dir.y))
	velocity = dir * SPEED
	move_and_slide()
	if dir != Vector2.ZERO:
		facing = dir
		_anim_time += delta
		frame = 1 + int(_anim_time * 8.0) % 2
		if trail.is_empty() or trail[-1].distance_to(global_position) > 3.0:
			trail.append(global_position)
			if trail.size() > 120:
				trail.remove_at(0)
	else:
		frame = 0
	if sprite:
		var anim := "asagi"
		if facing.y < 0: anim = "yukari"
		elif facing.x < 0: anim = "sol"
		elif facing.x > 0: anim = "sag"
		if sprite.sprite_frames.has_animation(anim):
			sprite.play(anim)
			if dir == Vector2.ZERO:
				sprite.frame = 0
	queue_redraw()


func _draw() -> void:
	if sprite == null:
		CharacterArt.draw_figure(self, Vector2.ZERO, look, facing, frame, true)
