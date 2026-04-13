extends Control

@export var chapter_num: int = 1

@onready var panel: PanelContainer = $Panel
@onready var speaker_label: Label = $Panel/Margin/VBox/Speaker
@onready var body_label: RichTextLabel = $Panel/Margin/VBox/Body
@onready var next_button: Button = $Panel/Margin/VBox/NextButton
@onready var close_button: Button = $Panel/Margin/VBox/CloseButton

const SYSTEM_SPEAKER := "システム"

var _scenes: Array = []
var _index: int = 0
var _normal_style: StyleBoxFlat
var _system_style: StyleBoxFlat

func _ready() -> void:
	next_button.pressed.connect(_advance)
	close_button.pressed.connect(queue_free)
	_build_styles()
	_scenes = StoryLoader.load_chapter(chapter_num)
	if _scenes.is_empty():
		body_label.text = "（この章のデータがまだ用意されていません）"
		next_button.disabled = true
		return
	_show_current()

func _build_styles() -> void:
	_normal_style = StyleBoxFlat.new()
	_normal_style.bg_color = Color(0.110, 0.082, 0.137, 1.0)
	_normal_style.border_color = Color(0.788, 0.655, 0.353, 0.6)
	_normal_style.set_border_width_all(1)
	_normal_style.set_corner_radius_all(2)
	_normal_style.set_content_margin_all(16)

	_system_style = StyleBoxFlat.new()
	_system_style.bg_color = Color(0.180, 0.145, 0.090, 1.0)
	_system_style.border_color = Color(1.0, 0.847, 0.541, 1.0)
	_system_style.set_border_width_all(2)
	_system_style.set_corner_radius_all(4)
	_system_style.set_content_margin_all(20)
	_system_style.shadow_color = Color(0.788, 0.655, 0.353, 0.4)
	_system_style.shadow_size = 6

func _show_current() -> void:
	var entry: Dictionary = _scenes[_index]
	var speaker := String(entry.get("speaker", ""))
	var body := String(entry.get("text", ""))
	if speaker == SYSTEM_SPEAKER:
		panel.add_theme_stylebox_override("panel", _system_style)
		speaker_label.text = "― 図書館より ―"
		speaker_label.add_theme_color_override("font_color", Color(1.0, 0.890, 0.667, 1.0))
		body_label.add_theme_color_override("default_color", Color(1.0, 0.929, 0.749, 1.0))
		body_label.text = "[i]%s[/i]" % body
	else:
		panel.add_theme_stylebox_override("panel", _normal_style)
		speaker_label.text = speaker
		speaker_label.remove_theme_color_override("font_color")
		body_label.remove_theme_color_override("default_color")
		body_label.text = body
	next_button.text = "閉じる" if _index == _scenes.size() - 1 else "次へ"

func _advance() -> void:
	if _index < _scenes.size() - 1:
		_index += 1
		_show_current()
		GameState.progress_to(chapter_num, "%d-%d" % [chapter_num, _index + 1])
	else:
		queue_free()
