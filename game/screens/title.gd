extends Control
## Title screen: Continue / New Game, Wren with her lantern on a painted backdrop.

const BACKDROP := preload("res://game/screens/backdrop.gd")

var _buttons: VBoxContainer
var _confirm := false

func _ready() -> void:
	if not Session.arg("room").is_empty():
		if Session.arg("fresh") == "1":
			Session.wipe()
		get_tree().change_scene_to_file.call_deferred("res://game/game.tscn")
		return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := BACKDROP.new()
	add_child(bg)
	bg.use_set("set09", Color(0.85, 0.8, 0.95))
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.01, 0.04, 0.35)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var hero := Node2D.new()
	add_child(hero)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = Sheets.frames("wren")
	spr.centered = false
	spr.offset = -Sheets.origin("wren")
	spr.scale = Vector2(4, 4)
	spr.play(&"idle")
	hero.add_child(spr)
	_place_hero.call_deferred(hero)
	get_viewport().size_changed.connect(_place_hero.bind(hero))

	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 80
	col.offset_top = 70
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	var title := _label("ASHES OF THE", 30, Color(1.0, 0.82, 0.6))
	col.add_child(title)
	col.add_child(_label("INNER DARK", 72, Color(1.0, 0.68, 0.36)))
	col.add_child(_label("Seven demons. Seven lanterns. One lamplighter.", 20, Color(0.9, 0.86, 0.95, 0.85)))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 40)
	col.add_child(gap)
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 10)
	col.add_child(_buttons)
	_build_menu()
	var foot := _label("Arrows / WASD move · Z jump · X strike · C dash · V spell · F hook · Up rest & talk · Esc pause", 14, Color(1, 1, 1, 0.45))
	foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	foot.offset_left = 80
	foot.offset_top = -44
	foot.offset_bottom = -16
	foot.offset_right = 1100
	if DisplayServer.is_touchscreen_available():
		foot.text = "Left side: move  ·  Right buttons: jump, strike, dash, spell, hook  ·  UP: rest & talk"
	add_child(foot)
	var music := AudioStreamPlayer.new()
	if ResourceLoader.exists("res://game/audio/music/title.ogg"):
		music.stream = load("res://game/audio/music/title.ogg")
		add_child(music)
		music.play()

func _place_hero(hero: Node2D) -> void:
	var s := get_viewport_rect().size
	hero.position = Vector2(s.x * 0.74, s.y * 0.8)

func _build_menu() -> void:
	for c in _buttons.get_children():
		c.queue_free()
	var first: Button
	if Session.has_save():
		first = _button("Continue", _continue)
		_button("New Game" if not _confirm else "Erase your journey and begin again?", _new_game)
	else:
		first = _button("Begin", _new_game)
	if not OS.has_feature("web") and not OS.has_feature("mobile"):
		_button("Quit", func() -> void: get_tree().quit())
	first.call_deferred("grab_focus")

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.05))
	l.add_theme_constant_override("outline_size", maxi(4, size / 8))
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_size_override("font_size", 24)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.05, 0.08, 0.55)
	sb.border_color = Color(1.0, 0.7, 0.4, 0.5)
	sb.set_border_width_all(0)
	sb.border_width_left = 3
	sb.content_margin_left = 18
	b.add_theme_stylebox_override("normal", sb)
	var hov := sb.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.35, 0.16, 0.08, 0.75)
	hov.border_color = Color(1.0, 0.75, 0.45)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("focus", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.8))
	b.pressed.connect(cb)
	_buttons.add_child(b)
	return b

func _continue() -> void:
	get_tree().change_scene_to_file("res://game/game.tscn")

func _new_game() -> void:
	if Session.has_save() and not _confirm:
		_confirm = true
		_build_menu()
		return
	Session.wipe()
	get_tree().change_scene_to_file("res://game/screens/intro.tscn")
