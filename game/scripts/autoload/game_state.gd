extends Node

signal fragments_changed(total: int)
signal chapter_progressed(chapter: int, scene_id: String)

const FRAGMENTS_PER_HOUR := 6
const MAX_OFFLINE_HOURS := 12

var current_chapter: int = 1
var current_scene_id: String = "1-1"
var fragments_owned: Array[int] = []
var fragment_total_count: int = 0
var ending_choice: String = ""
var last_play_time_unix: int = 0

func _ready() -> void:
	SaveManager.load_game()
	var now := int(Time.get_unix_time_from_system())
	if last_play_time_unix > 0:
		var elapsed := now - last_play_time_unix
		if elapsed > 60:
			var reward := calculate_offline_reward(elapsed)
			fragment_total_count += reward
			fragments_changed.emit(fragment_total_count)
	last_play_time_unix = now

func calculate_offline_reward(seconds_elapsed: int) -> int:
	var hours: float = min(float(seconds_elapsed) / 3600.0, float(MAX_OFFLINE_HOURS))
	return int(hours * float(FRAGMENTS_PER_HOUR))

func acquire_fragment(id: int) -> void:
	if id in fragments_owned:
		return
	fragments_owned.append(id)
	fragments_changed.emit(fragment_total_count)
	SaveManager.save_game()

func progress_to(chapter: int, scene_id: String) -> void:
	current_chapter = chapter
	current_scene_id = scene_id
	chapter_progressed.emit(chapter, scene_id)
	SaveManager.save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		last_play_time_unix = int(Time.get_unix_time_from_system())
		SaveManager.save_game()
