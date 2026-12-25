extends CanvasLayer
## On-screen controls for phones and tablets (Android, mobile web). A floating stick on the left
## half drives move_left/right/up/down (up also presses interact, so benches, doors and people
## answer); buttons on the right press jump, attack, dash, special and grapple; two small buttons at
## the top open the map and the pause menu. Everything goes through Input.parse_input_event, so the
## game sees the same actions as from a keyboard.

const STICK_RADIUS := 70.0
const DEAD := 22.0

var _stick_finger := -1
var _stick_origin := Vector2.ZERO
var _stick_pos := Vector2.ZERO
var _held_dirs := {}
var _buttons: Array[Dictionary] = []
var _finger_button := {}
var _pad: Control
var _refresh := 0.0

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pad = Control.new()
	_pad.name = "Pad"
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.draw.connect(_draw_pad)
	add_child(_pad)
	_layout()
	get_viewport().size_changed.connect(_layout)

func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	var r := 46.0
	var bx := s.x - 92.0
	var by := s.y - 92.0
	_buttons = [
		{"action": "jump", "label": "JUMP", "pos": Vector2(bx, by), "r": r + 10, "needs": ""},
		{"action": "attack", "label": "STRIKE", "pos": Vector2(bx - 130, by + 6), "r": r, "needs": ""},
		{"action": "dash", "label": "DASH", "pos": Vector2(bx - 64, by - 112), "r": r - 6, "needs": "dash"},
		{"action": "special", "label": "SPELL", "pos": Vector2(bx - 196, by - 84), "r": r - 10, "needs": ""},
		{"action": "grapple", "label": "HOOK", "pos": Vector2(bx + 20, by - 210), "r": r - 10, "needs": "grapple"},
		{"action": "interact", "label": "UP", "pos": Vector2(bx - 210, by - 186), "r": r - 14, "needs": ""},
		{"action": "map", "label": "MAP", "pos": Vector2(s.x * 0.5 - 60, 34), "r": 26.0, "needs": ""},
		{"action": "pause", "label": "II", "pos": Vector2(s.x * 0.5 + 60, 34), "r": 26.0, "needs": ""},
	]
	_pad.queue_redraw()

func _has(ability: String) -> bool:
	if ability.is_empty():
		return true
	var g := MDSWorldGame.instance
	return g != null and g.has_ability(ability)

func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh <= 0.0:
		_refresh = 0.5
		_pad.queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			var b := _button_at(t.position)
			if b >= 0:
				_finger_button[t.index] = b
				_send(_buttons[b].action, true)
			elif t.position.x < get_viewport().get_visible_rect().size.x * 0.45 and _stick_finger < 0 and not get_tree().paused:
				_stick_finger = t.index
				_stick_origin = t.position
				_stick_pos = t.position
				_update_stick()
		else:
			if _finger_button.has(t.index):
				_send(_buttons[_finger_button[t.index]].action, false)
				_finger_button.erase(t.index)
			if t.index == _stick_finger:
				_stick_finger = -1
				_stick_pos = _stick_origin
				_update_stick()
		_pad.queue_redraw()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _stick_finger:
			_stick_pos = d.position
			var off := _stick_pos - _stick_origin
			if off.length() > STICK_RADIUS * 1.6:
				_stick_origin = _stick_pos - off.normalized() * STICK_RADIUS * 1.6
			_update_stick()
			_pad.queue_redraw()

func _button_at(p: Vector2) -> int:
	for i in _buttons.size():
		var b: Dictionary = _buttons[i]
		if _has(b.needs) and p.distance_to(b.pos) <= float(b.r) + 10.0:
			return i
	return -1

func _update_stick() -> void:
	var off := _stick_pos - _stick_origin if _stick_finger >= 0 else Vector2.ZERO
	var want := {
		"move_left": off.x < -DEAD,
		"move_right": off.x > DEAD,
		"move_up": off.y < -DEAD * 2.0 and absf(off.y) > absf(off.x) * 0.9,
		"move_down": off.y > DEAD * 2.0 and absf(off.y) > absf(off.x) * 0.9,
	}
	for a in want:
		if bool(want[a]) != bool(_held_dirs.get(a, false)):
			_held_dirs[a] = want[a]
			_send(a, want[a])
			if a == "move_up":
				_send("interact", want[a])
				_send("ui_up", want[a])
			elif a == "move_down":
				_send("ui_down", want[a])

func _send(action: String, pressed: bool) -> void:
	if not InputMap.has_action(action):
		return
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	e.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(e)
	if action == "jump" and pressed:
		var accept := InputEventAction.new()
		accept.action = "ui_accept"
		accept.pressed = true
		Input.parse_input_event(accept)
	elif action == "jump":
		var accept_up := InputEventAction.new()
		accept_up.action = "ui_accept"
		accept_up.pressed = false
		Input.parse_input_event(accept_up)

func _draw_pad() -> void:
	var font := ThemeDB.fallback_font
	if _stick_finger >= 0:
		_pad.draw_circle(_stick_origin, STICK_RADIUS, Color(1, 1, 1, 0.08))
		_pad.draw_arc(_stick_origin, STICK_RADIUS, 0, TAU, 40, Color(1, 0.85, 0.6, 0.35), 2.0)
		var off := (_stick_pos - _stick_origin).limit_length(STICK_RADIUS)
		_pad.draw_circle(_stick_origin + off, 30.0, Color(1, 0.75, 0.45, 0.35))
	else:
		var s := get_viewport().get_visible_rect().size
		var home := Vector2(140, s.y - 130)
		_pad.draw_arc(home, STICK_RADIUS, 0, TAU, 40, Color(1, 1, 1, 0.12), 2.0)
		_pad.draw_string(font, home + Vector2(-34, 6), "MOVE", HORIZONTAL_ALIGNMENT_CENTER, 68, 14, Color(1, 1, 1, 0.25))
	for i in _buttons.size():
		var b: Dictionary = _buttons[i]
		if not _has(b.needs):
			continue
		var down := _finger_button.values().has(i)
		var c := Color(1.0, 0.72, 0.4, 0.42 if down else 0.16)
		_pad.draw_circle(b.pos, b.r, c)
		_pad.draw_arc(b.pos, b.r, 0, TAU, 40, Color(1, 0.85, 0.6, 0.55), 2.0)
		var fs := 15 if float(b.r) > 30.0 else 13
		_pad.draw_string(font, b.pos + Vector2(-b.r, fs * 0.35), b.label, HORIZONTAL_ALIGNMENT_CENTER, b.r * 2.0, fs, Color(1, 0.95, 0.85, 0.8))
