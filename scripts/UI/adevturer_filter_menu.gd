extends Panel

signal filter_changed(filter_data: Dictionary)

@onready var class_list_container = $MenuList/ClassSubListContainer
@onready var class_caret_icon = $MenuList/ListItem_Class/CARET
@onready var personality_caret_icon = $MenuList/ListItem_Personality/CARET
@onready var style_caret_icon = $MenuList/ListItem_Style/CARET
@onready var motivation_caret_icon = $MenuList/ListItem_Motivation/CARET
@onready var rank_button = $MenuList/ListItem_Rank/ChangeRank
@onready var level_button = $MenuList/ListItem_Level/ChangeLevel
@onready var personality_button = $MenuList/ListItem_Personality
@onready var style_button = $MenuList/ListItem_Style
@onready var motivation_button = $MenuList/ListItem_Motivation

@onready var accordion_sections = {
	$MenuList/ListItem_Class: $MenuList/ClassSubListContainer,
	$MenuList/ListItem_Personality: $MenuList/PersonalitySubListContainer2,
	$MenuList/ListItem_Style: $MenuList/StyleSubListContainer3,
	$MenuList/ListItem_Motivation: $MenuList/MotivationSubListContainer4
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_rank_dropdown()
	_setup_level_dropdown()
	_setup_accordion_logic()
	_init_caret_states()

#DROPDOWN
func _setup_rank_dropdown() -> void:
	var popup = rank_button.get_popup()
	_configure_popup_menu(popup)
	var ranks = ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"]

	popup.clear()
	for rank in ranks:
		popup.add_item(rank)

	popup.id_pressed.connect(func(id):
		rank_button.text = popup.get_item_text(id)
		filter_changed.emit(_collect_filter_data())
	)

func _setup_level_dropdown() -> void:
	var popup = level_button.get_popup()
	_configure_popup_menu(popup)
	var levels = [
		"1-10",
		"11-20",
		"21-30",
		"31-40",
		"41-50",
	]

	popup.clear()
	for level in levels:
		popup.add_item(level)

	popup.id_pressed.connect(func(id):
		level_button.text = popup.get_item_text(id)
		filter_changed.emit(_collect_filter_data())
	)

#ACCORDIAN
func _setup_accordion_logic() -> void:
	for header in accordion_sections.keys():
		header.pressed.connect(_on_header_pressed.bind(header))

func _on_header_pressed(clicked_header: Button) -> void:
	for section_header in accordion_sections.keys():
		var container = accordion_sections[section_header]
		if container == null: continue

		if section_header == clicked_header:
			container.visible = !container.visible
			_animate_caret(section_header, container.visible)
		else:
			container.visible = false
			_animate_caret(section_header, false)

func _animate_caret(header: Button, is_open: bool) -> void: #CARET ANIMATION
	var caret = header.get_node_or_null("CARET")
	if caret:
		caret.rotation = 0.0
		if caret.pivot_offset == Vector2.ZERO:
			caret.pivot_offset = caret.size * 0.5
		var target_scale_y = 1.0 if is_open else -1.0
		var tween = create_tween()
		tween.tween_property(caret, "scale:y", target_scale_y, 0.15).set_trans(Tween.TRANS_SINE)

func _collect_filter_data() -> Dictionary:
	return {
		"rank": rank_button.text,
		"level": level_button.text
	}

func _configure_popup_menu(popup: PopupMenu) -> void:
	popup.add_theme_font_size_override("item_font_size", 32)
	popup.add_theme_constant_override("item_height", 80)

func _init_caret_states() -> void:
	for header in accordion_sections.keys():
		var container = accordion_sections[header]
		var caret = header.get_node_or_null("CARET")
		if caret == null:
			continue
		caret.rotation = 0.0
		caret.scale = Vector2(1.0, 1.0 if container and container.visible else -1.0)
		call_deferred("_set_caret_pivot", caret)

func _set_caret_pivot(caret: Control) -> void:
	caret.pivot_offset = caret.size * 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
