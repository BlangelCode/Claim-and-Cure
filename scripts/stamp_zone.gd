extends Button
class_name ClaimStampZone

signal stamp_dropped(stamp_kind: String)
signal stamp_requested


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	stamp_requested.emit()


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	return ["approve", "block"].has(data.get("stamp", ""))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	stamp_dropped.emit(str(data.get("stamp", "")))
