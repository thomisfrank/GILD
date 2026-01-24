extends Panel

const ITEMS_PER_PAGE := 6

enum MessageState { UNREAD, READ }

@export var default_message_state: MessageState = MessageState.UNREAD
@export var default_message_selected := false

@onready var messages_container: VBoxContainer = $"InboxPanel/Messages"
@onready var nav_container: HBoxContainer = $"InboxPanel/Nav"
@onready var left_button: Button = $"InboxPanel/Nav/left"
@onready var right_button: Button = $"InboxPanel/Nav/right"
@onready var page_buttons: Array[Button] = [
	$"InboxPanel/Nav/pg1",
	$"InboxPanel/Nav/pg2",
	$"InboxPanel/Nav/pg3"
]
@onready var message_template: Panel = $"InboxPanel/Messages/Message"
@onready var message_box: Panel = $"MessageBox"
@onready var message_box_sender: RichTextLabel = $"MessageBox/Sender"
@onready var message_box_subject: RichTextLabel = $"MessageBox/Subject"
@onready var message_box_content: RichTextLabel = $"MessageBox/MessageContent"
@onready var message_box_person: Panel = $"MessageBox/SenderImageFrame/person"
@onready var message_box_buttons: HBoxContainer = $"MessageBox/Buttons"
@onready var message_box_button_one: Button = $"MessageBox/Buttons/Button_one"
@onready var message_box_button_two: Button = $"MessageBox/Buttons/Button_two"
@onready var message_box_button_separator: HSeparator = $"MessageBox/Buttons/HSeparator"

var _current_page := 1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_wire_nav()
	_wire_message_items()
	if message_template != null:
		message_template.visible = false
	if GameData != null:
		GameData.messages_changed.connect(_rebuild_messages)
	_wire_message_box_buttons()
	_rebuild_messages()


func set_message_state(message_panel: Panel, state: MessageState) -> void:
	if message_panel == null:
		return
	message_panel.set_meta("state", state)
	_apply_message_style(message_panel)


func set_message_selected(message_panel: Panel, selected: bool) -> void:
	if message_panel == null:
		return
	message_panel.set_meta("selected", selected)
	_apply_message_style(message_panel)


func _apply_default_states(message_panel: Panel) -> void:
	if not message_panel.has_meta("state"):
		message_panel.set_meta("state", default_message_state)
	if not message_panel.has_meta("selected"):
		message_panel.set_meta("selected", default_message_selected)
	_apply_message_style(message_panel)


func _apply_message_style(message_panel: Panel) -> void:
	if message_panel == null:
		return
	var stylebox = message_panel.get_theme_stylebox("panel")
	if stylebox is StyleBoxFlat:
		var local_stylebox := stylebox.duplicate()
		local_stylebox.bg_color = _get_message_bg_color(message_panel)
		message_panel.add_theme_stylebox_override("panel", local_stylebox)
	var content_alpha = 1.0
	var selected = _is_message_selected(message_panel)
	if not selected and _get_message_state(message_panel) == MessageState.READ:
		content_alpha = 0.5
	_set_content_opacity(message_panel, content_alpha)


func _get_message_bg_color(message_panel: Panel) -> Color:
	if _is_message_selected(message_panel):
		return Color("#292828")
	if _get_message_state(message_panel) == MessageState.UNREAD:
		return Color("#424242")
	return Color("#000000")


func _set_content_opacity(node: Node, alpha: float) -> void:
	for child in node.get_children():
		if child is CanvasItem:
			var color = child.modulate
			color.a = alpha
			child.modulate = color
		_set_content_opacity(child, alpha)


func _wire_nav() -> void:
	if left_button != null:
		left_button.pressed.connect(_on_left_pressed)
	if right_button != null:
		right_button.pressed.connect(_on_right_pressed)
	for page_button in page_buttons:
		if page_button != null:
			page_button.pressed.connect(_on_page_button_pressed.bind(page_button))


func _wire_message_items() -> void:
	if messages_container == null:
		return
	messages_container.child_entered_tree.connect(_on_message_child_entered)


func _on_message_child_entered(node: Node) -> void:
	if node is Panel:
		_wire_message_item(node)
		_refresh_pagination()


func _wire_message_item(message_panel: Panel) -> void:
	if message_panel == null:
		return
	var select_button: Button = message_panel.get_node_or_null("Select")
	if select_button != null and not select_button.is_connected("pressed", Callable(self, "_on_message_selected_pressed")):
		select_button.pressed.connect(_on_message_selected_pressed.bind(message_panel))
	_apply_default_states(message_panel)

func _on_message_selected_pressed(message_panel: Panel) -> void:
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_open_message(message_panel)


func _set_selected_message(message_panel: Panel) -> void:
	for item in _get_message_items():
		set_message_selected(item, item == message_panel)


func _fill_message_box(message_panel: Panel) -> void:
	if message_panel == null:
		return
	var sender_label: RichTextLabel = message_panel.get_node_or_null("Sender")
	var content_label: RichTextLabel = message_panel.get_node_or_null("Message")
	var subject_text = message_panel.get_meta("subject", "")
	var body_text = message_panel.get_meta("body", "")
	var buttons_meta = message_panel.get_meta("buttons", [])
	if sender_label != null:
		message_box_sender.text = sender_label.text
	if typeof(body_text) == TYPE_STRING and body_text != "":
		message_box_content.text = body_text
	elif content_label != null:
		message_box_content.text = content_label.text
	if typeof(subject_text) == TYPE_STRING and subject_text != "":
		message_box_subject.text = subject_text
	elif sender_label != null:
		message_box_subject.text = sender_label.text
	var person_panel: Panel = message_panel.get_node_or_null("SenderImageFrame/person")
	if person_panel != null and message_box_person != null:
		var stylebox = person_panel.get_theme_stylebox("panel")
		if stylebox != null:
			message_box_person.add_theme_stylebox_override("panel", stylebox)
	_render_message_buttons(buttons_meta)

func _open_message(message_panel: Panel) -> void:
	if message_panel == null:
		return
	var entry = message_panel.get_meta("entry", null)
	var entry_id = str(message_panel.get_meta("entry_id", ""))
	var was_unread = _get_message_state(message_panel) == MessageState.UNREAD
	if was_unread and entry != null and GameData != null:
		GameData.mark_message_read(entry)
		_rebuild_messages()
		var updated_panel = _find_message_panel_by_id(entry_id)
		if updated_panel != null:
			message_panel = updated_panel
	_set_selected_message(message_panel)
	_fill_message_box(message_panel)

func _rebuild_messages() -> void:
	if messages_container == null or message_template == null:
		return
	for child in messages_container.get_children():
		if child != message_template:
			child.queue_free()
	var items = _build_message_items()
	for item in items:
		messages_container.add_child(item)
		_wire_message_item(item)
	_refresh_pagination()

func _build_message_items() -> Array[Panel]:
	var items: Array[Panel] = []
	if GameData == null:
		_clear_message_box()
		return items
	var unread = GameData.messages_unread
	var read = GameData.messages_read
	if unread.is_empty() and read.is_empty():
		_clear_message_box()
	for entry in unread:
		var item = _create_message_item(entry, MessageState.UNREAD)
		if item != null:
			items.append(item)
	for entry in read:
		var item = _create_message_item(entry, MessageState.READ)
		if item != null:
			items.append(item)
	return items

func _create_message_item(entry: GameData.MessageEntry, state: MessageState) -> Panel:
	if entry == null:
		return null
	var item: Panel = message_template.duplicate()
	item.visible = true
	var sender_label: RichTextLabel = item.get_node_or_null("Sender")
	if sender_label != null:
		sender_label.text = entry.sender
	var content_label: RichTextLabel = item.get_node_or_null("Message")
	if content_label != null:
		content_label.text = _get_preview_text(entry.body)
	item.set_meta("subject", entry.subject)
	item.set_meta("body", entry.body)
	item.set_meta("buttons", entry.metadata.get("buttons", []))
	item.set_meta("entry", entry)
	item.set_meta("entry_id", entry.id)
	set_message_state(item, state)
	set_message_selected(item, false)
	return item

func _get_preview_text(text: String) -> String:
	var trimmed = text.strip_edges()
	if trimmed.length() <= 140:
		return trimmed
	return trimmed.substr(0, 137) + "..."

func _clear_message_box() -> void:
	if message_box_subject != null:
		message_box_subject.text = ""
	if message_box_sender != null:
		message_box_sender.text = ""
	if message_box_content != null:
		message_box_content.text = ""
	_render_message_buttons([])

func _find_message_panel_by_id(entry_id: String) -> Panel:
	if entry_id == "":
		return null
	for item in _get_message_items():
		if str(item.get_meta("entry_id", "")) == entry_id:
			return item
	return null

func _render_message_buttons(buttons_meta: Variant) -> void:
	if message_box_buttons == null:
		return
	var buttons: Array = []
	if buttons_meta is Array:
		buttons = buttons_meta
	message_box_buttons.visible = not buttons.is_empty()
	if message_box_button_one != null:
		message_box_button_one.visible = buttons.size() >= 1
		message_box_button_one.set_meta("action_id", "")
	if message_box_button_two != null:
		message_box_button_two.visible = buttons.size() >= 2
		message_box_button_two.set_meta("action_id", "")
	if message_box_button_separator != null:
		message_box_button_separator.visible = buttons.size() >= 2
	if buttons.size() >= 1 and message_box_button_one != null:
		var first = buttons[0]
		var label_one = ""
		var action_one = ""
		if first is Dictionary:
			label_one = str(first.get("label", ""))
			action_one = str(first.get("id", ""))
		if label_one == "":
			label_one = "Button"
		message_box_button_one.text = label_one
		message_box_button_one.set_meta("action_id", action_one)
	if buttons.size() >= 2 and message_box_button_two != null:
		var second = buttons[1]
		var label_two = ""
		var action_two = ""
		if second is Dictionary:
			label_two = str(second.get("label", ""))
			action_two = str(second.get("id", ""))
		if label_two == "":
			label_two = "Button"
		message_box_button_two.text = label_two
		message_box_button_two.set_meta("action_id", action_two)

func _wire_message_box_buttons() -> void:
	if message_box_button_one != null:
		message_box_button_one.pressed.connect(_on_message_box_button_pressed.bind(message_box_button_one))
	if message_box_button_two != null:
		message_box_button_two.pressed.connect(_on_message_box_button_pressed.bind(message_box_button_two))

func _on_message_box_button_pressed(button: Button) -> void:
	if button == null:
		return
	if SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	var action_id = str(button.get_meta("action_id", ""))
	if action_id == "start_onboarding":
		_show_onboarding()

func _show_onboarding() -> void:
	var panel = get_tree().get_root().get_node_or_null("main/Onboarding")
	if panel != null:
		if panel.has_method("show_onboarding"):
			panel.show_onboarding()
		else:
			panel.visible = true

func _on_left_pressed() -> void:
	_go_page(_current_page - 1)


func _on_right_pressed() -> void:
	_go_page(_current_page + 1)


func _on_page_button_pressed(button: Button) -> void:
	if button == null:
		return
	var page = int(button.get_meta("page", _current_page))
	_go_page(page)


func _go_page(page: int) -> void:
	var previous = _current_page
	_current_page = page
	if previous != _current_page and SoundManager != null and SoundManager.has_method("play_button_click"):
		SoundManager.play_button_click()
	_refresh_pagination()


func _refresh_pagination() -> void:
	var items = _get_message_items()
	var total_pages = _get_total_pages(items.size())
	_current_page = clamp(_current_page, 1, total_pages)
	var start_index = (_current_page - 1) * ITEMS_PER_PAGE
	var end_index = min(start_index + ITEMS_PER_PAGE, items.size())
	for i in range(items.size()):
		var item = items[i]
		item.visible = i >= start_index and i < end_index
	_update_nav(total_pages)


func _update_nav(total_pages: int) -> void:
	var show_nav = total_pages > 1
	if nav_container != null:
		nav_container.visible = show_nav
	if not show_nav:
		return
	if left_button != null:
		left_button.disabled = _current_page <= 1
	if right_button != null:
		right_button.disabled = _current_page >= total_pages
	var window_size = page_buttons.size()
	var half_window = int(floor(float(window_size) / 2.0))
	var start_page = clamp(_current_page - half_window, 1, max(1, total_pages - window_size + 1))
	for i in range(window_size):
		var page_num = start_page + i
		var page_button = page_buttons[i]
		if page_button == null:
			continue
		var page_visible = page_num <= total_pages
		page_button.visible = page_visible
		if page_visible:
			page_button.text = str(page_num)
			page_button.set_meta("page", page_num)
			page_button.disabled = page_num == _current_page


func _get_message_items() -> Array[Panel]:
	var items: Array[Panel] = []
	if messages_container == null:
		return items
	for child in messages_container.get_children():
		if child is Panel and child != message_template:
			items.append(child)
	return items


func _get_total_pages(total_items: int) -> int:
	if total_items <= 0:
		return 1
	return int(ceil(float(total_items) / float(ITEMS_PER_PAGE)))


func _get_message_state(message_panel: Panel) -> MessageState:
	return int(message_panel.get_meta("state", default_message_state)) as MessageState


func _is_message_selected(message_panel: Panel) -> bool:
	return bool(message_panel.get_meta("selected", default_message_selected))
