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
var retainer_fee = "retainer_fee"
var recruitment_fee = "recruitment_fee"

const CLASS_TYPES := ["Warrior", "Ranger", "Sneak", "Caster"]
const LEVEL_MIN := 1
const LEVEL_MAX := 50
const ADVENTURER_NAMES := ["Yoniq", "Billy", "Sam", "Ash"]
const ADVENTURER_SURNAMES := ["Shortwood", "Wandwaver", "Stronghand", "Black"]
const ADVENTURER_TITLES := [", The Brave", "Protector", ", The Loner", ", The Friendly"]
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

const RANK_POWER_VALUES := {
	"F": 10,
	"E": 20,
	"D": 30,
	"C": 40,
	"B": 55,
	"A": 70,
	"S": 85,
	"SS": 100,
	"SSS": 120
}

const LEVEL_TIER_BONUSES := [
	{"min": 1, "max": 10, "bonus": 15},
	{"min": 11, "max": 20, "bonus": 10},
	{"min": 21, "max": 30, "bonus": 15},
	{"min": 31, "max": 40, "bonus": 20},
	{"min": 41, "max": 50, "bonus": 25}
]

const PERSONALITY_POWER_VALUES := {
	"Cheerful": 1,
	"Irritable": 2,
	"Melancholic": 3,
	"Calm": 4
}

const STYLE_POWER_VALUES := {
	"Distant": 1,
	"Inflexible": 2,
	"Cooperative": 3,
	"Supportive": 4,
	"Coordinating": 5
}

const MOTIVATION_POWER_VALUES := {
	"Fame": 1,
	"Greed": 2,
	"Ego": 3,
	"Benevolence": 4
}

const SKILL_IMPACT_MULTIPLIERS := {
	"Small": 0.5,
	"Big": 1.5,
	"Large": 4.0
}

const RETAINER_SKILL_GP_VALUES := {
	"Small": 2,
	"Big": 4,
	"Large": 6
}

const RETAINER_RANK_GP_VALUES := {
	"F": 2,
	"E": 4,
	"D": 6,
	"C": 8,
	"B": 10,
	"A": 12,
	"S": 16,
	"SS": 18,
	"SSS": 20
}

const RETAINER_LEVEL_TIER_GP_VALUES := [ #Adding to adventurer power
	{"min": 1, "max": 10, "gp": 2},
	{"min": 11, "max": 20, "gp": 4},
	{"min": 21, "max": 30, "gp": 6},
	{"min": 31, "max": 40, "gp": 8},
	{"min": 41, "max": 50, "gp": 10}
]

const RETAINER_PERSONALITY_GP_VALUES := {
	"Cheerful": 2,
	"Irritable": 4,
	"Melancholic": 6,
	"Calm": 8
}

const RETAINER_STYLE_GP_VALUES := {
	"Distant": 2,
	"Inflexible": 4,
	"Cooperative": 6,
	"Supportive": 8,
	"Coordinating": 10
}

const RETAINER_MOTIVATION_GP_VALUES := {
	"Fame": 8,
	"Greed": 6,
	"Ego": 4,
	"Benevolence": 2
}

func calculate_adventurer_power() -> int:
	var rank_value = RANK_POWER_VALUES.get(rank, 0)
	var level_value = int(level)
	return rank_value + (2 * level_value)

func calculate_retainer_fee(applicable_skills: Array[String]) -> int:
	var rank_value = RETAINER_RANK_GP_VALUES.get(rank, 0)
	var level_value = _get_level_tier_value(RETAINER_LEVEL_TIER_GP_VALUES, int(level))
	var personality_value = RETAINER_PERSONALITY_GP_VALUES.get(personality, 0)
	var style_value = RETAINER_STYLE_GP_VALUES.get(style, 0)
	var motivation_value = RETAINER_MOTIVATION_GP_VALUES.get(motivation, 0)
	var skills_value = _sum_skill_values(applicable_skills, RETAINER_SKILL_GP_VALUES)
	var base = rank_value + skills_value + level_value + style_value + personality_value + motivation_value
	var raw_value = int(round(base * randf_range(0.95, 1.05)))
	return _round_gp_to_nearest_5(raw_value)

func get_retainer_fee(applicable_skills: Array[String]) -> int:
	return calculate_retainer_fee(applicable_skills)

func calculate_recruitment_fee(applicable_skills: Array[String]) -> int:
	return int(round(calculate_retainer_fee(applicable_skills) * 0.5))

func get_recruitment_fee(applicable_skills: Array[String]) -> int:
	return calculate_recruitment_fee(applicable_skills)

func _get_level_tier_value(tiers: Array, value: int) -> int:
	for tier in tiers:
		if value >= tier["min"] and value <= tier["max"]:
			return int(tier.get("gp", tier.get("bonus", 0)))
	return 0

func _sum_skill_values(skills: Array[String], table: Dictionary) -> int:
	var total = 0
	for skill_size in skills:
		total += int(table.get(skill_size, 0))
	return total

func _round_gp_to_nearest_5(value: int) -> int:
	return int(round(float(value) / 5.0) * 5.0)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
