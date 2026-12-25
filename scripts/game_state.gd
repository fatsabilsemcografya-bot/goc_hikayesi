extends Node
## Oyun kaydı: karakter, sahne, bayraklar, görülen nesneler, Yol Defteri.
## Ölçme (araştırma) verisi burada TUTULMAZ; bkz. assessment_store.gd.

signal notebook_changed
signal flags_changed

enum Mode { EXPLORE, DIALOGUE, CHOICE, ACTIVITY, PAUSE }

const SAVE_VERSION := 1
const BUILD_VERSION := "0.3.0"
const SAVE_DIR := "user://kayit"
const SAVE_PATH := "user://kayit/goc_yolu_kayit.json"
const BACKUP_PATH := "user://kayit/goc_yolu_kayit_yedek.json"
const SCENES := ["S01", "S02", "S03", "S04", "S05", "S06", "S07", "S08", "S09"]
## Etki Haritası: göçün etkileri iki yerde ve dört boyutta toplanır.
const PLACES := [["koy", "Köyde"], ["kent", "Şehirde"]]
const DIMS := [["toplumsal", "Toplumsal"], ["ekonomik", "Ekonomik"], ["psikolojik", "Psikolojik"], ["kulturel", "Kültürel"]]
const TONES := {"olumlu": "(+)", "olumsuz": "(−)", "iki_yonlu": "(±)"}

var mode: Mode = Mode.PAUSE  # çalışma anı durumu, kaydedilmez
var save_path := SAVE_PATH   # testler başka dosya kullanabilir
var backup_path := BACKUP_PATH

var character := ""          # "kiz" veya "erkek"
var scene_id := "S01"
var day := 1
var flags := {}
var seen := {}               # nesne kimliği -> bakılma sayısı
var notebook: Array = []     # {id, tab, text, origin, edited}
var effects: Array = []      # Etki Haritası: {id, place, dim, tone, text, origin}
var helped_log: Array = []   # yardımla yapılan görevler; PUANA EKLENMEZ
var chapter_finished := false
var area := ""  # sahne içindeki mekân (boşsa sahnenin ana odası)
var research_code := ""     # araştırma modunda ön ölçüm kodu; boşsa oyun ölçüsü yazılmaz


func new_game(chosen_character: String) -> void:
	character = chosen_character
	scene_id = "S01"
	day = 1
	flags = {}
	seen = {}
	notebook = []
	effects = []
	helped_log = []
	chapter_finished = false
	research_code = ""
	area = ""
	notebook_changed.emit()
	flags_changed.emit()


# --- Bayraklar --------------------------------------------------------------

func set_flag(key: String, value) -> void:
	flags[key] = value
	flags_changed.emit()


func get_flag(key: String, default_value = null):
	return flags.get(key, default_value)


func has_flag(key: String) -> bool:
	return flags.has(key)


func mark_seen(object_id: String) -> int:
	seen[object_id] = int(seen.get(object_id, 0)) + 1
	return seen[object_id]


func seen_count(object_id: String) -> int:
	return int(seen.get(object_id, 0))


# --- Yol Defteri ------------------------------------------------------------

func add_note(note_id: String, tab: String, text: String, origin: String = "") -> void:
	for n in notebook:
		if n.id == note_id:
			return
	notebook.append({"id": note_id, "tab": tab, "text": text, "origin": origin, "edited": false})
	notebook_changed.emit()


func edit_note(note_id: String, new_text: String) -> void:
	for n in notebook:
		if n.id == note_id:
			n.text = new_text
			n.edited = true
	notebook_changed.emit()


## Etki Haritası'na bir etki ekler (aynı kimlik ikinci kez eklenmez).
func add_effect(e: Dictionary, origin: String = "") -> void:
	for x in effects:
		if x.id == str(e.get("id", "")):
			return
	effects.append({"id": str(e.get("id", "")), "place": str(e.get("place", "")), "dim": str(e.get("dim", "")),
		"tone": str(e.get("tone", "iki_yonlu")), "text": str(e.get("text", "")), "origin": origin})
	notebook_changed.emit()


func effects_in(place: String, dim: String = "") -> Array:
	return effects.filter(func(e): return e.place == place and (dim == "" or e.dim == dim))


## Bölüm sonu özeti için sayımlar.
func effect_summary() -> Dictionary:
	var out := {"toplam": effects.size(), "olumlu": 0, "olumsuz": 0, "iki_yonlu": 0, "koy": 0, "kent": 0, "boyut": 0}
	var dims := {}
	for e in effects:
		out[e.tone] = int(out.get(e.tone, 0)) + 1
		out[e.place] = int(out.get(e.place, 0)) + 1
		dims[e.dim] = true
	out.boyut = dims.size()
	return out


func notes_in(tab: String) -> Array:
	return notebook.filter(func(n): return n.tab == tab)


## Oyun içinde yardımla yapılan görev kaydı (öğretmen gözlemi için).
## Kavram puanına ve son ölçüme eklenmez.
func log_helped(task_id: String, choice_id: String, extra: Dictionary = {}) -> void:
	var entry := {"task": task_id, "choice": choice_id, "scene": scene_id}
	entry.merge(extra)
	helped_log.append(entry)


## Oyun içi ölçüler (araştırmada "ürün performansı" ve "yardımla yapılan görev" kaydı).
## KAVRAM PUANINA EKLENMEZ.
func play_stats() -> Dictionary:
	var attempts := 0
	var first_ok := 0
	var cards := 0
	var unknown := 0
	var wrong := 0
	for e in helped_log:
		if str(e.get("task", "")).begins_with("kart/"):
			cards += 1
			var tries: Array = e.get("denemeler", [])
			attempts += tries.size()
			if tries.size() == 1 and str(tries[0]) != "bilmiyorum":
				first_ok += 1
			unknown += tries.count("bilmiyorum")
			wrong += maxi(tries.size() - 1, 0)
	var own := notebook.filter(func(n): return str(n.get("origin", "")) == "ogrenci_notu").size()
	var edited := notebook.filter(func(n): return bool(n.get("edited", false))).size()
	return {
		"kart_sayisi": cards, "kart_denemesi": attempts, "ilk_denemede_kabul": first_ok,
		"bilmiyorum": unknown, "ipucu_sonrasi_deneme": wrong,
		"not_sayisi": notebook.size(), "kendi_notu": own, "degistirilen_not": edited,
		"yardim_kaydi": helped_log.size(), "karakter": character,
		"etki_sayisi": effects.size(), "etki_koy": effect_summary().koy, "etki_kent": effect_summary().kent,
	}


# --- Kayıt ------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"build_version": BUILD_VERSION,
		"character": character,
		"scene_id": scene_id,
		"day": day,
		"flags": flags,
		"seen": seen,
		"notebook": notebook,
		"effects": effects,
		"helped_log": helped_log,
		"chapter_finished": chapter_finished,
		"research_code": research_code,
		"area": area,
	}


func from_dict(d: Dictionary) -> bool:
	d = migrate(d)
	if d.is_empty():
		return false
	if not (d.get("character", "") in ["kiz", "erkek"]):
		return false
	if not (d.get("scene_id", "") in SCENES):
		return false
	character = d.character
	scene_id = d.scene_id
	day = int(d.get("day", 1))
	flags = d.get("flags", {})
	seen = d.get("seen", {})
	notebook = d.get("notebook", [])
	effects = d.get("effects", [])
	helped_log = d.get("helped_log", [])
	chapter_finished = bool(d.get("chapter_finished", false))
	research_code = str(d.get("research_code", ""))
	area = str(d.get("area", ""))
	if not area.begins_with(scene_id):
		area = ""
	notebook_changed.emit()
	flags_changed.emit()
	return true


## Eski kayıtları güncel sürüme çevirir. Yeni bölümler eklendiğinde buraya adım eklenir.
func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("save_version", 0))
	if v <= 0 or v > SAVE_VERSION:
		return {}
	# Örnek: if v == 1: d["yeni_alan"] = ...; v = 2
	d["save_version"] = SAVE_VERSION
	return d


func save_game() -> bool:
	DirAccess.make_dir_recursive_absolute(save_path.get_base_dir())
	# Önceki sağlam kaydı yedekle
	if FileAccess.file_exists(save_path):
		var old := FileAccess.get_file_as_string(save_path)
		if _parse(old) != null:
			var b := FileAccess.open(backup_path, FileAccess.WRITE)
			if b:
				b.store_string(old)
				b.close()
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
	return DirAccess.rename_absolute(tmp, save_path) == OK


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func has_backup() -> bool:
	return FileAccess.file_exists(backup_path) and _parse(FileAccess.get_file_as_string(backup_path)) != null


## OK, ERR_FILE_NOT_FOUND veya ERR_FILE_CORRUPT döndürür.
func load_game(from_backup: bool = false) -> Error:
	var p := backup_path if from_backup else save_path
	if not FileAccess.file_exists(p):
		return ERR_FILE_NOT_FOUND
	var data = _parse(FileAccess.get_file_as_string(p))
	if data == null or not from_dict(data):
		return ERR_FILE_CORRUPT
	return OK


func _parse(text: String):
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		return null
	return json.data
