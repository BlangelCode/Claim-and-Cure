extends Control
class_name ClaimReferenceBook

const SOURCE_LINK_SCENE := preload("res://scenes/components/source_link.tscn")

var is_open: bool = false

@onready var _closed_cover: Button = %ClosedCover
@onready var _open_spread: Control = %OpenSpread
@onready var _close_button: Button = %CloseBookButton
@onready var _source_list: VBoxContainer = %SourceList
@onready var _tabs: TabContainer = %BookTabs
@onready var _tactics_tab: Button = %TacticsTabButton
@onready var _red_flags_tab: Button = %RedFlagsTabButton
@onready var _health_checks_tab: Button = %HealthChecksTabButton
@onready var _sources_tab: Button = %SourcesTabButton


func _ready() -> void:
	_closed_cover.pressed.connect(open_book)
	_close_button.pressed.connect(close_book)
	_tactics_tab.pressed.connect(_select_tab.bind(0))
	_red_flags_tab.pressed.connect(_select_tab.bind(1))
	_health_checks_tab.pressed.connect(_select_tab.bind(2))
	_sources_tab.pressed.connect(_select_tab.bind(3))
	_tabs.tab_changed.connect(_sync_tab_buttons)
	_sync_tab_buttons(_tabs.current_tab)
	_set_open(false)


func open_book() -> void:
	_set_open(true)
	_close_button.grab_focus()


func close_book() -> void:
	_set_open(false)
	_closed_cover.grab_focus()


func set_sources(sources: Array) -> void:
	for child in _source_list.get_children():
		_source_list.remove_child(child)
		child.queue_free()

	for source in sources:
		if typeof(source) != TYPE_DICTIONARY or not source.has("name") or not source.has("url"):
			push_warning("Ignoring malformed source link in current case.")
			continue
		var source_button: ClaimSourceLink = SOURCE_LINK_SCENE.instantiate()
		source_button.configure(str(source["name"]), str(source["url"]))
		_source_list.add_child(source_button)


func _select_tab(tab_index: int) -> void:
	_tabs.current_tab = tab_index
	_sync_tab_buttons(_tabs.current_tab)


func _sync_tab_buttons(tab_index: int) -> void:
	_tactics_tab.button_pressed = tab_index == 0
	_red_flags_tab.button_pressed = tab_index == 1
	_health_checks_tab.button_pressed = tab_index == 2
	_sources_tab.button_pressed = tab_index == 3


func _set_open(value: bool) -> void:
	is_open = value
	_closed_cover.visible = not value
	_open_spread.visible = value
