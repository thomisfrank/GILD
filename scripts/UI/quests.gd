extends Panel

@export var card_scene: PackedScene
@onready var request_list = $Request
@onready var active_list = $Active
@onready var completed_list = $Completed
@onready var nav_container = $Nav2
@onready var nav_left = $Nav2/left
@onready var nav_right = $Nav2/right
@onready var nav_page_active_template = $Nav2/pg1
@onready var nav_page_inactive_template = $Nav2/pg2
@onready var request_count_label = $Nav/NavOption_Request/Request/Counter/Count
@onready var active_count_label = $Nav/NavOption_Active/Active/Counter/Count
@onready var completed_count_label = $Nav/NavOption_Completed/Completed/Counter/Count
@onready var roster_pick_panel = $RosterPickPanel
var overlay_panel: Control = null
var overlay_result_label: RichTextLabel = null
var overlay_rewards_label: RichTextLabel = null
var overlay_note_label: RichTextLabel = null
var overlay_button: Button = null
@onready var tab_nav = $Nav
@onready var request_button = $Nav/NavOption_Request
@onready var active_button = $Nav/NavOption_Active
@onready var completed_button = $Nav/NavOption_Completed
@onready var request_indicator = $Nav/NavOption_Request/Request/Indicator
@onready var active_indicator = $Nav/NavOption_Active/Active/Indicator
@onready var completed_indicator = $Nav/NavOption_Completed/Completed/Indicator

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
const RANK_COMBAT_VALUES := {
	"F": 5,
	"E": 10,
	"D": 10,
	"C": 15,
	"B": 30,
	"A": 50,
	"S": 75,
	"SS": 100,
	"SSS": 250
}
const RANK_SKILL_LIMITS := {
	"F": 0,
	"E": 0,
	"D": 0,
	"C": 2,
	"B": 2,
	"A": 4,
	"S": 4,
	"SS": 10,
	"SSS": 10
}
@export var rank_duration_labels := {
	"F": "5-10m",
	"E": "10-30m",
	"D": "30-60m",
	"C": "2-4h",
	"B": "2-4h",
	"A": "8-12h",
	"S": "8-12h",
	"SS": "24-48h",
	"SSS": "48h"
}
const TEST_QUESTS := [
	{
		"id": "quest_01",
		"rank": "F",
		"motivation": "Benevolence",
		"required_skills": [],
		"required_vibe": {"personality": "Irritable"},
		"description": "Blasted, I’ve been blighted with rats. Exterminate them. -Jem the baker",
		"reward": "100 GR, 100 GP",
		"success_note": "Aye, thank ye.",
		"penalty": "-50 GR, -50 GP",
		"failure_note": "Oy, ye brains must be made o’ yeast!"
	},
	{
		"id": "quest_02",
		"rank": "E",
		"motivation": "Benevolence",
		"required_skills": [],
		"required_vibe": {"personality": "Cheerful", "style": "Cooperative"},
		"description": "Please protect me from the slimes in the forest, I need to gather medicinal herbs. -Katrina",
		"reward": "150 GR, 150 GP",
		"success_note": "Thank you, I’m so grateful!",
		"penalty": "-50 GR, -50 GP",
		"failure_note": "I just hope mum will be alright!"
	},
	{
		"id": "quest_03",
		"rank": "D",
		"motivation": "Fame",
		"required_skills": [],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"description": "The goblin population is getting dangerously high, open call to reduce their numbers.",
		"reward": "200 GR, 150 GP",
		"success_note": "The people are in your debt.",
		"penalty": "-150 GR, -100 GP, minor injury",
		"failure_note": "Infirmary will see you rookie."
	},
	{
		"id": "quest_04",
		"rank": "C",
		"motivation": "Ego",
		"required_skills": ["Maker's Point", "Salamander"],
		"required_vibe": {"personality": "Irritable", "style": "Inflexible"},
		"description": "A Kobold prince will be crowned this blood moon and evolve into a Kobold King, it must be killed before then. - Jaur, The Wise",
		"reward": "200 GR, 200 GP, Item: Kobold Cleaver",
		"success_note": "You’ve done the world a favor.",
		"penalty": "-150 GR, -100 GP, 50% chance major injury per adventurer",
		"failure_note": "I knew I should've gotten someone stronger"
	},
	{
		"id": "quest_05",
		"rank": "B",
		"motivation": "Benevolence",
		"required_skills": ["Mistrunning", "Rain of Healing"],
		"required_vibe": {"personality": "Melancholic", "style": "Coordinating"},
		"description": "My boys went off exploring and now they're trapped in a cave filled with monsters -Mama Maam",
		"reward": "300 GR, 300 GP, Title: \", the Protector\"",
		"success_note": "My boys!",
		"penalty": "-250 GR, -200 GP, 50% chance minor injury per adventurer",
		"failure_note": "My boys!!"
	},
	{
		"id": "quest_06",
		"rank": "A",
		"motivation": "Greed",
		"required_skills": ["Heaven's Shield", "Arcane Arrow", "Behind You!", "Magic Bullet"],
		"required_vibe": {"personality": "Cheerful", "style": "Distant"},
		"description": "For reasons I can’t get into: I need to get across the border without being recognized. -Councilman Rich",
		"reward": "500 GR, 500 GP, Item: Magic Amulet",
		"success_note": "Thank the heavens! You have my gratitude!",
		"penalty": "-500 GR, -400 GP, 50% chance lethal injury for 1 adventurer",
		"failure_note": "You will pay for this."
	},
	{
		"id": "quest_07",
		"rank": "S",
		"motivation": "Fame",
		"required_skills": ["Mistrunning", "Skyward Thrust", "Kobold Cleaver", "Magic Amulet"],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"description": "The temple only rises from the lake once every fifty years. I must explore it before it sinks again and I need protection. -Dr Enrd",
		"reward": "800 GR, 850 GP, Item: Aquamarine Ring",
		"success_note": "I may go back into the depths with it.",
		"penalty": "-800 GR, -650 GP, 50% chance lethal injury per adventurer",
		"failure_note": "No, this can’t be!"
	},
	{
		"id": "quest_08",
		"rank": "SS",
		"motivation": "Benevolence",
		"required_skills": ["Skyward Thrust", "Rain of Healing", "Salamander", "Double Shot", "Glint of Steel"],
		"required_vibe": {"personality": "Irritable", "style": "Cooperative"},
		"description": "The capital is under attack. Hold the main gate until the reinforcements arrive.",
		"reward": "1200 GR, 1050 GP, Title: \", the Friendly\"",
		"success_note": "You lot might think of becoming knights! -Sir Issac Fiyeten",
		"penalty": "-1000 GR, -900 GP, 50% chance major injury per adventurer",
		"failure_note": "I’m sorry I couldn’t be there in time!  -Sir Issac Fiyeten"
	},
	{
		"id": "quest_09",
		"rank": "SSS",
		"motivation": "Fame",
		"required_skills": ["Aquamarine Ring", "Rain of Healing", "Salamander", "Kobold Cleaver", "Magic Amulet", "Explosion Bolt", "Maker's Point", "Heaven's Shield"],
		"required_vibe": {"personality": "Calm", "style": "Supportive"},
		"description": "The world-ender has spawned and is looking for a fight. Any who is brave enough",
		"reward": "1500 GR, 2000 GP, Item: Dipped Daggers, Title: \", the Brave\"",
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
var _current_tab := "Request"
var _pending_result_quest: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_navigation()
	_setup_tabs()
	_setup_overlay()
	_seed_unseen_quests()
	_generate_daily_quests()
	_hide_roster_pick_panel()
	GameData.day_changed.connect(_on_day_changed)
	GameData.quests_changed.connect(_update_counts)
	if roster_pick_panel != null and roster_pick_panel.has_signal("adventurer_selected"):
		roster_pick_panel.adventurer_selected.connect(_on_roster_adventurer_selected)
	set_process_unhandled_input(true)

func ensure_request_cards() -> void:
	_set_tab("Request")
	_render_page()
	_refresh_pagination()

func _setup_overlay() -> void:
	overlay_panel = _resolve_overlay_panel()
	if overlay_panel == null:
		return
	overlay_result_label = overlay_panel.get_node_or_null("ResultsPanel/RESULT LABEL") as RichTextLabel
	overlay_rewards_label = overlay_panel.get_node_or_null("ResultsPanel/REWARDS_PENALTY") as RichTextLabel
	overlay_note_label = overlay_panel.get_node_or_null("ResultsPanel/NOTE") as RichTextLabel
	overlay_button = overlay_panel.get_node_or_null("ResultsPanel/Button") as Button
	overlay_panel.visible = false
	if overlay_button != null:
		overlay_button.pressed.connect(_on_overlay_collect_pressed)

func _resolve_overlay_panel() -> Control:
	var local_overlay = get_node_or_null("OVERLAY") as Control
	if local_overlay != null:
		return local_overlay
	var root_overlay = get_tree().get_root().get_node_or_null("main/OVERLAY") as Control
	return root_overlay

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

func _setup_tabs() -> void:
	if tab_nav != null:
		tab_nav.z_as_relative = false
		tab_nav.z_index = 200
		tab_nav.mouse_filter = Control.MOUSE_FILTER_STOP
		tab_nav.move_to_front()
	if request_button != null:
		request_button.mouse_filter = Control.MOUSE_FILTER_STOP
		for child in request_button.get_children():
			if child is Control:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		request_button.pressed.connect(_set_tab.bind("Request"))
	if active_button != null:
		active_button.mouse_filter = Control.MOUSE_FILTER_STOP
		for child in active_button.get_children():
			if child is Control:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		active_button.pressed.connect(_set_tab.bind("Active"))
	if completed_button != null:
		completed_button.mouse_filter = Control.MOUSE_FILTER_STOP
		for child in completed_button.get_children():
			if child is Control:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		completed_button.pressed.connect(_set_tab.bind("Completed"))
	_set_tab(_current_tab)

func _render_page() -> void:
	var list_container = _get_active_list_container()
	var quest_pool = _get_active_quest_pool()
	if list_container == null:
		return
	for child in list_container.get_children():
		child.queue_free()
	var start = current_page * PAGE_SIZE
	var end = min(start + PAGE_SIZE, quest_pool.size())
	for i in range(start, end):
		var entry = quest_pool[i]
		var card = card_scene.instantiate()
		list_container.add_child(card)
		if card.has_method("setup"):
			card.setup(entry)
			if card.has_signal("reject_requested"):
				card.reject_requested.connect(_on_card_reject_requested.bind(card))
			if card.has_signal("accept_requested"):
				card.accept_requested.connect(_on_card_accept_requested.bind(card))
			if card.has_signal("results_requested"):
				card.results_requested.connect(_on_card_results_requested.bind(card))
			if card.has_signal("quest_completed"):
				card.quest_completed.connect(_on_card_quest_completed.bind(card))
			if card.has_signal("roster_pick_requested"):
				card.roster_pick_requested.connect(_on_roster_pick_requested)
			if card.has_signal("adventurer_unassigned"):
				card.adventurer_unassigned.connect(_on_adventurer_unassigned)
		else:
			push_error("Quest card scene is missing a setup() method.")
	_bring_nav_to_front()

func _refresh_pagination() -> void:
	for button in page_buttons:
		button.queue_free()
	page_buttons.clear()

	var total_pages = _get_total_pages()
	nav_container.visible = _get_active_quest_pool().size() > PAGE_SIZE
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
	_bring_nav_to_front()

func _get_total_pages() -> int:
	var pool = _get_active_quest_pool()
	if pool.is_empty():
		return 0
	return int(ceil(float(pool.size()) / float(PAGE_SIZE)))

func _set_page(page_index: int) -> void:
	var previous = current_page
	current_page = clamp(page_index, 0, _get_total_pages() - 1)
	if previous != current_page and SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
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
	if GameData != null:
		GameData.advance_injury_recovery()
	if _move_requested_to(GameData.quest_accepted, quest_data, card):
		GameData.active_quests.append(quest_data)
	if card != null and card.has_method("get_selected_adventurers"):
		for adventurer in card.get_selected_adventurers():
			GameData.move_adventurer_to_on_quest(adventurer)
	_show_accept_notification(quest_data)
	if is_instance_valid(card):
		card.queue_free()
	_update_counts()
	GameData.notify_quests_changed()

func _on_card_quest_completed(quest_data: Dictionary, card: Control) -> void:
	var completed = _move_active_to_completed(quest_data)
	if completed.is_empty():
		return
	_show_complete_notification(completed)
	if is_instance_valid(card):
		card.queue_free()
	_update_counts()
	GameData.notify_quests_changed()

func _on_card_results_requested(quest_data: Dictionary, _card: Control) -> void:
	var entry = _find_completed_entry(str(quest_data.get("id", "")))
	if entry.is_empty():
		return
	_show_results_overlay(entry)

func _show_accept_notification(quest_data: Dictionary) -> void:
	var panel = get_tree().get_root().get_node_or_null("main/NotifPanel")
	if panel == null or not panel.has_method("show_notification"):
		return
	var quest_name = str(quest_data.get("name", "")).strip_edges()
	if quest_name == "":
		quest_name = str(quest_data.get("title", "")).strip_edges()
	if quest_name == "":
		quest_name = str(quest_data.get("description", "")).strip_edges()
	if quest_name == "":
		quest_name = "the quest"
	var message = "You accepted %s" % quest_name
	panel.show_notification(message)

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

func _set_tab(tab_name: String) -> void:
	var previous = _current_tab
	_current_tab = tab_name
	if previous != tab_name and SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if request_list != null:
		request_list.visible = tab_name == "Request"
	if active_list != null:
		active_list.visible = tab_name == "Active"
	if completed_list != null:
		completed_list.visible = tab_name == "Completed"
	if request_indicator != null:
		request_indicator.visible = tab_name == "Request"
	if active_indicator != null:
		active_indicator.visible = tab_name == "Active"
	if completed_indicator != null:
		completed_indicator.visible = tab_name == "Completed"
	current_page = 0
	_render_page()
	_refresh_pagination()

func _get_active_quest_pool() -> Array:
	if _current_tab == "Active":
		return GameData.quest_accepted
	if _current_tab == "Completed":
		return GameData.completed_quests
	return GameData.quest_requested

func _get_active_list_container() -> VBoxContainer:
	if _current_tab == "Active":
		return active_list
	if _current_tab == "Completed":
		return $Completed
	return request_list

func _bring_nav_to_front() -> void:
	if tab_nav != null:
		tab_nav.move_to_front()

func _on_adventurer_unassigned(adventurer: Adventurer) -> void:
	GameData.move_adventurer_to_active(adventurer)

func _move_requested_to(target_list: Array, quest_data: Dictionary, card: Control = null) -> bool:
	var quest_id = quest_data.get("id", "")
	var removed := false
	for i in range(GameData.quest_requested.size()):
		if GameData.quest_requested[i].get("id", "") == quest_id:
			var entry = GameData.quest_requested[i]
			if card != null and card.has_method("get_selected_adventurers"):
				entry["assigned_adventurers"] = card.get_selected_adventurers()
				entry["accepted_at_ms"] = Time.get_ticks_msec()
				entry["status"] = "active"
				if card.has_method("get_success_chance"):
					entry["success_chance"] = int(card.get_success_chance())
			GameData.quest_requested.remove_at(i)
			target_list.append(entry)
			removed = true
			break
	_render_page()
	_refresh_pagination()
	return removed

func _move_active_to_completed(quest_data: Dictionary) -> Dictionary:
	var quest_id = quest_data.get("id", "")
	for i in range(GameData.quest_accepted.size()):
		var entry = GameData.quest_accepted[i]
		if entry.get("id", "") == quest_id:
			GameData.quest_accepted.remove_at(i)
			var success_chance = int(entry.get("success_chance", 0))
			var success = randf() * 100.0 <= float(success_chance)
			entry["status"] = "completed"
			entry["completed_at_ms"] = Time.get_ticks_msec()
			entry["result_success"] = success
			entry["result_note"] = str(entry.get("success_note" if success else "failure_note", "")).strip_edges()
			var reward_text = str(entry.get("reward", "")).strip_edges()
			var penalty_text = str(entry.get("penalty", "")).strip_edges()
			var reward_vals = _extract_currency(reward_text)
			var penalty_vals = _extract_currency(penalty_text)
			entry["reward_gp"] = reward_vals["gp"]
			entry["reward_gr"] = reward_vals["gr"]
			entry["penalty_gp"] = penalty_vals["gp"]
			entry["penalty_gr"] = penalty_vals["gr"]
			entry["result_text"] = reward_text if success else penalty_text
			entry["rewards_collected"] = false
			if not success:
				_apply_injuries_for_failure(entry)
			_apply_motivation_progress(entry)
			_return_adventurers_from_quest(entry)
			GameData.completed_quests.append(entry)
			return entry
	return {}

func _extract_currency(text: String) -> Dictionary:
	var gp_total = 0
	var gr_total = 0
	var gp_regex = RegEx.new()
	gp_regex.compile("(\\d+)\\s*GP")
	var gr_regex = RegEx.new()
	gr_regex.compile("(\\d+)\\s*GR")
	for match in gp_regex.search_all(text):
		gp_total += int(match.get_string(1))
	for match in gr_regex.search_all(text):
		gr_total += int(match.get_string(1))
	return {"gp": gp_total, "gr": gr_total}

func _apply_injuries_for_failure(entry: Dictionary) -> void:
	if GameData == null:
		return
	var penalty = str(entry.get("penalty", "")).to_lower()
	var assigned: Array = entry.get("assigned_adventurers", [])
	if assigned.is_empty():
		return
	if penalty.find("all adventurers die") != -1:
		if randf() <= 0.5:
			for adventurer in assigned:
				GameData.mark_adventurer_deceased(adventurer)
		return
	var injury_type = ""
	if penalty.find("major injury") != -1:
		injury_type = "Major"
	elif penalty.find("minor injury") != -1:
		injury_type = "Minor"
	elif penalty.find("lethal injury") != -1:
		injury_type = "Life-Threatening"
	if injury_type == "":
		return
	var chance = 1.0
	if penalty.find("50% chance") != -1:
		chance = 0.5
	var per_adventurer = penalty.find("per adventurer") != -1
	var _single_target = penalty.find("for 1 adventurer") != -1
	if per_adventurer:
		for adventurer in assigned:
			if randf() <= chance:
				GameData.apply_injury(adventurer, injury_type)
		return
	if randf() > chance:
		return
	var target = _pick_random_adventurer(assigned)
	if target != null:
		GameData.apply_injury(target, injury_type)

func _pick_random_adventurer(adventurers: Array) -> Adventurer:
	if adventurers.is_empty():
		return null
	var idx = randi_range(0, adventurers.size() - 1)
	return adventurers[idx]

func _return_adventurers_from_quest(entry: Dictionary) -> void:
	var assigned: Array = entry.get("assigned_adventurers", [])
	for adventurer in assigned:
		GameData.return_adventurer_from_quest(adventurer)

func _apply_motivation_progress(entry: Dictionary) -> void:
	var quest_motivation = str(entry.get("motivation", "")).strip_edges()
	if quest_motivation == "":
		return
	var assigned: Array = entry.get("assigned_adventurers", [])
	for adventurer in assigned:
		if adventurer == null:
			continue
		var matched = quest_motivation == str(adventurer.motivation).strip_edges()
		adventurer.record_motivation_match(matched)
		if adventurer.has_quit and GameData != null:
			GameData.mark_adventurer_quit(adventurer)

func _show_complete_notification(quest_data: Dictionary) -> void:
	var panel = get_tree().get_root().get_node_or_null("main/NotifPanel")
	if panel == null or not panel.has_method("show_notification"):
		return
	var quest_name = str(quest_data.get("name", "")).strip_edges()
	if quest_name == "":
		quest_name = str(quest_data.get("title", "")).strip_edges()
	if quest_name == "":
		quest_name = str(quest_data.get("description", "")).strip_edges()
	if quest_name == "":
		quest_name = "Quest"
	panel.show_notification("%s complete" % quest_name, false, Callable(self, "_on_completed_notification_closed"), false)

func _on_completed_notification_closed() -> void:
	_set_tab("Completed")

func _show_results_overlay(quest_data: Dictionary) -> void:
	if overlay_panel == null:
		return
	_pending_result_quest = quest_data
	if SoundManager != null:
		if bool(quest_data.get("result_success", false)) and SoundManager.has_method("play_quest_success"):
			SoundManager.play_quest_success()
		elif SoundManager.has_method("play_quest_failed"):
			SoundManager.play_quest_failed()
	if overlay_result_label != null:
		overlay_result_label.text = "SUCCESS" if quest_data.get("result_success", false) else "FAILURE"
	if overlay_rewards_label != null:
		overlay_rewards_label.text = str(quest_data.get("result_text", "")).strip_edges()
	if overlay_note_label != null:
		overlay_note_label.text = str(quest_data.get("result_note", "")).strip_edges()
	if overlay_button != null:
		overlay_button.text = "Collect Rewards"
	overlay_panel.visible = true
	overlay_panel.move_to_front()

func _find_completed_entry(quest_id: String) -> Dictionary:
	for entry in GameData.completed_quests:
		if entry.get("id", "") == quest_id:
			return entry
	return {}

func _on_overlay_collect_pressed() -> void:
	if _pending_result_quest.is_empty():
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if not bool(_pending_result_quest.get("rewards_collected", false)):
		var success = bool(_pending_result_quest.get("result_success", false))
		if success:
			GameData.add_gp(int(_pending_result_quest.get("reward_gp", 0)))
			GameData.add_gr(int(_pending_result_quest.get("reward_gr", 0)))
			_grant_reward_items(_pending_result_quest)
		else:
			GameData.spend_gp(int(_pending_result_quest.get("penalty_gp", 0)))
			GameData.spend_gr(int(_pending_result_quest.get("penalty_gr", 0)))
		_pending_result_quest["rewards_collected"] = true
	if overlay_panel != null:
		overlay_panel.visible = false

func _grant_reward_items(entry: Dictionary) -> void:
	if GameData == null:
		return
	var reward_text = str(entry.get("reward", ""))
	var items = _extract_reward_items(reward_text)
	if items.is_empty():
		return
	var assigned: Array = entry.get("assigned_adventurers", [])
	var target: Adventurer = null
	for adventurer in assigned:
		if adventurer != null:
			target = adventurer
			break
	if target == null:
		return
	for item_name in items:
		var had_item = target.equipped_items.has(item_name)
		GameData.grant_equippable_item(target, item_name)
		if not had_item and target.equipped_items.has(item_name):
			_show_item_received_notification(target, item_name)
			_add_item_thank_you_message(target, item_name)

func _extract_reward_items(text: String) -> Array[String]:
	var items: Array[String] = []
	var regex = RegEx.new()
	regex.compile("Item:\\s*([^,]+)")
	for match in regex.search_all(text):
		var name = str(match.get_string(1)).strip_edges()
		if name != "":
			items.append(name)
	return items

func _show_item_received_notification(adventurer: Adventurer, item_name: String) -> void:
	var panel = get_tree().get_root().get_node_or_null("main/NotifPanel")
	if panel == null or not panel.has_method("show_notification"):
		return
	var name = adventurer.adventurer_name
	if name == "":
		name = "Adventurer"
	var message = "%s received %s." % [name, item_name]
	panel.show_notification(message)

func _add_item_thank_you_message(adventurer: Adventurer, item_name: String) -> void:
	if GameData == null:
		return
	var name = adventurer.adventurer_name
	if name == "":
		name = "Adventurer"
	var subject = "Thanks for the %s" % item_name
	var body = "Thanks for the %s — I’ll put it to good use.\n\n-%s" % [item_name, name]
	var message = GameData.MessageEntry.new(name, subject, body)
	GameData.messages_unread.append(message)
	GameData.notify_messages_changed()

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
	var required_skills = _limit_required_skills(entry.get("required_skills", []), rank)
	var required_slots = _required_slots_for_rank(rank)
	var combat_value = _combat_value_for_rank(rank)
	var data = {
		"id": str(entry.get("id", ResourceUID.create_id())),
		"rank": rank,
		"combat_value": combat_value,
		"required_skills": required_skills,
		"required_vibe": required_vibe,
		"motivation": str(entry.get("motivation", "")),
		"required_slots": required_slots,
		"description": str(entry.get("description", "")),
		"reward": str(entry.get("reward", "")),
		"success_note": str(entry.get("success_note", "")),
		"penalty": str(entry.get("penalty", "")),
		"failure_note": str(entry.get("failure_note", "")),
		"duration_seconds": _duration_seconds_from_rank(rank)
	}
	GameData.quest_requested.append(data)

func _duration_seconds_from_rank(rank: String) -> int:
	var duration_label = str(rank_duration_labels.get(rank, "")).strip_edges()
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

func _required_slots_for_rank(rank: String) -> int:
	var range_data = RANK_SLOT_RANGES.get(rank, {"min": 1, "max": 2})
	var min_value = int(range_data.get("min", 1))
	var max_value = int(range_data.get("max", 2))
	return randi_range(min_value, max_value)

func _combat_value_for_rank(rank: String) -> int:
	return int(RANK_COMBAT_VALUES.get(rank, 0))

func _limit_required_skills(skills: Array, rank: String) -> Array:
	var limit = int(RANK_SKILL_LIMITS.get(rank, 0))
	if limit <= 0:
		return []
	if skills.size() <= limit:
		return skills
	var trimmed: Array = []
	for i in range(limit):
		trimmed.append(skills[i])
	return trimmed

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos = get_viewport().get_mouse_position()
		if request_button != null and request_button.get_global_rect().has_point(mouse_pos):
			_set_tab("Request")
			get_viewport().set_input_as_handled()
			return
		if active_button != null and active_button.get_global_rect().has_point(mouse_pos):
			_set_tab("Active")
			get_viewport().set_input_as_handled()
			return
		if completed_button != null and completed_button.get_global_rect().has_point(mouse_pos):
			_set_tab("Completed")
			get_viewport().set_input_as_handled()
			return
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
