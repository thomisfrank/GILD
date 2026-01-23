extends Panel

@onready var message_label = $Message
@onready var ok_button = $Button

var _shown_position := Vector2.ZERO
var _hidden_position := Vector2.ZERO
var _hide_timer: SceneTreeTimer = null
var _tween: Tween = null
var _game_over := false
var _on_close: Callable = Callable()

func _ready() -> void:
	z_as_relative = false
	z_index = 2000
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shown_position = position
	_hidden_position = position + Vector2(size.x + 40.0, 0.0)
	visible = false
	if ok_button != null:
		ok_button.pressed.connect(_on_ok_pressed)

func show_notification(text: String, game_over: bool = false, on_close: Callable = Callable(), auto_hide: bool = true) -> void:
	_game_over = game_over
	_on_close = on_close
	if message_label != null:
		message_label.text = text
	if _hide_timer != null:
		_hide_timer = null
	if _tween != null:
		_tween.kill()
	_tween = null
	call_deferred("move_to_front")
	visible = true
	position = _hidden_position
	modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(self, "position", _shown_position, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(self, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if _game_over:
		get_tree().paused = true
	elif auto_hide:
		_hide_timer = get_tree().create_timer(3.5)
		_hide_timer.timeout.connect(func():
			_hide_now(false)
		)

func _on_ok_pressed() -> void:
	_hide_now(true)

func _hide_now(manual: bool) -> void:
	if not visible:
		return
	if _game_over:
		GameData.reset_game()
		get_tree().paused = false
		get_tree().reload_current_scene()
		return
	if manual and _on_close.is_valid():
		_on_close.call()
		_on_close = Callable()
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", _hidden_position, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(self, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.finished.connect(func():
		visible = false
	)
