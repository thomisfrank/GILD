extends Panel

@onready var message_label = $Message
@onready var ok_button = $Button

var _shown_position := Vector2.ZERO
var _hidden_position := Vector2.ZERO
var _hide_timer: SceneTreeTimer = null
var _tween: Tween = null
var _game_over := false
var _on_close: Callable = Callable()
var _notification_queue: Array[Dictionary] = []
var _last_recruitment_count := 0
var _last_request_count := 0
var _last_unread_message_count := 0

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
	if GameData != null:
		_last_recruitment_count = GameData.recruitment_pool.size()
		_last_request_count = GameData.quest_requests.size()
		_last_unread_message_count = GameData.messages_unread.size()
		GameData.recruitment_pool_changed.connect(_on_recruitment_pool_changed)
		GameData.quest_requests_changed.connect(_on_quest_requests_changed)
		GameData.messages_changed.connect(_on_messages_changed)

func show_notification(text: String, game_over: bool = false, on_close: Callable = Callable(), auto_hide: bool = true) -> void:
	if game_over:
		_notification_queue.clear()
		_show_notification_now(text, game_over, on_close, auto_hide)
		return
	if visible:
		_notification_queue.append({
			"text": text,
			"game_over": game_over,
			"on_close": on_close,
			"auto_hide": auto_hide
		})
		return
	_show_notification_now(text, game_over, on_close, auto_hide)

func _show_notification_now(text: String, game_over: bool, on_close: Callable, auto_hide: bool) -> void:
	_game_over = game_over
	_on_close = on_close
	if message_label != null:
		message_label.text = text
	if SoundManager != null and SoundManager.has_method("play_new_notification"):
		SoundManager.play_new_notification()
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
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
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
		_show_next_notification()
	)

func _show_next_notification() -> void:
	if _notification_queue.is_empty():
		return
	var next = _notification_queue.pop_at(0)
	_show_notification_now(
		next.get("text", ""),
		bool(next.get("game_over", false)),
		next.get("on_close", Callable()),
		bool(next.get("auto_hide", true))
	)

func _on_recruitment_pool_changed(count: int) -> void:
	if count > _last_recruitment_count:
		var delta = count - _last_recruitment_count
		show_notification(_format_count_message(delta, "New applicant available.", "New applicants available (%d)."))
	_last_recruitment_count = count

func _on_quest_requests_changed() -> void:
	var count = GameData.quest_requests.size()
	if count > _last_request_count:
		var delta = count - _last_request_count
		show_notification(_format_count_message(delta, "New quest request received.", "New quest requests received (%d)."))
	_last_request_count = count

func _on_messages_changed() -> void:
	var count = GameData.messages_unread.size()
	if count > _last_unread_message_count:
		var delta = count - _last_unread_message_count
		show_notification(
			_format_count_message(delta, "New message received.", "New messages received (%d)."),
			false,
			Callable(self, "_open_inbox"),
			true
		)
	_last_unread_message_count = count

func _format_count_message(delta: int, singular: String, plural: String) -> String:
	if delta <= 1:
		return singular
	return plural.replace("%d", str(delta))

func _open_inbox() -> void:
	var side_panel = get_tree().get_root().get_node_or_null("main/SidePanel")
	if side_panel != null and side_panel.has_method("open_inbox"):
		side_panel.open_inbox()
