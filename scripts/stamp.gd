extends Control
class_name ClaimStamp

signal selected(stamp_kind: String)

@export_enum("approve", "block") var stamp_kind: String = "approve"

var disabled: bool = false
var _drag_proxy: Sprite2D = null
var _is_dragging: bool = false

@onready var stamp_sprite: Sprite2D = $StampSprite

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	stamp_sprite.texture = preload("res://assets/table/stamp_true.png") if stamp_kind == "approve" else preload("res://assets/table/stamp_false.png")


func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		selected.emit(stamp_kind)
		
		accept_event()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("ui_accept"):
			selected.emit(stamp_kind)
			accept_event()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if disabled:
		return null

	_cleanup_drag()
	_is_dragging = true
	stamp_sprite.visible = false

	# Capa superior para que el Sprite2D se dibuje sobre toda la UI sin bloquear el drop
	var layer := CanvasLayer.new()
	layer.name = "StampDragLayer"
	layer.layer = 100
	get_tree().root.add_child(layer)

	var proxy := Sprite2D.new()
	proxy.texture = stamp_sprite.texture
	proxy.centered = stamp_sprite.centered
	proxy.offset = stamp_sprite.offset
	proxy.scale = stamp_sprite.scale
	proxy.global_position = get_global_mouse_position()
	layer.add_child(proxy)
	_drag_proxy = proxy

	# Preview invisible para mantener activo el ciclo drag-and-drop de Control
	var dummy_preview := Control.new()
	dummy_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_drag_preview(dummy_preview)

	return {"stamp": stamp_kind}


func _process(_delta: float) -> void:
	if _is_dragging and is_instance_valid(_drag_proxy):
		_drag_proxy.global_position = get_global_mouse_position()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_cleanup_drag()


func _exit_tree() -> void:
	_cleanup_drag()


func _cleanup_drag() -> void:
	_is_dragging = false
	if is_instance_valid(_drag_proxy):
		var layer := _drag_proxy.get_parent()
		_drag_proxy.queue_free()
		if layer is CanvasLayer:
			layer.queue_free()
	_drag_proxy = null
	if is_instance_valid(stamp_sprite):
		stamp_sprite.visible = true
	if not disabled:
		modulate = Color.WHITE


func set_disabled(value: bool) -> void:
	disabled = value
	mouse_filter = Control.MOUSE_FILTER_IGNORE if value else Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE if value else Control.FOCUS_ALL
	modulate = Color("#e8d8bd") if value else Color.WHITE
	if value:
		_cleanup_drag()
