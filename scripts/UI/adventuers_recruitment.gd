extends Panel

@export var card_scene: PackedScene
@onready var adventurer_list = $Content/AdventurerList
@onready var applicants_label = $Content/ViewFilter/NumberofApplicants/ApplicantsLabel
@onready var nav_container = $Nav2
@onready var nav_left = $Nav2/left
@onready var nav_right = $Nav2/right
@onready var nav_page_active_template = $Nav2/pg1
@onready var nav_page_inactive_template = $Nav2/pg2
@onready var roster_count_label = $Nav/NavOption_Roster/Roster/Counter/Count
@onready var filter_menu = $AdevturerFilterMenu

const PAGE_SIZE := 3
const RANK_ORDER := ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"]

var applicants: Array = []
var current_page := 0
var page_buttons: Array[Button] = []
var current_filters: Dictionary = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_navigation()
	if filter_menu != null and filter_menu.has_signal("filter_changed"):
		filter_menu.filter_changed.connect(_on_filter_changed)
	_generate_daily_applicants()
	GameData.day_changed.connect(_on_day_changed)
	set_process_unhandled_input(true)

func ensure_applicant_cards() -> void:
	if GameData.recruitment_pool.is_empty():
		_generate_daily_applicants()
	if filter_menu != null and filter_menu.has_method("get_filter_data"):
		current_filters = filter_menu.get_filter_data()
	_apply_filters()

func generate_applicants(amount: int, clear_existing: bool = true) -> void:
	if card_scene == null:
		push_error("Applicant card scene is not assigned.")
		return
	if clear_existing:
		applicants.clear()
		GameData.recruitment_pool.clear()
	for i in range(amount):
		var adventurer = Adventurer.new()
		adventurer.class_type = _random_key_from_array(Adventurer.CLASS_TYPES)
		adventurer.rank = _random_rank_for_gr()
		adventurer.level = _random_level_for_rank(adventurer.rank)
		adventurer.personality = _random_key_from_array(Adventurer.PERSONALITY_TYPES)
		adventurer.style = _random_key_from_array(Adventurer.STYLE_TYPES)
		adventurer.motivation = _random_key_from_array(Adventurer.MOTIVATION_TYPES)
		adventurer.adventurer_name = _random_key_from_array(Adventurer.ADVENTURER_NAMES)
		adventurer.surname = _random_key_from_array(Adventurer.ADVENTURER_SURNAMES)
		adventurer.title = _random_title_for_rank(adventurer.rank)
		var applicable_skills: Array[String] = []
		_assign_skills_for_adventurer(adventurer, applicable_skills)
		_assign_appearance(adventurer)
		adventurer.retainer_fee = adventurer.get_retainer_fee()
		adventurer.recruitment_fee = adventurer.get_recruitment_fee()
		GameData.recruitment_pool.append(adventurer)
	current_page = 0
	_update_roster_count()
	GameData.notify_recruitment_pool_changed()
	if filter_menu != null and filter_menu.has_method("get_filter_data"):
		current_filters = filter_menu.get_filter_data()
	_apply_filters()

func _on_day_changed(_day: int, _cycle: int) -> void:
	_generate_daily_applicants()

func _generate_daily_applicants() -> void:
	if card_scene == null:
		return
	var caps = GameData.get_daily_caps_for_gr()
	var max_total = int(caps["max_total"])
	var max_per_day = int(caps["max_per_day"])
	var min_per_day = int(caps["min_per_day"])
	var available = max_total - GameData.recruitment_pool.size()
	if available <= 0:
		return
	var max_spawn = min(max_per_day, available)
	var min_spawn = min(min_per_day, max_spawn)
	var spawn = max_spawn if min_spawn == max_spawn else randi_range(min_spawn, max_spawn)
	generate_applicants(spawn, false)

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
	for child in adventurer_list.get_children():
		child.queue_free()
	var start = current_page * PAGE_SIZE
	var end = min(start + PAGE_SIZE, applicants.size())
	for i in range(start, end):
		var entry = applicants[i]
		var card = card_scene.instantiate()
		adventurer_list.add_child(card)
		if card.has_method("setup"):
			card.setup(entry["adventurer"])
			if card.has_signal("reject_requested"):
				card.reject_requested.connect(_on_card_reject_requested.bind(card))
			if card.has_signal("hire_requested"):
				card.hire_requested.connect(_on_card_hire_requested.bind(card))
		else:
			push_error("Applicant card scene is missing a setup() method.")

func _refresh_pagination() -> void:
	for button in page_buttons:
		button.queue_free()
	page_buttons.clear()

	var total_pages = _get_total_pages()
	nav_container.visible = applicants.size() > PAGE_SIZE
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
	_update_applicants_label()

func _update_applicants_label() -> void:
	if applicants_label == null:
		return
	var count = applicants.size()
	applicants_label.text = "%d Applicants" % count

func _get_total_pages() -> int:
	if applicants.is_empty():
		return 0
	return int(ceil(float(applicants.size()) / float(PAGE_SIZE)))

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

func _on_card_reject_requested(adventurer: Adventurer, card: Control) -> void:
	reject_applicant(adventurer)
	if is_instance_valid(card):
		card.queue_free()
	GameData.notify_recruitment_pool_changed()

func _on_card_hire_requested(adventurer: Adventurer, fee: int, card: Control) -> void:
	hire_applicant(adventurer, fee)
	if is_instance_valid(card):
		card.queue_free()
	GameData.notify_recruitment_pool_changed()

func _update_roster_count() -> void:
	if roster_count_label == null:
		return
	roster_count_label.text = str(GameData.active_roster.size())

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

func _random_rank_for_gr() -> String:
	var max_rank = GameData.get_max_rank_for_gr()
	var max_index = RANK_ORDER.find(max_rank)
	if max_index == -1:
		max_index = 0
	var allowed_ranks = RANK_ORDER.slice(0, max_index + 1)
	return allowed_ranks[randi_range(0, allowed_ranks.size() - 1)]

func _random_key_from_array(values: Array) -> String:
	return values[randi_range(0, values.size() - 1)]

func _random_unique_indices(pool_size: int, count: int) -> Array[int]:
	var indices: Array[int] = []
	var pool: Array[int] = []
	for i in range(pool_size):
		pool.append(i)
	pool.shuffle()
	for i in range(min(count, pool.size())):
		indices.append(pool[i])
	return indices

func _random_level_for_rank(rank: String) -> int:
	match rank:
		"F":
			return randi_range(1, 5)
		"E":
			return randi_range(6, 10)
		"D":
			return randi_range(11, 15)
		"C":
			return randi_range(16, 20)
		"B":
			return randi_range(21, 25)
		"A":
			return randi_range(26, 30)
		"S":
			return randi_range(31, 35)
		"SS":
			return randi_range(36, 45)
		"SSS":
			return randi_range(46, 50)
	return randi_range(Adventurer.LEVEL_MIN, Adventurer.LEVEL_MAX)

func _random_title_for_rank(rank: String) -> String:
	if rank not in ["S", "SS", "SSS"]:
		return ""
	if randf() > 0.2:
		return ""
	return _random_key_from_array(Adventurer.ADVENTURER_TITLES)

func _assign_skills_for_adventurer(adventurer: Adventurer, applicable_skills: Array[String]) -> void:
	var level_value = int(adventurer.level)
	var max_slots = 0
	if level_value >= 5 and level_value <= 24:
		max_slots = 1
	elif level_value >= 25:
		max_slots = 2
	if max_slots == 0:
		adventurer.skill_one = ""
		adventurer.skill_two = ""
		adventurer.skill_one_size = ""
		adventurer.skill_two_size = ""
		return
	var pool = Adventurer.CLASS_SKILLS.get(adventurer.class_type, [])
	if pool.is_empty():
		adventurer.skill_one = ""
		adventurer.skill_two = ""
		adventurer.skill_one_size = ""
		adventurer.skill_two_size = ""
		return
	var available_pool = pool.duplicate()
	available_pool.shuffle()
	adventurer.skill_one = ""
	adventurer.skill_two = ""
	adventurer.skill_one_size = ""
	adventurer.skill_two_size = ""
	for slot_index in range(max_slots):
		if randf() > 0.65:
			continue
		if available_pool.is_empty():
			break
		var entry = available_pool.pop_back()
		if slot_index == 0:
			adventurer.skill_one = entry["name"]
			adventurer.skill_one_size = entry["size"]
			applicable_skills.append(adventurer.skill_one_size)
		else:
			adventurer.skill_two = entry["name"]
			adventurer.skill_two_size = entry["size"]
			applicable_skills.append(adventurer.skill_two_size)

func _assign_appearance(adventurer: Adventurer) -> void:
	adventurer.body_index = randi_range(0, Adventurer.BODY_VARIANTS - 1)
	adventurer.shirt_index = randi_range(0, Adventurer.SHIRT_VARIANTS - 1)
	adventurer.hair_index = randi_range(0, Adventurer.HAIR_VARIANTS - 1)
	adventurer.palette_index = randi_range(0, Adventurer.PALETTE_VARIANTS - 1)

func refresh_ui(pool: Array[Adventurer]) -> void:
	applicants.clear()
	for adventurer in pool:
		var applicable_skills: Array[String] = []
		if adventurer.skill_one_size != "":
			applicable_skills.append(adventurer.skill_one_size)
		if adventurer.skill_two_size != "":
			applicable_skills.append(adventurer.skill_two_size)
		applicants.append({
			"adventurer": adventurer,
			"skills": applicable_skills
		})
	current_page = 0
	_render_page()
	_refresh_pagination()
	_update_applicants_label()

# RecruitmentManager.gd

func reject_applicant(adventurer: Adventurer):
	# 1. Remove from the current visual list
	GameData.recruitment_pool.erase(adventurer)
	
	# 2. Add to the permanent rejected list
	if not GameData.rejected_pool.has(adventurer):
		GameData.rejected_pool.append(adventurer)
		
	# 3. Refresh the UI to show they are gone
	_apply_filters()
	
	pass

func hire_applicant(adventurer: Adventurer, fee: int) -> void:
	if GameData.gp <= 0 or fee > GameData.gp:
		return
	GameData.recruitment_pool.erase(adventurer)
	if not GameData.active_roster.has(adventurer):
		GameData.active_roster.append(adventurer)
	GameData.spend_gp(fee)
	_apply_filters()
	_update_roster_count()
	GameData.notify_active_roster_changed()

func _on_filter_changed(filter_data: Dictionary) -> void:
	current_filters = filter_data
	_apply_filters()

func _apply_filters() -> void:
	var filtered: Array[Adventurer] = []
	for adventurer in GameData.recruitment_pool:
		if _matches_filters(adventurer, current_filters):
			filtered.append(adventurer)
	refresh_ui(filtered)

func _matches_filters(adventurer: Adventurer, filters: Dictionary) -> bool:
	if filters.is_empty():
		return true

	var class_filters: Array = filters.get("classes", [])
	if class_filters.size() > 0 and not class_filters.has(adventurer.class_type):
		return false

	var personality_filters: Array = filters.get("personalities", [])
	if personality_filters.size() > 0 and not personality_filters.has(adventurer.personality):
		return false

	var style_filters: Array = filters.get("styles", [])
	if style_filters.size() > 0 and not style_filters.has(adventurer.style):
		return false

	var motivation_filters: Array = filters.get("motivations", [])
	if motivation_filters.size() > 0 and not motivation_filters.has(adventurer.motivation):
		return false

	var rank_active = bool(filters.get("rank_active", false))
	if rank_active:
		var rank_value = String(filters.get("rank", ""))
		if rank_value != "" and rank_value != adventurer.rank:
			return false

	var level_active = bool(filters.get("level_active", false))
	if level_active:
		var level_range = _parse_level_range(String(filters.get("level", "")))
		if level_range.size() == 2:
			var min_level = int(level_range[0])
			var max_level = int(level_range[1])
			var level_value = int(adventurer.level)
			if level_value < min_level or level_value > max_level:
				return false
	return true

func _parse_level_range(text: String) -> Array:
	if not text.contains("-"):
		return []
	var parts = text.split("-", false, 2)
	if parts.size() != 2:
		return []
	var min_value = int(parts[0].strip_edges())
	var max_value = int(parts[1].strip_edges())
	return [min_value, max_value]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
