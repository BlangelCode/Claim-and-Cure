extends Control

const REQUIRED_CASE_KEYS := [
	"id",
	"day",
	"channel",
	"character",
	"claim",
	"verdict",
	"tactic",
	"why_right",
	"why_wrong",
	"source",
	"source_urls",
	"impact_if_approved",
]

const CHARACTER_POOLS_BY_DAY := {
	1: ["tiktoker", "student-fitness", "reposter"],
	2: ["grandmother", "uncle", "grandfather"],
}

var _cases_by_day: Dictionary = {1: [], 2: []}
var _character_order_by_day: Dictionary = {1: [], 2: []}
var _current_case: Dictionary = {}
var _current_day: int = 1
var _case_index: int = 0
var _selected_stamp: String = ""
var _resolved: bool = false
var _trust: int = 50
var _health: int = 50
var _daily_correct: int = 0
var _total_correct: int = 0
var _day_trust_start: int = 50
var _day_health_start: int = 50
var _daily_case_reports: Array[Dictionary] = []
var _day_reports: Array[Dictionary] = []
var _report_mode: String = "daily"

@onready var _day_label: Label = %DayLabel
@onready var _progress_label: Label = %ProgressLabel
@onready var _trust_label: Label = %TrustLabel
@onready var _health_label: Label = %HealthLabel
@onready var _character_dialogue: ClaimCharacterDialogue = %CharacterDialogue
@onready var _stamp_zone: ClaimStampZone = %StampZone
@onready var _stamp_tray: ClaimStampTray = %StampTray
@onready var _book: ClaimReferenceBook = %ReferenceBook
@onready var _report_overlay: ClaimReportOverlay = %ReportOverlay


func _ready() -> void:
	_stamp_zone.stamp_dropped.connect(_resolve_case)
	_stamp_zone.stamp_requested.connect(_on_stamp_zone_requested)
	_stamp_tray.stamp_selected.connect(_select_stamp)
	_character_dialogue.next_requested.connect(_advance_case)
	_report_overlay.action_requested.connect(_on_report_action)
	if _load_cases():
		_render_case()
	else:
		_show_load_error()


func _load_cases() -> bool:
	var file := FileAccess.open("res://cases.json", FileAccess.READ)
	if file == null:
		push_error("Could not open res://cases.json.")
		return false

	var parser := JSON.new()
	var parse_result: Error = parser.parse(file.get_as_text())
	if parse_result != OK:
		push_error(
			"Could not parse cases.json at line %d: %s"
			% [parser.get_error_line(), parser.get_error_message()]
		)
		return false

	var parsed: Variant = parser.get_data()
	if not parsed is Array:
		push_error("cases.json must contain a JSON array.")
		return false

	var seen_ids: Dictionary = {}
	for item in parsed:
		if typeof(item) != TYPE_DICTIONARY:
			push_error("Every cases.json entry must be an object.")
			return false
		var case_data: Dictionary = item
		for key in REQUIRED_CASE_KEYS:
			if not case_data.has(key):
				push_error("Case entry is missing required field '%s'." % key)
				return false
		if typeof(case_data["id"]) != TYPE_STRING or seen_ids.has(case_data["id"]):
			push_error("Case IDs must be unique strings.")
			return false
		seen_ids[case_data["id"]] = true
		var raw_day: Variant = case_data["day"]
		if typeof(raw_day) != TYPE_INT and typeof(raw_day) != TYPE_FLOAT:
			push_error("Case %s has an unsupported day." % case_data["id"])
			return false
		var day: int = int(raw_day)
		if float(raw_day) != float(day) or not [1, 2].has(day):
			push_error("Case %s has an unsupported day." % case_data["id"])
			return false
		if not ["truth", "myth"].has(case_data["verdict"]):
			push_error("Case %s must have verdict 'truth' or 'myth'." % case_data["id"])
			return false
		if (
			typeof(case_data["source_urls"]) != TYPE_ARRAY
			or typeof(case_data["impact_if_approved"]) != TYPE_DICTIONARY
		):
			push_error("Case %s has invalid source_urls or impact_if_approved data." % case_data["id"])
			return false
		var impact: Dictionary = case_data["impact_if_approved"]
		if not impact.has("trust") or not impact.has("health") or not impact.has("headline"):
			push_error("Case %s has incomplete impact_if_approved data." % case_data["id"])
			return false
		for source in case_data["source_urls"]:
			if typeof(source) != TYPE_DICTIONARY or not source.has("name") or not source.has("url"):
				push_error("Case %s has a malformed source link." % case_data["id"])
				return false
		var day_cases: Array = _cases_by_day[day]
		day_cases.append(case_data)

	for day in [1, 2]:
		var day_cases: Array = _cases_by_day[day]
		if day_cases.size() != 6:
			push_error("Day %d must contain exactly six cases; found %d." % [day, day_cases.size()])
			return false
		var truths := 0
		var myths := 0
		for case_data in day_cases:
			if case_data["verdict"] == "truth":
				truths += 1
			else:
				myths += 1
		if truths != 3 or myths != 3:
			push_error("Day %d must contain three truths and three myths." % day)
			return false

		var character_order: Array = CHARACTER_POOLS_BY_DAY[day].duplicate()
		character_order.append_array(CHARACTER_POOLS_BY_DAY[day])
		character_order.shuffle()
		_character_order_by_day[day] = character_order
	return true


func _render_case() -> void:
	var day_cases: Array = _cases_by_day[_current_day]
	_current_case = day_cases[_case_index]
	_resolved = false
	_selected_stamp = ""

	_day_label.text = "DAY %d" % _current_day
	_progress_label.text = "CASE %d / 6" % (_case_index + 1)
	_trust_label.text = "TRUST %d" % _trust
	_health_label.text = "HEALTH %d" % _health
	_character_dialogue.show_case(
		str(_current_case["claim"]),
		str(_character_order_by_day[_current_day][_case_index]),
		str(_current_case["channel"])
	)
	_stamp_zone.text = "SELLO"
	_stamp_zone.disabled = false
	_stamp_tray.set_disabled(false)
	_book.set_sources(_current_case.get("source_urls", []))
	_stamp_zone.grab_focus()


func _select_stamp(stamp_kind: String) -> void:
	if _resolved:
		return
	_selected_stamp = stamp_kind
	_stamp_zone.text = "SELLO\n%s" % stamp_kind.to_upper()


func _on_stamp_zone_requested() -> void:
	if _selected_stamp.is_empty():
		_stamp_zone.text = "CHOOSE A STAMP"
		return
	_resolve_case(_selected_stamp)


func _resolve_case(stamp_kind: String) -> void:
	if _resolved or not ["approve", "block"].has(stamp_kind):
		return

	_resolved = true
	var correct: bool = (
		(stamp_kind == "approve" and _current_case["verdict"] == "truth")
		or (stamp_kind == "block" and _current_case["verdict"] == "myth")
	)
	var approved_impact: Dictionary = _current_case["impact_if_approved"]
	var direction := 1 if stamp_kind == "approve" else -1
	var trust_delta := int(approved_impact["trust"]) * direction
	var health_delta := int(approved_impact["health"]) * direction
	_trust = clampi(_trust + trust_delta, 0, 100)
	_health = clampi(_health + health_delta, 0, 100)
	_trust_label.text = "TRUST %d (%+d)" % [_trust, trust_delta]
	_health_label.text = "HEALTH %d (%+d)" % [_health, health_delta]

	if correct:
		_daily_correct += 1
		_total_correct += 1
	_character_dialogue.show_result(
		"%s | %s" % [stamp_kind.to_upper(), "CORRECT" if correct else "INCORRECT"],
		str(_current_case["why_right"] if correct else _current_case["why_wrong"]),
		str(_current_case["tactic"]),
		str(_current_case["source"]),
		stamp_kind
	)

	var headline := str(approved_impact["headline"])
	if stamp_kind == "block":
		headline = "CLAIM BLOCKED: " + str(_current_case["claim"])
	_daily_case_reports.append({
		"case_number": _daily_case_reports.size() + 1,
		"headline": headline,
		"claim": str(_current_case["claim"]),
		"verdict": str(_current_case["verdict"]),
		"stamp": stamp_kind,
		"correct": correct,
		"trust_delta": trust_delta,
		"health_delta": health_delta,
	})

	_stamp_zone.disabled = true
	_stamp_tray.set_disabled(true)


func _advance_case() -> void:
	if not _resolved:
		return
	var day_cases: Array = _cases_by_day[_current_day]
	if _case_index + 1 < day_cases.size():
		_case_index += 1
		_render_case()
		return
	_show_daily_summary()


func _show_daily_summary() -> void:
	var edition := {
		"day": _current_day,
		"cases": _daily_case_reports.duplicate(true),
		"correct": _daily_correct,
		"trust": _trust,
		"trust_delta": _trust - _day_trust_start,
		"health": _health,
		"health_delta": _health - _day_health_start,
	}
	_day_reports.append(edition)
	_report_mode = "daily"
	var editions: Array[Dictionary] = [edition]
	_show_report_overlay(
		editions,
		"DAY %d EDITION  |  %d / 6 CORRECT  |  TRUST %+d  |  HEALTH %+d" % [
			_current_day,
			_daily_correct,
			int(edition["trust_delta"]),
			int(edition["health_delta"]),
		],
		"NEXT DAY" if _current_day == 1 else "NEXT"
	)


func _on_daily_summary_continue() -> void:
	if _current_day == 1:
		_close_report_overlay()
		_current_day = 2
		_case_index = 0
		_daily_correct = 0
		_daily_case_reports.clear()
		_day_trust_start = _trust
		_day_health_start = _health
		_render_case()
		return
	_show_final_report()


func _show_final_report() -> void:
	_report_mode = "paired"
	_show_report_overlay(
		_day_reports,
		"FINAL EDITION  |  12 CASES  |  %d / 12 CORRECT  |  TRUST %d  |  HEALTH %d" % [
			_total_correct,
			_trust,
			_health,
		],
		"RETURN TO TITLE"
	)


func _show_report_overlay(
	editions: Array[Dictionary],
	summary_text: String,
	button_text: String
) -> void:
	_report_overlay.visible = true
	_report_overlay.configure(editions, summary_text, button_text)


func _on_report_action() -> void:
	if _report_mode == "daily":
		_on_daily_summary_continue()
	elif _report_mode == "paired":
		_return_to_title()


func _return_to_title() -> void:
	var result: Error = get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	if result != OK:
		push_error("Could not return to the title screen: %s" % error_string(result))


func _close_report_overlay() -> void:
	_report_overlay.visible = false


func _show_load_error() -> void:
	_character_dialogue.show_error(
		"The case file could not be loaded.",
		"Check cases.json and the errors reported by Godot."
	)
	_stamp_zone.disabled = true
	_stamp_tray.set_disabled(true)
