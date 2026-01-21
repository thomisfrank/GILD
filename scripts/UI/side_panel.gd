extends Panel

@onready var _panels := {
	"Dashboard": get_parent().get_node_or_null("Dashboard") as CanvasItem,
	"Adventurers": get_parent().get_node_or_null("Adventurers") as CanvasItem,
}

@onready var _buttons := {
	"Dashboard": $MenuList/ListItem_Dashboard,
	"Quests": $MenuList/ListItem_Quests,
	"Adventurers": $MenuList/ListItem_Adventurers,
	"Index": $MenuList/ListItem_Index,
	"Options": $MenuList/ListItem_Options,
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for nav_name in _buttons.keys():
		var button: Button = _buttons[nav_name]
		button.toggle_mode = true
		button.pressed.connect(_on_nav_pressed.bind(nav_name))
		if not _panels.has(nav_name) or _panels[nav_name] == null:
			button.disabled = true

	var initial_name := ""
	for nav_name in ["Dashboard", "Adventurers"]:
		if _panels.has(nav_name) and _panels[nav_name] != null:
			initial_name = nav_name
			break

	if initial_name != "":
		_activate_nav(initial_name)


func _on_nav_pressed(nav_name: String) -> void:
	if not _panels.has(nav_name) or _panels[nav_name] == null:
		return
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
