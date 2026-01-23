extends Panel

@onready var body_slots: Array[CanvasItem] = [
	$body_slot,
	$body_slot2,
	$body_slot3,
]
@onready var shirt_slots: Array[CanvasItem] = [
	$shirt_slot,
	$shirt_slot2,
	$shirt_slot3,
	$shirt_slot4,
	$shirt_slot5,
	$shirt_slot6,
]
@onready var hair_slots: Array[CanvasItem] = [
	$hair_slot1,
	$hair_slot2,
	$hair_slot3,
	$hair_slot4,
	$hair_slot5,
]
@onready var _rng := RandomNumberGenerator.new()
var _appearance := {}

const _PALETTES := [
	{
		"deep": Color(0.04, 0.06, 0.18),
		"mid": Color(0.10, 0.18, 0.42),
		"high": Color(0.14, 0.28, 0.70),
	},
	{
		"deep": Color(0.10, 0.05, 0.18),
		"mid": Color(0.28, 0.14, 0.44),
		"high": Color(0.55, 0.26, 0.70),
	},
	{
		"deep": Color(0.02, 0.10, 0.12),
		"mid": Color(0.04, 0.24, 0.28),
		"high": Color(0.06, 0.42, 0.46),
	},
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_rng.randomize()
	_make_material_unique()
	if _appearance.is_empty():
		_reveal_one_per_slot()
		_apply_random_palette()
	else:
		_apply_appearance(_appearance)

func _reveal_one_per_slot() -> void:
	_set_random_visible(body_slots)
	_set_random_visible(shirt_slots)
	_set_random_visible(hair_slots)

func apply_appearance(appearance: Dictionary) -> void:
	_appearance = appearance
	_make_material_unique()
	_apply_appearance(_appearance)

func _apply_appearance(appearance: Dictionary) -> void:
	_set_visible_index(body_slots, int(appearance.get("body_index", 0)))
	_set_visible_index(shirt_slots, int(appearance.get("shirt_index", 0)))
	_set_visible_index(hair_slots, int(appearance.get("hair_index", 0)))
	_apply_palette_index(int(appearance.get("palette_index", 0)))

func _set_random_visible(slots: Array[CanvasItem]) -> void:
	if slots.is_empty():
		return
	for slot in slots:
		slot.visible = false
	var index = _rng.randi_range(0, slots.size() - 1)
	slots[index].visible = true

func _set_visible_index(slots: Array[CanvasItem], index: int) -> void:
	if slots.is_empty():
		return
	for slot in slots:
		slot.visible = false
	var clamped_index = clamp(index, 0, slots.size() - 1)
	slots[clamped_index].visible = true

func _apply_random_palette() -> void:
	var shader_material := material as ShaderMaterial
	if shader_material == null:
		return
	if _PALETTES.is_empty():
		return
	var palette = _PALETTES[_rng.randi_range(0, _PALETTES.size() - 1)]
	shader_material.set_shader_parameter("color_deep", palette["deep"])
	shader_material.set_shader_parameter("color_mid", palette["mid"])
	shader_material.set_shader_parameter("color_high", palette["high"])

func _apply_palette_index(index: int) -> void:
	var shader_material := material as ShaderMaterial
	if shader_material == null:
		return
	if _PALETTES.is_empty():
		return
	var clamped_index = clamp(index, 0, _PALETTES.size() - 1)
	var palette = _PALETTES[clamped_index]
	shader_material.set_shader_parameter("color_deep", palette["deep"])
	shader_material.set_shader_parameter("color_mid", palette["mid"])
	shader_material.set_shader_parameter("color_high", palette["high"])

func _make_material_unique() -> void:
	var shader_material := material as ShaderMaterial
	if shader_material == null:
		return
	if shader_material.resource_local_to_scene:
		return
	material = shader_material.duplicate()
	material.resource_local_to_scene = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
