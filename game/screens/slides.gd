extends Control
## A story slideshow (the intro and the ending): each slide is a painted backdrop, a few figures
## and a paragraph typed in. Jump / Strike / Enter / tap advances (or finishes the typing); Esc or
## the Skip button jumps to the end.

const BACKDROP := preload("res://game/screens/backdrop.gd")

## [{set, tint, ember, text, figures:[{sheet, anim, x, y, scale, alpha, tint}], portraits:[...]}]
var slides: Array = []
var next_scene := ""
var music_path := ""

var _i := -1
var _bg: Control
var _figs: Node2D
var _text: Label
var _typing := 0.0
var _fade: ColorRect
var _busy := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg = BACKDROP.new()
	add_child(_bg)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0, 0, 0, 0.3)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_figs = Node2D.new()
	add_child(_figs)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_top = -190
	panel.offset_left = 120
	panel.offset_right = -120
	panel.offset_bottom = -40
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.02, 0.04, 0.72)
	sb.border_color = Color(1.0, 0.7, 0.4, 0.4)
	sb.border_width_top = 2
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 18
	panel.add_theme_stylebox_override("panel", sb)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_font_size_override("font_size", 25)
	_text.add_theme_color_override("font_color", Color(1.0, 0.93, 0.86))
	_text.add_theme_constant_override("line_spacing", 6)
	panel.add_child(_text)
	var skip := Button.new()
	skip.text = "Skip  ›"
	skip.flat = true
	skip.focus_mode = Control.FOCUS_NONE
	skip.add_theme_font_size_override("font_size", 18)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -150
	skip.offset_right = -20
	skip.offset_top = 16
	skip.offset_bottom = 60
	skip.pressed.connect(_finish)
	add_child(skip)
	var hint := Label.new()
	hint.text = "Jump / tap to continue"
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.4))
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.offset_left = -260
	hint.offset_right = -20
	hint.offset_top = -34
	hint.offset_bottom = -8
	add_child(hint)
	_fade = ColorRect.new()
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0, 0, 0, 1)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	if not music_path.is_empty() and ResourceLoader.exists(music_path):
		var m := AudioStreamPlayer.new()
		m.stream = load(music_path)
		add_child(m)
		m.play()
	_next()

func _process(delta: float) -> void:
	if _typing < 1.0 and _i >= 0 and _i < slides.size():
		var full: String = slides[_i].text
		_typing = minf(1.0, _typing + delta * 38.0 / maxf(1.0, full.length()))
		_text.visible_ratio = _typing

func _unhandled_input(event: InputEvent) -> void:
	var go := false
	if event is InputEventScreenTouch and event.pressed:
		go = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		go = true
	elif event.is_action_pressed(&"jump") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		go = true
	elif event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		_finish()
		return
	if go:
		get_viewport().set_input_as_handled()
		if _typing < 1.0:
			_typing = 1.0
			_text.visible_ratio = 1.0
		else:
			_next()

func _next() -> void:
	if _busy:
		return
	_busy = true
	if _i >= 0:
		var out := create_tween()
		out.tween_property(_fade, "color:a", 1.0, 0.45)
		await out.finished
	_i += 1
	if _i >= slides.size():
		_finish()
		return
	_show(slides[_i])
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 0.7)
	await tw.finished
	_busy = false

func _show(s: Dictionary) -> void:
	_bg.use_set(s.get("set", "set02"), s.get("tint", Color.WHITE))
	_bg.ember_color = s.get("ember", Color(1.0, 0.6, 0.25))
	for c in _figs.get_children():
		c.queue_free()
	var size := get_viewport_rect().size
	for f: Dictionary in s.get("figures", []):
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = Sheets.frames(f.sheet)
		spr.centered = false
		spr.offset = -Sheets.origin(f.sheet)
		spr.scale = Vector2(f.get("scale", 3.0) * (-1.0 if f.get("flip", false) else 1.0), f.get("scale", 3.0))
		spr.position = Vector2(size.x * float(f.x), size.y * float(f.y))
		spr.modulate = f.get("tint", Color.WHITE)
		spr.modulate.a = f.get("alpha", 1.0)
		spr.rotation = f.get("rot", 0.0)
		_figs.add_child(spr)
		spr.play(f.get("anim", "idle"))
	var ports: Array = s.get("portraits", [])
	for j in ports.size():
		var p: Dictionary = ports[j]
		var tr := Sprite2D.new()
		tr.texture = Sheets.portrait(p.who)
		var n := ports.size()
		tr.position = Vector2(size.x * (0.5 + (j - (n - 1) * 0.5) * 0.12), size.y * 0.36)
		tr.scale = Vector2(0.48, 0.48)
		tr.modulate = Color(1, 1, 1, 0.95) if p.get("lit", true) else Color(0.25, 0.25, 0.3, 0.8)
		_figs.add_child(tr)
		if p.get("lit", true):
			var flame := Sprite2D.new()
			flame.texture = load("res://game/art/portraits/pip.png")
			flame.scale = Vector2(0.16, 0.16)
			flame.position = tr.position + Vector2(0, 80)
			_figs.add_child(flame)
	_text.text = s.text
	_typing = 0.0
	_text.visible_ratio = 0.0

func _finish() -> void:
	set_process_unhandled_input(false)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	get_tree().change_scene_to_file(next_scene)
