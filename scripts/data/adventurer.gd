extends Node

class_name Adventurer

var adventurer_name = "name"
var surname = "surname"
var title = "title"
var class_type = "class"
var rank = "rank"
var level = "level"
var personality = "personality"
var style = "style"
var motivation = "motivation"
var skill_one = "Skill_Item_Label"
var skill_two = "Skill_Item_Label2"
var skill_one_size = ""
var skill_two_size = ""
var quests_completed = 0
var quests_completed_since_level = 0
var body_index = 0
var shirt_index = 0
var hair_index = 0
var palette_index = 0
var retainer_fee = "retainer_fee"
var recruitment_fee = "recruitment_fee"
var injury_type := ""
var injury_quests_remaining := 0
var equipped_items: Array[String] = []
var consumables: Array[String] = []
var happiness := "Happy"
var _matched_quest_count := 0
var _mismatched_quest_count := 0
var has_quit := false

const CLASS_TYPES := ["Warrior", "Ranger", "Sneak", "Caster"]
const LEVEL_MIN := 1
const LEVEL_MAX := 50
const BODY_VARIANTS := 3
const SHIRT_VARIANTS := 6
const HAIR_VARIANTS := 5
const PALETTE_VARIANTS := 3
const ADVENTURER_NAMES := ["Yoniq", "Billy", "Sam", "Ash"]
const ADVENTURER_SURNAMES := ["Shortwood", "Wandwaver", "Stronghand", "Black"]
const ADVENTURER_TITLES := [", The Brave", "Protector", ", The Loner", ", The Friendly"]
const PERSONALITY_TYPES := ["Cheerful", "Irritable", "Melancholic", "Calm"]
const STYLE_TYPES := ["Distant", "Inflexible", "Cooperative", "Supportive", "Coordinating"]
const MOTIVATION_TYPES := ["Fame", "Greed", "Ego", "Benevolence"]
const HAPPINESS_ORDER := ["Burnt Out", "Upset", "Happy", "Ecstatic"]
const CLASS_SKILLS := {
	"Warrior": [
		{"name": "Skyward Thrust", "size": "Small"},
		{"name": "Heaven's Shield", "size": "Big"},
		{"name": "Maker's Point", "size": "Large"}
	],
	"Ranger": [
		{"name": "Double Shot", "size": "Small"},
		{"name": "Arcane Arrow", "size": "Big"},
		{"name": "Explosion Bolt", "size": "Large"}
	],
	"Sneak": [
		{"name": "Mistrunning", "size": "Small"},
		{"name": "Behind You!", "size": "Big"},
		{"name": "Glint of Steel", "size": "Large"}
	],
	"Caster": [
		{"name": "Magic Bullet", "size": "Small"},
		{"name": "Salamander", "size": "Big"},
		{"name": "Rain of Healing", "size": "Large"}
	]
}

const RETAINER_RANK_GP_RANGES := {
	"F": {"min": 50, "max": 50},
	"E": {"min": 50, "max": 100},
	"D": {"min": 100, "max": 100},
	"C": {"min": 150, "max": 150},
	"B": {"min": 300, "max": 300},
	"A": {"min": 500, "max": 500},
	"S": {"min": 750, "max": 750},
	"SS": {"min": 1000, "max": 1000},
	"SSS": {"min": 2500, "max": 2500}
}
const LEVEL_RANK_THRESHOLDS := [
	{"min": 41, "rank": "SSS"},
	{"min": 36, "rank": "SS"},
	{"min": 31, "rank": "S"},
	{"min": 26, "rank": "A"},
	{"min": 21, "rank": "B"},
	{"min": 16, "rank": "C"},
	{"min": 11, "rank": "D"},
	{"min": 6, "rank": "E"},
	{"min": 1, "rank": "F"}
]

func record_quest_completed() -> void:
	quests_completed += 1
	quests_completed_since_level += 1
	var threshold = _get_level_up_threshold(int(level))
	if threshold <= 0:
		return
	if quests_completed_since_level >= threshold:
		level = min(int(level) + 1, LEVEL_MAX)
		quests_completed_since_level = 0
		_update_rank_for_level()

func record_motivation_match(is_match: bool) -> void:
	if is_match:
		_matched_quest_count += 1
		if _matched_quest_count >= 3:
			_shift_happiness(1)
			_matched_quest_count = 0
			_mismatched_quest_count = 0
	else:
		if happiness == "Burnt Out":
			has_quit = true
			return
		_mismatched_quest_count += 1
		if _mismatched_quest_count >= 5:
			_shift_happiness(-1)
			_mismatched_quest_count = 0
			_matched_quest_count = 0

func get_happiness_modifier() -> int:
	match happiness:
		"Ecstatic":
			return 5
		"Upset":
			return -5
		"Burnt Out":
			return -10
		_:
			return 0

func _shift_happiness(direction: int) -> void:
	var current_index = HAPPINESS_ORDER.find(happiness)
	if current_index == -1:
		current_index = HAPPINESS_ORDER.find("Happy")
	var next_index = clamp(current_index + direction, 0, HAPPINESS_ORDER.size() - 1)
	happiness = HAPPINESS_ORDER[next_index]

func _get_level_up_threshold(current_level: int) -> int:
	if current_level <= 5:
		return 3
	if current_level <= 39:
		return 5
	return 8

func _update_rank_for_level() -> void:
	var current_level = int(level)
	for entry in LEVEL_RANK_THRESHOLDS:
		if current_level >= int(entry["min"]):
			rank = str(entry["rank"])
			return

func calculate_retainer_fee() -> int:
	var range_data = RETAINER_RANK_GP_RANGES.get(rank, {"min": 0, "max": 0})
	var min_value = int(range_data.get("min", 0))
	var max_value = int(range_data.get("max", 0))
	if max_value <= min_value:
		return min_value
	return randi_range(min_value, max_value)

func get_retainer_fee() -> int:
	return calculate_retainer_fee()

func calculate_recruitment_fee() -> int:
	return int(round(calculate_retainer_fee() * 0.5))

func get_recruitment_fee() -> int:
	return calculate_recruitment_fee()



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_update_rank_for_level()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
