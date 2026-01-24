extends Panel

signal adventurer_selected(adventurer: Adventurer)

@export var card_scene: PackedScene
@onready var roster_list = $Roster
@onready var nav_container = $Nav
@onready var nav_left = $Nav/left
@onready var nav_right = $Nav/right
@onready var nav_page_active_template = $Nav/pg1
@onready var nav_page_inactive_template = $Nav/pg2

const PAGE_SIZE := 5

var current_page := 0
var page_buttons: Array[Button] = []
var _shown_position := Vector2.ZERO
var _hidden_position := Vector2.ZERO
var _is_animating := false

func _ready() -> void:
	z_as_relative = false
	z_index = 1000
	mouse_filter = Control.MOUSE_FILTER_STOP
	call_deferred("move_to_front")
	_setup_navigation()
	_cache_positions()
	_hide_instant()
	_render_page()
	_refresh_pagination()
	GameData.active_roster_changed.connect(_on_roster_changed)
	set_process_unhandled_input(true)

func _setup_navigation() -> void:
	nav_page_active_template.visible = false
	nav_page_inactive_template.visible = false
	$Nav/pg3.visible = false
	nav_container.z_as_relative = false
	nav_container.z_index = 100
	nav_container.mouse_filter = Control.MOUSE_FILTER_STOP
	nav_container.move_to_front()
	nav_left.pressed.connect(_go_previous_page)
	nav_right.pressed.connect(_go_next_page)
	nav_left.gui_input.connect(_on_nav_button_input.bind("left"))
	nav_right.gui_input.connect(_on_nav_button_input.bind("right"))

func _render_page() -> void:
	if roster_list == null:
		return
	for child in roster_list.get_children():
		child.queue_free()
	if card_scene == null:
		push_error("Guild card scene is not assigned.")
		return
	var start = current_page * PAGE_SIZE
	var end = min(start + PAGE_SIZE, GameData.active_roster.size())
	for i in range(start, end):
		var adventurer = GameData.active_roster[i]
		var card = card_scene.instantiate()
		roster_list.add_child(card)
		if card.has_method("setup"):
			card.setup(adventurer)
			_connect_selection(card, adventurer)
		else:
			push_error("Guild card scene is missing a setup() method.")

func _refresh_pagination() -> void:
	for button in page_buttons:
		button.queue_free()
	page_buttons.clear()

	var total_pages = _get_total_pages()
	nav_container.visible = GameData.active_roster.size() > PAGE_SIZE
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

func _get_total_pages() -> int:
	if GameData.active_roster.is_empty():
		return 0
	return int(ceil(float(GameData.active_roster.size()) / float(PAGE_SIZE)))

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

func _on_roster_changed(_count: int) -> void:
	_render_page()
	_refresh_pagination()

func _connect_selection(card: Control, adventurer: Adventurer) -> void:
	var selection_button = card.find_child("Selection", true, false)
	if selection_button is Button:
		selection_button.pressed.connect(_on_selection_pressed.bind(adventurer))
		return
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(_on_card_input.bind(adventurer))

func _on_selection_pressed(adventurer: Adventurer) -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	adventurer_selected.emit(adventurer)

func _on_card_input(event: InputEvent, adventurer: Adventurer) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if SoundManager != null and SoundManager.has_method("play_button_click"):
			SoundManager.play_button_click()
		adventurer_selected.emit(adventurer)

func show_with_slide() -> void:
	if _is_animating:
		return
	_is_animating = true
	visible = true
	call_deferred("move_to_front")
	position = _hidden_position
	var tween = create_tween()
	tween.tween_property(self, "position", _shown_position, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.finished.connect(func():
		_is_animating = false
	)

func hide_with_slide() -> void:
	if _is_animating:
		return
	_is_animating = true
	var tween = create_tween()
	tween.tween_property(self, "position", _hidden_position, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.finished.connect(func():
		visible = false
		_is_animating = false
	)

func _cache_positions() -> void:
	_shown_position = position
	_hidden_position = position + Vector2(size.x + 40.0, 0.0)

func _hide_instant() -> void:
	visible = false
	position = _hidden_position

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
