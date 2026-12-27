extends Control
class_name ClaimReportOverlay

signal action_requested

@onready var _title: Label = %ReportTitle
@onready var _summary: Label = %ReportSummary
@onready var _news: Label = %ReportNews
@onready var _action_button: Button = %ReportActionButton


func _ready() -> void:
	_action_button.pressed.connect(_on_action_pressed)


func configure(title_text: String, summary_text: String, news_text: String, button_text: String) -> void:
	_title.text = title_text
	_summary.text = summary_text
	_news.text = news_text
	_action_button.text = button_text
	_action_button.grab_focus()


func _on_action_pressed() -> void:
	action_requested.emit()
