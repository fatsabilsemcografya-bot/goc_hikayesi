class_name DialogueRunner
extends RefCounted
## Diyalog düğümlerini yürütür. Arayüzden bağımsızdır; testler doğrudan kullanır.
##
## Düğüm türleri (data/story/tr/Sxx.json):
##   konuşma : {"origin", "speaker", "text", "next"}
##   seçim   : {"origin", "speaker", "text", "choices": [{"id","label","next","set"?,"note"?,"requires"?}]}
##   dallanma: {"type": "branch", "flag", "cases": {"değer": "düğüm"}, "default"}
##   etki    : herhangi bir düğüm ya da seçenekte "effect": {"id","place":"koy|kent","dim","tone","text"} (Etki Haritası)
##   olay    : {"origin", "event": "card:KIMLIK" | "packing" | "goto:S02" | "end_day" | "chapter_end" | ..., "next"}
## "end" yalnızca konuşmayı bitirir; odadan çıkışı sahne yöneticisi (main.gd) denetler.

var scene_id := ""
var nodes := {}
var current_id := ""
var finished := true
var state  # GameState ya da aynı işlevleri sunan bir test nesnesi
var visited: Array[String] = []


func start(p_scene_id: String, start_id: String, p_state) -> void:
	scene_id = p_scene_id
	nodes = StoryDB.scene(scene_id).get("nodes", {})
	state = p_state
	finished = false
	visited.clear()
	_goto(start_id)


func current() -> Dictionary:
	if finished or not nodes.has(current_id):
		return {}
	return nodes[current_id]


func speaker() -> String:
	return _fill(str(current().get("speaker", "")))


func text() -> String:
	return _fill(str(current().get("text", "")))


func event() -> String:
	return str(current().get("event", ""))


func has_choices() -> bool:
	return not visible_choices().is_empty()


func visible_choices() -> Array:
	var out: Array = []
	for c in current().get("choices", []):
		var req = c.get("requires", null)
		if req is Dictionary:
			var v = state.get_flag(str(req["flag"]), null)
			if req.has("value") and str(v) != str(req["value"]):
				continue
			if req.has("not") and str(v) == str(req["not"]):
				continue
		out.append(c)
	return out


func choose(index: int) -> void:
	var list := visible_choices()
	if index < 0 or index >= list.size():
		return
	var c: Dictionary = list[index]
	_apply(c)
	if c.get("log", false):
		state.log_helped("%s/%s" % [scene_id, current_id], str(c.id))
	_goto(str(c.next))


## Seçimsiz bir düğümden sonrakine geçer.
func advance() -> void:
	if finished:
		return
	if has_choices():
		return
	_goto(str(current().get("next", "end")))


func _goto(id: String) -> void:
	var guard := 0
	while guard < 64:
		guard += 1
		if id == "end" or id == "" or not nodes.has(id):
			if id != "end" and id != "":
				push_error("Diyalog düğümü bulunamadı: %s/%s" % [scene_id, id])
			finished = true
			current_id = ""
			return
		var n: Dictionary = nodes[id]
		visited.append(id)
		_apply(n)
		if n.get("type", "") == "branch":
			var v = state.get_flag(str(n.flag), null)
			id = str(n.cases.get(str(v), n.default))
			continue
		current_id = id
		return
	push_error("Diyalog döngüsü: %s" % scene_id)
	finished = true


func _apply(d: Dictionary) -> void:
	var sets: Dictionary = d.get("set", {})
	for k in sets.keys():
		state.set_flag(k, str(sets[k]))
	var note = d.get("note", null)
	if note is Dictionary:
		state.add_note(str(note.id), str(note.tab), _fill(str(note.text)), str(d.get("origin", "")))
	var eff = d.get("effect", null)
	if eff is Dictionary:
		eff = [eff]
	if eff is Array and state.has_method("add_effect"):
		for e in eff:
			var e2: Dictionary = e.duplicate()
			e2["text"] = _fill(str(e.get("text", "")))
			state.add_effect(e2, str(d.get("origin", "")))


## Metindeki {bayrak} kalıplarını bayrak değeriyle doldurur (ör. {first_friend}).
func _fill(s: String) -> String:
	if s.find("{") == -1:
		return s
	for k in state.flags.keys():
		s = s.replace("{%s}" % k, str(state.flags[k]))
	return s
