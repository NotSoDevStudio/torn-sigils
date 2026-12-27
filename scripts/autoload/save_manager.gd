extends Node
## Persists player settings, discovered Sigil Lore, and Stage 1 completion stats under user://.

const SAVE_PATH: String = "user://torn_sigils_save.json"

var data: Dictionary = {
	"haptics": true,
	"sfx": true,
	"tutorial_seen": false,
	"highest_stage": 1,
	"best_wins": 0,
	"runs_attempted": 0,
	"unlocked_lore": ["origin_fold", "origin_ink"],
	"discovered_cards": [],
	"last_branch": "",
}


func _ready() -> void:
	load_data()
	AudioManager.set_enabled(bool(data.get("sfx", true)))


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		for key in parsed.keys():
			data[key] = parsed[key]


func save_data() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


func haptics_enabled() -> bool:
	return bool(data.get("haptics", true))


func set_haptics(enabled: bool) -> void:
	data["haptics"] = enabled
	save_data()


func sfx_enabled() -> bool:
	return bool(data.get("sfx", true))


func set_sfx(enabled: bool) -> void:
	data["sfx"] = enabled
	AudioManager.set_enabled(enabled)
	save_data()


func unlock_lore(lore_id: String) -> void:
	var list: Array = data.get("unlocked_lore", [])
	if not list.has(lore_id):
		list.append(lore_id)
		data["unlocked_lore"] = list
		save_data()


func discover_card(card_id: String) -> void:
	var list: Array = data.get("discovered_cards", [])
	if not list.has(card_id):
		list.append(card_id)
		data["discovered_cards"] = list
		save_data()


func is_lore_unlocked(lore_id: String) -> bool:
	var list: Array = data.get("unlocked_lore", [])
	return list.has(lore_id)


func record_run_start() -> void:
	data["runs_attempted"] = int(data.get("runs_attempted", 0)) + 1
	save_data()


func record_win() -> void:
	data["best_wins"] = int(data.get("best_wins", 0)) + 1
	save_data()
