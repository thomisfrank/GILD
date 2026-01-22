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
@onready var personality_label = $AdventurerInfoCard/SynergySlots/PersonalitySlot/PersonalityLabel
@onready var style_label = $AdventurerInfoCard/SynergySlots/StyleSlot/StyleLabel
@onready var motivation_label = $AdventurerInfoCard/SynergySlots/MotivationSlot/MotivationLabel
@onready var rank_label = $AdventurerInfoCard/PowerSlots/AdventurerRank/RankLabel
@onready var level_label = $AdventurerInfoCard/PowerSlots/AdventurerLevel/LevelLabel

var _is_rejecting := false
var _is_hiring := false
var _recruitment_fee := 0

func setup(adventurer: Adventurer, applicable_skills: Array[String] = []) -> void:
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
	style_label.text = adventurer.style
	motivation_label.text = adventurer.motivation
	rank_label.text = str(adventurer.rank)
	level_label.text = str(adventurer.level)
	retainer_value_label.text = str(adventurer.retainer_fee)
	_recruitment_fee = int(adventurer.recruitment_fee)
	hire_button.text = "Hire\n%s" % str(_recruitment_fee)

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

func _fit_name_labels() -> void:
	_resize_label_to_content(name_label)
	_resize_label_to_content(surname_label)
	_resize_label_to_content(title_label)

func _resize_label_to_content(label: RichTextLabel) -> void:
	label.custom_minimum_size.x = label.get_content_width()
	label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reject_button.pressed.connect(_on_reject_pressed)
	hire_button.pressed.connect(_on_hire_pressed)

func _on_reject_pressed() -> void:
	if _is_rejecting:
		return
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
