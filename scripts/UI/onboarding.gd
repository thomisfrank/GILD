extends Panel

@onready var ok_button: Button = $Button
@onready var tutorial_text: RichTextLabel = $TutortialText
@onready var skip_text_button: Button = $SkipTextAnimation

const HIGHLIGHT_GLOW_SIZE := 12
const HIGHLIGHT_GLOW_COLOR := Color(0.9, 0.95, 1.0, 0.55)
const TYPE_DELAY := 0.02
const BACKSPACE_DELAY := 0.0067
const HIGHLIGHT_TWEEN_TIME := 0.4

var _step_running := false
var _current_step := 0
var _skip_text := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visibility_changed.connect(_on_visibility_changed)
	if ok_button != null:
		ok_button.process_mode = Node.PROCESS_MODE_ALWAYS
		ok_button.pressed.connect(_on_ok_pressed)
	if skip_text_button != null:
		skip_text_button.process_mode = Node.PROCESS_MODE_ALWAYS
		skip_text_button.pressed.connect(_on_skip_text_pressed)


func show_onboarding() -> void:
	visible = true
	move_to_front()
	_current_step = 0
	_on_visibility_changed()


func _on_ok_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	if _step_running:
		_skip_text = true
		return
	_step_running = true
	if _current_step == 0:
		await _play_budget_step()
		_current_step = 1
	elif _current_step == 1:
		await _play_reputation_step()
		_current_step = 2
	elif _current_step == 2:
		await _play_calendar_step()
		_current_step = 3
	elif _current_step == 3:
		await _play_time_step()
		_current_step = 4
	elif _current_step == 4:
		await _play_inbox_step()
		_current_step = 5
	elif _current_step == 5:
		await _play_nav_step()
		_current_step = 6
	elif _current_step == 6:
		await _play_quest_timer_step()
		_current_step = 7
	elif _current_step == 7:
		await _play_quest_text_step()
		_current_step = 8
	elif _current_step == 8:
		await _play_quest_personality_step()
		_current_step = 9
	elif _current_step == 9:
		await _play_quest_style_step()
		_current_step = 10
	elif _current_step == 10:
		await _play_quest_slots_step()
		_current_step = 11
	elif _current_step == 11:
		await _play_quest_success_step()
		_current_step = 12
	elif _current_step == 12:
		await _play_quest_combat_step()
		_current_step = 13
	elif _current_step == 13:
		await _play_quest_buttons_step()
		_current_step = 14
	elif _current_step == 14:
		await _play_adventurer_nav_step()
		_current_step = 15
	elif _current_step == 15:
		await _play_recruitment_tab_step()
		_current_step = 16
	elif _current_step == 16:
		await _play_roster_tab_step()
		_current_step = 17
	elif _current_step == 17:
		await _play_filter_class_step()
		_current_step = 18
	elif _current_step == 18:
		await _play_filter_rank_step()
		_current_step = 19
	elif _current_step == 19:
		await _play_filter_level_step()
		_current_step = 20
	elif _current_step == 20:
		await _play_filter_personality_step()
		_current_step = 21
	elif _current_step == 21:
		await _play_filter_style_step()
		_current_step = 22
	elif _current_step == 22:
		await _play_filter_motivation_step()
		_current_step = 23
	elif _current_step == 23:
		await _play_filter_reset_step()
		_current_step = 24
	elif _current_step == 24:
		await _play_applicant_count_step()
		_current_step = 25
	elif _current_step == 25:
		await _play_applicant_name_step()
		_current_step = 26
	elif _current_step == 26:
		await _play_applicant_class_step()
		_current_step = 27
	elif _current_step == 27:
		await _play_applicant_power_step()
		_current_step = 28
	elif _current_step == 28:
		await _play_applicant_personality_step()
		_current_step = 29
	elif _current_step == 29:
		await _play_applicant_style_step()
		_current_step = 30
	elif _current_step == 30:
		await _play_applicant_motivation_step()
		_current_step = 31
	elif _current_step == 31:
		await _play_applicant_retainer_step()
		_current_step = 32
	elif _current_step == 32:
		await _play_applicant_buttons_step()
		_current_step = 33
	elif _current_step == 33:
		await _play_goal_step()
		_current_step = 34
	elif _current_step == 34:
		await _play_closing_step()
		_current_step = 35
	elif _current_step == 35:
		visible = false
		_current_step = 0
	else:
		visible = false
		_current_step = 0
	_step_running = false

func _await_delay(seconds: float) -> void:
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = seconds
	timer.process_mode = Node.PROCESS_MODE_ALWAYS
	timer.ignore_time_scale = true
	add_child(timer)
	timer.start()
	await timer.timeout
	timer.queue_free()


func _show_budget_highlight() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var budget_button = get_tree().get_root().get_node_or_null("main/SidePanel/Header/BudgetButton") as Control
	if budget_button != null:
		highlight.global_position = budget_button.global_position
		highlight.size = budget_button.size
	var stylebox = highlight.get_theme_stylebox("panel")
	if stylebox is StyleBoxFlat:
		var glow_style := stylebox.duplicate()
		glow_style.shadow_size = HIGHLIGHT_GLOW_SIZE
		glow_style.shadow_color = HIGHLIGHT_GLOW_COLOR
		highlight.add_theme_stylebox_override("panel", glow_style)
	highlight.visible = true
	highlight.move_to_front()


func _play_budget_step() -> void:
	_show_budget_highlight()
	if tutorial_text == null:
		return
	var initial_amount = str(GameData.gp)
	var message = "Track your Gold Pieces (GP) here. Your initial stipend is %s. Make revenue through successful quest fulfillment. Note: Any negative balance results in immediate contract termination." % initial_amount
	await _backspace_text()
	await _type_text(message)

func _play_reputation_step() -> void:
	await _move_highlight_to_reputation()
	var message = "This is your reputation. It shows your Guild Rank and Reputation (GR), which controls quest and applicant volume. Higher reputation unlocks more opportunities."
	await _backspace_text()
	await _type_text(message)

func _play_calendar_step() -> void:
	await _move_highlight_to_calendar()
	var message = "This is the calendar. It shows the current cycle and day so you can plan around daily quest spawns and cycle-end retainer costs."
	await _backspace_text()
	await _type_text(message)

func _play_time_step() -> void:
	await _move_highlight_to_time()
	var message = "This is the clock. It shows the current time of day as the in-game day advances."
	await _backspace_text()
	await _type_text(message)

func _play_inbox_step() -> void:
	await _move_highlight_to_inbox()
	var message = "This is your inbox. It collects messages, item notes, and onboarding updates. Check here when you see a notification."
	await _backspace_text()
	await _type_text(message)

func _play_nav_step() -> void:
	_hide_onboarding()
	_open_quests_panel()
	_refresh_quests_cards()
	await get_tree().process_frame
	await _move_highlight_to_quests_nav()
	_show_onboarding()
	var message = "This is the quests navigation. Use it to switch between Request, Active, and Completed quests."
	await _backspace_text()
	await _type_text(message)

func _play_quest_timer_step() -> void:
	await _move_highlight_to_quest_timer()
	var message = "Quest timer shows how long the quest will run once accepted."
	await _backspace_text()
	await _type_text(message)

func _play_quest_text_step() -> void:
	await _move_highlight_to_quest_text()
	var message = "Quest text describes the client request and context."
	await _backspace_text()
	await _type_text(message)

func _play_quest_personality_step() -> void:
	await _move_highlight_to_quest_personality()
	var message = "Personality shows the vibe preference for this quest. Matching it boosts success chance."
	await _backspace_text()
	await _type_text(message)

func _play_quest_style_step() -> void:
	await _move_highlight_to_quest_style()
	var message = "Style shows the preferred working style. Matching it boosts success chance."
	await _backspace_text()
	await _type_text(message)

func _play_quest_slots_step() -> void:
	await _move_highlight_to_quest_slots()
	var message = "Assign adventurers to these slots to form a party."
	await _backspace_text()
	await _type_text(message)

func _play_quest_success_step() -> void:
	await _move_highlight_to_quest_success()
	var message = "Success chance updates based on your party’s skills, vibe, and levels."
	await _backspace_text()
	await _type_text(message)

func _play_quest_combat_step() -> void:
	await _move_highlight_to_quest_combat()
	var message = "Combat value is the quest’s base difficulty."
	await _backspace_text()
	await _type_text(message)

func _play_quest_buttons_step() -> void:
	await _move_highlight_to_quest_buttons()
	var message = "Accept or reject the quest from here. Accepted quests move to Active."
	await _backspace_text()
	await _type_text(message)

func _play_adventurer_nav_step() -> void:
	_hide_onboarding()
	_open_adventurers_panel()
	await get_tree().process_frame
	_show_onboarding()
	await _move_highlight_to_adventurers_nav()
	var message = "This is the adventurers navigation. Use it to switch between Recruitment and Roster."
	await _backspace_text()
	await _type_text(message)

func _play_recruitment_tab_step() -> void:
	await _move_highlight_to_adventurers_recruitment()
	var message = "Recruitment shows new applicants you can hire or reject."
	await _backspace_text()
	await _type_text(message)

func _play_roster_tab_step() -> void:
	await _move_highlight_to_adventurers_roster()
	var message = "Roster shows your active adventurers and their current status."
	await _backspace_text()
	await _type_text(message)

func _play_filter_class_step() -> void:
	await _move_highlight_to_filter_node("MenuList/ListItem_Class")
	var message = "Class filter: narrow applicants by class type."
	await _backspace_text()
	await _type_text(message)

func _play_filter_rank_step() -> void:
	await _move_highlight_to_filter_node("MenuList/ListItem_Rank")
	var message = "Rank filter: adjust the rank range you want to see."
	await _backspace_text()
	await _type_text(message)

func _play_filter_level_step() -> void:
	await _move_highlight_to_filter_node("MenuList/ListItem_Level")
	var message = "Level filter: target adventurers by level."
	await _backspace_text()
	await _type_text(message)

func _play_filter_personality_step() -> void:
	_set_onboarding_position(Vector2(322.0, 131.0))
	await _move_highlight_to_filter_node("MenuList/ListItem_Personality")
	var message = "Personality filter: match the vibe needed for specific quests."
	await _backspace_text()
	await _type_text(message)

func _play_filter_style_step() -> void:
	await _move_highlight_to_filter_node("MenuList/ListItem_Style")
	var message = "Style filter: narrow by working style."
	await _backspace_text()
	await _type_text(message)

func _play_filter_motivation_step() -> void:
	await _move_highlight_to_filter_node("MenuList/ListItem_Motivation")
	var message = "Motivation filter: align adventurers with quest motivations."
	await _backspace_text()
	await _type_text(message)
	_reset_onboarding_position()

func _play_filter_reset_step() -> void:
	await _move_highlight_to_filter_node("Reset")
	var message = "Reset clears all filter selections back to defaults."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_count_step() -> void:
	_refresh_applicant_cards()
	await _move_highlight_to_node("main/Adventurers/Content/ViewFilter/NumberofApplicants/ApplicantsLabel")
	var message = "Applicants count shows how many candidates are currently available."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_name_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/NameSlots")
	var message = "Name, surname, and title identify the applicant."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_class_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/ClassSlot")
	var message = "Class shows the applicant’s archetype and skill pool."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_power_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/PowerSlots")
	var message = "Rank and level show power and growth potential."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_skills_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/Skill_Item_Slots")
	var message = "Skills and items list what the applicant brings to quests."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_personality_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/SynergySlots/PersonalitySlot")
	var message = "Personality indicates which quests they naturally vibe with."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_style_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/SynergySlots/StyleSlot")
	var message = "Style shows how they operate in a party."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_motivation_step() -> void:
	await _move_highlight_to_applicant_card_node("AdventurerInfoCard/SynergySlots/MotivationSlot")
	var message = "Motivation drives happiness and performance when matched to quests."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_retainer_step() -> void:
	await _move_highlight_to_applicant_card_node("EconmicCard/AdvntuererCosts/RetainerFee")
	var message = "Retainer fee is the ongoing cost to keep this adventurer employed."
	await _backspace_text()
	await _type_text(message)

func _play_applicant_buttons_step() -> void:
	await _move_highlight_to_applicant_card_node("EconmicCard/AdvntuererCosts/Buttons")
	var message = "Reject or hire the applicant from here."
	await _backspace_text()
	await _type_text(message)

func _play_goal_step() -> void:
	_open_inbox_panel()
	_hide_highlight()
	var message = "Goal: build a stronger roster to take on more dangerous quests and grow your reputation and income."
	await _backspace_text()
	await _type_text(message)

func _play_closing_step() -> void:
	_hide_highlight()
	var message = "Good luck, Agent — and try not to get fired. (Just kidding. Mostly.)"
	await _backspace_text()
	await _type_text(message)

func _set_onboarding_position(pos: Vector2) -> void:
	position = pos

func _reset_onboarding_position() -> void:
	position = Vector2(322.0, 760.0)

func _move_highlight_to_reputation() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var reputation_button = get_tree().get_root().get_node_or_null("main/SidePanel/Header/ReputationButton") as Control
	if reputation_button == null:
		return
	await _move_highlight_to_control(reputation_button)

func _move_highlight_to_calendar() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var calendar_button = get_tree().get_root().get_node_or_null("main/SidePanel/Header/CalendarButton") as Control
	if calendar_button == null:
		return
	await _move_highlight_to_control(calendar_button)

func _move_highlight_to_time() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var time_label = get_tree().get_root().get_node_or_null("main/SidePanel/HourLabel") as Control
	if time_label == null:
		return
	await _move_highlight_to_control(time_label)

func _move_highlight_to_inbox() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var inbox_button = get_tree().get_root().get_node_or_null("main/SidePanel/Inbox") as Control
	if inbox_button == null:
		return
	await _move_highlight_to_control(inbox_button)

func _move_highlight_to_quests_nav() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		print("Onboarding highlight missing: main/OnboardingHighlight")
		return
	var nav = get_tree().get_root().get_node_or_null("main/Quests/Nav") as Control
	if nav == null:
		print("Onboarding nav missing: main/Quests/Nav")
		return
	await _move_highlight_to_control(nav)

func _move_highlight_to_quest_timer() -> void:
	await _move_highlight_to_quest_card_node("TimerLabel/TimerProgressBar")

func _move_highlight_to_quest_text() -> void:
	await _move_highlight_to_quest_card_node("QuestText")

func _move_highlight_to_quest_personality() -> void:
	await _move_highlight_to_quest_card_node("PersonalityIcon")

func _move_highlight_to_quest_style() -> void:
	await _move_highlight_to_quest_card_node("StyleIcon")

func _move_highlight_to_quest_slots() -> void:
	await _move_highlight_to_quest_card_node("AdventurerSlots")

func _move_highlight_to_quest_success() -> void:
	await _move_highlight_to_quest_card_node("SuccessChance")

func _move_highlight_to_quest_combat() -> void:
	await _move_highlight_to_quest_card_node("CombatValue")

func _move_highlight_to_quest_buttons() -> void:
	await _move_highlight_to_quest_card_node("Buttons")

func _move_highlight_to_adventurers_nav() -> void:
	await _move_highlight_to_node("main/Adventurers/Nav")

func _move_highlight_to_adventurers_recruitment() -> void:
	await _move_highlight_to_node("main/Adventurers/Nav/NavOption_Recruitment")

func _move_highlight_to_adventurers_roster() -> void:
	await _move_highlight_to_node("main/Adventurers/Nav/NavOption_Roster")

func _move_highlight_to_node(node_path: String) -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null:
		return
	var target = get_tree().get_root().get_node_or_null(node_path) as Control
	if target == null:
		return
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(highlight, "global_position", target.global_position, HIGHLIGHT_TWEEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(highlight, "size", target.size, HIGHLIGHT_TWEEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

func _move_highlight_to_filter_node(child_path: String) -> void:
	var filter_menu = get_tree().get_root().get_node_or_null("main/Adventurers/AdevturerFilterMenu") as Control
	if filter_menu == null:
		print("Onboarding filter menu missing: main/Adventurers/AdevturerFilterMenu")
		return
	var target = filter_menu.get_node_or_null(child_path) as Control
	if target == null:
		print("Onboarding filter node missing: %s" % child_path)
		return
	await _move_highlight_to_control(target)

func _move_highlight_to_applicant_card_node(child_path: String) -> void:
	_refresh_applicant_cards()
	var card = await _wait_for_applicant_card()
	if card == null:
		print("Onboarding applicant card missing in main/Adventurers/Content/AdventurerList")
		return
	var target = card.get_node_or_null(child_path) as Control
	if target == null:
		print("Onboarding applicant card node missing: %s" % child_path)
		return
	await _move_highlight_to_control(target)

func _wait_for_applicant_card() -> Control:
	for _i in range(15):
		var card = _get_applicant_card()
		if card != null:
			return card
		await get_tree().process_frame
	return null

func _get_applicant_card() -> Control:
	var list = get_tree().get_root().get_node_or_null("main/Adventurers/Content/AdventurerList") as Control
	if list == null:
		print("Onboarding applicant list missing: main/Adventurers/Content/AdventurerList")
		return null
	for child in list.get_children():
		if child is Control and child.name.begins_with("ApplicantCard"):
			return child
	print("Onboarding no ApplicantCard child found in AdventurerList")
	return null

func _refresh_applicant_cards() -> void:
	var adventurers = get_tree().get_root().get_node_or_null("main/Adventurers")
	if adventurers != null and adventurers.has_method("ensure_applicant_cards"):
		adventurers.ensure_applicant_cards()

func _move_highlight_to_quest_card_node(child_name: String) -> void:
	_refresh_quests_cards()
	var quest_card = await _wait_for_request_quest_card()
	if quest_card == null:
		print("Onboarding quest card missing in main/Quests/Request")
		return
	var target = quest_card.get_node_or_null(child_name) as Control
	if target == null:
		print("Onboarding quest card node missing: %s" % child_name)
		return
	await _move_highlight_to_control(target)

func _get_request_quest_card() -> Control:
	var request_list = get_tree().get_root().get_node_or_null("main/Quests/Request") as Control
	if request_list == null:
		print("Onboarding request list missing: main/Quests/Request")
		return null
	for child in request_list.get_children():
		if child is Control and child.name.begins_with("QuestCard"):
			return child
	print("Onboarding no QuestCard child found in Request list")
	return null

func _wait_for_request_quest_card() -> Control:
	for _i in range(15):
		var card = _get_request_quest_card()
		if card != null:
			return card
		await get_tree().process_frame
	return null

func _move_highlight_to_control(target: Control) -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight == null or target == null:
		if highlight == null:
			print("Onboarding highlight missing when moving to target")
		if target == null:
			print("Onboarding target missing for highlight move")
		return
	if SoundManager != null and SoundManager.has_method("play_highlight_move"):
		SoundManager.play_highlight_move()
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(highlight, "global_position", target.global_position, HIGHLIGHT_TWEEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(highlight, "size", target.size, HIGHLIGHT_TWEEN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished

func _open_quests_panel() -> void:
	var side_panel = get_tree().get_root().get_node_or_null("main/SidePanel")
	if side_panel != null and side_panel.has_method("open_quests"):
		side_panel.open_quests()

func _open_adventurers_panel() -> void:
	var side_panel = get_tree().get_root().get_node_or_null("main/SidePanel")
	if side_panel != null and side_panel.has_method("open_adventurers"):
		side_panel.open_adventurers()

func _open_inbox_panel() -> void:
	var side_panel = get_tree().get_root().get_node_or_null("main/SidePanel")
	if side_panel != null and side_panel.has_method("open_inbox"):
		side_panel.open_inbox()

func _hide_highlight() -> void:
	var highlight = get_tree().get_root().get_node_or_null("main/OnboardingHighlight") as Control
	if highlight != null:
		highlight.visible = false

func _refresh_quests_cards() -> void:
	var quests = get_tree().get_root().get_node_or_null("main/Quests")
	if quests != null and quests.has_method("ensure_request_cards"):
		quests.ensure_request_cards()

func _hide_onboarding() -> void:
	visible = false
	_on_visibility_changed()

func _show_onboarding() -> void:
	visible = true
	move_to_front()
	_on_visibility_changed()


func _backspace_text() -> void:
	if tutorial_text == null:
		return
	while tutorial_text.text.length() > 0:
		if _skip_text:
			tutorial_text.text = ""
			_skip_text = false
			return
		tutorial_text.text = tutorial_text.text.left(tutorial_text.text.length() - 1)
		await _await_delay(BACKSPACE_DELAY)


func _type_text(message: String) -> void:
	if tutorial_text == null:
		return
	tutorial_text.text = ""
	for i in range(message.length()):
		if _skip_text:
			tutorial_text.text = message
			_skip_text = false
			return
		tutorial_text.text += message[i]
		if SoundManager != null and SoundManager.has_method("play_typing"):
			SoundManager.play_typing()
		await _await_delay(TYPE_DELAY)

func _on_skip_text_pressed() -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_skip_text = true


func _on_visibility_changed() -> void:
	var tree = get_tree()
	if tree == null:
		return
	tree.paused = visible
