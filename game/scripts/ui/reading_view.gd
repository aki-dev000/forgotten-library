extends Control

@export var chapter_num: int = 1

@onready var speaker_label: Label = $Panel/Margin/VBox/Speaker
@onready var body_label: RichTextLabel = $Panel/Margin/VBox/Body
@onready var next_button: Button = $Panel/Margin/VBox/NextButton
@onready var close_button: Button = $Panel/Margin/VBox/CloseButton

var _scenes: Array = []
var _index: int = 0

func _ready() -> void:
	next_button.pressed.connect(_advance)
	close_button.pressed.connect(queue_free)
	_scenes = StoryLoader.load_chapter(chapter_num)
	if _scenes.is_empty():
		body_label.text = "（この章のデータがまだ用意されていません）"
		next_button.disabled = true
		return
	_show_current()

func _show_current() -> void:
	var entry: Dictionary = _scenes[_index]
	speaker_label.text = String(entry.get("speaker", ""))
	body_label.text = String(entry.get("text", ""))
	if _index == _scenes.size() - 1:
		next_button.text = "閉じる"

func _advance() -> void:
	if _index < _scenes.size() - 1:
		_index += 1
		_show_current()
		GameState.progress_to(chapter_num, "%d-%d" % [chapter_num, _index + 1])
	else:
		queue_free()
