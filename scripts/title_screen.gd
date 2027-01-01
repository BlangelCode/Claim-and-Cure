extends Control


func _ready() -> void:
	%StartButton.pressed.connect(_start_game)
	%StartButton.grab_focus()


func _start_game() -> void:
	var result: Error = get_tree().change_scene_to_file("res://scenes/game.tscn")
	if result != OK:
		push_error("Could not open the game scene: %s" % error_string(result))
