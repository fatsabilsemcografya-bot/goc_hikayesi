extends Node
## Oyunun ana akışı: veri denetimi, ana menü, karakter seçimi, sahneler,
## diyalog olayları, Yol Defteri, bölüm sonu, etkinlik ve ölçme ekranlarına geçiş.
## Öykü metni ve oda yerleşimi data/ klasöründeki JSON dosyalarından okunur.

const RoomScript := preload("res://scripts/room.gd")
const DialogueBoxScript := preload("res://scripts/ui/dialogue_box.gd")
const NotebookScript := preload("res://scripts/ui/notebook.gd")
const CardMatchScript := preload("res://scripts/ui/card_match.gd")
const PackingScript := preload("res://scripts/ui/packing_panel.gd")
const SettingsMenuScript := preload("res://scripts/ui/settings_menu.gd")
const ActivityScript := preload("res://scripts/ui/activity_ui.gd")
const AssessmentScript := preload("res://scripts/ui/assessment_ui.gd")
const TeacherScript := preload("res://scripts/ui/teacher_ui.gd")

var world: Node2D
var room: Node2D
var ui_root: Control
var screen_holder: Control
var dbox: Control
var notebook: Control
var card_ui: Control
var packing_ui: Control
var banner: Label
var toast: Label
var runner := DialogueRunner.new()
var data_errors: Array[String] = []
var _banner_time := 0.0
var area_label: Label  # alt mekân adı: sahne başlığının altında, sol üstte (eşyaların üstüne binmez)
var _area_time := 0.0
var _toast_time := 0.0


func _ready() -> void:
	world = Node2D.new()
	add_child(world)
	var layer := CanvasLayer.new()
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = UIKit.make_theme()
	layer.add_child(ui_root)

	banner = UIKit.label("", 1, UIKit.PAPER)
	banner.autowrap_mode = TextServer.AUTOWRAP_OFF
	banner.position = Vector2(8, 6)
	banner.add_theme_color_override("font_outline_color", UIKit.INK)
	banner.add_theme_constant_override("outline_size", 4)
	ui_root.add_child(banner)
	area_label = UIKit.label("", -1, UIKit.YELLOW)
	area_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	area_label.position = Vector2(8, 30)
	area_label.add_theme_color_override("font_outline_color", UIKit.INK)
	area_label.add_theme_constant_override("outline_size", 4)
	area_label.modulate.a = 0.0
	ui_root.add_child(area_label)
	toast = UIKit.label("", 0, UIKit.PAPER)
	toast.autowrap_mode = TextServer.AUTOWRAP_OFF
	toast.anchor_left = 0.0
	toast.anchor_right = 1.0
	toast.offset_top = 40
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_color_override("font_outline_color", UIKit.INK)
	toast.add_theme_constant_override("outline_size", 4)
	ui_root.add_child(toast)

	# Menü ekranları en altta; Yol Defteri ve paneller bölüm sonu ekranının üstünde açılır.
	screen_holder = Control.new()
	screen_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(screen_holder)
	dbox = _make(DialogueBoxScript)
	dbox.advance_requested.connect(_on_advance)
	dbox.choice_made.connect(_on_choice)
	notebook = _make(NotebookScript)
	notebook.hide()
	notebook.closed.connect(_close_notebook)
	card_ui = _make(CardMatchScript)
	card_ui.hide()
	card_ui.finished.connect(_on_panel_finished.bind("card"))
	packing_ui = _make(PackingScript)
	packing_ui.hide()
	packing_ui.finished.connect(_on_panel_finished.bind("packing"))

	Settings.changed.connect(func(): ui_root.theme = UIKit.make_theme())

	data_errors = StoryDB.validate_all(GameState.SCENES)
	if not data_errors.is_empty():
		_write_error_report()
		show_data_errors()
	else:
		show_title()


func _make(script: Script) -> Control:
	var c := Control.new()
	c.set_script(script)
	ui_root.add_child(c)
	return c


func _process(delta: float) -> void:
	if _banner_time > 0.0:
		_banner_time -= delta
		banner.modulate.a = clampf(_banner_time, 0.0, 1.0)
	if _area_time > 0.0:
		_area_time -= delta
		area_label.modulate.a = clampf(_area_time, 0.0, 1.0)
	if _toast_time > 0.0:
		_toast_time -= delta
		toast.modulate.a = clampf(_toast_time, 0.0, 1.0)


# --- Ekran yönetimi ---------------------------------------------------------

func _clear_screen() -> void:
	for c in screen_holder.get_children():
		c.queue_free()
	screen_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _screen_page(title: String, bg: Color = UIKit.PAPER) -> VBoxContainer:
	_clear_screen()
	screen_holder.mouse_filter = Control.MOUSE_FILTER_STOP
	return UIKit.page(screen_holder, title, bg)


func _open_screen(script: Script) -> Control:
	_clear_screen()
	screen_holder.mouse_filter = Control.MOUSE_FILTER_STOP
	var c := Control.new()
	c.set_script(script)
	screen_holder.add_child(c)
	return c


func show_toast(text: String, seconds: float = 2.0) -> void:
	toast.text = text
	toast.modulate.a = 1.0
	_toast_time = seconds


# --- Veri denetimi ----------------------------------------------------------

func _write_error_report() -> void:
	var f := FileAccess.open("user://veri_hatalari.txt", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(data_errors))
		f.close()


func show_data_errors() -> void:
	GameState.mode = GameState.Mode.PAUSE
	var v := _screen_page("Öykü dosyalarında sorun bulundu")
	v.add_child(UIKit.label("Oyun açılırken data/ klasöründeki dosyalar denetlendi. Aşağıdaki sorunlar düzeltilmeden bazı sahneler yarıda kalabilir. Liste ayrıca kullanıcı klasöründeki veri_hatalari.txt dosyasına yazıldı."))
	for e in data_errors.slice(0, 30):
		v.add_child(UIKit.label("• " + e, -2, UIKit.TILE))
	if data_errors.size() > 30:
		v.add_child(UIKit.label("… ve %d sorun daha." % (data_errors.size() - 30), -2))
	v.add_child(UIKit.button("Yine de ana menüye geç", show_title))
	v.add_child(UIKit.button("Çıkış", func(): get_tree().quit()))
	UIKit.focus_first(v)


# --- Ana menü ---------------------------------------------------------------

func show_title() -> void:
	GameState.mode = GameState.Mode.PAUSE
	_clear_room()
	dbox.hide()
	var v := _screen_page("")
	var t := UIKit.label("GÖÇ YOLU", 14, UIKit.PETROL)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := UIKit.label("Küçük bir şehirden büyük şehre: ilk yurt günü ve ilk okul günü", 0, UIKit.TILE)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(260, 0)
	col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(col)
	col.add_child(UIKit.button("Yeni oyun", show_character_select))
	var cont := UIKit.button("Devam et", _continue_game)
	cont.disabled = not (GameState.has_save() or GameState.has_backup())
	col.add_child(cont)
	col.add_child(UIKit.button("İki Yerde Birden (etkinlik)", func(): show_activity(false)))
	col.add_child(UIKit.button("Değerlendirme formları", func(): show_assessment("")))
	col.add_child(UIKit.button("Ayarlar", func(): show_settings(show_title)))
	col.add_child(UIKit.button("Öğretmen ekranı", show_teacher))
	col.add_child(UIKit.button("Çıkış", func(): get_tree().quit()))
	var foot := UIKit.label("Sürüm %s · Özgün piksel çizimler · Araştırma kaydı: %s" % [GameState.BUILD_VERSION, "AÇIK" if Settings.research_mode else "kapalı"], -3, UIKit.PETROL)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(foot)
	UIKit.focus_first(col)


func _continue_game() -> void:
	var r := GameState.load_game()
	if r == OK:
		_resume()
		return
	if GameState.has_backup() and GameState.load_game(true) == OK:
		show_toast("Kayıt okunamadı; bir önceki sağlam kayıttan devam ediliyor.", 4.0)
		_resume()
		return
	var v := _screen_page("Kayıt okunamadı")
	v.add_child(UIKit.label("Kayıt dosyası bozulmuş ve yedek bulunamadı. Yeni bir oyun başlatabilirsin."))
	v.add_child(UIKit.button("Yeni oyun", show_character_select))
	v.add_child(UIKit.button("Ana menü", show_title))
	UIKit.focus_first(v)


func _resume() -> void:
	if GameState.chapter_finished:
		show_end_panel()
	else:
		enter_scene(GameState.scene_id, GameState.area)


func show_character_select() -> void:
	var v := _screen_page("Karakterini seç")
	v.add_child(UIKit.label("İki karakterin yetenekleri aynıdır. Öykü, seçimler ve sorular değişmez; yalnızca görünüş farklıdır."))
	var h := UIKit.row()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	h.add_child(_character_card("kiz", "Kumral saçlı, kahverengi gözlü, uzun boylu, yapılı ve güçlü."))
	h.add_child(_character_card("erkek", "Esmer, yeşil gözlü, uzun boylu, yapılı ve güçlü."))
	v.add_child(UIKit.button("Geri", show_title))
	UIKit.focus_first(h)


func _character_card(id: String, desc: String) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(220, 0)
	var v := VBoxContainer.new()
	p.add_child(v)
	var pic := Control.new()
	pic.custom_minimum_size = Vector2(200, 70)
	pic.draw.connect(func():
		pic.draw_rect(Rect2(Vector2.ZERO, pic.size), Color.BLACK)
		pic.draw_rect(Rect2(Vector2.ZERO, pic.size), Color.WHITE, false, 2.0)
		var look: Dictionary = CharacterArt.PLAYERS[id]
		pic.draw_texture_rect(PixelArt.portrait(look), Rect2(10, 11, 48, 48), false)
		var dirs := [Vector2.DOWN, Vector2.RIGHT, Vector2.UP]
		for i in 3:
			pic.draw_set_transform(Vector2(100 + i * 36, 62), 0.0, Vector2(2, 2))
			CharacterArt.draw_figure(pic, Vector2.ZERO, look, dirs[i], 0, false)
		pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE))
	v.add_child(pic)
	v.add_child(UIKit.label(desc, -1))
	v.add_child(UIKit.button("Bu karakterle başla", func(): _start_new(id)))
	return p


func _start_new(id: String) -> void:
	GameState.new_game(id)
	if AssessmentStore.is_enabled():
		_ask_research_code()
	else:
		enter_scene("S01")


## Araştırma modu açıksa oyun ölçüleri ön ölçüm koduyla eşleştirilir. Kod isteğe bağlıdır.
func _ask_research_code() -> void:
	var v := _screen_page("Araştırma kodu", UIKit.ASSESS_BG)
	v.add_child(UIKit.label("Ön ölçümde aldığın kodu yaz. Oyun yalnızca süreyi ve kart denemelerini bu kodla kaydeder; adın kaydedilmez. Kodun yoksa kodsuz devam edebilirsin."))
	var e := LineEdit.new()
	e.placeholder_text = "GY-…"
	v.add_child(e)
	var msg := UIKit.label("", -1, UIKit.TILE)
	v.add_child(msg)
	var go := func():
		var c := e.text.strip_edges().to_upper()
		if AssessmentStore.load_session(c).is_empty():
			msg.text = "Bu kod bulunamadı. Harfleri kontrol et ya da öğretmenine sor."
			return
		GameState.research_code = c
		AssessmentStore.record_play(c, "basla", {"karakter": GameState.character})
		enter_scene("S01")
	e.text_submitted.connect(func(_t): go.call())
	v.add_child(UIKit.button("Başla", go))
	v.add_child(UIKit.button("Kodsuz devam et", func(): enter_scene("S01")))
	e.grab_focus.call_deferred()


# --- Sahneler ---------------------------------------------------------------

func _clear_room() -> void:
	if room:
		room.queue_free()
		room = null


## Bir sahneye girer. area boşsa sahnenin başlangıç mekânı ("start_area", yoksa ana oda) açılır.
func enter_scene(id: String, area: String = "") -> void:
	_clear_screen()
	notebook.hide()
	GameState.scene_id = id
	AssessmentStore.record_play(GameState.research_code, "sahne", {"sahne": id, "gun": GameState.day})
	if area == "" or not area.begins_with(id) or StoryDB.room(area).is_empty():
		area = str(StoryDB.room(id).get("start_area", id))
	banner.text = "Gün %d · %s" % [GameState.day, str(StoryDB.scene(id).get("title", id))]
	banner.modulate.a = 1.0
	_banner_time = 3.5
	enter_area(area)


## Aynı sahne içinde başka bir mekâna geçer (koridor, peron, vagon...).
## Öykü düğümleri sahnenin öykü dosyasından okunur. spawn verilirse oyuncu oradan başlar.
func enter_area(area_id: String, spawn = null) -> void:
	_clear_room()
	GameState.area = area_id
	GameState.save_game()
	room = Node2D.new()
	room.set_script(RoomScript)
	world.add_child(room)
	var rd := StoryDB.room(area_id)
	if spawn is Array and spawn.size() == 2:
		rd = rd.duplicate()
		rd["player_start"] = spawn
	room.build(rd, GameState.character)
	room.exit_touched.connect(_on_exit)
	room.door_touched.connect(_on_door)
	if area_id != GameState.scene_id and rd.has("area_title"):
		area_label.text = "› " + str(rd.area_title)
		area_label.modulate.a = 1.0
		_area_time = 3.0
	else:
		_area_time = 0.0
		area_label.modulate.a = 0.0
	var key := "_giris_" + area_id
	if GameState.seen_count(key) == 0 and rd.has("on_enter"):
		GameState.mark_seen(key)
		start_dialogue(str(rd.on_enter))
	else:
		GameState.mode = GameState.Mode.EXPLORE


func _on_door(door: Dictionary) -> void:
	if GameState.mode != GameState.Mode.EXPLORE:
		return
	for f in door.get("requires", []):
		if not GameState.has_flag(f):
			if door.has("locked_node"):
				start_dialogue(str(door.locked_node))
			return
	enter_area(str(door.to), door.get("spawn", null))


func _on_exit(ex: Dictionary) -> void:
	if GameState.mode != GameState.Mode.EXPLORE:
		return
	for f in ex.get("requires", []):
		if not GameState.has_flag(f):
			start_dialogue(str(ex.get("locked_node", "exit_locked")))
			return
	start_dialogue(str(ex.node))


func _unhandled_input(event: InputEvent) -> void:
	if GameState.mode != GameState.Mode.EXPLORE or room == null:
		return
	if event.is_echo():
		return
	if event.is_action_pressed("interact"):
		var target: Dictionary = room.current_target()
		if not target.is_empty():
			get_viewport().set_input_as_handled()
			_interact(target)
	elif event.is_action_pressed("notebook"):
		get_viewport().set_input_as_handled()
		_open_notebook()
	elif event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		show_pause()


func _interact(entry: Dictionary) -> void:
	var d: Dictionary = entry.data
	var node := pick_node(d, str(entry.id), GameState)
	GameState.mark_seen(str(entry.id))
	start_dialogue(node)


## Bir nesne ya da kişiyle konuşurken hangi düğümün açılacağını seçer.
## again_when: bayrak koşulu sağlanınca "again" düğümü.
## seen_when: koşul sağlanıyorsa nesne zaten görülmüş sayılır.
## Aksi halde ikinci bakışta "again" düğümü.
static func pick_node(d: Dictionary, object_id: String, state) -> String:
	if not d.has("again"):
		return str(d.node)
	if d.has("again_when"):
		return str(d.again) if cond(d.again_when, state) else str(d.node)
	if state.seen_count(object_id) > 0:
		return str(d.again)
	if d.has("seen_when") and cond(d.seen_when, state):
		return str(d.again)
	return str(d.node)


static func cond(c: Dictionary, state) -> bool:
	var v = state.get_flag(str(c.flag), null)
	if v == null:
		return false
	if c.has("value"):
		return str(v) == str(c.value)
	return true


# --- Diyalog ----------------------------------------------------------------

func start_dialogue(node_id: String) -> void:
	GameState.mode = GameState.Mode.DIALOGUE
	runner.start(GameState.scene_id, node_id, GameState)
	_show_current()


func _show_current() -> void:
	if runner.finished:
		_end_dialogue()
		return
	var n := runner.current()
	dbox.show_node(runner.speaker(), runner.text(), str(n.get("origin", "")), runner.visible_choices(), speaker_look(runner.speaker()))


## Konuşanın portresi için görünüşü bulur. Anlatıcı (boş ad) portresizdir.
## "Oyuncu" ve "İç ses" seçilen karakterdir; diğerleri odadaki kişilerden ya da PORTRAITS'ten gelir.
const PORTRAITS := {
	"Kayıt görevlisi": {"hair": "#3b2a1a", "shirt": "#1f5e5b", "skin": "#c98f66", "long_hair": true},
	"Görevli": {"hair": "#8a8a8a", "shirt": "#1f5e5b", "skin": "#d9a67e"},
	"Deniz": {"hair": "#2a1d14", "shirt": "#e3b23c", "skin": "#d9a67e"},
	"Ekin": {"hair": "#6b4a2b", "shirt": "#8cc3e0", "skin": "#e8c09a", "long_hair": true},
}


func speaker_look(name: String) -> Dictionary:
	if name == "":
		return {}
	if name == "Oyuncu" or name == "İç ses":
		return CharacterArt.PLAYERS.get(GameState.character, CharacterArt.PLAYERS.kiz)
	if room != null:
		for npc in room.data.get("npcs", []) + room.data.get("followers", []):
			if str(npc.get("name", "")) == name:
				return npc
	if PORTRAITS.has(name):
		return PORTRAITS[name]
	return {"hair": "#3b2a1a", "shirt": "#5b6770"}


func _end_dialogue() -> void:
	dbox.hide()
	GameState.mode = GameState.Mode.EXPLORE
	GameState.save_game()


func _on_choice(index: int) -> void:
	runner.choose(index)
	_show_current()


func _on_advance() -> void:
	if runner.finished:
		return
	var ev := runner.event()
	if ev == "":
		runner.advance()
		_show_current()
	else:
		_run_event(ev)


func _run_event(ev: String) -> void:
	var kind := ev.get_slice(":", 0)
	var arg := ev.substr(kind.length() + 1) if ev.contains(":") else ""
	match kind:
		"goto":
			dbox.hide()
			runner.finished = true
			enter_scene(arg)
		"area":
			dbox.hide()
			runner.finished = true
			enter_area(arg)
		"card":
			dbox.hide()
			GameState.mode = GameState.Mode.ACTIVITY
			card_ui.open(arg)
		"packing":
			dbox.hide()
			GameState.mode = GameState.Mode.ACTIVITY
			packing_ui.open()
		"time_skip":
			dbox.hide()
			show_toast(arg if arg != "" else "Biraz zaman geçti…", 1.2)
			await get_tree().create_timer(0.3 if Settings.instant_text else 1.0).timeout
			runner.advance()
			_show_current()
		"sound":
			# Ses dosyası henüz yok; ses her zaman yazılı altyazıyla da verilir.
			show_toast("(Ses: tuşlara basılıyor)" if arg == "tus" else "(Ses)", 1.8)
			runner.advance()
			_show_current()
		"dim_lights":
			if room:
				room.data["tint"] = "#0a1030a0"
				room.queue_redraw()
			runner.advance()
			_show_current()
		"end_day":
			# end_day ya da end_day:S08|Hafta sonu  (sahne | gösterilecek yazı)
			dbox.hide()
			runner.finished = true
			GameState.day += 1
			var target := arg.get_slice("|", 0) if arg != "" else "S06"
			var label := arg.get_slice("|", 1) if arg.contains("|") else "Ertesi sabah"
			show_toast(label, 2.5)
			enter_scene(target)
		"chapter_end":
			dbox.hide()
			runner.finished = true
			GameState.chapter_finished = true
			GameState.save_game()
			AssessmentStore.record_play(GameState.research_code, "bitis", GameState.play_stats())
			show_end_panel()
		_:
			push_warning("Bilinmeyen olay: " + ev)
			runner.advance()
			_show_current()


func _on_panel_finished(which: String) -> void:
	if which == "card":
		card_ui.hide()
	else:
		packing_ui.hide()
	GameState.mode = GameState.Mode.DIALOGUE
	runner.advance()
	_show_current()


# --- Yol Defteri ve duraklatma ----------------------------------------------

func _open_notebook() -> void:
	GameState.mode = GameState.Mode.PAUSE
	notebook.open()


func _close_notebook() -> void:
	notebook.hide()
	GameState.mode = GameState.Mode.EXPLORE


func show_pause() -> void:
	GameState.mode = GameState.Mode.PAUSE
	var v := _screen_page("Duraklatıldı")
	v.add_child(UIKit.button("Oyuna dön", _resume_from_pause))
	v.add_child(UIKit.button("Yol Defteri", func():
		_clear_screen()
		_open_notebook()))
	v.add_child(UIKit.button("Ayarlar", func(): show_settings(show_pause)))
	v.add_child(UIKit.button("Kaydet ve ana menüye dön", func():
		GameState.save_game()
		show_title()))
	UIKit.focus_first(v)


func _resume_from_pause() -> void:
	_clear_screen()
	GameState.mode = GameState.Mode.EXPLORE


func show_settings(back: Callable) -> void:
	var s := _open_screen(SettingsMenuScript)
	s.closed.connect(back)


# --- Bölüm sonu, etkinlik, ölçme --------------------------------------------

func show_end_panel() -> void:
	GameState.mode = GameState.Mode.PAUSE
	_clear_room()
	var v := _screen_page("Bölüm sona erdi: İki yerde bir göç")
	v.add_child(UIKit.label("Öğrencilerin yazdığı öykü kampüste bitiyordu. Köy ve mahalle günleri, göçün iki yerdeki etkilerini yaşatmak için eklendi."))
	for line in end_summary_lines():
		v.add_child(UIKit.label(line, -1, UIKit.PETROL))
	v.add_child(UIKit.button("Yol Defteri'ni aç", func():
		notebook.open()))
	v.add_child(UIKit.button("Değerlendirmeye geç", func(): show_activity(true)))
	v.add_child(UIKit.button("Ana menü", show_title))
	UIKit.focus_first(v)


## Bölüm sonu yansıması: Etki Haritası'ndan ve S08–S09 kararlarından üretilir. Puan değildir.
func end_summary_lines() -> Array[String]:
	var s := GameState.effect_summary()
	var out: Array[String] = []
	out.append("Etki Haritası: köyde %d, şehirde %d etki; %d boyuttan %d tanesi dolu." % [s.koy, s.kent, GameState.DIMS.size(), s.boyut])
	if s.olumlu > 0 and s.olumsuz > 0:
		out.append("Hem kazanç (%d) hem kayıp (%d) gördün. Göç tek yönlü değil: aynı göç bir yerde boşluk, başka yerde fırsat yaratabiliyor." % [s.olumlu, s.olumsuz])
	elif s.toplam > 0:
		out.append("Etkilerin çoğu tek yönde. Haritadaki boş kutulara bakıp öbür yüzü de arayabilirsin.")
	var picks := {
		"hasat_yolu": {"imece": "Hasatta imece: gelenek canlandı ama herkes köye gidince şehirdeki dernek boşaldı.",
			"isci": "Hasatta mevsimlik işçi: ürün toplandı; işçilerin zor koşulları şehirde konuşuldu.",
			"kooperatif": "Hasatta kooperatif: köyün fındığı şehirde satıldı; köyle şehir arasında yeni bir bağ kuruldu."},
		"selim_is": {"kurye": "Selim'e iş: hemen kazanç, ama sigortasız ve yorucu.",
			"sigortali": "Selim'e iş: birkaç hafta bekleme, sonra sigortalı ve düzenli iş."},
		"selim_ev": {"yakin": "Selim'e ev: yakın ama pahalı; kira gelirin büyük kısmını alıyor.",
			"paylasim": "Selim'e ev: arkadaşlarla paylaşımlı; daha ucuz, daha kalabalık.",
			"uzak": "Selim'e ev: ucuz ama uzak; yolda geçen saatler arttı."},
	}
	for k in picks:
		var v = GameState.get_flag(k, null)
		if v != null and picks[k].has(str(v)):
			out.append(picks[k][str(v)])
	out.append("Yol Defteri'nde %d not var. Hiçbir seçim puanlanmadı." % GameState.notebook.size())
	return out


func show_activity(then_assessment: bool) -> void:
	_clear_room()
	GameState.mode = GameState.Mode.ACTIVITY
	var a := _open_screen(ActivityScript)
	a.finished.connect(func():
		if then_assessment:
			show_assessment("son")
		else:
			show_title())


func show_assessment(phase_hint: String) -> void:
	GameState.mode = GameState.Mode.ACTIVITY
	var a := _open_screen(AssessmentScript)
	a.open(phase_hint)
	a.closed.connect(show_title)


func show_teacher() -> void:
	var t := _open_screen(TeacherScript)
	t.closed.connect(show_title)
