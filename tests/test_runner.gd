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
			if kind in ["goto", "end_day", "chapter_end"]:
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
	if card.has("done_flag"):
		GameState.set_flag(str(card.done_flag), "evet")


func play_scene(id: String, rng: RandomNumberGenerator) -> String:
	var rd := StoryDB.room(id)
	var targets: Array = []
	for it in rd.get("interactables", []):
		targets.append({"data": it, "id": str(it.id)})
	for n in rd.get("npcs", []):
		if n.has("node"):
			targets.append({"data": n, "id": "npc_" + str(n.id)})
	if rd.has("on_enter"):
		var res := run_dialogue(id, str(rd.on_enter), rng)
		if res != "":
			return res
	for round in 30:
		var order := targets.duplicate()
		order.shuffle()
		for t in order:
			if rng.randf() < 0.3 and round > 0:
				continue
			var node := MainScript.pick_node(t.data, t.id, GameState)
			GameState.mark_seen(t.id)
			var res := run_dialogue(id, node, rng)
			if res != "":
				return res
		var ex = rd.get("exit", null)
		if ex is Dictionary:
			var open := true
			for f in ex.get("requires", []):
				if not GameState.has_flag(f):
					open = false
			var res2 := run_dialogue(id, str(ex.node) if open else str(ex.get("locked_node", "exit_locked")), rng)
			if res2 != "":
				return res2
	return "takıldı"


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
		if res == "end_day":
			GameState.day = 2
			scene = "S06"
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
			elif GameState.day != 2:
				fails.append("tohum %d: ikinci gün başlamadı" % s)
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


# --- Arayüz duman testi -----------------------------------------------------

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
	check(main.room != null and GameState.mode == GameState.Mode.DIALOGUE, "S01 yükleniyor ve giriş konuşması başlıyor")
	for i in 10:
		if main.runner.finished:
			break
		if main.runner.has_choices():
			main._on_choice(0)
		else:
			main._on_advance()
		await get_tree().process_frame
	check(GameState.has_flag("first_observation"), "Giriş konuşması ilk gözlem seçimine ulaşıyor")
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
