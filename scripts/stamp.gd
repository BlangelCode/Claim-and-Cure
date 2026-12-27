extends Control
class_name ClaimStamp

signal selected(stamp_kind: String)

@export_enum("approve", "block") var stamp_kind: String = "approve"

var disabled: bool = false

@onready var _base: PanelContainer = %StampBase
@onready var _mark: Label = %StampMark
@onready var _name: Label = %StampName
@onready var _selection_marker: Label = %SelectionMarker


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_refresh_appearance()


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
	var preview := ColorRect.new()
	preview.color = _stamp_color()
	preview.custom_minimum_size = Vector2(92, 54)
	var preview_text := Label.new()
	preview_text.text = stamp_kind.to_upper()
	preview_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview.add_child(preview_text)
	set_drag_preview(preview)
	return {"stamp": stamp_kind}


func set_selected(value: bool) -> void:
	if is_node_ready():
		_selection_marker.visible = value
		_base.modulate = Color("#fff1c8") if value else Color.WHITE


func set_disabled(value: bool) -> void:
	disabled = value
	mouse_filter = Control.MOUSE_FILTER_IGNORE if value else Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE if value else Control.FOCUS_ALL
	modulate = Color("#99938b") if value else Color.WHITE


func _refresh_appearance() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = _stamp_color()
	style.border_color = Color("#201b18")
	style.set_border_width_all(3)
	style.set_content_margin_all(4)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	_base.add_theme_stylebox_override("panel", style)
	_mark.text = "A" if stamp_kind == "approve" else "B"
	_name.text = stamp_kind.to_upper()


func _stamp_color() -> Color:
	return Color("#20a84a") if stamp_kind == "approve" else Color("#e3222d")
