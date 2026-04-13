extends Node

const SAVE_PATH := "user://savefile.json"
const SAVE_VERSION := 1

func save_game() -> void:
	var data := {
		"version": SAVE_VERSION,
		"current_chapter": GameState.current_chapter,
		"current_scene_id": GameState.current_scene_id,
		"last_play_time_unix": GameState.last_play_time_unix,
		"fragments_owned": GameState.fragments_owned,
		"fragment_total_count": GameState.fragment_total_count,
		"ending_choice": GameState.ending_choice,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("save_game: failed to open %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("load_game: invalid save data, starting fresh")
		return
	GameState.current_chapter = int(parsed.get("current_chapter", 1))
	GameState.current_scene_id = String(parsed.get("current_scene_id", "1-1"))
	GameState.last_play_time_unix = int(parsed.get("last_play_time_unix", 0))
	var owned = parsed.get("fragments_owned", [])
	GameState.fragments_owned.clear()
	for v in owned:
		GameState.fragments_owned.append(int(v))
	GameState.fragment_total_count = int(parsed.get("fragment_total_count", 0))
	GameState.ending_choice = String(parsed.get("ending_choice", ""))
