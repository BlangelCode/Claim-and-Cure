extends Control
class_name ClaimReportOverlay

signal action_requested

const PAPER_COLOR := Color(0.965, 0.927, 0.839, 1.0)
const INK_COLOR := Color(0.204, 0.161, 0.118, 1.0)
const MUTED_INK_COLOR := Color(0.365, 0.278, 0.196, 1.0)
const RULE_COLOR := Color(0.588, 0.431, 0.278, 1.0)
const POSITIVE_COLOR := Color(0.235, 0.353, 0.243, 1.0)
const NEGATIVE_COLOR := Color(0.525, 0.247, 0.192, 1.0)

@onready var _title: Label = %ReportTitle
@onready var _summary: Label = %ReportSummary
@onready var _editions: HBoxContainer = %EditionsContainer
@onready var _action_button: Button = %ReportActionButton


func _ready() -> void:
	_action_button.pressed.connect(_on_action_pressed)


func configure(editions: Array[Dictionary], summary_text: String, button_text: String) -> void:
	_title.text = "THE HEALTH BULLETIN"
	_summary.text = summary_text
	_action_button.text = button_text
	for child in _editions.get_children():
		_editions.remove_child(child)
		child.queue_free()
	for edition in editions:
		_editions.add_child(_build_edition(edition))
	_action_button.grab_focus()


func _build_edition(edition: Dictionary) -> Control:
	var page := PanelContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_stylebox_override("panel", _make_page_style())

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	page.add_child(content)

	var day: int = int(edition["day"])
	content.add_child(_make_label("DAY %d  |  EDITION %02d" % [day, day], 16, INK_COLOR))
	content.add_child(_make_label(
		"CORRECT %d/6   TRUST %d (%+d)   HEALTH %d (%+d)" % [
			int(edition["correct"]),
			int(edition["trust"]),
			int(edition["trust_delta"]),
			int(edition["health"]),
			int(edition["health_delta"]),
		],
		11,
		MUTED_INK_COLOR
	))
	content.add_child(_make_rule())

	var cases: Array = edition["cases"]
	for index in range(cases.size()):
		var case_report: Dictionary = cases[index]
		var article := VBoxContainer.new()
		article.add_theme_constant_override("separation", 2)
		article.add_child(_make_label(
			str(case_report["headline"]),
			17 if index == 0 else 14,
			INK_COLOR
		))
		var claim_line := "CLAIM: " + str(case_report["claim"])
		if case_report["stamp"] == "block":
			claim_line = "DECISION: CLAIM BLOCKED"
		article.add_child(_make_label(claim_line, 11, MUTED_INK_COLOR))

		var ruling: String = "APPROVED" if case_report["stamp"] == "approve" else "BLOCKED"
		var correctness: bool = bool(case_report["correct"])
		var status_color: Color = POSITIVE_COLOR if correctness else NEGATIVE_COLOR
		article.add_child(_make_label(
			"CASE %d  |  %s  |  %s  |  %s  |  TRUST %+d  HEALTH %+d" % [
				int(case_report["case_number"]),
				ruling,
				str(case_report["verdict"]).to_upper(),
				"CORRECT" if correctness else "INCORRECT",
				int(case_report["trust_delta"]),
				int(case_report["health_delta"]),
			],
			10,
			status_color
		))
		content.add_child(article)
		if index + 1 < cases.size():
			content.add_child(_make_rule())

	return page


func _make_label(label_text: String, font_size: int, font_color: Color) -> Label:
	var label := Label.new()
	label.text = label_text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", font_color)
	return label


func _make_rule() -> ColorRect:
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = RULE_COLOR
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rule


func _make_page_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER_COLOR
	style.border_color = RULE_COLOR
	style.set_border_width_all(1)
	style.set_content_margin_all(10)
	return style


func _on_action_pressed() -> void:
	action_requested.emit()
