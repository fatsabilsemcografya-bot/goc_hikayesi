extends Node
## Ölçme (ön/son test) kayıtları. Oyun kaydından AYRIDIR.
## - Araştırma modu kapalıyken hiçbir yanıt dosyaya yazılmaz.
## - Katılımcıya ad sorulmaz; rastgele oturum kodu kullanılır.
## - Açık yanıtlar hiçbir çevrimiçi hizmete gönderilmez; otomatik puanlama yoktur.

const DIR := "user://arastirma"
const PIN_PATH := "user://arastirma/ogretmen.cfg"
const CSV_FIELDS := ["session_code", "form", "phase", "item_id", "response", "rubric_score", "missing_reason", "build_version"]
const MISSING_REASONS := {
	"": "—",
	"yanitsiz": "Yanıtsız (öğrenci geçti)",
	"teknik": "Teknik nedenle kayıp",
	"ayrildi": "Öğrenci araştırmadan ayrıldı",
}

var base_dir := DIR  # testler başka klasör kullanabilir


func is_enabled() -> bool:
	return Settings.research_mode


func _session_path(code: String) -> String:
	return base_dir.path_join("oturum_%s.json" % code)


## Kişisel bilgi içermeyen, karışmayan harflerden kod üretir (ör. GY-K7MP).
func new_code() -> String:
	var alphabet := "ACDEFHJKLMNPRTUVWXY3479"
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var code := ""
	while true:
		code = "GY-"
		for i in 4:
			code += alphabet[rng.randi_range(0, alphabet.length() - 1)]
		if not FileAccess.file_exists(_session_path(code)):
			break
	return code


## Ön ölçümde yeni oturum açar. order: "AB" (ön A, son B) veya "BA".
## Araştırma kapalıysa boş dizi döner ve dosya oluşturmaz.
func start_session(order: String) -> String:
	if not is_enabled():
		return ""
	var code := new_code()
	var rec := {
		"session_code": code,
		"order": order,
		"build_version": GameState.BUILD_VERSION,
		"phases": {"on": {}, "son": {}},
	}
	_write(code, rec)
	return code


func form_for(order: String, phase: String) -> String:
	if phase == "on":
		return order.substr(0, 1)
	return order.substr(1, 1)


## Bir oturumu sırasıyla dönüşümlü atamak için: oturum sayısı çiftse AB, tekse BA.
func suggested_order() -> String:
	return "AB" if list_sessions().size() % 2 == 0 else "BA"


func load_session(code: String) -> Dictionary:
	var p := _session_path(code.strip_edges().to_upper())
	if not FileAccess.file_exists(p):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(p)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


## Bir maddenin yanıtını kaydeder. missing_reason boş değilse response boş tutulur.
func record_response(code: String, phase: String, item_id: String, response: String, missing_reason: String = "") -> bool:
	if not is_enabled() or code == "":
		return false
	var rec := load_session(code)
	if rec.is_empty():
		return false
	if not rec.phases.has(phase):
		rec.phases[phase] = {}
	var form := form_for(rec.order, phase)
	rec.phases[phase][item_id] = {
		"form": form,
		"response": "" if missing_reason != "" else response,
		"missing_reason": missing_reason,
		"rubric_score": null,  # öğretmen girer; girilmezse boş kalır
	}
	_write(code, rec)
	return true


## Öğretmen puanı: 0, 1, 2 veya null (girilmedi).
func set_score(code: String, phase: String, item_id: String, score) -> bool:
	var rec := load_session(code)
	if rec.is_empty() or not rec.phases.get(phase, {}).has(item_id):
		return false
	if score != null and not (int(score) in [0, 1, 2]):
		return false
	rec.phases[phase][item_id]["rubric_score"] = null if score == null else int(score)
	_write(code, rec)
	return true


func set_missing_reason(code: String, phase: String, item_id: String, reason: String) -> bool:
	var rec := load_session(code)
	if rec.is_empty() or not MISSING_REASONS.has(reason):
		return false
	if not rec.phases.get(phase, {}).has(item_id):
		rec.phases[phase][item_id] = {"form": form_for(rec.order, phase), "response": "", "rubric_score": null}
	rec.phases[phase][item_id]["missing_reason"] = reason
	_write(code, rec)
	return true


## Toplam yalnızca 5 maddenin hepsi puanlanmışsa hesaplanır; aksi halde null.
func phase_total(code: String, phase: String, item_ids: Array):
	var rec := load_session(code)
	if rec.is_empty():
		return null
	var total := 0
	for id in item_ids:
		var it = rec.phases.get(phase, {}).get(id, null)
		if it == null or it.get("rubric_score") == null or str(it.get("missing_reason", "")) != "":
			return null
		total += int(it.rubric_score)
	return total


func list_sessions() -> Array:
	var out: Array = []
	var d := DirAccess.open(base_dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.begins_with("oturum_") and f.ends_with(".json"):
			out.append(f.trim_prefix("oturum_").trim_suffix(".json"))
	out.sort()
	return out


func delete_all() -> int:
	var n := 0
	for code in list_sessions():
		if DirAccess.remove_absolute(_session_path(code)) == OK:
			n += 1
	return n


func _write(code: String, rec: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(base_dir)
	var f := FileAccess.open(_session_path(code), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(rec, "\t"))
		f.close()


# --- Oyun içi ölçüler (kavram puanından AYRI) -------------------------------

## Oyun sırasında olay ekler: "basla", "sahne", "bitis". Araştırma kapalıysa hiçbir şey yazmaz.
func record_play(code: String, event_name: String, data: Dictionary = {}) -> bool:
	if not is_enabled() or code == "":
		return false
	var rec := load_session(code)
	if rec.is_empty():
		return false
	var play: Dictionary = rec.get("oyun", {"olaylar": []})
	var e := {"t": int(Time.get_unix_time_from_system()), "olay": event_name}
	e.merge(data)
	play["olaylar"].append(e)
	rec["oyun"] = play
	_write(code, rec)
	return true


const PLAY_FIELDS := ["session_code", "grup", "bitti", "sure_dk", "sahne_sayisi", "kart_denemesi", "ilk_denemede_kabul", "bilmiyorum", "ipucu_sonrasi_deneme", "not_sayisi", "kendi_notu", "degistirilen_not", "etki_sayisi", "etki_koy", "etki_kent", "build_version"]


## Bir oturumun oyun olaylarını tek satırlık özete çevirir (oyun oynanmadıysa boş sözlük).
static func play_summary(rec: Dictionary) -> Dictionary:
	var events: Array = rec.get("oyun", {}).get("olaylar", [])
	if events.is_empty():
		return {}
	var start := int(events[0].t)
	var end_event: Dictionary = {}
	var scenes := {}
	for e in events:
		if str(e.olay) == "sahne":
			scenes[str(e.get("sahne", ""))] = true
		if str(e.olay) == "bitis":
			end_event = e
	var out := {"session_code": rec.get("session_code", ""), "grup": rec.get("grup", ""), "bitti": 1 if not end_event.is_empty() else 0,
		"sure_dk": "" if end_event.is_empty() else snappedf((int(end_event.t) - start) / 60.0, 0.1),
		"sahne_sayisi": scenes.size(), "build_version": rec.get("build_version", "")}
	for k in ["kart_denemesi", "ilk_denemede_kabul", "bilmiyorum", "ipucu_sonrasi_deneme", "not_sayisi", "kendi_notu", "degistirilen_not", "etki_sayisi", "etki_koy", "etki_kent"]:
		out[k] = end_event.get(k, "")
	return out


func build_play_csv() -> String:
	var lines: Array[String] = []
	var header: Array[String] = []
	for h in PLAY_FIELDS:
		header.append(csv_cell(h))
	lines.append(",".join(header))
	for code in list_sessions():
		var s := play_summary(load_session(code))
		if s.is_empty():
			continue
		var row: Array[String] = []
		for h in PLAY_FIELDS:
			row.append(csv_cell(s.get(h, "")))
		lines.append(",".join(row))
	return "\n".join(lines) + "\n"


# --- Grup ve kör puanlama ----------------------------------------------------

const GROUPS := ["", "deney", "kontrol"]


## Öğretmen, kodun hangi gruba ait olduğunu yazar (deney: oyun, kontrol: karşılaştırma etkinliği).
func set_group(code: String, group: String) -> bool:
	var rec := load_session(code)
	if rec.is_empty() or not (group in GROUPS):
		return false
	rec["grup"] = group
	_write(code, rec)
	return true


## İki değerlendiricinin grubu, ölçüm zamanını ve kodu görmeden puanlaması için
## karıştırılmış bir puanlama tablosu ve ayrı bir anahtar dosyası yazar.
## Dönüş: [puanlama_tablosu_yolu, anahtar_yolu] ya da boş dizi.
func export_blind(seed_value: int = -1) -> Array:
	var rows: Array = []
	for code in list_sessions():
		var rec := load_session(code)
		for phase in ["on", "son"]:
			var items: Dictionary = rec.get("phases", {}).get(phase, {})
			for item_id in items.keys():
				var it: Dictionary = items[item_id]
				if str(it.get("missing_reason", "")) != "" or str(it.get("response", "")) == "":
					continue
				rows.append({"code": code, "grup": rec.get("grup", ""), "phase": phase, "form": it.get("form", ""), "item_id": item_id, "response": it.get("response", "")})
	if rows.is_empty():
		return []
	var rng := RandomNumberGenerator.new()
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	for i in range(rows.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = rows[i]
		rows[i] = rows[j]
		rows[j] = tmp
	DirAccess.make_dir_recursive_absolute(base_dir)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var sheet := ["\"satir\",\"madde\",\"yanit\",\"puan_1\",\"puan_2\",\"not\""]
	var key := ["\"satir\",\"session_code\",\"grup\",\"phase\",\"form\",\"item_id\""]
	for i in rows.size():
		var r: Dictionary = rows[i]
		var n := str(i + 1)
		sheet.append(",".join([csv_cell(n), csv_cell(r.item_id), csv_cell(r.response), "\"\"", "\"\"", "\"\""]))
		key.append(",".join([csv_cell(n), csv_cell(r.code), csv_cell(r.grup), csv_cell(r.phase), csv_cell(r.form), csv_cell(r.item_id)]))
	var p1 := base_dir.path_join("kor_puanlama_%s.csv" % stamp)
	var p2 := base_dir.path_join("kor_puanlama_ANAHTAR_%s.csv" % stamp)
	for pair in [[p1, sheet], [p2, key]]:
		var f := FileAccess.open(pair[0], FileAccess.WRITE)
		if f == null:
			return []
		f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
		f.store_string("\n".join(pair[1]) + "\n")
		f.close()
	return [ProjectSettings.globalize_path(p1), ProjectSettings.globalize_path(p2)]


# --- CSV dışa aktarım (yalnız öğretmen işlemi) ------------------------------

## Elektronik tablonun formül olarak yorumlayabileceği girdileri etkisizleştirir
## ve CSV kurallarına göre tırnaklar.
static func csv_cell(value) -> String:
	var s := "" if value == null else str(value)
	s = s.replace("\r\n", "\n").replace("\r", "\n")
	if s.length() > 0 and s[0] in ["=", "+", "-", "@", "\t"]:
		s = "'" + s
	return "\"" + s.replace("\"", "\"\"") + "\""


func build_csv() -> String:
	var lines: Array[String] = []
	var header: Array[String] = []
	for h in CSV_FIELDS:
		header.append(csv_cell(h))
	lines.append(",".join(header))
	for code in list_sessions():
		var rec := load_session(code)
		if rec.is_empty():
			continue
		for phase in ["on", "son"]:
			var items: Dictionary = rec.phases.get(phase, {})
			var ids := items.keys()
			ids.sort()
			for item_id in ids:
				var it: Dictionary = items[item_id]
				var row: Array[String] = []
				row.append(csv_cell(code))
				row.append(csv_cell(it.get("form", "")))
				row.append(csv_cell(phase))
				row.append(csv_cell(item_id))
				row.append(csv_cell(it.get("response", "")))
				var sc = it.get("rubric_score", null)
				row.append(csv_cell("" if sc == null else str(int(sc))))
				row.append(csv_cell(it.get("missing_reason", "")))
				row.append(csv_cell(rec.get("build_version", "")))
				lines.append(",".join(row))
	return "\n".join(lines) + "\n"


func export_csv() -> String:
	DirAccess.make_dir_recursive_absolute(base_dir)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := base_dir.path_join("disa_aktarim_%s.csv" % stamp)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))  # Excel için UTF-8 BOM
	f.store_string(build_csv())
	f.close()
	var p2 := base_dir.path_join("oyun_olculeri_%s.csv" % stamp)
	var g := FileAccess.open(p2, FileAccess.WRITE)
	if g:
		g.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
		g.store_string(build_play_csv())
		g.close()
	return ProjectSettings.globalize_path(path)


# --- Öğretmen PIN'i ---------------------------------------------------------

func has_pin() -> bool:
	return FileAccess.file_exists(PIN_PATH)


func set_pin(pin: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var cfg := ConfigFile.new()
	cfg.set_value("ogretmen", "pin_sha256", pin.sha256_text())
	cfg.save(PIN_PATH)


func check_pin(pin: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(PIN_PATH) != OK:
		return false
	return str(cfg.get_value("ogretmen", "pin_sha256", "")) == pin.sha256_text()
