extends Node

signal gp_changed(new_gp: int)
signal gr_changed(new_gr: int)
signal gp_spent(amount: int, new_gp: int)
signal gp_gained(amount: int, new_gp: int)
signal recruitment_pool_changed(count: int)
signal settled_parties_changed()
signal quest_requests_changed()
signal day_changed(day: int, cycle: int)
signal cycle_changed(cycle: int)
signal active_roster_changed(count: int)
signal waiting_for_departure_changed(count: int)
signal on_quest_changed(count: int)
signal quests_changed()
signal time_changed(day: int, cycle: int, day_progress: float)
signal messages_changed()

class SettledParty:
	var id: String
	var party_name: String
	var members: Array[Adventurer] = []
	var cohesion: int = 0
	var total_quests_completed: int = 0
	
	func _init(_name: String, _members: Array[Adventurer]):
		id = str(ResourceUID.create_id()) # Generates a unique ID
		party_name = _name
		members = _members

class MessageEntry:
	var id: String
	var sender: String
	var subject: String
	var body: String
	var metadata: Dictionary = {}

	func _init(_sender: String, _subject: String, _body: String, _metadata: Dictionary = {}):
		id = str(ResourceUID.create_id())
		sender = _sender
		subject = _subject
		body = _body
		metadata = _metadata

var active_roster: Array[Adventurer] = []
var recruitment_pool: Array[Adventurer] = []
var rejected_pool: Array[Adventurer] = [] # Fired, Rejected, or Quit adventurers
var settled_parties: Array[SettledParty] = []
var quest_requests: Array = []
var active_quests: Array = []
var completed_quests: Array = []
var quest_unseen: Array = []
var quest_requested: Array = []
var quest_rejected: Array = []
var quest_accepted: Array = []
var quest_failed: Array = []
var gp: int = 50
var gr: int = 5
var day: int = 1
var cycle: int = 1
var _day_elapsed := 0.0
var waiting_for_departure: Array[Adventurer] = []
var on_quest: Array[Adventurer] = []
var quit_adventurers: Array[Adventurer] = []
var deceased_adventurers: Array[Adventurer] = []
var messages_unsent: Array[MessageEntry] = []
var messages_unread: Array[MessageEntry] = []
var messages_read: Array[MessageEntry] = []
var _message_delivery_token := 0

const GR_MAX := 5000
const GR_STEP := 5
const DAY_SECONDS := 300.0
const DAYS_PER_CYCLE := 24
const MIN_DAILY_SPAWNS := 2
const GR_THRESHOLDS := [
	{"min": 5000, "rank": "SSS"},
	{"min": 3500, "rank": "SS"},
	{"min": 2500, "rank": "S"},
	{"min": 1500, "rank": "A"},
	{"min": 1000, "rank": "B"},
	{"min": 500, "rank": "C"}
]
const INJURY_RECOVERY := {
	"Minor": "Unavailable for 1 quest.",
	"Major": "Unavailable for 2 quests.",
	"Life-Threatening": "Unavailable for 4 quests."
}
const INJURY_QUEST_COUNTS := {
	"Minor": 1,
	"Major": 2,
	"Life-Threatening": 4
}
const ITEM_DEFS := {
	"Healing Potion": {
		"type": "consumable",
		"effect": "heal_minor_injury"
	},
	"Kobold Cleaver": {
		"type": "equippable",
		"classes": ["Warrior", "Ranger"]
	},
	"Aquamarine Ring": {
		"type": "equippable",
		"classes": ["Warrior", "Caster"]
	},
	"Magic Amulet": {
		"type": "equippable",
		"classes": ["Sneak", "Caster"]
	},
	"Dipped Daggers": {
		"type": "equippable",
		"classes": ["Ranger", "Sneak"]
	}
}

# --- Party Management Functions ---

func settle_party(selected_adventurers: Array[Adventurer], custom_name: String) -> void:
	# 1. Validation: Ensure none of these adventurers are already in a settled party
	for adv in selected_adventurers:
		if is_adventurer_in_party(adv):
			push_warning("Adventurer " + adv.adventurer_name + " is already in a settled party!")
			return
	
	# 2. Create the new party object
	var new_party = SettledParty.new(custom_name, selected_adventurers)
	settled_parties.append(new_party)
	
	settled_parties_changed.emit()
	print("New party settled: ", custom_name)

func disband_party(party_id: String) -> void:
	for i in range(settled_parties.size()):
		if settled_parties[i].id == party_id:
			settled_parties.remove_at(i)
			settled_parties_changed.emit()
			return

func is_adventurer_in_party(adv: Adventurer) -> bool:
	for party in settled_parties:
		if adv in party.members:
			return true
	return false

# --- Recruitment Functions ---
func set_gp(value: int) -> void:
	gp = value
	gp_changed.emit(gp)

func spend_gp(amount: int) -> void:
	if amount <= 0:
		return
	var new_gp = max(gp - amount, 0)
	set_gp(new_gp)
	gp_spent.emit(amount, new_gp)

func add_gp(amount: int) -> void:
	if amount <= 0:
		return
	var new_gp = gp + amount
	set_gp(new_gp)
	gp_gained.emit(amount, new_gp)

func notify_recruitment_pool_changed() -> void:
	recruitment_pool_changed.emit(recruitment_pool.size())

func notify_active_roster_changed() -> void:
	active_roster_changed.emit(active_roster.size())

func notify_waiting_for_departure_changed() -> void:
	waiting_for_departure_changed.emit(waiting_for_departure.size())

func notify_on_quest_changed() -> void:
	on_quest_changed.emit(on_quest.size())

func notify_quest_requests_changed() -> void:
	quest_requests_changed.emit()

func reset_game() -> void:
	active_roster.clear()
	recruitment_pool.clear()
	rejected_pool.clear()
	quest_unseen.clear()
	quest_requested.clear()
	quest_rejected.clear()
	quest_accepted.clear()
	quest_failed.clear()
	completed_quests.clear()
	active_quests.clear()
	waiting_for_departure.clear()
	on_quest.clear()
	deceased_adventurers.clear()
	quit_adventurers.clear()
	messages_unsent.clear()
	messages_unread.clear()
	messages_read.clear()
	_seed_messages()
	_day_elapsed = 0.0
	day = 1
	cycle = 1
	set_gp(50)
	set_gr(5)
	day_changed.emit(day, cycle)
	cycle_changed.emit(cycle)
	notify_recruitment_pool_changed()
	notify_active_roster_changed()
	notify_waiting_for_departure_changed()
	notify_on_quest_changed()
	notify_quests_changed()
	notify_messages_changed()
	quests_changed.emit()

func notify_quests_changed() -> void:
	quests_changed.emit()

func notify_messages_changed() -> void:
	messages_changed.emit()

# --- Message Pool ---
func add_unsent_message(message: MessageEntry) -> void:
	if message == null:
		return
	messages_unsent.append(message)
	notify_messages_changed()

func deliver_message(message: MessageEntry) -> void:
	if message == null:
		return
	if messages_unsent.has(message):
		messages_unsent.erase(message)
	if not messages_unread.has(message):
		messages_unread.append(message)
	notify_messages_changed()

func mark_message_read(message: MessageEntry) -> void:
	if message == null:
		return
	if messages_unread.has(message):
		messages_unread.erase(message)
	if not messages_read.has(message):
		messages_read.append(message)
	notify_messages_changed()

func deliver_all_unsent() -> void:
	if messages_unsent.is_empty():
		return
	var pending = messages_unsent.duplicate()
	messages_unsent.clear()
	for message in pending:
		if not messages_unread.has(message):
			messages_unread.append(message)
	notify_messages_changed()

func _schedule_unsent_delivery(delay_seconds: float) -> void:
	_message_delivery_token += 1
	var token = _message_delivery_token
	var timer = get_tree().create_timer(delay_seconds)
	timer.timeout.connect(func():
		if token != _message_delivery_token:
			return
		deliver_all_unsent()
	)

func _seed_messages() -> void:
	var onboarding_message = MessageEntry.new(
		"The Guild",
		"Welcome to the GILD Ecosystem | Onboarding",
		"Valued Associate,\n\nWelcome to the family. We are thrilled to have you join our team as a dedicated Agent for the GILD platform. At the Guild, we pride ourselves on a tradition of excellence that spans centuries; a high-impact, proprietary digital solution designed to streamline adventurer management into a single, optimized interface. As an Agent, you are the primary driver of our core mission: facilitating the intersection of client demand and adventurer talent. To ensure your transition into this role is seamless, our designated brand mascot, Shine, is standing by to provide a comprehensive, guided tour of our functional modules.\n\nWe look forward to seeing you disrupt the questing market. Remember: in GILD, your reputation is our greatest asset.\n\nBest regards,\n\nThe Guild Staff Global Operations & Talent Acquisition",
		{
			"buttons": [
				{"label": "Start Onboarding", "id": "start_onboarding"}
			]
		}
	)
	add_unsent_message(onboarding_message)

# --- Guild Reputation ---
func set_gr(value: int) -> void:
	var clamped = clamp(value, 0, GR_MAX)
	var stepped = int(round(float(clamped) / float(GR_STEP)) * GR_STEP)
	gr = clamp(stepped, 0, GR_MAX)
	gr_changed.emit(gr)

func add_gr(amount: int) -> void:
	set_gr(gr + amount)

func spend_gr(amount: int) -> void:
	set_gr(gr - amount)

func get_max_rank_for_gr() -> String:
	for entry in GR_THRESHOLDS:
		if gr >= int(entry["min"]):
			return str(entry["rank"])
	return "F"

func is_adventurer_available(adventurer: Adventurer) -> bool:
	if not active_roster.has(adventurer):
		return false
	return int(adventurer.injury_quests_remaining) <= 0

func apply_injury(adventurer: Adventurer, injury_type: String) -> void:
	if adventurer == null:
		return
	if not INJURY_QUEST_COUNTS.has(injury_type):
		return
	var quests_to_recover = int(INJURY_QUEST_COUNTS[injury_type])
	adventurer.injury_type = injury_type
	adventurer.injury_quests_remaining = max(int(adventurer.injury_quests_remaining), quests_to_recover)

func heal_minor_injury(adventurer: Adventurer) -> void:
	if adventurer == null:
		return
	if adventurer.injury_type != "Minor":
		return
	if int(adventurer.injury_quests_remaining) <= 0:
		adventurer.injury_type = ""
		adventurer.injury_quests_remaining = 0
		return
	adventurer.injury_quests_remaining = max(int(adventurer.injury_quests_remaining) - 1, 0)
	if int(adventurer.injury_quests_remaining) == 0:
		adventurer.injury_type = ""

func advance_injury_recovery() -> void:
	for adventurer in active_roster:
		if int(adventurer.injury_quests_remaining) > 0:
			adventurer.injury_quests_remaining = max(int(adventurer.injury_quests_remaining) - 1, 0)
			if int(adventurer.injury_quests_remaining) == 0:
				adventurer.injury_type = ""
	for adventurer in waiting_for_departure:
		if int(adventurer.injury_quests_remaining) > 0:
			adventurer.injury_quests_remaining = max(int(adventurer.injury_quests_remaining) - 1, 0)
			if int(adventurer.injury_quests_remaining) == 0:
				adventurer.injury_type = ""

func grant_equippable_item(adventurer: Adventurer, item_name: String) -> bool:
	if adventurer == null:
		return false
	var item_name_clean = item_name.strip_edges()
	if item_name_clean == "":
		return false
	var def = ITEM_DEFS.get(item_name_clean, {})
	if def.get("type", "") != "equippable":
		return false
	var allowed_classes: Array = def.get("classes", [])
	if not allowed_classes.is_empty() and not allowed_classes.has(adventurer.class_type):
		return false
	if not adventurer.equipped_items.has(item_name_clean):
		adventurer.equipped_items.append(item_name_clean)
		return true
	return false

func grant_consumable(adventurer: Adventurer, item_name: String) -> void:
	if adventurer == null:
		return
	var item_name_clean = item_name.strip_edges()
	if item_name_clean == "":
		return
	adventurer.consumables.append(item_name_clean)

func consume_item(adventurer: Adventurer, item_name: String) -> bool:
	if adventurer == null:
		return false
	var item_name_clean = item_name.strip_edges()
	if item_name_clean == "":
		return false
	if not adventurer.consumables.has(item_name_clean):
		return false
	var def = ITEM_DEFS.get(item_name_clean, {})
	if def.get("type", "") != "consumable":
		return false
	adventurer.consumables.erase(item_name_clean)
	var effect = str(def.get("effect", "")).strip_edges()
	if effect == "heal_minor_injury":
		heal_minor_injury(adventurer)
	return true

func return_adventurer_from_quest(adventurer: Adventurer) -> bool:
	if not on_quest.has(adventurer):
		return false
	on_quest.erase(adventurer)
	if deceased_adventurers.has(adventurer):
		notify_on_quest_changed()
		return true
	if not active_roster.has(adventurer):
		active_roster.append(adventurer)
	notify_active_roster_changed()
	notify_on_quest_changed()
	return true

func mark_adventurer_deceased(adventurer: Adventurer) -> void:
	if adventurer == null:
		return
	if active_roster.has(adventurer):
		active_roster.erase(adventurer)
	if waiting_for_departure.has(adventurer):
		waiting_for_departure.erase(adventurer)
	if on_quest.has(adventurer):
		on_quest.erase(adventurer)
	if not deceased_adventurers.has(adventurer):
		deceased_adventurers.append(adventurer)
	notify_active_roster_changed()
	notify_waiting_for_departure_changed()
	notify_on_quest_changed()

func mark_adventurer_quit(adventurer: Adventurer) -> void:
	if adventurer == null:
		return
	if active_roster.has(adventurer):
		active_roster.erase(adventurer)
	if waiting_for_departure.has(adventurer):
		waiting_for_departure.erase(adventurer)
	if on_quest.has(adventurer):
		on_quest.erase(adventurer)
	if not quit_adventurers.has(adventurer):
		quit_adventurers.append(adventurer)
	rejected_pool.append(adventurer)
	notify_active_roster_changed()
	notify_waiting_for_departure_changed()
	notify_on_quest_changed()

func move_adventurer_to_waiting(adventurer: Adventurer) -> bool:
	if not active_roster.has(adventurer):
		return false
	active_roster.erase(adventurer)
	if not waiting_for_departure.has(adventurer):
		waiting_for_departure.append(adventurer)
	notify_active_roster_changed()
	notify_waiting_for_departure_changed()
	return true

func move_adventurer_to_active(adventurer: Adventurer) -> bool:
	if not waiting_for_departure.has(adventurer):
		return false
	waiting_for_departure.erase(adventurer)
	if not active_roster.has(adventurer):
		active_roster.append(adventurer)
	notify_active_roster_changed()
	notify_waiting_for_departure_changed()
	return true

func move_adventurer_to_on_quest(adventurer: Adventurer) -> bool:
	if not waiting_for_departure.has(adventurer):
		return false
	waiting_for_departure.erase(adventurer)
	if not on_quest.has(adventurer):
		on_quest.append(adventurer)
	notify_waiting_for_departure_changed()
	notify_on_quest_changed()
	return true

func get_daily_caps_for_gr() -> Dictionary:
	var max_per_day = 5
	var max_total = 50
	match get_max_rank_for_gr():
		"C", "B":
			max_per_day = 6
			max_total = 75
		"A", "S":
			max_per_day = 10
			max_total = 100
		"SS", "SSS":
			max_per_day = 15
			max_total = 150
		_:
			max_per_day = 5
			max_total = 50
	return {
		"min_per_day": MIN_DAILY_SPAWNS,
		"max_per_day": max_per_day,
		"max_total": max_total
	}

func advance_time(delta: float) -> void:
	_day_elapsed += delta
	var day_advanced = false
	while _day_elapsed >= DAY_SECONDS:
		_day_elapsed -= DAY_SECONDS
		_advance_day()
		day_advanced = true
	if day_advanced:
		time_changed.emit(day, cycle, 0.0)
	else:
		_emit_time_changed()

func _emit_time_changed() -> void:
	var progress = 0.0
	if DAY_SECONDS > 0.0:
		progress = clamp(_day_elapsed / DAY_SECONDS, 0.0, 1.0)
	time_changed.emit(day, cycle, progress)

func _advance_day() -> void:
	day += 1
	if day > DAYS_PER_CYCLE:
		day = 1
		cycle += 1
		cycle_changed.emit(cycle)
		_apply_monthly_costs()
	day_changed.emit(day, cycle)

func _apply_monthly_costs() -> void:
	var total_retainer = 0
	for adventurer in active_roster:
		total_retainer += int(adventurer.retainer_fee)
	if total_retainer <= 0:
		return
	if gp <= 0:
		_show_game_over("Sorry, you've not met your quotas, so we're transitioning you out of employment at GILD. Best of luck out there.")
		return
	spend_gp(total_retainer)

func _show_game_over(message: String) -> void:
	var panel = get_tree().get_root().get_node_or_null("main/NotifPanel")
	if panel != null and panel.has_method("show_notification"):
		panel.show_notification(message, true)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_seed_messages()
	_schedule_unsent_delivery(3.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	advance_time(delta)
