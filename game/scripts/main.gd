extends Control

@onready var status_label: Label = $Margin/VBox/Status
@onready var read_button: Button = $Margin/VBox/ReadButton
@onready var fragments_button: Button = $Margin/VBox/FragmentsButton
@onready var idle_button: Button = $Margin/VBox/IdleButton

const READING_SCENE := preload("res://scenes/ui/reading_view.tscn")
const FRAGMENT_SCENE := preload("res://scenes/ui/fragment_list.tscn")
const CHAPTER_SELECT_SCENE := preload("res://scenes/ui/chapter_select.tscn")

func _ready() -> void:
	read_button.pressed.connect(_on_read_pressed)
	fragments_button.pressed.connect(_on_fragments_pressed)
	idle_button.pressed.connect(_on_idle_pressed)
	GameState.fragments_changed.connect(_refresh_status)
	_refresh_status(GameState.fragment_total_count)

func _refresh_status(total: int) -> void:
	status_label.text = "司書、ようこそ。\n所持断片：%d 個\n進行：第%d章 シーン %s" % [
		total, GameState.current_chapter, GameState.current_scene_id
	]

func _on_read_pressed() -> void:
	var view := CHAPTER_SELECT_SCENE.instantiate()
	add_child(view)

func _on_fragments_pressed() -> void:
	var view := FRAGMENT_SCENE.instantiate()
	add_child(view)

func _on_idle_pressed() -> void:
	GameState.fragment_total_count += 1
	GameState.fragments_changed.emit(GameState.fragment_total_count)
	SaveManager.save_game()
