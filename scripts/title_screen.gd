extends Control


func _ready() -> void:
	_configure_desktop_window()
	%StartButton.pressed.connect(_start_game)
	%StartButton.grab_focus()


func _configure_desktop_window() -> void:
	if OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	if window == null:
		return
	window.min_size = Vector2i(1100, 736)
	if window.size.x < 1100 or window.size.y < 736:
		window.size = Vector2i(1100, 736)


func _start_game() -> void:
	var result: Error = get_tree().change_scene_to_file("res://scenes/game.tscn")
	if result != OK:
		push_error("Could not open the game scene: %s" % error_string(result))
