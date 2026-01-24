extends Panel

@onready var _panels := {
	"Dashboard": get_parent().get_node_or_null("Dashboard") as CanvasItem,
	"Quests": get_parent().get_node_or_null("Quests") as CanvasItem,
	"Adventurers": get_parent().get_node_or_null("Adventurers") as CanvasItem,
	"Inbox": get_parent().get_node_or_null("Inbox") as CanvasItem,
}

@onready var _buttons := {
	"Dashboard": $MenuList/ListItem_Dashboard,
	"Quests": $MenuList/ListItem_Quests,
	"Adventurers": $MenuList/ListItem_Adventurers,
	"Index": $MenuList/ListItem_Index,
	"Options": $MenuList/ListItem_Options,
	"Inbox": $Inbox,
}
@onready var _budget_button = $Header/BudgetButton
@onready var _reputation_button = $Header/ReputationButton
@onready var _calendar_button = $Header/CalendarButton
@onready var _hour_label = $HourLabel
@onready var _spending_label = $SpendingLabel
@onready var _gaining_label = $GainingLabel

var _displayed_gp := 0
var _gp_tween: Tween
var _spend_tween: Tween
var _gain_tween: Tween
var _pending_gp_target := -1
var _is_spending_animation := false
var _spend_start_position := Vector2.ZERO
var _gain_start_position := Vector2.ZERO
@onready var _applicant_badge = get_node_or_null("MenuList/ListItem_Adventurers/ApplicantCount")
@onready var _applicant_count_label = get_node_or_null("MenuList/ListItem_Adventurers/ApplicantCount/CountLabel")
@onready var _inbox_notif = get_node_or_null("Inbox/Notif")
var _last_gr := -1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for nav_name in _buttons.keys():
		var button: Button = _buttons[nav_name]
		button.toggle_mode = true
		button.pressed.connect(_on_nav_pressed.bind(nav_name))
		if not _panels.has(nav_name) or _panels[nav_name] == null:
			button.disabled = true

	var initial_name := ""
	for nav_name in ["Dashboard", "Quests", "Adventurers"]:
		if _panels.has(nav_name) and _panels[nav_name] != null:
			initial_name = nav_name
			break

	if initial_name != "":
		_activate_nav(initial_name)

	_displayed_gp = GameData.gp
	_last_gr = GameData.gr
	_update_budget(GameData.gp)
	GameData.gp_changed.connect(_update_budget)
	GameData.gp_spent.connect(_on_gp_spent)
	GameData.gp_gained.connect(_on_gp_gained)
	_update_reputation(GameData.gr)
	GameData.gr_changed.connect(_update_reputation)
	_update_calendar(GameData.day, GameData.cycle)
	GameData.day_changed.connect(_update_calendar)
	_update_hour_label(GameData.day, GameData.cycle, 0.0)
	GameData.time_changed.connect(_update_hour_label)
	_update_applicant_count(GameData.recruitment_pool.size())
	GameData.recruitment_pool_changed.connect(_update_applicant_count)
	_update_inbox_notif()
	GameData.messages_changed.connect(_update_inbox_notif)

func _update_budget(value: int) -> void:
	if _budget_button != null:
		if _is_spending_animation and value == _pending_gp_target:
			return
		_animate_budget_to(value, 0.0)

func _update_reputation(value: int) -> void:
	if _reputation_button != null:
		_reputation_button.text = "%s | %d" % [GameData.get_max_rank_for_gr(), value]
	if _last_gr != -1 and value != _last_gr:
		if SoundManager != null and SoundManager.has_method("play_reputation"):
			SoundManager.play_reputation()
	_last_gr = value

func _update_calendar(day: int, cycle: int) -> void:
	if _calendar_button != null:
		_calendar_button.text = "Cycle %02d | Day %02d" % [cycle, day]

func _update_hour_label(_day: int, _cycle: int, day_progress: float) -> void:
	if _hour_label == null:
		return
	var total_minutes = int(floor(day_progress * 24.0 * 60.0))
	if total_minutes >= 1440:
		total_minutes = 1439
	var hour24 = int(total_minutes / 60.0)
	var minute = total_minutes % 60
	var am_pm = "AM" if hour24 < 12 else "PM"
	var hour12 = hour24 % 12
	if hour12 == 0:
		hour12 = 12
	_hour_label.text = "%d:%02d %s" % [hour12, minute, am_pm]

func _on_gp_spent(amount: int, new_gp: int) -> void:
	_pending_gp_target = new_gp
	_is_spending_animation = true
	_animate_spending_label(amount)
	_animate_budget_to(new_gp, 0.2)
	if SoundManager != null and SoundManager.has_method("play_gold_pieces"):
		SoundManager.play_gold_pieces()

func _animate_budget_to(target: int, delay: float) -> void:
	if _budget_button == null:
		return
	if _gp_tween != null:
		_gp_tween.kill()
	var start_value = _displayed_gp
	_gp_tween = create_tween()
	if delay > 0.0:
		_gp_tween.tween_interval(delay)
	_gp_tween.tween_method(func(value: float):
		_displayed_gp = int(round(value))
		_budget_button.text = str(_displayed_gp)
	, start_value, target, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_gp_tween.finished.connect(func():
		if _pending_gp_target == target:
			_is_spending_animation = false
	)

func _animate_spending_label(amount: int) -> void:
	if _spending_label == null:
		return
	if _spend_tween != null:
		_spend_tween.kill()
	if _spend_start_position == Vector2.ZERO:
		_spend_start_position = _spending_label.position
	_spending_label.text = "-%d" % amount
	_spending_label.visible = true
	_spending_label.modulate.a = 1.0
	_spending_label.position = _spend_start_position
	var end_position = _spend_start_position + Vector2(0.0, 24.0)
	_spend_tween = create_tween()
	_spend_tween.tween_property(_spending_label, "position", end_position, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_spend_tween.parallel().tween_property(_spending_label, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_spend_tween.finished.connect(func():
		_spending_label.visible = false
		_spending_label.position = _spend_start_position
		_spending_label.modulate.a = 1.0
	)

func _on_gp_gained(amount: int, new_gp: int) -> void:
	_pending_gp_target = new_gp
	_is_spending_animation = false
	_animate_gaining_label(amount)
	_animate_budget_to(new_gp, 0.2)
	if SoundManager != null and SoundManager.has_method("play_gold_pieces"):
		SoundManager.play_gold_pieces()

func _animate_gaining_label(amount: int) -> void:
	if _gaining_label == null:
		return
	if _gain_tween != null:
		_gain_tween.kill()
	if _gain_start_position == Vector2.ZERO:
		_gain_start_position = _gaining_label.position
	_gaining_label.text = "+%d" % amount
	_gaining_label.visible = true
	_gaining_label.modulate.a = 1.0
	_gaining_label.position = _gain_start_position
	var end_position = _gain_start_position + Vector2(0.0, -24.0)
	_gain_tween = create_tween()
	_gain_tween.tween_property(_gaining_label, "position", end_position, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_gain_tween.parallel().tween_property(_gaining_label, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_gain_tween.finished.connect(func():
		_gaining_label.visible = false
		_gaining_label.position = _gain_start_position
		_gaining_label.modulate.a = 1.0
	)

func _update_applicant_count(count: int) -> void:
	if _applicant_badge == null or _applicant_count_label == null:
		return
	_applicant_badge.visible = count > 0
	_applicant_count_label.text = str(count)

func _update_inbox_notif() -> void:
	if _inbox_notif == null:
		return
	_inbox_notif.visible = GameData.messages_unread.size() > 0


func _on_nav_pressed(nav_name: String) -> void:
	if not _panels.has(nav_name) or _panels[nav_name] == null:
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_activate_nav(nav_name)


func _activate_nav(nav_name: String) -> void:
	for panel_name in _panels.keys():
		var panel: CanvasItem = _panels[panel_name]
		if panel != null:
			panel.visible = panel_name == nav_name
	for button_name in _buttons.keys():
		var button: Button = _buttons[button_name]
		if button != null:
			button.set_pressed_no_signal(button_name == nav_name)

func open_inbox() -> void:
	if _panels.has("Inbox") and _panels["Inbox"] != null:
		if SoundManager != null and SoundManager.has_method("play_new_inbox"):
			SoundManager.play_new_inbox()
		_activate_nav("Inbox")

func open_quests() -> void:
	if _panels.has("Quests") and _panels["Quests"] != null:
		_activate_nav("Quests")

func open_adventurers() -> void:
	if _panels.has("Adventurers") and _panels["Adventurers"] != null:
		_activate_nav("Adventurers")
