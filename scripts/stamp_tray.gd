extends PanelContainer
class_name ClaimStampTray

signal stamp_selected(stamp_kind: String)

@onready var _approve_stamp: ClaimStamp = %ApproveStamp
@onready var _block_stamp: ClaimStamp = %BlockStamp


func _ready() -> void:
	_approve_stamp.selected.connect(_on_stamp_selected)
	_block_stamp.selected.connect(_on_stamp_selected)


func set_selected(stamp_kind: String) -> void:
	_approve_stamp.set_selected(stamp_kind == "approve")
	_block_stamp.set_selected(stamp_kind == "block")


func set_disabled(value: bool) -> void:
	_approve_stamp.set_disabled(value)
	_block_stamp.set_disabled(value)


func _on_stamp_selected(stamp_kind: String) -> void:
	stamp_selected.emit(stamp_kind)
