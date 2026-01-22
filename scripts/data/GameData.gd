extends Node

signal gp_changed(new_gp: int)
signal recruitment_pool_changed(count: int)
signal settled_parties_changed()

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

var active_roster: Array[Adventurer] = []
var recruitment_pool: Array[Adventurer] = []
var rejected_pool: Array[Adventurer] = [] # Fired, Rejected, or Quit adventurers
var settled_parties: Array[SettledParty] = []
var gp: int = 1000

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
	set_gp(max(gp - amount, 0))

func add_gp(amount: int) -> void:
	set_gp(gp + amount)

func notify_recruitment_pool_changed() -> void:
	recruitment_pool_changed.emit(recruitment_pool.size())

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
