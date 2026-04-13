extends Control

@onready var list: VBoxContainer = $Panel/Margin/Scroll/VBox
@onready var close_button: Button = $Panel/Margin/CloseButton

func _ready() -> void:
	close_button.pressed.connect(queue_free)
	var fragments := StoryLoader.load_fragments()
	if fragments.is_empty():
		var l := Label.new()
		l.text = "（断片データなし）"
		list.add_child(l)
		return
	for frag in fragments:
		var owned: bool = int(frag.get("id", -1)) in GameState.fragments_owned
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var prefix := "■" if owned else "□"
		label.text = "%s [%d] %s\n  %s" % [
			prefix, int(frag.get("id", 0)), String(frag.get("name", "")), String(frag.get("text", ""))
		]
		list.add_child(label)
