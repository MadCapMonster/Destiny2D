extends RefCounted

static func setup() -> void:
	_bind(&"move_left", KEY_A)
	_bind(&"move_right", KEY_D)
	_bind(&"jump", KEY_SPACE)
	_bind(&"fire", MOUSE_BUTTON_LEFT, true)
	_bind(&"grenade", KEY_G)
	_bind(&"super", KEY_Q)
	_bind(&"interact", KEY_E)

static func _bind(action: StringName, code: int, mouse: bool = false) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event: InputEvent
	if mouse:
		var button := InputEventMouseButton.new()
		button.button_index = code
		event = button
	else:
		var key := InputEventKey.new()
		key.physical_keycode = code
		event = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)
