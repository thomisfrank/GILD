extends Panel

@export var card_scene: PackedScene
@onready var quest_list = $Request
@onready var nav_container = $Nav2
@onready var nav_left = $Nav2/left
@onready var nav_right = $Nav2/right
@onready var nav_page_active_template = $Nav2/pg1
@onready var nav_page_inactive_template = $Nav2/pg2
@onready var request_count_label = $Nav/NavOption_Request/Request/Counter/Count
@onready var active_count_label = $Nav/NavOption_Active/Active/Counter/Count
@onready var completed_count_label = $Nav/NavOption_Completed/Completed/Counter/Count
@onready var roster_pick_panel = $RosterPickPanel

const PAGE_SIZE := 3
const RANK_ORDER := ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"]
const RANK_SLOT_RANGES := {
	"F": {"min": 1, "max": 2},
	"E": {"min": 1, "max": 2},
	"D": {"min": 1, "max": 2},
	"C": {"min": 3, "max": 3},
	"B": {"min": 3, "max": 3},
	"A": {"min": 5, "max": 5},
	"S": {"min": 5, "max": 5},
	"SS": {"min": 5, "max": 5},
	"SSS": {"min": 5, "max": 5}
}
const TEST_QUESTS := [
	{
		"id": "quest_01",
		"rank": "F",
		"combat_value": 5,
		"required_skills": [],
		"required_vibe": {"personality": "Irritable"},
		"quest_score": 10,
		"description": "Blasted, I’ve been blighted with rats. Exterminate them. -Jem the baker",
		"reward": "100 GR, 100 GP",
		"success_note": "Aye, thank ye.",
		"penalty": "-50 GR, -50 GP",
		"failure_note": "Oy, ye brains must be made o’ yeast!"
	},
	{
		"id": "quest_02",
		"rank": "E",
		"combat_value": 10,
		"required_skills": [],
		"required_vibe": {"personality": "Cheerful", "style": "Cooperative"},
		"quest_score": 15,
		"description": "Please protect me from the slimes in the forest, I need to gather medicinal herbs. -Katrina",
		"reward": "150 GR, 150 GP",
		"success_note": "Thank you, I’m so grateful!",
		"penalty": "-50 GR, -50 GP",
		"failure_note": "I just hope mum will be alright!"
	},
	{
		"id": "quest_03",
		"rank": "D",
		"combat_value": 10,
		"required_skills": [],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"quest_score": 15,
		"description": "The goblin population is getting dangerously high, open call to reduce their numbers.",
		"reward": "200 GR, 150 GP",
		"success_note": "The people are in your debt.",
		"penalty": "-150 GR, -100 GP, minor injury",
		"failure_note": "Infirmary will see you rookie."
	},
	{
		"id": "quest_04",
		"rank": "C",
		"combat_value": 15,
		"required_skills": ["Maker's Point", "Salamander"],
		"required_vibe": {"personality": "Irritable", "style": "Inflexible"},
		"quest_score": 30,
		"description": "A Kobold prince will be crowned this blood moon and evolve into a Kobold King, it must be killed before then. - Jaur, The Wise",
		"reward": "200 GR, 200 GP, Item: Kobold Cleaver",
		"success_note": "You’ve done the world a favor.",
		"penalty": "-150 GR, -100 GP, 50% chance major injury per adventurer",
		"failure_note": "I knew I should've gotten someone stronger"
	},
	{
		"id": "quest_05",
		"rank": "B",
		"combat_value": 30,
		"required_skills": ["Mistrunning", "Rain of Healing"],
		"required_vibe": {"personality": "Melancholic", "style": "Coordinating"},
		"quest_score": 50,
		"description": "My boys went off exploring and now they're trapped in a cave filled with monsters -Mama Maam",
		"reward": "300 GR, 300 GP, Title: \", the Protector\"",
		"success_note": "My boys!",
		"penalty": "-250 GR, -200 GP, 50% chance minor injury per adventurer",
		"failure_note": "My boys!!"
	},
	{
		"id": "quest_06",
		"rank": "A",
		"combat_value": 50,
		"required_skills": ["Heaven's Shield", "Arcane Arrow", "Behind You!", "Magic Bullet"],
		"required_vibe": {"personality": "Cheerful", "style": "Distant"},
		"quest_score": 75,
		"description": "For reasons I can’t get into: I need to get across the border without being recognized. -Councilman Rich",
		"reward": "500 GR, 500 GP, Item: Magic Amulet",
		"success_note": "Thank the heavens! You have my gratitude!",
		"penalty": "-500 GR, -400 GP, 50% chance lethal injury for 1 adventurer",
		"failure_note": "You will pay for this."
	},
	{
		"id": "quest_07",
		"rank": "S",
		"combat_value": 75,
		"required_skills": ["Mistrunning", "Skyward Thrust", "Kobold Cleaver", "Magic Amulet"],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"quest_score": 100,
		"description": "The temple only rises from the lake once every fifty years. I must explore it before it sinks again and I need protection. -Dr Enrd",
		"reward": "800 GR, 850 GP, Item: Aquamarine Ring",
		"success_note": "I may go back into the depths with it.",
		"penalty": "-800 GR, -650 GP, 50% chance lethal injury per adventurer",
		"failure_note": "No, this can’t be!"
	},
	{
		"id": "quest_08",
		"rank": "SS",
		"combat_value": 100,
		"required_skills": ["Skyward Thrust", "Rain of Healing", "Salamander", "Double Shot", "Glint of Steel"],
		"required_vibe": {"personality": "Irritable", "style": "Cooperative"},
		"quest_score": 130,
		"description": "The capital is under attack. Hold the main gate until the reinforcements arrive.",
		"reward": "1200 GR, 1050 GP, Title: \", the Friendly\"",
		"success_note": "You lot might think of becoming knights! -Sir Issac Fiyeten",
		"penalty": "-1000 GR, -900 GP, 50% chance major injury per adventurer",
		"failure_note": "I’m sorry I couldn’t be there in time!  -Sir Issac Fiyeten"
	},
	{
		"id": "quest_09",
		"rank": "SSS",
		"combat_value": 250,
		"required_skills": ["Aquamarine Ring", "Rain of Healing", "Salamander", "Kobold Cleaver", "Magic Amulet", "Explosion Bolt", "Maker's Point", "Heaven's Shield"],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"quest_score": 300,
		"description": "The world-ender has spawned and is looking for a fight. Any who is brave enough",
		"reward": "1500 GR, 2000 GP, Item: Aquamarine Ring, Title: \", the Brave\"",
		"success_note": "Henceforth you all should be known as heroes!",
		"penalty": "-1200 GR, -1200 GP, 50% chance all adventurers die",
		"failure_note": "We will remember your sacrifices."
	}
]
const VIBE_REQUIREMENT_WEIGHTS := {
	"none": 0.25,
	"personality": 0.35,
	"style": 0.35,
	"combo": 0.05
}

var current_page := 0
var page_buttons: Array[Button] = []
var _pending_pick_card: Control = null
var _pending_pick_slot_index := -1
var _test_quest_index := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_navigation()
	_seed_unseen_quests()
	_generate_daily_quests()
	_hide_roster_pick_panel()
	GameData.day_changed.connect(_on_day_changed)
	GameData.quests_changed.connect(_update_counts)
	if roster_pick_panel != null and roster_pick_panel.has_signal("adventurer_selected"):
		roster_pick_panel.adventurer_selected.connect(_on_roster_adventurer_selected)
	set_process_unhandled_input(true)

func generate_quests(amount: int) -> void:
	if card_scene == null:
		push_error("Quest card scene is not assigned.")
		return
	GameData.quest_requested.clear()
	GameData.quest_accepted.clear()
	GameData.quest_rejected.clear()
	GameData.quest_failed.clear()
	GameData.completed_quests.clear()
	for i in range(amount):
		_add_request_from_unseen()
	current_page = 0
	_render_page()
	_refresh_pagination()
	_update_counts()
	GameData.notify_quests_changed()

func _on_day_changed(_day: int, _cycle: int) -> void:
	_generate_daily_quests()

func _generate_daily_quests() -> void:
	if card_scene == null:
		return
	var caps = GameData.get_daily_caps_for_gr()
	var max_total = int(caps["max_total"])
	var max_per_day = int(caps["max_per_day"])
	var min_per_day = int(caps["min_per_day"])
	var available = max_total - GameData.quest_requested.size()
	if available <= 0:
		return
	var max_spawn = min(max_per_day, available)
	var min_spawn = min(min_per_day, max_spawn)
	var spawn = max_spawn if min_spawn == max_spawn else randi_range(min_spawn, max_spawn)
	for i in range(spawn):
		_add_request_from_unseen()
	current_page = 0
	_render_page()
	_refresh_pagination()
	_update_counts()
	GameData.notify_quests_changed()

func _setup_navigation() -> void:
	nav_page_active_template.visible = false
	nav_page_inactive_template.visible = false
	$Nav2/pg3.visible = false
	nav_container.z_as_relative = false
	nav_container.z_index = 100
	nav_container.mouse_filter = Control.MOUSE_FILTER_STOP
	nav_container.move_to_front()
	nav_left.pressed.connect(_go_previous_page)
	nav_right.pressed.connect(_go_next_page)
	nav_left.gui_input.connect(_on_nav_button_input.bind("left"))
	nav_right.gui_input.connect(_on_nav_button_input.bind("right"))

func _render_page() -> void:
	for child in quest_list.get_children():
		child.queue_free()
	var start = current_page * PAGE_SIZE
	var end = min(start + PAGE_SIZE, GameData.quest_requested.size())
	for i in range(start, end):
		var entry = GameData.quest_requested[i]
		var card = card_scene.instantiate()
		quest_list.add_child(card)
		if card.has_method("setup"):
			card.setup(entry)
			if card.has_signal("reject_requested"):
				card.reject_requested.connect(_on_card_reject_requested.bind(card))
			if card.has_signal("accept_requested"):
				card.accept_requested.connect(_on_card_accept_requested.bind(card))
			if card.has_signal("roster_pick_requested"):
				card.roster_pick_requested.connect(_on_roster_pick_requested)
			if card.has_signal("adventurer_unassigned"):
				card.adventurer_unassigned.connect(_on_adventurer_unassigned)
		else:
			push_error("Quest card scene is missing a setup() method.")

func _refresh_pagination() -> void:
	for button in page_buttons:
		button.queue_free()
	page_buttons.clear()

	var total_pages = _get_total_pages()
	nav_container.visible = GameData.quest_requested.size() > PAGE_SIZE
	nav_left.disabled = current_page <= 0
	nav_right.disabled = current_page >= total_pages - 1

	for page_index in range(total_pages):
		var template = nav_page_active_template if page_index == current_page else nav_page_inactive_template
		var button = template.duplicate()
		button.name = "pg_%d" % (page_index + 1)
		button.text = str(page_index + 1)
		button.visible = true
		button.pressed.connect(_set_page.bind(page_index))
		button.gui_input.connect(_on_nav_button_input.bind("page_%d" % (page_index + 1)))
		nav_container.add_child(button)
		nav_container.move_child(button, nav_right.get_index())
		page_buttons.append(button)

func _get_total_pages() -> int:
	if GameData.quest_requested.is_empty():
		return 0
	return int(ceil(float(GameData.quest_requested.size()) / float(PAGE_SIZE)))

func _set_page(page_index: int) -> void:
	current_page = clamp(page_index, 0, _get_total_pages() - 1)
	_render_page()
	_refresh_pagination()

func _go_previous_page() -> void:
	_set_page(current_page - 1)

func _go_next_page() -> void:
	_set_page(current_page + 1)

func _on_nav_button_input(event: InputEvent, _label: String) -> void:
	if event is InputEventMouseButton and event.pressed:
		return

func _on_card_reject_requested(quest_data: Dictionary, card: Control) -> void:
	_move_requested_to(GameData.quest_rejected, quest_data)
	if card != null and card.has_method("get_selected_adventurers"):
		for adventurer in card.get_selected_adventurers():
			GameData.move_adventurer_to_active(adventurer)
	if is_instance_valid(card):
		card.queue_free()
	_update_counts()
	GameData.notify_quests_changed()

func _on_card_accept_requested(quest_data: Dictionary, card: Control) -> void:
	if _move_requested_to(GameData.quest_accepted, quest_data):
		GameData.active_quests.append(quest_data)
	if card != null and card.has_method("get_selected_adventurers"):
		for adventurer in card.get_selected_adventurers():
			GameData.move_adventurer_to_on_quest(adventurer)
	if is_instance_valid(card):
		card.queue_free()
	_update_counts()
	GameData.notify_quests_changed()

func _on_roster_pick_requested(card: Control, slot_index: int) -> void:
	if roster_pick_panel != null:
		_pending_pick_card = card
		_pending_pick_slot_index = slot_index
		if roster_pick_panel.has_method("show_with_slide"):
			roster_pick_panel.show_with_slide()
		else:
			roster_pick_panel.visible = true
		roster_pick_panel.move_to_front()

func _on_roster_adventurer_selected(adventurer: Adventurer) -> void:
	if not GameData.is_adventurer_available(adventurer):
		_hide_roster_pick_panel()
		return
	if _pending_pick_card != null and _pending_pick_slot_index >= 0:
		GameData.move_adventurer_to_waiting(adventurer)
		if _pending_pick_card.has_method("assign_adventurer"):
			_pending_pick_card.assign_adventurer(_pending_pick_slot_index, adventurer)
	_pending_pick_card = null
	_pending_pick_slot_index = -1
	_hide_roster_pick_panel()

func _on_adventurer_unassigned(adventurer: Adventurer) -> void:
	GameData.move_adventurer_to_active(adventurer)

func _move_requested_to(target_list: Array, quest_data: Dictionary) -> bool:
	var quest_id = quest_data.get("id", "")
	var removed := false
	for i in range(GameData.quest_requested.size()):
		if GameData.quest_requested[i].get("id", "") == quest_id:
			var entry = GameData.quest_requested[i]
			GameData.quest_requested.remove_at(i)
			target_list.append(entry)
			removed = true
			break
	_render_page()
	_refresh_pagination()
	return removed

func _update_counts() -> void:
	if request_count_label != null:
		request_count_label.text = str(GameData.quest_requested.size())
	if active_count_label != null:
		active_count_label.text = str(GameData.quest_accepted.size())
	if completed_count_label != null:
		completed_count_label.text = str(GameData.completed_quests.size())

func _hide_roster_pick_panel() -> void:
	if roster_pick_panel != null:
		if roster_pick_panel.has_method("hide_with_slide"):
			roster_pick_panel.hide_with_slide()
		else:
			roster_pick_panel.visible = false

func _build_quest_data() -> Dictionary:
	var max_rank = GameData.get_max_rank_for_gr()
	var max_rank_index = RANK_ORDER.find(max_rank)
	if max_rank_index == -1:
		max_rank_index = 0
	while true:
		if TEST_QUESTS.is_empty():
			return {}
		var entry = TEST_QUESTS[_test_quest_index % TEST_QUESTS.size()]
		_test_quest_index += 1
		var rank = str(entry.get("rank", "F"))
		var rank_index = RANK_ORDER.find(rank)
		if rank_index == -1 or rank_index > max_rank_index:
			continue
		var required_vibe = entry.get("required_vibe", {})
		var required_slots = _required_slots_for_rank(rank)
		return {
			"id": str(entry.get("id", ResourceUID.create_id())),
			"rank": rank,
			"combat_value": int(entry.get("combat_value", 0)),
			"required_skills": entry.get("required_skills", []),
			"required_vibe": required_vibe,
			"required_slots": required_slots,
			"description": str(entry.get("description", "")),
			"reward": str(entry.get("reward", "")),
			"success_note": str(entry.get("success_note", "")),
			"penalty": str(entry.get("penalty", "")),
			"failure_note": str(entry.get("failure_note", "")),
			"quest_score": int(entry.get("quest_score", 0)),
			"duration_seconds": _duration_seconds_from_rank(rank)
		}
	return {}

func _seed_unseen_quests() -> void:
	if not GameData.quest_unseen.is_empty():
		return
	for entry in TEST_QUESTS:
		GameData.quest_unseen.append(entry.duplicate(true))

func _add_request_from_unseen() -> void:
	if GameData.quest_unseen.is_empty():
		return
	var entry = GameData.quest_unseen.pop_front()
	var rank = str(entry.get("rank", "F"))
	var required_vibe = entry.get("required_vibe", {})
	var required_slots = _required_slots_for_rank(rank)
	var data = {
		"id": str(entry.get("id", ResourceUID.create_id())),
		"rank": rank,
		"combat_value": int(entry.get("combat_value", 0)),
		"required_skills": entry.get("required_skills", []),
		"required_vibe": required_vibe,
		"required_slots": required_slots,
		"description": str(entry.get("description", "")),
		"reward": str(entry.get("reward", "")),
		"success_note": str(entry.get("success_note", "")),
		"penalty": str(entry.get("penalty", "")),
		"failure_note": str(entry.get("failure_note", "")),
		"quest_score": int(entry.get("quest_score", 0)),
		"duration_seconds": _duration_seconds_from_rank(rank)
	}
	GameData.quest_requested.append(data)

func _duration_seconds_from_rank(rank: String) -> int:
	var duration_label = str(Quests.QUEST_REWARDS.get(rank, {}).get("duration", "")).strip_edges()
	if duration_label == "":
		return 0
	var unit = ""
	var range_text = duration_label
	if duration_label.ends_with("m") or duration_label.ends_with("h"):
		unit = duration_label.right(1)
		range_text = duration_label.left(duration_label.length() - 1)
	var min_value = 0
	var max_value = 0
	if range_text.find("-") != -1:
		var parts = range_text.split("-", false)
		min_value = int(parts[0])
		max_value = int(parts[1])
	else:
		min_value = int(range_text)
		max_value = min_value
	var picked = randi_range(min_value, max_value)
	if unit == "h":
		return picked * 3600
	return picked * 60

func _random_rank_for_gr() -> String:
	var max_rank = GameData.get_max_rank_for_gr()
	var max_index = RANK_ORDER.find(max_rank)
	if max_index == -1:
		max_index = 0
	var allowed_ranks = RANK_ORDER.slice(0, max_index + 1)
	return allowed_ranks[randi_range(0, allowed_ranks.size() - 1)]

func _required_slots_for_rank(rank: String) -> int:
	var range_data = RANK_SLOT_RANGES.get(rank, {"min": 1, "max": 2})
	var min_value = int(range_data.get("min", 1))
	var max_value = int(range_data.get("max", 2))
	return randi_range(min_value, max_value)


func _build_modifier_fragment() -> String:
	if not GameData.are_modifiers_enabled():
		return ""
	if randf() * 100.0 > float(Quests.DIFFICULTY_MODIFIER_PROBABILITY):
		return ""
	if Quests.DIFFICULTY_MODIFIER_EVENTS.is_empty():
		return ""
	var event = Quests.DIFFICULTY_MODIFIER_EVENTS[randi_range(0, Quests.DIFFICULTY_MODIFIER_EVENTS.size() - 1)]
	return str(event.get("description", ""))



func _random_quest_fragment() -> Dictionary:
	return Quests.QUEST_FRAGMENTS[randi_range(0, Quests.QUEST_FRAGMENTS.size() - 1)]

func _random_key_from_dict(values: Dictionary) -> String:
	var keys = values.keys()
	return keys[randi_range(0, keys.size() - 1)]

func _random_key_from_array(values: Array) -> String:
	return values[randi_range(0, values.size() - 1)]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if roster_pick_panel != null and roster_pick_panel.visible:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var rect = Rect2(roster_pick_panel.global_position, roster_pick_panel.size)
			var mouse_pos = get_viewport().get_mouse_position()
			if not rect.has_point(mouse_pos):
				_pending_pick_card = null
				_pending_pick_slot_index = -1
				_hide_roster_pick_panel()
				get_viewport().set_input_as_handled()
				return

func _unhandled_input(event: InputEvent) -> void:
	if _get_total_pages() <= 1:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("ui_left"):
			_go_previous_page()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right"):
			_go_next_page()
			get_viewport().set_input_as_handled()
