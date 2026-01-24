extends Panel

signal filter_changed(filter_data: Dictionary)

@onready var class_list_container = $MenuList/ClassSubListContainer
@onready var class_caret_icon = $MenuList/ListItem_Class/CARET
@onready var personality_caret_icon = $MenuList/ListItem_Personality/CARET
@onready var style_caret_icon = $MenuList/ListItem_Style/CARET
@onready var motivation_caret_icon = $MenuList/ListItem_Motivation/CARET
@onready var rank_button = $MenuList/ListItem_Rank/ChangeRank
@onready var level_button = $MenuList/ListItem_Level/ChangeLevel
@onready var rank_header_button = $MenuList/ListItem_Rank
@onready var level_header_button = $MenuList/ListItem_Level
@onready var class_header_button = $MenuList/ListItem_Class
@onready var personality_header_button = $MenuList/ListItem_Personality
@onready var style_header_button = $MenuList/ListItem_Style
@onready var motivation_header_button = $MenuList/ListItem_Motivation
@onready var reset_button = $Reset
@onready var personality_button = $MenuList/ListItem_Personality
@onready var style_button = $MenuList/ListItem_Style
@onready var motivation_button = $MenuList/ListItem_Motivation
@onready var menu_list = $MenuList
@onready var class_buttons = $MenuList/ClassSubListContainer/ClassSubList.get_children()
@onready var personality_buttons = $MenuList/PersonalitySubListContainer2/PersonalitySubList.get_children()
@onready var style_buttons = $MenuList/StyleSubListContainer3/StyleSubList.get_children()
@onready var motivation_buttons = $MenuList/MotivationSubListContainer4/MotivationSubList.get_children()

var _rank_active := false
var _level_active := false
var _rank_default_text := ""
var _level_default_text := ""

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
	_center_menu_list()
	resized.connect(_center_menu_list)
	menu_list.resized.connect(_center_menu_list)
	_setup_filter_toggles()
	_rank_default_text = rank_button.text
	_level_default_text = level_button.text
	rank_button.toggle_mode = true
	level_button.toggle_mode = true
	rank_header_button.toggle_mode = true
	level_header_button.toggle_mode = true
	class_header_button.toggle_mode = true
	personality_header_button.toggle_mode = true
	style_header_button.toggle_mode = true
	motivation_header_button.toggle_mode = true
	rank_button.pressed.connect(_on_rank_button_pressed)
	level_button.pressed.connect(_on_level_button_pressed)
	rank_header_button.pressed.connect(_on_rank_button_pressed)
	level_header_button.pressed.connect(_on_level_button_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	_initialize_filter_states()

#DROPDOWN
func _setup_rank_dropdown() -> void:
	var popup = rank_button.get_popup()
	_configure_popup_menu(popup)
	var ranks = ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"]

	popup.clear()
	for rank in ranks:
		popup.add_item(rank)

	_sync_popup_width(rank_button, popup)

	popup.id_pressed.connect(func(id):
		if SoundManager != null and SoundManager.has_method("play_button_click"):
			SoundManager.play_button_click()
		rank_button.text = popup.get_item_text(id)
		_rank_active = true
		rank_button.button_pressed = true
		rank_header_button.button_pressed = true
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

	_sync_popup_width(level_button, popup)

	popup.id_pressed.connect(func(id):
		if SoundManager != null and SoundManager.has_method("play_button_click"):
			SoundManager.play_button_click()
		level_button.text = popup.get_item_text(id)
		_level_active = true
		level_button.button_pressed = true
		level_header_button.button_pressed = true
		filter_changed.emit(_collect_filter_data())
	)

#ACCORDIAN
func _setup_accordion_logic() -> void:
	for header in accordion_sections.keys():
		header.pressed.connect(_on_header_pressed.bind(header))

func _on_header_pressed(clicked_header: Button) -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	for section_header in accordion_sections.keys():
		var container = accordion_sections[section_header]
		if container == null: continue

		if section_header == clicked_header:
			container.visible = !container.visible
			_animate_caret(section_header, container.visible)
		else:
			container.visible = false
			_animate_caret(section_header, false)
	call_deferred("_center_menu_list")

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
		"level": level_button.text,
		"rank_active": _rank_active,
		"level_active": _level_active,
		"classes": _get_pressed_labels(class_buttons),
		"personalities": _get_pressed_labels(personality_buttons),
		"styles": _get_pressed_labels(style_buttons),
		"motivations": _get_pressed_labels(motivation_buttons)
	}

func get_filter_data() -> Dictionary:
	return _collect_filter_data()

func _on_rank_button_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if _rank_active:
		_rank_active = false
		rank_button.text = _rank_default_text
		rank_button.button_pressed = false
		rank_header_button.button_pressed = false
		rank_button.get_popup().hide()
		filter_changed.emit(_collect_filter_data())
	elif rank_button.text != _rank_default_text:
		_rank_active = true
		rank_button.button_pressed = true
		rank_header_button.button_pressed = true
		rank_button.get_popup().hide()
		filter_changed.emit(_collect_filter_data())

func _on_level_button_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if _level_active:
		_level_active = false
		level_button.text = _level_default_text
		level_button.button_pressed = false
		level_header_button.button_pressed = false
		level_button.get_popup().hide()
		filter_changed.emit(_collect_filter_data())
	elif level_button.text != _level_default_text:
		_level_active = true
		level_button.button_pressed = true
		level_header_button.button_pressed = true
		level_button.get_popup().hide()
		filter_changed.emit(_collect_filter_data())

func _configure_popup_menu(popup: PopupMenu) -> void:
	# 1. Font and Spacing Settings
	popup.add_theme_font_size_override("font_size", 28)
	popup.add_theme_constant_override("v_separation", 12)
	popup.add_theme_constant_override("item_start_padding", 15)
	popup.min_size = Vector2(200, 0)
	
	# 2. Create the Background Style (Dark & Rounded)
	var style_panel = StyleBoxFlat.new()
	style_panel.bg_color = Color("1a1a1a") # Deep charcoal
	style_panel.set_corner_radius_all(8)    # Rounded corners
	style_panel.set_content_margin_all(10)  # Padding inside the popup
	style_panel.border_width_left = 2
	style_panel.border_width_top = 2
	style_panel.border_width_right = 2
	style_panel.border_width_bottom = 2
	style_panel.border_color = Color("333333") # Subtle border
	
	# 3. Create the Hover/Selection Style
	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color("4a4a4a") # Lighter grey when hovering
	style_hover.set_corner_radius_all(4)
	
	# 4. Apply Styles to the Popup
	popup.add_theme_stylebox_override("panel", style_panel)
	popup.add_theme_stylebox_override("hover", style_hover)

func _center_menu_list() -> void:
	if menu_list == null:
		return
	var target_top = (size.y - menu_list.size.y) * 0.5
	menu_list.offset_top = target_top
	menu_list.offset_bottom = target_top + menu_list.size.y

func _sync_popup_width(button: MenuButton, popup: PopupMenu) -> void:
	call_deferred("_apply_popup_width", button, popup)

func _apply_popup_width(button: MenuButton, popup: PopupMenu) -> void:
	if button == null or popup == null:
		return
	popup.min_size = Vector2(max(button.size.x, popup.min_size.x), 0.0)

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

func _setup_filter_toggles() -> void:
	_connect_toggle_group(class_buttons)
	_connect_toggle_group(personality_buttons)
	_connect_toggle_group(style_buttons)
	_connect_toggle_group(motivation_buttons)
	_neutralize_pressed_style(class_buttons)
	_neutralize_pressed_style(personality_buttons)
	_neutralize_pressed_style(style_buttons)
	_neutralize_pressed_style(motivation_buttons)
	_set_header_selected_states()

func _connect_toggle_group(buttons: Array) -> void:
	for button in buttons:
		if button is Button:
			button.toggled.connect(_on_filter_toggle.bind(button))

func _on_filter_toggle(pressed: bool, button: Button) -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if pressed:
		_reset_buttons_in_group(button)
	_set_header_selected_states()
	filter_changed.emit(_collect_filter_data())

func _reset_buttons_in_group(active_button: Control) -> void:
	if active_button == null:
		return
	var groups = [class_buttons, personality_buttons, style_buttons, motivation_buttons]
	for group in groups:
		if group.has(active_button):
			for button in group:
				if button != active_button and button is Button:
					button.button_pressed = false
			return

func _neutralize_pressed_style(buttons: Array) -> void:
	for button in buttons:
		if button is Button:
			var normal_style = button.get_theme_stylebox("normal")
			if normal_style != null:
				button.add_theme_stylebox_override("pressed", normal_style)

func _set_header_selected_states() -> void:
	class_header_button.button_pressed = _has_any_pressed(class_buttons)
	personality_header_button.button_pressed = _has_any_pressed(personality_buttons)
	style_header_button.button_pressed = _has_any_pressed(style_buttons)
	motivation_header_button.button_pressed = _has_any_pressed(motivation_buttons)

func _has_any_pressed(buttons: Array) -> bool:
	for button in buttons:
		if button is Button and button.button_pressed:
			return true
	return false

func _on_reset_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_rank_active = false
	_level_active = false
	rank_button.text = _rank_default_text
	level_button.text = _level_default_text
	rank_button.button_pressed = false
	level_button.button_pressed = false
	rank_header_button.button_pressed = false
	level_header_button.button_pressed = false
	rank_button.get_popup().hide()
	level_button.get_popup().hide()
	_clear_group(class_buttons)
	_clear_group(personality_buttons)
	_clear_group(style_buttons)
	_clear_group(motivation_buttons)
	_set_header_selected_states()
	filter_changed.emit(_collect_filter_data())

func _clear_group(buttons: Array) -> void:
	for button in buttons:
		if button is Button:
			button.button_pressed = false

func _initialize_filter_states() -> void:
	_rank_active = false
	_level_active = false
	rank_button.text = _rank_default_text
	level_button.text = _level_default_text
	rank_button.button_pressed = false
	level_button.button_pressed = false
	rank_header_button.button_pressed = false
	level_header_button.button_pressed = false
	_clear_group(class_buttons)
	_clear_group(personality_buttons)
	_clear_group(style_buttons)
	_clear_group(motivation_buttons)
	_set_header_selected_states()

func _get_pressed_labels(buttons: Array) -> Array[String]:
	var result: Array[String] = []
	for button in buttons:
		if button is Button and button.button_pressed:
			result.append(button.text.strip_edges())
	return result

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
