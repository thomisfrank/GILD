extends Node

class_name Quests

const QUEST_RANK_CHALLENGE_SCORE := {
	"F": {"min": 10, "max": 35},
	"E": {"min": 36, "max": 70},
	"D": {"min": 71, "max": 110},
	"C": {"min": 111, "max": 160},
	"B": {"min": 161, "max": 255},
	"A": {"min": 266, "max": 310},
	"S": {"min": 311, "max": 450},
	"SS": {"min": 451, "max": 700},
	"SSS": {"min": 701, "max": 1000}
}

const QUEST_REWARDS := {
	"F": {
		"challenge_score": "9-35",
		"duration": "5-10m",
		"poor": "8-10gp",
		"average": "12-14",
		"well_off": "14-16",
		"wealthy": "16-20"
	},
	"E": {
		"challenge_score": "36-70",
		"duration": "10-30m",
		"poor": "8-10gp",
		"average": "12-14",
		"well_off": "14-16",
		"wealthy": "16-20"
	},
	"D": {
		"challenge_score": "71-110",
		"duration": "30-60m",
		"poor": "14-16",
		"average": "16-20",
		"well_off": "20-25",
		"wealthy": "25-30"
	},
	"C": {
		"challenge_score": "111-160",
		"duration": "2-4h",
		"poor": "20-25",
		"average": "25-30",
		"well_off": "30-35",
		"wealthy": "35-40"
	},
	"B": {
		"challenge_score": "161-225",
		"duration": "2-4h",
		"poor": "20-25",
		"average": "25-30",
		"well_off": "30-35",
		"wealthy": "35-40"
	},
	"A": {
		"challenge_score": "226-310",
		"duration": "8-12h",
		"poor": "45-50",
		"average": "55-60",
		"well_off": "65-70",
		"wealthy": "75-80"
	},
	"S": {
		"challenge_score": "311-450",
		"duration": "8-12h",
		"poor": "100-115",
		"average": "115-120",
		"well_off": "120-125",
		"wealthy": "125-150"
	},
	"SS": {
		"challenge_score": "451-700",
		"duration": "24-48h",
		"poor": "200-215",
		"average": "215-220",
		"well_off": "220-225",
		"wealthy": "225-250"
	},
	"SSS": {
		"challenge_score": "701-1000+",
		"duration": "48h",
		"poor": "300-325",
		"average": "325-350",
		"well_off": "350-375",
		"wealthy": "375-400"
	}
}

const CLIENT_WEALTH_TYPES := ["Poor", "Average", "Well Off", "Wealthy"]
const CLIENT_HONESTY_CHANCES := {
	"Liar": 50,
	"Dishonest": 25,
	"Shady": 15,
	"Upstanding": 0
}

const CHALLENGE_SCORE_BASE := {"min": 10, "max": 100}
const QUEST_TYPE_VALUES := {
	"Combat": {"min": 20, "max": 100},
	"Escort": {"min": 5, "max": 100},
	"Collection": {"min": 5, "max": 50},
	"Investigation": {"min": 10, "max": 60},
	"Exploration": {"min": 5, "max": 25},
	"Delivery": {"min": 5, "max": 45},
	"Diplomacy": {"min": 20, "max": 75},
	"Sabotage": {"min": 45, "max": 100},
	"Disaster Response": {"min": 50, "max": 100},
	"Spying": {"min": 45, "max": 90}
}

const DIFFICULTY_MODIFIER_PROBABILITY := 45
const DIFFICULTY_MODIFIER_LIMITS := {
	"F-D": 1,
	"C-A": 2,
	"S-SSS": 3
}
const DIFFICULTY_MODIFIER_PROBABILITY_HIGH := 55

const SKILL_SIZE_MULTIPLIERS := {
	"Small": 0.5,
	"Big": 1.5,
	"Large": 4.0
}

const EFFORT_RANGE := {"min": 2, "max": 40}
const SYNERGY_BASELINE_RANGE := {"min": 1, "max": 45}

const SUCCESS_OUTCOMES := [
	{
		"range": "90-100",
		"label": "Critical Success",
		"result": "Full reward, +High Reputation, and an Item."
	},
	{
		"range": "70-89",
		"label": "Success",
		"result": "Full reward, +Standard Reputation."
	},
	{
		"range": "50-69",
		"label": "Passable",
		"result": "50% chance to receive 50% reward; 50% chance for 0 reward. 25% chance of Injury per party member."
	},
	{
		"range": "30-49",
		"label": "Failure",
		"result": "0 reward, -Reputation. 30% chance of Injury per party member."
	},
	{
		"range": "0-29",
		"label": "Critical Failure",
		"result": "Client charges 50% of the reward as a recoup fee. 1 guaranteed Injury; others have 45% chance. 5% chance of quitting; 1% chance of death."
	}
]

const INJURY_RECOVERY := {
	"Minor": "Unavailable for 1 quest.",
	"Major": "Unavailable for 2 quests.",
	"Life-Threatening": "Unavailable for 4 quests."
}

const CLIENT_NAMES := ["Arujhan", "Tsekho", "N'valori", "Heshraya", "Kumariq"]

const SYNERGY_DESC_FRAGMENTS := {
	"Cheerful": "bright",
	"Irritable": "dark",
	"Melancholic": "quiet",
	"Calm": "serious"
}

const SYNERGY_JOB_FRAGMENTS := {
	"Distant": "soldier",
	"Inflexible": "locksmith",
	"Cooperative": "brewer",
	"Supportive": "baker"
}

const MOTIVATION_WEATHER := {
	"Fame": "Sunny",
	"Greed": "Raining",
	"Ego": "Cloudy",
	"Benevolence": "Clear"
}

const QUEST_FRAGMENTS := [
	{"text": "Cull goblins", "type": "Combat", "good": "You culled the goblins", "bad": "That was unfortunate"},
	{"text": "Defend the Merchant's Cart", "type": "Combat", "good": "The Merchant made it though", "bad": "This is going to be costly"},
	{"text": "Take [Client Name] to the forest", "type": "Escort", "good": "[Client's Name] is safely in the forest", "bad": "Didn't quite make it..."},
	{"text": "Lead the monster herd to the river", "type": "Escort", "good": "They're drinking water", "bad": "I suppose that was a lot"},
	{"text": "Collect [#] harpy's feathers", "type": "Collection", "good": "They're all accounted for, good work", "bad": "We were expecting more"},
	{"text": "Bring [Client's name] herbs from the Black Garden", "type": "Collection", "good": "These are the ones", "bad": "This is not good enough"},
	{"text": "Find out why the Upper District is falling ill", "type": "Investigation", "good": "The Guild will have to work with city on the rest", "bad": "Unbelievable"},
	{"text": "Track the origin of the rumors surrounding the Great Smith", "type": "Investigation", "good": "None of our business anyways", "bad": "That was pointless..."},
	{"text": "Learn what you can of the mysterious tower in the west", "type": "Exploration", "good": "Fascinating, we must learn more", "bad": "That's all you could find?"},
	{"text": "Chart an Open Dungeon", "type": "Exploration", "good": "Seems to be much the same as they normally are", "bad": "Will have to redo this"},
	{"text": "Deliver the parcel to the neighboring village", "type": "Delivery", "good": "Package received", "bad": "What happened?"},
	{"text": "See that [Client Name]'s Magic Item is handed to them in one piece", "type": "Delivery", "good": "Its beautiful", "bad": "Yikes"},
	{"text": "Attend the Adventurer's Ball in the Elven Lands this year", "type": "Diplomacy", "good": "That was a lot of fruit and vegetables", "bad": "Let's just hope this isn't seen as an international incident"},
	{"text": "Train the allied nations Adventurers", "type": "Diplomacy", "good": "A+", "bad": "EMBARRASSING"},
	{"text": "Seduce the rival nations soldiers", "type": "Sabotage", "good": "They missed their presentation. Losers", "bad": "Oof...Are you going to be okay?"},
	{"text": "Burn the cargo before it reaches the city", "type": "Sabotage", "good": "It's a shame, but it had to be done", "bad": "There is no record of the mission you are speaking of"},
	{"text": "Hand out food in the town square", "type": "Disaster Response", "good": "Everyone was able to a nice break", "bad": "At least you tried"},
	{"text": "Repair the homes", "type": "Disaster Response", "good": "The people are so grateful", "bad": "I think they were better off before"},
	{"text": "Discover the routine of the Councilman", "type": "Spying", "good": "Quite the lazy, I see", "bad": "Things are going to get complicated now"},
	{"text": "Listen to the secret meeting", "type": "Spying", "good": "OMG, no WAY", "bad": "Nothing else?"}
]

const REQUEST_FRAGMENTS := [
	"Needs you to",
	"Is asking for you to",
	"Wants you to",
	"Would like if you were to"
]

const LOCATIONS := ["Markahsh", "Bunny Hell Zone", "Golden County", "Ettaatia", "Graze"]

const QUEST_DESCRIPTION_FORMAT := "[ClientName], a [Desc Fragment] [Job Fragment] [request fragment] [Quest Fragment] in [Location]."

const DIFFICULTY_MODIFIER_EVENTS := [
	{
		"size": "Big",
		"reward": "20GP",
		"success": "Child's play",
		"failure": "Sending back up!",
		"gp_bonus": 40,
		"description": "Your party has stumbled into a monster's den"
	},
	{
		"size": "Big",
		"reward": "Consumable Item: The Will of Man [Caster - Big]",
		"success": "Hazard of the gig",
		"failure": "The guild is planning a rescue mission",
		"gp_bonus": 40,
		"description": "Your party was trapped in a mirror dimension"
	}
]

static func calculate_challenge_score(base_difficulty: float, quest_type_value: float, synergy_baseline: float, effort: float, difficulty_modifier: float) -> float:
	return (base_difficulty + quest_type_value + synergy_baseline + effort) * difficulty_modifier

static func calculate_success_chance(party_power: float, challenge_score: float) -> float:
	var total = party_power + challenge_score
	if total <= 0.0:
		return 0.0
	var ratio = party_power / total
	var alpha = 0.32
	return 100.0 * pow(ratio, alpha)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
