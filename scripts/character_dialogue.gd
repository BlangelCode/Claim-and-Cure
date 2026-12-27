extends PanelContainer
class_name ClaimCharacterDialogue

signal next_requested

@onready var _character_name: Label = %CharacterName
@onready var _channel: Label = %ChannelLabel
@onready var _claim: Label = %ClaimLabel
@onready var _verdict: Label = %VerdictLabel
@onready var _feedback: Label = %FeedbackLabel
@onready var _tactic: Label = %TacticLabel
@onready var _source: Label = %SourceLabel
@onready var _next_button: Button = %NextButton


func _ready() -> void:
	_next_button.pressed.connect(_on_next_pressed)


func show_case(claim_text: String, character: String, channel: String) -> void:
	_character_name.text = character.replace("_", " ").capitalize()
	_channel.text = channel
	_claim.text = claim_text
	_verdict.visible = false
	_feedback.visible = false
	_tactic.visible = false
	_source.visible = false
	_next_button.visible = false


func show_result(verdict_text: String, feedback_text: String, tactic_text: String, source_text: String) -> void:
	_verdict.text = verdict_text
	var correct := verdict_text.ends_with(" | CORRECT")
	_verdict.add_theme_color_override(
		"font_color",
		Color("#176b2d") if correct else Color("#a51b24")
	)
	_verdict.visible = true
	_feedback.text = feedback_text
	_feedback.visible = true
	_tactic.text = "Tactic: " + tactic_text
	_tactic.visible = true
	_source.text = "Source: " + source_text
	_source.visible = true
	_next_button.visible = true
	_next_button.grab_focus()


func show_error(title_text: String, message: String) -> void:
	_claim.text = title_text
	_feedback.text = message
	_feedback.visible = true


func _on_next_pressed() -> void:
	next_requested.emit()
