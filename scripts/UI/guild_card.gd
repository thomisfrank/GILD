extends Control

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

func setup(adventurer: Adventurer) -> void:
	if adventurer == null:
		return
	_apply_names(adventurer)
	_apply_class(adventurer)
	_apply_skills(adventurer)
	_apply_synergy(adventurer)
	_apply_power(adventurer)
	_apply_appearance(adventurer)

func _apply_names(adventurer: Adventurer) -> void:
	_set_label("AdventurerInfoCard/NameSlots/AdventurerName", adventurer.adventurer_name)
	_set_label("AdventurerInfoCard/NameSlots/AdventurerSurname", adventurer.surname)
	_set_label("AdventurerInfoCard/NameSlots/AdventurerTitle", adventurer.title)
	_set_label("AdventurerQuickViewCard/NameSlots/AdventurerName", adventurer.adventurer_name)
	_set_label("AdventurerQuickViewCard/NameSlots/AdventurerSurname", adventurer.surname)
	_set_label("AdventurerQuickViewCard/NameSlots/AdventurerTitle", adventurer.title)
	_set_label("AdventurerTinyCard/AdventurerName", adventurer.adventurer_name)

func _apply_class(adventurer: Adventurer) -> void:
	_set_label("AdventurerInfoCard/ClassSlot/ClassLabel", adventurer.class_type)
	_set_icon_panel("AdventurerInfoCard/ClassSlot/ClassIcon", CLASS_ICON_TEXTURES, adventurer.class_type)

func _apply_skills(adventurer: Adventurer) -> void:
	_set_label("AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot/Skill_Item_Label", adventurer.skill_one)
	_set_label("AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot2/Skill_Item_Label", adventurer.skill_two)
	_update_skill_slots(
		"AdventurerInfoCard/Skill_Item_Slots",
		"AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot",
		"AdventurerInfoCard/Skill_Item_Slots/Skill_Item_Slot2",
		"AdventurerInfoCard/Skill_Item_Slots/HSeparator",
		adventurer.skill_one,
		adventurer.skill_two
	)

func _apply_synergy(adventurer: Adventurer) -> void:
	_set_label("AdventurerInfoCard/SynergySlots/PersonalitySlot/PersonalityLabel", adventurer.personality)
	_set_label("AdventurerInfoCard/SynergySlots/StyleSlot/StyleLabel", adventurer.style)
	_set_label("AdventurerInfoCard/SynergySlots/MotivationSlot/MotivationLabel", adventurer.motivation)
	_set_icon_panel("AdventurerInfoCard/SynergySlots/PersonalitySlot/PersonalityIcon", PERSONALITY_ICON_TEXTURES, adventurer.personality)
	_set_icon_panel("AdventurerInfoCard/SynergySlots/StyleSlot/StyleIcon", STYLE_ICON_TEXTURES, adventurer.style)
	_set_icon_panel("AdventurerInfoCard/SynergySlots/MotivationSlot/MotivationIcon", MOTIVATION_ICON_TEXTURES, adventurer.motivation)

func _apply_power(adventurer: Adventurer) -> void:
	_set_label("AdventurerInfoCard/PowerSlots/AdventurerRank/RankLabel", str(adventurer.rank))
	_set_label("AdventurerInfoCard/PowerSlots/AdventurerLevel/LevelLabel", str(adventurer.level))
	_set_label("AdventurerQuickViewCard/PowerSlots/AdventurerRank/RankLabel", str(adventurer.rank))
	_set_label("AdventurerQuickViewCard/PowerSlots/AdventurerLevel/LevelLabel", str(adventurer.level))
	_set_label("AdventurerTinyCard/PowerSlots/AdventurerRank/RankLabel", str(adventurer.rank))
	_set_label("AdventurerTinyCard/PowerSlots/AdventurerLevel/LevelLabel", str(adventurer.level))

func _apply_appearance(adventurer: Adventurer) -> void:
	var appearance = {
		"body_index": adventurer.body_index,
		"shirt_index": adventurer.shirt_index,
		"hair_index": adventurer.hair_index,
		"palette_index": adventurer.palette_index
	}
	_apply_appearance_to_node("AdventurerInfoCard/AdventurerImage2", appearance)
	_apply_appearance_to_node("AdventurerQuickViewCard/AdventurerImage2", appearance)
	_apply_appearance_to_node("AdventurerTinyCard/AdventurerImage2", appearance)

func _set_label(path: String, text: String) -> void:
	var label = get_node_or_null(path)
	if label is RichTextLabel:
		label.text = text

func _set_icon_panel(path: String, textures: Dictionary, key: String) -> void:
	var panel = get_node_or_null(path)
	if panel == null or not textures.has(key):
		return
	var texture = textures[key]
	var stylebox = StyleBoxTexture.new()
	stylebox.texture = texture
	panel.add_theme_stylebox_override("panel", stylebox)

func _update_skill_slots(slot_path: String, slot_one_path: String, slot_two_path: String, separator_path: String, skill_one: String, skill_two: String) -> void:
	var slots = get_node_or_null(slot_path)
	var slot_one = get_node_or_null(slot_one_path)
	var slot_two = get_node_or_null(slot_two_path)
	var separator = get_node_or_null(separator_path)
	if slots == null or slot_one == null or slot_two == null or separator == null:
		return
	var has_one = skill_one != ""
	var has_two = skill_two != ""
	var show_any = has_one or has_two
	slots.visible = show_any
	slot_one.visible = has_one
	slot_two.visible = has_two
	separator.visible = has_one and has_two

func _apply_appearance_to_node(path: String, appearance: Dictionary) -> void:
	var image_node = get_node_or_null(path)
	if image_node == null or not image_node.has_method("apply_appearance"):
		return
	image_node.apply_appearance(appearance)
