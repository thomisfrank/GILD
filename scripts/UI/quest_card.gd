extends Panel

signal accept_requested(quest_data: Dictionary)
signal reject_requested(quest_data: Dictionary)
signal roster_pick_requested(card: Control, slot_index: int)
signal adventurer_unassigned(adventurer: Adventurer)
signal results_requested(quest_data: Dictionary)
signal quest_completed(quest_data: Dictionary)

var quest_data: Dictionary = {}

@onready var timer_label = $TimerLabel
@onready var quest_timer = $TimerLabel/QuestTimer
@onready var timer_progress = $TimerLabel/TimerProgressBar
@onready var description_label = $QuestText
@onready var combat_value_label = $CombatValue
@onready var reject_button = $Buttons/RejectButton
@onready var accept_button = $Buttons/AcceptButton
@onready var button_separator = $Buttons/HSeparator
@onready var adventurer_slots = $AdventurerSlots
@onready var success_chance_label = $SuccessChance
@onready var skill_slots = _get_skill_slots()
@onready var personality_icon = $PersonalityIcon
@onready var style_icon = $StyleIcon

const ADVENTURER_IMAGE_SCENE := preload("res://scenes/UI/adventurer_image.tscn")
const ADVENTURER_IMAGE_SCALE := Vector2(0.7, 0.7)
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

var _slot_buttons: Array[Button] = []
var _selected_adventurers: Array[Adventurer] = []
var _required_slots := 0
var _timer_duration := 0
var _timer_started_at_ms := -1
var _is_active := false
var _quest_completed_emitted := false
var _state := "requested"
var _last_success_chance := 0

func setup(data: Dictionary) -> void:
	quest_data = data.duplicate(true)
	_quest_completed_emitted = false
	_last_success_chance = 0
	if _slot_buttons.is_empty():
		_connect_adventurer_slots()
	_apply_active_state(data)
	_apply_description(data)
	_apply_skill_slots(data)
	_apply_vibe_icons(data)
	_apply_timer(data)
	_apply_rank(data)
	_required_slots = int(data.get("required_slots", 0))
	_apply_slot_requirements()
	_apply_assigned_adventurers(data)
	_apply_success_chance()

func _apply_active_state(data: Dictionary) -> void:
	_state = str(data.get("status", "requested"))
	_is_active = _state != "requested"
	if reject_button != null:
		reject_button.visible = _state == "requested"
	if accept_button != null:
		accept_button.visible = _state != "active"
		accept_button.text = "Accept" if _state == "requested" else "Show Results"
		if _state == "completed":
			accept_button.disabled = false
	if button_separator != null:
		button_separator.visible = _state == "requested"
	for slot in _slot_buttons:
		slot.disabled = _is_active

func _apply_description(data: Dictionary) -> void:
	if description_label == null:
		return
	var description = str(data.get("description", "")).strip_edges()
	description_label.text = description

func _apply_skill_slots(data: Dictionary) -> void:
	if skill_slots.is_empty():
		return
	var skills: Array = data.get("required_skills", [])
	for slot in skill_slots:
		slot.visible = false
	for i in range(min(skills.size(), skill_slots.size())):
		var label = skill_slots[i]
		label.text = str(skills[i])
		label.visible = true

func _apply_vibe_icons(data: Dictionary) -> void:
	var vibe: Dictionary = data.get("required_vibe", {})
	var personality = str(vibe.get("personality", "")).strip_edges()
	var style = str(vibe.get("style", "")).strip_edges()
	_set_vibe_icon(personality_icon, PERSONALITY_ICON_TEXTURES, personality)
	_set_vibe_icon(style_icon, STYLE_ICON_TEXTURES, style)

func _set_vibe_icon(target: Panel, textures: Dictionary, key: String) -> void:
	if target == null:
		return
	if key == "" or not textures.has(key):
		target.visible = false
		return
	var texture = textures[key]
	var stylebox = StyleBoxTexture.new()
	stylebox.texture = texture
	target.add_theme_stylebox_override("panel", stylebox)
	target.visible = true


func _get_skill_slots() -> Array[RichTextLabel]:
	var slots: Array[RichTextLabel] = []
	for i in range(1, 11):
		var node = get_node_or_null("SkillSlot" if i == 1 else "SkillSlot%d" % i)
		if node is RichTextLabel:
			slots.append(node)
	return slots

func _apply_timer(data: Dictionary) -> void:
	if timer_label == null:
		return
	if _state == "completed":
		_timer_started_at_ms = -1
		_timer_duration = int(data.get("duration_seconds", 0))
		timer_label.text = _format_duration(0)
		if timer_progress != null:
			timer_progress.max_value = max(_timer_duration, 0)
			timer_progress.value = timer_progress.max_value
		set_process(false)
		return
	_timer_duration = int(data.get("duration_seconds", 0))
	_timer_started_at_ms = int(data.get("accepted_at_ms", -1))
	if _timer_duration > 0 and _timer_started_at_ms > 0:
		if timer_progress != null:
			timer_progress.max_value = _timer_duration
		set_process(true)
		_update_timer_ui()
		return
	if data.has("duration_label"):
		timer_label.text = str(data["duration_label"])
		return
	if _timer_duration > 0:
		timer_label.text = _format_duration(_timer_duration)
		if quest_timer != null:
			quest_timer.stop()
			quest_timer.wait_time = _timer_duration
	else:
		var time_remaining = str(data.get("time_remaining", "")).strip_edges()
		if time_remaining != "":
			timer_label.text = time_remaining

func _apply_rank(data: Dictionary) -> void:
	if combat_value_label == null:
		return
	if data.has("combat_value"):
		combat_value_label.text = str(data["combat_value"])

func _format_duration(seconds: int) -> String:
	var clamped = max(seconds, 0)
	var hours = clamped / 3600
	var minutes = (clamped % 3600) / 60
	var secs = clamped % 60
	return "%02d:%02d:%02d" % [hours, minutes, secs]

func _ready() -> void:
	if reject_button != null:
		reject_button.pressed.connect(_on_reject_pressed)
	if accept_button != null:
		accept_button.pressed.connect(_on_accept_pressed)
	if _slot_buttons.is_empty():
		_connect_adventurer_slots()
	set_process(_timer_started_at_ms > 0 and _timer_duration > 0)

func _process(_delta: float) -> void:
	if _timer_started_at_ms <= 0 or _timer_duration <= 0:
		return
	_update_timer_ui()

func _update_timer_ui() -> void:
	if timer_label == null:
		return
	var elapsed = (Time.get_ticks_msec() - _timer_started_at_ms) / 1000.0
	var remaining = max(_timer_duration - int(floor(elapsed)), 0)
	timer_label.text = _format_duration(remaining)
	if timer_progress != null:
		timer_progress.value = _timer_duration - remaining
	if remaining <= 0:
		if not _quest_completed_emitted:
			_quest_completed_emitted = true
			quest_completed.emit(quest_data)
		set_process(false)

func get_success_chance() -> int:
	return _last_success_chance

func _on_reject_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	reject_requested.emit(quest_data)

func _on_accept_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if _state == "requested":
		accept_requested.emit(quest_data)
	elif _state == "completed":
		results_requested.emit(quest_data)

func get_selected_adventurers() -> Array[Adventurer]:
	var result: Array[Adventurer] = []
	for adventurer in _selected_adventurers:
		if adventurer != null:
			result.append(adventurer)
	return result

func _connect_adventurer_slots() -> void:
	if adventurer_slots == null:
		return
	_slot_buttons.clear()
	for child in adventurer_slots.get_children():
		if child is Button:
			var slot_index = _slot_buttons.size()
			_slot_buttons.append(child)
			child.pressed.connect(_on_adventurer_slot_pressed.bind(slot_index))
	_apply_slot_requirements()

func _on_adventurer_slot_pressed(slot_index: int) -> void:
	if _required_slots > 0 and slot_index >= _required_slots:
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if _has_assigned_adventurer(slot_index):
		var removed = _unassign_adventurer(slot_index)
		if removed != null:
			adventurer_unassigned.emit(removed)
		_apply_success_chance()
		return
	roster_pick_requested.emit(self, slot_index)

func assign_adventurer(slot_index: int, adventurer: Adventurer) -> void:
	if slot_index < 0 or slot_index >= _slot_buttons.size():
		return
	if _required_slots > 0 and slot_index >= _required_slots:
		return
	if _selected_adventurers.has(adventurer):
		return
	while _selected_adventurers.size() < _slot_buttons.size():
		_selected_adventurers.append(null)
	_selected_adventurers[slot_index] = adventurer
	_set_slot_adventurer(_slot_buttons[slot_index], adventurer)
	_apply_success_chance()

func _unassign_adventurer(slot_index: int) -> Adventurer:
	if slot_index < 0 or slot_index >= _selected_adventurers.size():
		if slot_index >= 0 and slot_index < _slot_buttons.size():
			_clear_slot(_slot_buttons[slot_index])
		return null
	var removed = _selected_adventurers[slot_index]
	_selected_adventurers[slot_index] = null
	_clear_slot(_slot_buttons[slot_index])
	return removed

func _apply_success_chance() -> void:
	if success_chance_label == null:
		return
	var combat_value = int(quest_data.get("combat_value", 0))
	var quest_skills: Array = quest_data.get("required_skills", [])
	var quest_vibe: Dictionary = quest_data.get("required_vibe", {})
	var selected_count = 0
	var party_level = 0
	var party_skills: Array[String] = []
	var has_personality = false
	var has_style = false
	for adventurer in _selected_adventurers:
		if adventurer == null:
			continue
		selected_count += 1
		party_level += int(adventurer.level)
		party_level += int(adventurer.get_happiness_modifier())
		if adventurer.skill_one != "":
			party_skills.append(adventurer.skill_one)
		if adventurer.skill_two != "":
			party_skills.append(adventurer.skill_two)
		if adventurer.equipped_items.size() > 0:
			for item_name in adventurer.equipped_items:
				if item_name != "":
					party_skills.append(item_name)
		if quest_vibe.get("personality", "") == adventurer.personality:
			has_personality = true
		if quest_vibe.get("style", "") == adventurer.style:
			has_style = true

	var matched_skills = 0
	for skill in quest_skills:
		if party_skills.has(skill):
			matched_skills += 1
	var skill_points = matched_skills * 5.0
	var quest_skill_points = quest_skills.size() * 5.0

	var vibe_points = _vibe_points_for_match(quest_vibe, has_personality, has_style)
	var quest_vibe_points = 5.0 if (quest_vibe.has("personality") or quest_vibe.has("style")) else 0.0

	var party_score = float(party_level) + skill_points + vibe_points
	var quest_score = float(combat_value) + quest_skill_points + quest_vibe_points
	var chance = 0
	if quest_score > 0:
		chance = int(round(100.0 * party_score / quest_score))

	if _state == "completed":
		accept_button.disabled = false
	else:
		accept_button.disabled = selected_count < 1
	_last_success_chance = clamp(chance, 0, 100)
	_animate_success_chance(_last_success_chance)

func _vibe_points_for_match(quest_vibe: Dictionary, has_personality: bool, has_style: bool) -> float:
	if quest_vibe.is_empty():
		return 0.0
	var needs_personality = quest_vibe.has("personality")
	var needs_style = quest_vibe.has("style")
	if needs_personality and needs_style:
		if has_personality and has_style:
			return 5.0
		if has_personality or has_style:
			return 2.5
		return 0.0
	if needs_personality:
		return 5.0 if has_personality else 0.0
	if needs_style:
		return 5.0 if has_style else 0.0
	return 0.0

func _apply_slot_requirements() -> void:
	if _slot_buttons.is_empty():
		return
	var slots_required = _required_slots if _required_slots > 0 else _slot_buttons.size()
	for i in range(_slot_buttons.size()):
		var slot = _slot_buttons[i]
		var enabled = i < slots_required
		slot.visible = enabled
		slot.disabled = not enabled

func _apply_assigned_adventurers(data: Dictionary) -> void:
	if _slot_buttons.is_empty():
		return
	_selected_adventurers.clear()
	var assigned: Array = data.get("assigned_adventurers", [])
	var max_count = min(assigned.size(), _slot_buttons.size())
	for i in range(max_count):
		var adventurer = assigned[i]
		if adventurer != null:
			assign_adventurer(i, adventurer)

func _animate_success_chance(target: int) -> void:
	if success_chance_label == null:
		return
	success_chance_label.visible = true
	var current = int(success_chance_label.text.strip_edges().trim_suffix("%"))
	var tween = create_tween()
	tween.tween_method(func(value: float):
		success_chance_label.text = "%d%%" % int(round(value))
	, current, target, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _set_slot_adventurer(slot_button: Button, adventurer: Adventurer) -> void:
	if slot_button == null:
		return
	slot_button.text = ""
	for child in slot_button.get_children():
		if child.name == "AdventurerImage":
			child.queue_free()
	var image = ADVENTURER_IMAGE_SCENE.instantiate()
	image.name = "AdventurerImage"
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot_button.add_child(image)
	image.scale = ADVENTURER_IMAGE_SCALE
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image.offset_left = 0.0
	image.offset_top = 0.0
	image.offset_right = 0.0
	image.offset_bottom = 0.0
	if image.has_method("apply_appearance"):
		var appearance = {
			"body_index": adventurer.body_index,
			"shirt_index": adventurer.shirt_index,
			"hair_index": adventurer.hair_index,
			"palette_index": adventurer.palette_index
		}
		image.apply_appearance(appearance)

func _clear_slot(slot_button: Button) -> void:
	if slot_button == null:
		return
	for child in slot_button.get_children():
		if child.name == "AdventurerImage":
			child.queue_free()
	slot_button.text = "+"

func _has_assigned_adventurer(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= _slot_buttons.size():
		return false
	if slot_index < _selected_adventurers.size() and _selected_adventurers[slot_index] != null:
		return true
	for child in _slot_buttons[slot_index].get_children():
		if child.name == "AdventurerImage":
			return true
	return false
