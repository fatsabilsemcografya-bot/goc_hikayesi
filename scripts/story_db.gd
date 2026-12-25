class_name StoryDB
extends RefCounted
## Öykü, oda, kart ve bayrak verilerini JSON dosyalarından okur ve denetler.
## JSON içinden kod çalıştırılmaz; yalnızca veri okunur.

const STORY_DIR := "res://data/story/tr"
const ROOM_DIR := "res://data/rooms"
const ORIGINS := ["ogrenci_olayi", "temsili_diyalog", "ogretim_etkinligi"]
const EVENTS := ["card", "packing", "goto", "end_day", "chapter_end", "time_skip", "sound", "dim_lights", "area"]

static var _cache := {}


static func read_json(path: String):
	if _cache.has(path):
		return _cache[path]
	if not FileAccess.file_exists(path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("JSON okunamadı: %s satır %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	_cache[path] = json.data
	return json.data


static func clear_cache() -> void:
	_cache.clear()


static func scene(scene_id: String) -> Dictionary:
	var d = read_json("%s/%s.json" % [STORY_DIR, scene_id])
	return d if d is Dictionary else {}


## Oda verisi. "layout" alanı varsa o odanın yerleşimi temel alınır (S04 -> S02).
static func room(scene_id: String) -> Dictionary:
	var d = read_json("%s/%s.json" % [ROOM_DIR, scene_id])
	if not (d is Dictionary):
		return {}
	if d.has("layout"):
		var base = read_json("%s/%s.json" % [ROOM_DIR, d.layout])
		if base is Dictionary:
			var merged: Dictionary = base.duplicate(true)
			for k in d.keys():
				merged[k] = d[k]
			return merged
	return d


## Bir sahnenin ana odası dışındaki mekânları (data/rooms/<sahne>_*.json).
static func areas_of(scene_id: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(ROOM_DIR)
	if dir == null:
		return out
	for f in dir.get_files():
		var fn := f.trim_suffix(".remap")
		if fn.begins_with(scene_id + "_") and fn.ends_with(".json"):
			out.append(fn.trim_suffix(".json"))
	out.sort()
	return out


static func cards() -> Dictionary:
	var d = read_json("%s/cards.json" % STORY_DIR)
	return d if d is Dictionary else {}


static func flag_defs() -> Dictionary:
	var d = read_json("%s/flags.json" % STORY_DIR)
	return d.get("flags", {}) if d is Dictionary else {}


## Tüm veriyi denetler. Hata yoksa boş dizi döner.
## Denetlenenler: eksik kimlik, kırık bağlantı, tanımsız bayrak, çıkışsız düğüm, kaynak etiketi.
static func validate_all(scene_ids: Array) -> Array[String]:
	var errors: Array[String] = []
	var flags := flag_defs()
	var card_defs := cards()
	if flags.is_empty():
		errors.append("flags.json bulunamadı veya boş.")
	for sid in scene_ids:
		var s := scene(sid)
		if s.is_empty():
			errors.append("%s: öykü dosyası yok veya bozuk." % sid)
			continue
		var nodes: Dictionary = s.get("nodes", {})
		var refs: Array = []
		var room_ids: Array = [sid]
		room_ids.append_array(areas_of(sid))
		var main_room := room(sid)
		if main_room.has("start_area") and not (main_room.start_area in room_ids):
			errors.append("%s: başlangıç mekânı yok: '%s'." % [sid, main_room.start_area])
		for rid in room_ids:
			var r := room(rid)
			if r.is_empty():
				errors.append("%s: oda dosyası yok veya bozuk." % rid)
			else:
				for door in r.get("doors", []):
					if not door.has("to") or not door.has("rect"):
						errors.append("%s: kapıda to/rect eksik." % rid)
					elif not (str(door.to) in room_ids):
						errors.append("%s: kapı bilinmeyen mekâna açılıyor: '%s'." % [rid, door.to])
					for f in door.get("requires", []):
						if not flags.has(f):
							errors.append("%s: kapı koşulunda tanımsız bayrak '%s'." % [rid, f])
					if door.has("locked_node"):
						refs.append(door.locked_node)
				if r.has("on_enter"):
					refs.append(r.on_enter)
				for it in r.get("interactables", []):
					if not it.has("id") or not it.has("node"):
						errors.append("%s: etkileşim nesnesinde id/node eksik." % sid)
						continue
					refs.append(it.node)
					if it.has("again"):
						refs.append(it.again)
				for npc in r.get("npcs", []):
					if npc.has("node"):
						refs.append(npc.node)
					if npc.has("again"):
						refs.append(npc.again)
				var ex = r.get("exit", null)
				if ex is Dictionary:
					for f in ex.get("requires", []):
						if not flags.has(f):
							errors.append("%s: çıkış koşulunda tanımsız bayrak '%s'." % [sid, f])
					if ex.has("locked_node"):
						refs.append(ex.locked_node)
					if ex.has("node"):
						refs.append(ex.node)
		for ref in refs:
			if not nodes.has(ref):
				errors.append("%s: oda dosyası olmayan düğüme bağlanıyor: '%s'." % [sid, ref])
		for nid in nodes.keys():
			var n: Dictionary = nodes[nid]
			var where := "%s/%s" % [sid, nid]
			if n.get("type", "") == "branch":
				if not flags.has(n.get("flag", "")):
					errors.append("%s: tanımsız bayrak '%s'." % [where, n.get("flag", "")])
				for v in n.get("cases", {}).values():
					_check_target(v, nodes, where, errors)
				if not n.has("default"):
					errors.append("%s: dallanmada 'default' çıkışı yok." % where)
				else:
					_check_target(n.default, nodes, where, errors)
				continue
			if not (n.get("origin", "") in ORIGINS):
				errors.append("%s: kaynak etiketi eksik/yanlış (%s)." % [where, n.get("origin", "")])
			_check_sets(n.get("set", {}), flags, where, errors)
			_check_effect(n.get("effect", null), where, errors)
			if n.has("event"):
				var ev := str(n.event)
				var kind := ev.get_slice(":", 0)
				if not (kind in EVENTS):
					errors.append("%s: bilinmeyen olay '%s'." % [where, ev])
				if kind == "area" and not (ev.get_slice(":", 1) in areas_of(sid) or ev.get_slice(":", 1) == sid):
					errors.append("%s: bilinmeyen mekân '%s'." % [where, ev])
				if kind == "card" and not card_defs.has(ev.get_slice(":", 1)):
					errors.append("%s: tanımsız kart '%s'." % [where, ev.get_slice(":", 1)])
			var choices: Array = n.get("choices", [])
			if choices.is_empty() and not n.has("next"):
				errors.append("%s: çıkışsız düğüm (next veya choices yok)." % where)
			if n.has("next"):
				_check_target(n.next, nodes, where, errors)
			var ids := {}
			for c in choices:
				if not c.has("id") or not c.has("label") or not c.has("next"):
					errors.append("%s: seçenekte id/label/next eksik." % where)
					continue
				if ids.has(c.id):
					errors.append("%s: aynı seçenek kimliği iki kez: %s." % [where, c.id])
				ids[c.id] = true
				_check_target(c.next, nodes, where, errors)
				_check_sets(c.get("set", {}), flags, where, errors)
				_check_effect(c.get("effect", null), where, errors)
				var req = c.get("requires", null)
				if req is Dictionary and not flags.has(req.get("flag", "")):
					errors.append("%s: koşulda tanımsız bayrak '%s'." % [where, req.get("flag", "")])
			if choices.size() == 1:
				errors.append("%s: tek seçenekli seçim; 'next' kullanın." % where)
	return errors


static func _check_effect(eff, where: String, errors: Array[String]) -> void:
	if eff == null:
		return
	var list: Array = eff if eff is Array else [eff]
	var places := GameState.PLACES.map(func(p): return p[0])
	var dims := GameState.DIMS.map(func(p): return p[0])
	for e in list:
		if not (e is Dictionary) or str(e.get("id", "")) == "" or str(e.get("text", "")) == "":
			errors.append("%s: etkide id/text eksik." % where)
			continue
		if not (str(e.get("place", "")) in places):
			errors.append("%s: etkide yanlış yer '%s'." % [where, e.get("place", "")])
		if not (str(e.get("dim", "")) in dims):
			errors.append("%s: etkide yanlış boyut '%s'." % [where, e.get("dim", "")])
		if not GameState.TONES.has(str(e.get("tone", ""))):
			errors.append("%s: etkide yanlış yön '%s'." % [where, e.get("tone", "")])


static func _check_target(target, nodes: Dictionary, where: String, errors: Array[String]) -> void:
	var t := str(target)
	if t != "end" and not nodes.has(t):
		errors.append("%s: kırık bağlantı -> '%s'." % [where, t])


static func _check_sets(sets: Dictionary, flags: Dictionary, where: String, errors: Array[String]) -> void:
	for k in sets.keys():
		if not flags.has(k):
			errors.append("%s: tanımsız bayrak '%s'." % [where, k])
		else:
			var allowed: Array = flags[k]
			if not allowed.is_empty() and not (str(sets[k]) in allowed):
				errors.append("%s: '%s' bayrağı için izin verilmeyen değer '%s'." % [where, k, str(sets[k])])
