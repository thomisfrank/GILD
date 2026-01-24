extends Control

signal reject_requested(adventurer: Adventurer)
signal hire_requested(adventurer: Adventurer, fee: int)

var adventurer_data: Adventurer

const CLASS_ICON_TEXTURES := {
	"Warrior": preload("res://assets/UI/Warrior.png"),
	"Ranger": preload("res://assets/UI/Ranger.png"),
	"Sneak": preload("res://assets/UI/Sneak.png"),
	"Caster": preload("res://assets/UI/Caster.png")
}

const PERSONALITY_ICON_TEXTURES := {
	"Cheerful": preload("res://assets/UI/Cheerful.png"),
	"Irritable": preload("res://assets/UI/irritable.png"),
	"Melancholic": preload("res://assets/UI/melancholic.png"),
	"Calm": preload("res://assets/UI/calm.png")
}

const STYLE_ICON_TEXTURES := {
	"Distant": preload("res://assets/UI/Distant.png"),
	"Inflexible": preload("res://assets/UI/Inflexible.png"),
	"Cooperative": preload("res://assets/UI/Cooperative.png"),
	"Supportive": preload("res://assets/UI/Supportive.png"),
	"Coordinating": preload("res://assets/UI/Coordinating.png")
}

const MOTIVATION_ICON_TEXTURES := {
	"Fame": preload("res://assets/UI/fame.png"),
	"Greed": preload("res://assets/UI/greed.png"),
	"Ego": preload("res://assets/UI/Ego.png"),
	"Benevolence": preload("res://assets/UI/Benevolence.png")
}

@onready var retainer_value_label = $EconmicCard/AdvntuererCosts/RetainerFee/RetainerValue
@onready var hire_button = $EconmicCard/AdvntuererCosts/Buttons/HireButton
@onready var reject_button = $EconmicCard/AdvntuererCosts/Buttons/RejectButton
@onready var name_label = $AdventurerInfoCard/NameSlots/AdventurerName
@onready var surname_label = $AdventurerInfoCard/NameSlots/AdventurerSurname
@onready var title_label = $AdventurerInfoCard/NameSlots/AdventurerTitle
@onready var class_label = $AdventurerInfoCard/ClassSlot/ClassLabel
@onready var class_icon = $AdventurerInfoCard/ClassSlot/ClassIcon
@onready var skill_slots = $AdventurerInfoCard/Skill_Item_Slots
@onready var skill_slot_one = $AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot
@onready var skill_slot_two = $AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot2
@onready var skill_slot_separator = $AdventurerInfoCard/Skill_Item_Slots/HSeparator
@onready var skill_one_label = $AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot/Skill_Item_Label
@onready var skill_two_label = $AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot2/Skill_Item_Label
@onready var adventurer_image = $AdventurerInfoCard/AdventurerImage2
@onready var personality_label = $AdventurerInfoCard/SynergySlots/PersonalitySlot/PersonalityLabel
@onready var personality_icon = $AdventurerInfoCard/SynergySlots/PersonalitySlot/PersonalityIcon
@onready var style_label = $AdventurerInfoCard/SynergySlots/StyleSlot/StyleLabel
@onready var style_icon = $AdventurerInfoCard/SynergySlots/StyleSlot/StyleIcon
@onready var motivation_label = $AdventurerInfoCard/SynergySlots/MotivationSlot/MotivationLabel
@onready var motivation_icon = $AdventurerInfoCard/SynergySlots/MotivationSlot/MotivationIcon
@onready var rank_label = $AdventurerInfoCard/PowerSlots/AdventurerRank/RankLabel
@onready var level_label = $AdventurerInfoCard/PowerSlots/AdventurerLevel/LevelLabel

var _is_rejecting := false
var _is_hiring := false
var _recruitment_fee := 0

func setup(adventurer: Adventurer, _applicable_skills: Array[String] = []) -> void:
	adventurer_data = adventurer
	if adventurer == null:
		return
	name_label.text = adventurer.adventurer_name
	surname_label.text = adventurer.surname
	title_label.text = adventurer.title
	_fit_name_labels()
	class_label.text = adventurer.class_type
	_set_class_icon(adventurer.class_type)
	skill_one_label.text = adventurer.skill_one
	skill_two_label.text = adventurer.skill_two
	_update_skill_slots(adventurer.skill_one, adventurer.skill_two)
	personality_label.text = adventurer.personality
	_set_synergy_icon(personality_icon, PERSONALITY_ICON_TEXTURES, adventurer.personality)
	style_label.text = adventurer.style
	_set_synergy_icon(style_icon, STYLE_ICON_TEXTURES, adventurer.style)
	motivation_label.text = adventurer.motivation
	_set_synergy_icon(motivation_icon, MOTIVATION_ICON_TEXTURES, adventurer.motivation)
	rank_label.text = str(adventurer.rank)
	level_label.text = str(adventurer.level)
	retainer_value_label.text = str(adventurer.retainer_fee)
	_recruitment_fee = int(adventurer.recruitment_fee)
	hire_button.text = "Hire\n%s" % str(_recruitment_fee)
	_apply_appearance(adventurer)

func _set_class_icon(class_type: String) -> void:
	if not CLASS_ICON_TEXTURES.has(class_type):
		push_error("Unknown class type for icon: %s" % class_type)
		return
	var texture = CLASS_ICON_TEXTURES[class_type]
	var stylebox = StyleBoxTexture.new()
	stylebox.texture = texture
	class_icon.add_theme_stylebox_override("panel", stylebox)

func _update_skill_slots(skill_one: String, skill_two: String) -> void:
	var has_one = skill_one != ""
	var has_two = skill_two != ""
	var show_any = has_one or has_two
	skill_slots.visible = show_any
	skill_slot_one.visible = has_one
	skill_slot_two.visible = has_two
	skill_slot_separator.visible = has_one and has_two

func _set_synergy_icon(icon_panel: Panel, textures: Dictionary, key: String) -> void:
	if icon_panel == null or not textures.has(key):
		return
	var texture = textures[key]
	var stylebox = StyleBoxTexture.new()
	stylebox.texture = texture
	icon_panel.add_theme_stylebox_override("panel", stylebox)

func _fit_name_labels() -> void:
	_resize_label_to_content(name_label)
	_resize_label_to_content(surname_label)
	_resize_label_to_content(title_label)

func _resize_label_to_content(label: RichTextLabel) -> void:
	label.custom_minimum_size.x = label.get_content_width()
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func _apply_appearance(adventurer: Adventurer) -> void:
	if adventurer_image == null or not adventurer_image.has_method("apply_appearance"):
		return
	var appearance = {
		"body_index": adventurer.body_index,
		"shirt_index": adventurer.shirt_index,
		"hair_index": adventurer.hair_index,
		"palette_index": adventurer.palette_index
	}
	adventurer_image.apply_appearance(appearance)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reject_button.pressed.connect(_on_reject_pressed)
	hire_button.pressed.connect(_on_hire_pressed)

func _on_reject_pressed() -> void:
	if _is_rejecting:
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_is_rejecting = true
	z_as_relative = false
	z_index = 100
	var tween = create_tween()
	tween.tween_property(self, "position:x", -size.x, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.finished.connect(func():
		reject_requested.emit(adventurer_data)
	)

func _on_hire_pressed() -> void:
	if _is_hiring:
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_is_hiring = true
	z_as_relative = false
	z_index = 100
	var viewport_width = get_viewport().get_visible_rect().size.x
	var tween = create_tween()
	tween.tween_property(self, "position:x", viewport_width + size.x, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.finished.connect(func():
		hire_requested.emit(adventurer_data, _recruitment_fee)
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
