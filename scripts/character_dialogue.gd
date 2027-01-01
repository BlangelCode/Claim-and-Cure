extends PanelContainer
class_name ClaimCharacterDialogue

signal next_requested

const AVATAR_FIT_RATIO := 0.9

const CHARACTER_TEXTURES := {
	"tiktoker": preload("res://assets/characters/tiktoker.png"),
	"student-fitness": preload("res://assets/characters/student-fitness.png"),
	"reposter": preload("res://assets/characters/reposter.png"),
	"grandmother": preload("res://assets/characters/grandmother.png"),
	"uncle": preload("res://assets/characters/uncle.png"),
	"grandfather": preload("res://assets/characters/grandfather.png"),
}

@onready var _character_name: Label = %CharacterName
@onready var _channel: Label = %ChannelLabel
@onready var _claim: Label = %ClaimLabel
@onready var _verdict: Label = %VerdictLabel
@onready var _feedback: Label = %FeedbackLabel
@onready var _tactic: Label = %TacticLabel
@onready var _source: Label = %SourceLabel
@onready var _next_button: Button = %NextButton
@onready var _avatar_stage: Control = $InspectionRow/CharacterPanel/CharacterContent/AvatarStage
@onready var _character_sprite: Sprite2D = $InspectionRow/CharacterPanel/CharacterContent/AvatarStage/CharacterSprite


func _ready() -> void:
	_next_button.pressed.connect(_on_next_pressed)
	_character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_avatar_stage.resized.connect(_fit_character_sprite)
	_fit_character_sprite()


func show_case(claim_text: String, character_key: String, channel: String) -> void:
	if not CHARACTER_TEXTURES.has(character_key):
		push_error("Unknown character sprite: %s." % character_key)
		return

	var character_texture: Texture2D = CHARACTER_TEXTURES[character_key]
	_set_character_sprite(character_texture)
	_character_name.text = character_key.replace("-", " ").capitalize()
	_channel.text = channel
	_claim.text = claim_text
	_verdict.visible = false
	_feedback.visible = false
	_tactic.visible = false
	_source.visible = false
	_next_button.visible = false


func show_result(
	verdict_text: String,
	feedback_text: String,
	tactic_text: String,
	source_text: String,
	stamp_kind: String
) -> void:
	match stamp_kind:
		"approve":
			_character_sprite.frame = 1
		"block":
			_character_sprite.frame = 2
		_:
			push_error("Unknown stamp kind for character expression: %s." % stamp_kind)
			return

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


func _set_character_sprite(character_texture: Texture2D) -> void:
	_character_sprite.texture = character_texture
	if character_texture.get_width() == character_texture.get_height() * 3:
		_character_sprite.hframes = 3
		_character_sprite.vframes = 1
	elif character_texture.get_height() == character_texture.get_width() * 3:
		_character_sprite.hframes = 1
		_character_sprite.vframes = 3
	else:
		push_error("Character sprite must contain three equal frames.")
		_character_sprite.texture = null
		return
	_character_sprite.frame = 0
	_fit_character_sprite()


func _fit_character_sprite() -> void:
	_character_sprite.position = _avatar_stage.size / 2
	if _character_sprite.texture == null:
		return

	var stage_size := _avatar_stage.size
	if stage_size.x <= 0.0 or stage_size.y <= 0.0:
		return

	var character_texture: Texture2D = _character_sprite.texture
	var frame_size := Vector2(
		float(character_texture.get_width()) / float(_character_sprite.hframes),
		float(character_texture.get_height()) / float(_character_sprite.vframes)
	)
	var scale_factor := minf(
		stage_size.x * AVATAR_FIT_RATIO / frame_size.x,
		stage_size.y * AVATAR_FIT_RATIO / frame_size.y
	)
	_character_sprite.scale = Vector2.ONE * scale_factor


func show_error(title_text: String, message: String) -> void:
	_claim.text = title_text
	_feedback.text = message
	_feedback.visible = true


func _on_next_pressed() -> void:
	next_requested.emit()
