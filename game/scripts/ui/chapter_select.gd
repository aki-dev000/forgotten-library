extends Control

const READING_SCENE := preload("res://scenes/ui/reading_view.tscn")
const TOTAL_CHAPTERS := 7

const CHAPTER_TITLES := {
	1: "黄昏の図書館にて",
	2: "吟遊詩人の歌",
	3: "灰の女、現る",
	4: "失われた最終連",
	5: "黒火の襲撃",
	6: "書庫の地下にて",
	7: "最終連、響く",
}

@onready var list: VBoxContainer = $Panel/Margin/Scroll/VBox
@onready var close_button: Button = $Panel/Margin/CloseButton

func _ready() -> void:
	close_button.pressed.connect(queue_free)
	for chap in range(1, TOTAL_CHAPTERS + 1):
		var button := Button.new()
		var marker := _progress_marker(chap)
		button.text = "%s 第%d章「%s」" % [marker, chap, CHAPTER_TITLES[chap]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_chapter_selected.bind(chap))
		list.add_child(button)

func _progress_marker(chap: int) -> String:
	if chap < GameState.current_chapter:
		return "■"
	if chap == GameState.current_chapter:
		return "▶"
	return "□"

func _on_chapter_selected(chap: int) -> void:
	var view := READING_SCENE.instantiate()
	view.chapter_num = chap
	get_parent().add_child(view)
	queue_free()
