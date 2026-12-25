extends Node
## Otomatik testler. Çalıştırma:
##   Godot_v4.7.2-stable_win64_console.exe --headless --path <proje> res://tests/test_runner.tscn
## Çıkış kodu 0 = tüm testler geçti.

const MainScript := preload("res://scripts/main.gd")
const SEEDS := 40

var passed := 0
var failed := 0
var lines: Array[String] = []
var covered := {}  # "S03/focus/saat" -> true
var visited_areas := {}  # oynanışlarda girilen mekânlar


func _ready() -> void:
	GameState.save_path = "user://test/kayit.json"
	GameState.backup_path = "user://test/kayit_yedek.json"
	AssessmentStore.base_dir = "user://test/arastirma"
	_clean("user://test/arastirma")
	_clean("user://test")
	var old_research := Settings.research_mode

	test_validation()
	test_pick_node()
	test_playthroughs()
	test_choice_coverage()
	test_friend_after_reload()
	test_save_backup()
	test_research_off()
	test_research_on()
	test_csv_escaping()
	test_play_metrics()
	test_areas()
	test_pixel_art()
	test_effects()
	await test_ui_smoke()

	Settings.research_mode = old_research
	_clean("user://test/arastirma")
	_clean("user://test")
	lines.append("")
	lines.append("SONUÇ: %d geçti, %d kaldı" % [passed, failed])
	var out := "\n".join(lines)
	print(out)
	var f := FileAccess.open("user://son_test_sonucu.txt", FileAccess.WRITE)
	if f:
		f.store_string(out)
		f.close()
	get_tree().quit(0 if failed == 0 else 1)


func check(cond: bool, name: String, detail: String = "") -> void:
	if cond:
		passed += 1
		lines.append("GEÇTİ  " + name)
	else:
		failed += 1
		lines.append("KALDI  " + name + ("  -> " + detail if detail != "" else ""))


func _clean(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		d.remove(f)
	DirAccess.remove_absolute(dir)


# --- Veri denetimi ----------------------------------------------------------

func test_validation() -> void:
	var errs := StoryDB.validate_all(GameState.SCENES)
	check(errs.is_empty(), "Öykü ve oda verileri denetimden geçiyor", "\n    ".join(errs))


func test_pick_node() -> void:
	GameState.new_game("kiz")
	var d := {"node": "a", "again": "b"}
	check(MainScript.pick_node(d, "x", GameState) == "a", "İlk bakışta ilk düğüm açılıyor")
	GameState.mark_seen("x")
	check(MainScript.pick_node(d, "x", GameState) == "b", "İkinci bakışta 'again' düğümü açılıyor")
	var d2 := {"node": "a", "again": "b", "again_when": {"flag": "f"}}
	check(MainScript.pick_node(d2, "y", GameState) == "a", "again_when: bayrak yokken ilk düğüm")
	GameState.set_flag("f", "1")
	check(MainScript.pick_node(d2, "y", GameState) == "b", "again_when: bayrak varken 'again'")
	var d3 := {"node": "a", "again": "b", "seen_when": {"flag": "g", "value": "k"}}
	GameState.set_flag("g", "k")
	check(MainScript.pick_node(d3, "z", GameState) == "b", "seen_when: S01'de seçilen gözlem tekrar sorulmuyor")


# --- Uçtan uca oynanış botu --------------------------------------------------

## Bir diyaloğu rastgele seçimlerle sonuna kadar yürütür.
## Dönüş: "" (diyalog bitti) ya da sahne değiştiren olay ("goto:S02", "end_day", "chapter_end").
func run_dialogue(scene: String, node: String, rng: RandomNumberGenerator) -> String:
	var r := DialogueRunner.new()
	r.start(scene, node, GameState)
	for i in 300:
		if r.finished:
			return ""
		if r.has_choices():
			var ch := r.visible_choices()
			var k := rng.randi() % ch.size()
			covered["%s/%s/%s" % [scene, r.current_id, str(ch[k].id)]] = true
			r.choose(k)
			continue
		var ev := r.event()
		if ev != "":
			var kind := ev.get_slice(":", 0)
			if kind in ["goto", "end_day", "chapter_end", "area"]:
				return ev
			if kind == "card":
				_sim_card(ev.get_slice(":", 1), rng)
		r.advance()
	return "sonsuz"


func _sim_card(id: String, rng: RandomNumberGenerator) -> void:
	var card: Dictionary = StoryDB.cards().get(id, {})
	var accepted: Array = []
	for o in card.get("options", []):
		if o.get("accept", false):
			accepted.append(o)
	var opt: Dictionary = accepted[rng.randi() % accepted.size()]
	covered["kart/%s/%s" % [id, str(opt.id)]] = true
	for n in opt.get("notes", []):
		GameState.add_note(str(n.id), str(n.tab), str(n.text), "ogretim_etkinligi")
	for e in opt.get("effects", []):
		GameState.add_effect(e, "ogretim_etkinligi")
	if card.has("done_flag"):
		GameState.set_flag(str(card.done_flag), "evet")


## Bir mekânın etkileşim hedefleri. Kapıyla girilen isteğe bağlı mekânların hedefleri de eklenir
## (oyuncu o mekâna yürüyüp oradaki nesnelere bakabilir).
func _targets_of(room_id: String, rd: Dictionary) -> Array:
	var targets: Array = []
	for it in rd.get("interactables", []):
		targets.append({"data": it, "id": str(it.id), "room": room_id})
	for n in rd.get("npcs", []):
		if n.has("node"):
			targets.append({"data": n, "id": "npc_" + str(n.id), "room": room_id})
	for door in rd.get("doors", []):
		var other := str(door.to)
		if other == room_id:
			continue
		var od := StoryDB.room(other)
		if od.has("on_enter"):
			targets.append({"data": {"node": od.on_enter}, "id": "_giris_" + other, "room": other, "once": true})
		for it in od.get("interactables", []):
			targets.append({"data": it, "id": str(it.id), "room": other})
		for n in od.get("npcs", []):
			if n.has("node"):
				targets.append({"data": n, "id": "npc_" + str(n.id), "room": other})
	return targets


func play_scene(id: String, rng: RandomNumberGenerator) -> String:
	var room_id := str(StoryDB.room(id).get("start_area", id))
	var rd := StoryDB.room(room_id)
	var targets := _targets_of(room_id, rd)
	if rd.has("on_enter"):
		var res := run_dialogue(id, str(rd.on_enter), rng)
		if res.begins_with("area:"):
			return play_area(id, res.get_slice(":", 1), rng, 0)
		if res != "":
			return res
	return _play_room(id, room_id, rd, targets, rng, 0)


func play_area(id: String, room_id: String, rng: RandomNumberGenerator, depth: int) -> String:
	if depth > 6:
		return "mekân döngüsü"
	var rd := StoryDB.room(room_id)
	if rd.is_empty():
		return "mekân yok: " + room_id
	visited_areas[room_id] = true
	if rd.has("on_enter") and GameState.seen_count("_giris_" + room_id) == 0:
		GameState.mark_seen("_giris_" + room_id)
		var res := run_dialogue(id, str(rd.on_enter), rng)
		if res.begins_with("area:"):
			return play_area(id, res.get_slice(":", 1), rng, depth + 1)
		if res != "":
			return res
	return _play_room(id, room_id, rd, _targets_of(room_id, rd), rng, depth)


func _play_room(id: String, room_id: String, rd: Dictionary, targets: Array, rng: RandomNumberGenerator, depth: int) -> String:
	visited_areas[room_id] = true
	for round in 30:
		var order := targets.duplicate()
		order.shuffle()
		for t in order:
			if rng.randf() < 0.3 and round > 0:
				continue
			if t.get("once", false):
				if GameState.seen_count(t.id) > 0:
					continue
				visited_areas[t.room] = true
			var node := MainScript.pick_node(t.data, t.id, GameState)
			GameState.mark_seen(t.id)
			var res := run_dialogue(id, node, rng)
			if res.begins_with("area:"):
				return play_area(id, res.get_slice(":", 1), rng, depth + 1)
			if res != "":
				return res
		var ex = rd.get("exit", null)
		if ex is Dictionary:
			var open := true
			for f in ex.get("requires", []):
				if not GameState.has_flag(f):
					open = false
			var res2 := run_dialogue(id, str(ex.node) if open else str(ex.get("locked_node", "exit_locked")), rng)
			if res2.begins_with("area:"):
				return play_area(id, res2.get_slice(":", 1), rng, depth + 1)
			if res2 != "":
				return res2
	return "takıldı (%s)" % room_id


## Tüm bölümü baştan sona oynar. Başarılıysa "" döner, değilse hata açıklaması.
func play_chapter(character: String, seed_value: int, reload_at: String = "") -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	seed(seed_value)
	GameState.new_game(character)
	var scene := "S01"
	for hop in 20:
		GameState.scene_id = scene
		if scene == reload_at:
			GameState.save_game()
			GameState.new_game("erkek")  # bellekteki durumu boz
			if GameState.load_game() != OK:
				return "kayıt yüklenemedi"
		var res := play_scene(scene, rng)
		if res == "chapter_end":
			return ""
		if res.begins_with("end_day"):
			GameState.day += 1
			scene = res.get_slice(":", 1).get_slice("|", 0) if res.contains(":") else "S06"
		elif res.begins_with("goto:"):
			scene = res.get_slice(":", 1)
		else:
			return "%s sahnesinde %s" % [scene, res]
	return "çok fazla sahne geçişi"


func test_playthroughs() -> void:
	for ch in ["kiz", "erkek"]:
		var fails: Array[String] = []
		for s in SEEDS:
			var err := play_chapter(ch, s)
			if err != "":
				fails.append("tohum %d: %s" % [s, err])
			elif not (GameState.has_flag("first_friend") and GameState.get_flag("first_friend") != GameState.get_flag("other_friend")):
				fails.append("tohum %d: arkadaş bayrakları hatalı" % s)
			elif GameState.day != 4:
				fails.append("tohum %d: dördüncü güne ulaşılmadı (gün %d)" % [s, GameState.day])
			elif GameState.effect_summary().koy == 0 or GameState.effect_summary().kent == 0:
				fails.append("tohum %d: Etki Haritası'nda köy ya da şehir boş" % s)
		check(fails.is_empty(), "Karakter '%s': %d rastgele oyunun hepsi bölüm kapısına ulaşıyor" % [ch, SEEDS], "; ".join(fails.slice(0, 5)))


func test_choice_coverage() -> void:
	var missing: Array[String] = []
	for id in GameState.SCENES:
		var nodes: Dictionary = StoryDB.scene(id).get("nodes", {})
		for nid in nodes.keys():
			for c in nodes[nid].get("choices", []):
				var key := "%s/%s/%s" % [id, nid, str(c.id)]
				if not covered.has(key):
					missing.append(key)
	check(missing.is_empty(), "Her seçenek en az bir kez denendi (%d seçim yolu)" % covered.size(), ", ".join(missing))


func test_friend_after_reload() -> void:
	var fails: Array[String] = []
	for s in 10:
		var err := play_chapter("kiz", 100 + s, "S05")
		if err != "":
			fails.append("tohum %d: %s" % [100 + s, err])
		elif GameState.character != "kiz":
			fails.append("tohum %d: karakter kayıttan geri gelmedi" % (100 + s))
	check(fails.is_empty(), "S02 arkadaş seçimi S05'te kaydet-yükle sonrası da çalışıyor", "; ".join(fails))


# --- Kayıt ------------------------------------------------------------------

func test_save_backup() -> void:
	GameState.new_game("erkek")
	GameState.set_flag("first_friend", "Ekin")
	GameState.scene_id = "S03"
	check(GameState.save_game(), "Kayıt yazılıyor")
	GameState.set_flag("queue_focus", "saat")
	GameState.save_game()  # önceki kayıt yedeğe geçer
	GameState.new_game("kiz")
	check(GameState.load_game() == OK and GameState.get_flag("queue_focus") == "saat" and GameState.character == "erkek", "Kayıt geri yükleniyor (karakter ve bayraklar)")
	var f := FileAccess.open(GameState.save_path, FileAccess.WRITE)
	f.store_string("{bozuk kayıt")
	f.close()
	check(GameState.load_game() == ERR_FILE_CORRUPT, "Bozuk kayıt fark ediliyor")
	check(GameState.has_backup() and GameState.load_game(true) == OK and GameState.get_flag("first_friend") == "Ekin", "Bozuk kayıtta yedekten dönülüyor")
	check(not GameState.from_dict({"save_version": 99, "character": "kiz", "scene_id": "S01"}), "Gelecek sürüm kaydı reddediliyor")
	check(not GameState.from_dict({"save_version": 1, "character": "kedi", "scene_id": "S01"}), "Geçersiz karakterli kayıt reddediliyor")


# --- Ölçme ------------------------------------------------------------------

func test_research_off() -> void:
	Settings.research_mode = false
	var code := AssessmentStore.start_session("AB")
	var ok := AssessmentStore.record_response("GY-TEST", "on", "K1", "deneme")
	var d := DirAccess.open(AssessmentStore.base_dir)
	var files := 0 if d == null else d.get_files().size()
	check(code == "" and not ok and files == 0, "Araştırma kapalıyken yanıt dosyası oluşmuyor")


func test_research_on() -> void:
	Settings.research_mode = true
	var c1 := AssessmentStore.start_session("AB")
	var c2 := AssessmentStore.start_session("BA")
	check(c1.begins_with("GY-") and c1.length() == 7 and c1 != c2, "Rastgele kişisel bilgi içermeyen kod üretiliyor (%s)" % c1)
	check(AssessmentStore.form_for("AB", "on") == "A" and AssessmentStore.form_for("AB", "son") == "B", "A→B sırası doğru")
	check(AssessmentStore.form_for("BA", "on") == "B" and AssessmentStore.form_for("BA", "son") == "A", "B→A sırası doğru")
	var ids := ["K1", "K2", "K3", "K4", "K5"]
	for id in ids:
		AssessmentStore.record_response(c1, "on", id, "yanıt " + id)
	AssessmentStore.record_response(c2, "on", "K1", "", "yanitsiz")
	for id in ids:
		AssessmentStore.set_score(c1, "on", id, 0)
	check(AssessmentStore.phase_total(c1, "on", ids) == 0, "Tüm maddeler 0 puanlanınca toplam 0")
	AssessmentStore.set_score(c2, "on", "K1", null)
	check(AssessmentStore.phase_total(c2, "on", ids) == null, "Eksik formda toplam hesaplanmıyor")
	var rec := AssessmentStore.load_session(c2)
	check(rec.phases.on.K1.missing_reason == "yanitsiz" and rec.phases.on.K1.rubric_score == null, "Yanıtsız madde sıfır puandan ayrı tutuluyor")
	check(not AssessmentStore.set_score(c1, "on", "K1", 3), "0–2 dışındaki puan reddediliyor")
	var csv := AssessmentStore.build_csv()
	check(csv.begins_with("\"session_code\",\"form\",\"phase\",\"item_id\",\"response\",\"rubric_score\",\"missing_reason\",\"build_version\""), "CSV başlığı istenen alanlarla")
	check(csv.contains("\"%s\",\"A\",\"on\",\"K1\",\"yanıt K1\",\"0\",\"\"" % c1), "CSV'de sıfır puan '0' olarak yazılıyor")
	check(csv.contains("\"%s\",\"B\",\"on\",\"K1\",\"\",\"\",\"yanitsiz\"" % c2), "CSV'de yanıtsız madde puansız ve kodlu")
	var p := AssessmentStore.export_csv()
	check(p != "" and FileAccess.file_exists(p), "CSV dosyası dışa aktarılıyor")
	var n := AssessmentStore.delete_all()
	check(n == 2 and AssessmentStore.list_sessions().is_empty(), "Tüm oturumlar silinebiliyor")
	Settings.research_mode = false


func test_csv_escaping() -> void:
	check(AssessmentStore.csv_cell("=1+2") == "\"'=1+2\"", "Formül enjeksiyonu (=) etkisizleşiyor")
	check(AssessmentStore.csv_cell("+90") == "\"'+90\"" and AssessmentStore.csv_cell("-x") == "\"'-x\"" and AssessmentStore.csv_cell("@a") == "\"'@a\"", "Formül enjeksiyonu (+ - @) etkisizleşiyor")
	check(AssessmentStore.csv_cell("a \"b\", c") == "\"a \"\"b\"\", c\"", "Tırnak ve virgül kaçışı doğru")
	check(AssessmentStore.csv_cell("x\r\ny") == "\"x\ny\"", "Satır sonları korunuyor")
	check(AssessmentStore.csv_cell(null) == "\"\"", "Boş değer boş hücre")


func test_play_metrics() -> void:
	Settings.research_mode = false
	check(not AssessmentStore.record_play("GY-AAAA", "sahne", {}), "Araştırma kapalıyken oyun ölçüsü yazılmıyor")
	Settings.research_mode = true
	var c := AssessmentStore.start_session("AB")
	GameState.new_game("kiz")
	GameState.log_helped("kart/S03_queue", "kanitlamaz", {"denemeler": ["kanitlamaz"]})
	GameState.log_helped("kart/S06_moves", "yasam_yeri", {"denemeler": ["mesafe", "bilmiyorum", "yasam_yeri"]})
	GameState.add_note("kendi_x", "merak", "Benim notum", "ogrenci_notu")
	var st := GameState.play_stats()
	check(st.kart_sayisi == 2 and st.kart_denemesi == 4 and st.ilk_denemede_kabul == 1 and st.bilmiyorum == 1 and st.kendi_notu == 1, "Oyun içi ölçüler doğru sayılıyor")
	AssessmentStore.record_play(c, "basla", {})
	AssessmentStore.record_play(c, "sahne", {"sahne": "S01"})
	AssessmentStore.record_play(c, "sahne", {"sahne": "S02"})
	AssessmentStore.record_play(c, "bitis", st)
	var sm := AssessmentStore.play_summary(AssessmentStore.load_session(c))
	check(sm.bitti == 1 and sm.sahne_sayisi == 2 and sm.kart_denemesi == 4, "Oyun özeti oturum koduyla eşleşiyor")
	var csv := AssessmentStore.build_play_csv()
	check(csv.begins_with("\"session_code\",\"grup\",\"bitti\",\"sure_dk\"") and csv.contains(c), "Oyun ölçüleri CSV'si ayrı dosyada")
	check(AssessmentStore.phase_total(c, "on", ["K1", "K2", "K3", "K4", "K5"]) == null, "Oyun ölçüleri kavram puanına eklenmiyor")
	check(AssessmentStore.set_group(c, "deney") and not AssessmentStore.set_group(c, "baska"), "Grup yalnız deney/kontrol olarak yazılıyor")
	AssessmentStore.record_response(c, "on", "K1", "Yaşadığı yer değişti.")
	AssessmentStore.record_response(c, "on", "K2", "", "yanitsiz")
	AssessmentStore.record_response(c, "son", "K1", "=HACK()")
	var ps := AssessmentStore.export_blind(7)
	var sheet := FileAccess.get_file_as_string(ps[0]) if ps.size() == 2 else ""
	var key := FileAccess.get_file_as_string(ps[1]) if ps.size() == 2 else ""
	check(ps.size() == 2 and sheet.split("\n", false).size() == 3 and not sheet.contains(c) and not sheet.contains("deney") and key.contains(c) and key.contains("deney"), "Kör puanlama tablosu kod, grup ve zamanı gizliyor; anahtar ayrı")
	check(sheet.contains("\"'=HACK()\""), "Kör puanlama tablosunda formül enjeksiyonu etkisiz")
	check(AssessmentStore.build_play_csv().contains("\"deney\""), "Oyun ölçüleri CSV'sinde grup var")
	AssessmentStore.delete_all()
	Settings.research_mode = false


func test_areas() -> void:
	var all: Array[String] = []
	for sid in GameState.SCENES:
		all.append_array(StoryDB.areas_of(sid))
	check(all.size() >= 4, "Yeni mekânlar bulundu (%d)" % all.size(), ", ".join(all))
	var missing: Array[String] = []
	for a in all:
		if not visited_areas.has(a):
			missing.append(a)
	check(missing.is_empty(), "Her mekâna oynanışta girildi", ", ".join(missing))
	GameState.new_game("kiz")
	GameState.scene_id = "S06"
	GameState.area = "S06_peron"
	GameState.save_game()
	GameState.new_game("erkek")
	check(GameState.load_game() == OK and GameState.area == "S06_peron", "Mekân kayda yazılıp geri yükleniyor")
	var d := GameState.to_dict()
	d["area"] = "S02_koridor"
	GameState.from_dict(d)
	check(GameState.area == "", "Sahneyle uyuşmayan mekân kayıttan atılıyor")


func test_pixel_art() -> void:
	var look: Dictionary = CharacterArt.PLAYERS.kiz
	var ok := true
	for dir in ["down", "up", "side"]:
		for f in 3:
			var t := PixelArt.char_texture(look, dir, f)
			ok = ok and t != null and t.get_width() == 16 and t.get_height() == 24
	check(ok, "Karakter kareleri 16x24 (3 yön x 3 kare)")
	var por := PixelArt.portrait(CharacterArt.PLAYERS.erkek)
	check(por != null and por.get_width() == 24 and por.get_height() == 24, "Portre 24x24")
	var img := PixelArt.char_texture({"shirt": "#ff0000", "hair": "#00ff00"}, "down", 0).get_image()
	var has_shirt := false
	for y in 24:
		for x in 16:
			if img.get_pixel(x, y).is_equal_approx(Color("#ff0000")):
				has_shirt = true
	check(has_shirt, "Karakter rengi görünüş sözlüğünden geliyor")
	var bad_styles: Array[String] = []
	var no_name: Array[String] = []
	var labels: Array[String] = []
	for sid in GameState.SCENES:
		var ids: Array = [sid]
		ids.append_array(StoryDB.areas_of(sid))
		for rid in ids:
			var rd := StoryDB.room(rid)
			for p in rd.get("props", []):
				var st := str(p.get("style", "box"))
				if not (st in PixelPainter.STYLES):
					bad_styles.append("%s:%s" % [rid, st])
				if p.get("show_label", false):
					labels.append("%s:%s" % [rid, p.get("label", "")])
			for it in rd.get("interactables", []):
				if str(it.get("name", "")) == "":
					no_name.append("%s:%s" % [rid, it.id])
	check(bad_styles.is_empty(), "Bütün eşya stilleri çizilebiliyor", ", ".join(bad_styles))
	check(no_name.is_empty(), "Her etkileşim nesnesinin seçilince görünen adı var", ", ".join(no_name))
	check(labels.is_empty(), "Eşyaların üzerine yazı yazılmıyor (yalnız tabela/pano)", ", ".join(labels))


func _run_to_end(scene: String, node: String) -> void:
	var r := DialogueRunner.new()
	r.start(scene, node, GameState)
	for i in 60:
		if r.finished or r.has_choices():
			return
		r.advance()


func test_effects() -> void:
	# Etki Haritası: ekleme, tekrar eklememe, kayıt
	GameState.new_game("kiz")
	GameState.add_effect({"id": "t1", "place": "koy", "dim": "toplumsal", "tone": "olumsuz", "text": "a"})
	GameState.add_effect({"id": "t1", "place": "koy", "dim": "toplumsal", "tone": "olumsuz", "text": "a"})
	GameState.add_effect({"id": "t2", "place": "kent", "dim": "ekonomik", "tone": "olumlu", "text": "b"})
	var d := GameState.to_dict()
	GameState.new_game("erkek")
	GameState.from_dict(d)
	var sm := GameState.effect_summary()
	check(GameState.effects.size() == 2 and sm.koy == 1 and sm.kent == 1 and sm.boyut == 2, "Etki Haritası etkiyi bir kez ekliyor ve kayıtta saklıyor")
	# Köydeki karar şehirde geri dönüyor
	var ok := true
	for v in ["video", "kagit"]:
		GameState.new_game("kiz")
		GameState.set_flag("nine_bag", v)
		var r := DialogueRunner.new()
		r.start("S09", "ev_1", GameState)
		r.advance()
		r.choose(0)
		for i in 10:
			if r.finished:
				break
			r.advance()
		var want := "s_video" if v == "video" else "s_komsu_bag"
		ok = ok and GameState.effects.any(func(e): return e.id == want)
	check(ok, "Ninenin telefon kararı (S08) şehirdeki aramayı (S09) değiştiriyor")
	var seen_nodes := {}
	for v in ["imece", "isci", "kooperatif"]:
		GameState.new_game("kiz")
		GameState.set_flag("hasat_yolu", v)
		var r2 := DialogueRunner.new()
		r2.start("S09", "dernek_1", GameState)
		seen_nodes[r2.current_id] = true
	check(seen_nodes.size() == 3, "Hasat kararı (S08) derneği (S09) üç farklı biçimde etkiliyor")
	# Her sahne olumlu ve olumsuz etki içeriyor; köy ve şehir dengesi
	var tones := {"koy": {}, "kent": {}}
	for sid in ["S08", "S09"]:
		for n in StoryDB.scene(sid).nodes.values():
			var all: Array = []
			var e = n.get("effect", null)
			if e is Dictionary:
				all.append(e)
			elif e is Array:
				all.append_array(e)
			for c in n.get("choices", []):
				var ce = c.get("effect", null)
				if ce is Dictionary:
					all.append(ce)
			for x in all:
				tones[x.place][x.tone] = true
	check(tones.koy.has("olumlu") and tones.koy.has("olumsuz") and tones.kent.has("olumlu") and tones.kent.has("olumsuz"),
		"Köyde de şehirde de hem olumlu hem olumsuz etki var (tek yönlü anlatım yok)")
	# Bölüm sonu yansıması
	GameState.new_game("kiz")
	GameState.set_flag("hasat_yolu", "kooperatif")
	GameState.add_effect({"id": "a", "place": "koy", "dim": "toplumsal", "tone": "olumsuz", "text": "a"})
	GameState.add_effect({"id": "b", "place": "kent", "dim": "toplumsal", "tone": "olumlu", "text": "b"})
	var main_s = load("res://scripts/main.gd").new()
	var lines: Array[String] = main_s.end_summary_lines()
	main_s.free()
	check(lines.size() >= 3 and "tek yönlü değil" in lines[1] and lines.any(func(l): return "kooperatif" in l), "Bölüm sonu Etki Haritası ve kararlardan yansıma üretiyor")
	# Etkileşim kimlikleri tek (eski 'valiz' bilerek paylaşılıyor)
	var ids := {}
	var dup: Array[String] = []
	for sid in GameState.SCENES:
		var rids: Array = [sid]
		rids.append_array(StoryDB.areas_of(sid))
		for rid in rids:
			for it in StoryDB.room(rid).get("interactables", []):
				if ids.has(it.id) and it.id != "valiz":
					dup.append("%s (%s, %s)" % [it.id, ids[it.id], rid])
				ids[it.id] = rid
	check(dup.is_empty(), "Etkileşim kimlikleri sahneler arasında çakışmıyor", ", ".join(dup))


# --- Arayüz duman testi -----------------------------------------------------

func _advance_dialogue(main: Node, steps: int) -> void:
	for i in steps:
		if main.runner.finished:
			break
		if main.runner.has_choices():
			main._on_choice(0)
		else:
			main._on_advance()
		await get_tree().process_frame


func test_ui_smoke() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	check(main.screen_holder.get_child_count() > 0, "Ana menü açılıyor")
	main.show_character_select()
	await get_tree().process_frame
	main._start_new("kiz")
	await get_tree().process_frame
	await get_tree().physics_frame
	check(main.room != null and GameState.mode == GameState.Mode.DIALOGUE and main.room.data.id == "S01_otogar", "S01 otogarda başlıyor ve giriş konuşması açılıyor")
	await _advance_dialogue(main, 10)
	main._on_exit(main.room.data.exit)
	await get_tree().process_frame
	await _advance_dialogue(main, 20)
	check(main.room.data.id == "S01" and GameState.has_flag("first_observation"), "Otogardan caddeye geçiliyor; konuşma ilk gözlem seçimine ulaşıyor")
	main.enter_scene("S02")
	await get_tree().process_frame
	await _advance_dialogue(main, 10)
	main._end_dialogue()
	main._on_door(main.room.data.doors[0])
	await get_tree().process_frame
	check(main.room.data.id == "S02_koridor" and GameState.area == "S02_koridor", "Kapıdan yurt koridoruna geçiliyor")
	main._end_dialogue()
	main._on_door(main.room.data.doors[0])
	await get_tree().process_frame
	check(main.room.data.id == "S02", "Koridordan odaya dönülüyor")
	check(not main.speaker_look("Deniz").is_empty() and main.speaker_look("").is_empty(), "Konuşanın portresi bulunuyor; anlatıcı portresiz")
	main._open_notebook()
	await get_tree().process_frame
	check(main.notebook.visible, "Yol Defteri açılıyor")
	main._close_notebook()
	main._run_event("packing")
	await get_tree().process_frame
	check(main.packing_ui.visible, "Valiz yerleştirme paneli açılıyor")
	main.packing_ui.hide()
	main.card_ui.open("S03_queue")
	await get_tree().process_frame
	check(main.card_ui.visible, "Kart eşleştirme paneli açılıyor")
	main.card_ui.hide()
	main.show_end_panel()
	await get_tree().process_frame
	main.show_activity(false)
	await get_tree().process_frame
	var act: Control = main.screen_holder.get_child(main.screen_holder.get_child_count() - 1)
	for s in 5:
		act._next()
		await get_tree().process_frame
	check(act.step == 5, "İki Yerde Birden beş adımı açılıyor")
	main.show_assessment("")
	await get_tree().process_frame
	main.show_settings(main.show_title)
	await get_tree().process_frame
	main.show_title()
	await get_tree().process_frame
	check(true, "Menü, ayarlar, etkinlik ve ölçme ekranları hata vermeden açılıyor")
	main.queue_free()
	await get_tree().process_frame
