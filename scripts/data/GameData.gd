extends Node

signal gp_changed(new_gp: int)
signal recruitment_pool_changed(count: int)

var active_roster: Array[Adventurer] = []
var recruitment_pool: Array[Adventurer] = []
var rejected_pool: Array[Adventurer] = [] # Fired, Rejected, or Quit adventurers
var gp: int = 1000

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
