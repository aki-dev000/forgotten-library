extends Node

const CHAPTER_DATA_PATH := "res://data/chapters/"

func load_chapter(chapter_num: int) -> Array:
	var path := "%schapter%02d.json" % [CHAPTER_DATA_PATH, chapter_num]
	if not FileAccess.file_exists(path):
		push_warning("load_chapter: %s not found" % path)
		return []
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("load_chapter: invalid format in %s" % path)
		return []
	return parsed

func load_fragments() -> Array:
	var path := "res://data/fragments/fragments.json"
	if not FileAccess.file_exists(path):
		return []
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		return []
	return parsed
