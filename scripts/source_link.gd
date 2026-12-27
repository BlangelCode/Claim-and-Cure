extends Button
class_name ClaimSourceLink

var _url: String = ""


func _ready() -> void:
	pressed.connect(_open_source)


func configure(label_text: String, source_url: String) -> void:
	text = label_text
	tooltip_text = source_url
	_url = source_url


func _open_source() -> void:
	if _url.is_empty():
		push_error("Source link is missing its URL.")
		return
	var result: Error = OS.shell_open(_url)
	if result != OK:
		push_warning("Could not open source URL %s: %s" % [_url, error_string(result)])
