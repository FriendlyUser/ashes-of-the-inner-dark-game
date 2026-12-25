extends Node
## Ashes of the Inner Dark's glue, a child of the MDSWorldGame root:
## - dresses every enemy, demon and NPC in its painted skin as it enters the tree (bosses summon
##   adds and twins at runtime, so this watches the whole tree);
## - gives dialogue lines their speakers' portraits, and Wren hers;
## - plays the sound effects, counts the lanterns relit and points the pause menu at the title;
## - adds the touch controls on touch screens;
## - a test hook: ?room=<id>&abilities=all (web) or -- --room=<id> --abilities=all starts there.

const CREATURE_SKIN := preload("res://game/scripts/skins/creature_skin.gd")
const TOUCH := preload("res://game/scripts/touch_controls.gd")
const SFX := ["jump", "land", "swing", "hit", "hurt", "dash", "pickup", "ability", "roar", "lantern", "rest", "death", "shard"]
const MG := "res://asset_packs/mossgrove/frames/"

var game: MDSWorldGame
var kit: MDSGameplay
var player: Node
var _sfx := {}
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0
var _last_sfx := {}

func _ready() -> void:
	game = get_parent() as MDSWorldGame
	kit = MDSGameplay.find(game) if game else null
	player = game.player if game else null
	_apply_quality()
	_swap_hero_visual()
	_load_sfx()
	get_tree().node_added.connect(_on_node_added)
	_dress_tree(game)
	_hook()
	if DisplayServer.is_touchscreen_available() or _arg("touch") == "1":
		var t := CanvasLayer.new()
		t.set_script(TOUCH)
		t.name = "Touch"
		game.add_child.call_deferred(t)
	call_deferred("_setup_ui")
	if _arg("fps") == "1":
		var layer := CanvasLayer.new()
		layer.layer = 90
		var l := Label.new()
		l.name = "Fps"
		l.position = Vector2(20, 110)
		l.add_theme_font_size_override("font_size", 22)
		layer.add_child(l)
		game.add_child.call_deferred(layer)
		var tm := Timer.new()
		tm.wait_time = 0.5
		tm.autostart = true
		tm.timeout.connect(func() -> void: l.text = "FPS %d" % Engine.get_frames_per_second())
		add_child(tm)
	var room := _arg("room")
	if not room.is_empty():
		get_tree().create_timer(0.6).timeout.connect(_warp.bind(room))

## Effect layers by quality: the URL can switch each off (profiling), and "lite" drops the costly
## full-screen shaders (animated backgrounds, darkness) for weaker devices.
func _apply_quality() -> void:
	if not game:
		return
	var lite := _arg("lite") == "1" or Settings.lite()
	if lite or _arg("nobg") == "1":
		game.room_background = false
	if lite or _arg("nodark") == "1":
		game.room_darkness = false
	if _arg("noweather") == "1":
		game.room_weather = false
	if _arg("noparallax") == "1":
		game.room_parallax = false

## Wren replaces the kit's placeholder look (the player scene is an instance, so this is done here).
func _swap_hero_visual() -> void:
	if not player:
		return
	var old := player.get_node_or_null(^"Visual")
	var v := Node2D.new()
	v.set_script(load("res://game/scripts/skins/hero_visual.gd"))
	v.z_index = 3
	if old:
		old.name = "PlaceholderVisual"
		old.queue_free()
	v.name = "Visual"
	player.add_child(v)
	player.set("visual", v)
	var h := player.get_node_or_null(^"Health")
	if h and "visual" in h:
		h.set("visual", v)

# --- Skins ---------------------------------------------------------------------------------------

func _on_node_added(n: Node) -> void:
	if n is MDSEnemy or n is MDSNPC or n is MDSDialogueTrigger:
		_dress.call_deferred(n)
	if n is MDSDialogueTrigger or n is MDSBossArena:
		_hold_trigger.call_deferred(n)

## A touch trigger the player stands in as its room loads would talk while the room still fades
## in (the dialogue pauses the game, and the fade with it): it listens only once the room is shown.
func _hold_trigger(t: Area2D) -> void:
	if not is_instance_valid(t):
		return
	t.monitoring = false
	var id := t.get_instance_id()
	get_tree().create_timer(1.3).timeout.connect(func() -> void:
		var node := instance_from_id(id) as Area2D
		if node and node.is_inside_tree():
			node.monitoring = true)

func _dress_tree(n: Node) -> void:
	for c in n.get_children():
		_on_node_added(c)
		_dress_tree(c)

func level_index() -> int:
	if not game:
		return 0
	var i := Levels.index_of_area(game.current_area)
	return clampi(i, 0, Levels.LIST.size() - 1)

func _dress(n: Node) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree():
		return
	_portraits_for(n)
	if n.has_meta(&"ashes_skin") or n is MDSDialogueTrigger:
		return
	n.set_meta(&"ashes_skin", true)
	var k := level_index()
	var tint: Color = Levels.LIST[k].tint
	var skin := CREATURE_SKIN.new()
	skin.name = "Visual"
	if n is MDSBoss:
		var bi := Levels.index_of_demon((n as MDSBoss).boss_name)
		if bi < 0:
			bi = k
		match Levels.LIST[bi].skin:
			"dread": skin.setup("dread", "feet", 1.0)
			"murmur": skin.setup("murmur", "center", 0.9, Color.WHITE, 4.0)
			"wrath": skin.setup("wrath", "feet", 0.95)
			"lament": skin.setup("lament", "center", 1.0, Color.WHITE, 2.0)
			"vesper": skin.setup("vesper", "center", 0.85, Color.WHITE, 3.0)
			"archivist": skin.setup("archivist", "feet", 0.78)
			"hollow": skin.setup("hollow", "feet", 1.45)
	elif n is MDSShop:
		skin.setup("brannoc", "feet", 0.95)
		skin.flip_with_facing = true
	elif n is MDSNPC:
		skin.setup("pip", "center", 1.15, Color.WHITE, 4.0)
	elif n is MDSCharger:
		skin.setup("horned_shade", "feet", 1.0, tint)
	elif n is MDSTurret:
		skin.setup("gloom_eye", "center", 1.0, tint)
	elif n is MDSAmbusher:
		skin.setup("grasp", "feet", 1.0, tint)
		skin.hide_when_hidden = true
	elif n is MDSFlyer:
		skin.setup("", "center", 0.9, tint)
		skin.set_meta(&"frames", [MG + "moth_frames.tres", Vector2(32, 36)])
	elif n is MDSEnemy:
		skin.setup("", "feet", 0.9, tint)
		skin.set_meta(&"frames", [MG + "crawler_frames.tres", Vector2(32, 44)])
	else:
		skin.free()
		return
	var old := n.get_node_or_null(^"Visual")
	if old:
		old.name = "OldVisual"
		old.queue_free()
	(n as CanvasItem).self_modulate = Color(1, 1, 1, 0)
	n.add_child(skin)

func _portraits_for(n: Node) -> void:
	var datas: Array = []
	for prop in ["dialogue", "intro_dialogue", "defeat_dialogue"]:
		var d: Variant = n.get(prop)
		if d is MDSDialogueData:
			datas.append(d)
	var alts: Variant = n.get("alt_dialogues")
	if alts is Array:
		for e in alts:
			if e is Dictionary and e.get("dialogue") is MDSDialogueData:
				datas.append(e.dialogue)
	for d: MDSDialogueData in datas:
		for line in d.lines:
			if line and not line.portrait and not line.from_player:
				line.portrait = Sheets.portrait(line.speaker)

func _setup_ui() -> void:
	var box := get_tree().get_first_node_in_group(&"mds_dialogue_box")
	if box:
		box.set("player_name", "Wren")
		box.set("player_portrait", Sheets.portrait("wren"))
	for n in game.find_children("*", "MDSPauseMenu", true, false):
		n.set("quit_scene", "res://main.tscn")

# --- Sounds and story beats ---------------------------------------------------------------------

func _load_sfx() -> void:
	for s in SFX:
		var p := "res://game/audio/sfx/%s.ogg" % s
		if ResourceLoader.exists(p):
			_sfx[s] = load(p)
	for i in 8:
		var a := AudioStreamPlayer.new()
		a.bus = &"Master"
		add_child(a)
		_players.append(a)

func sfx(name: String, volume_db := 0.0, pitch := 1.0, min_gap := 0.05) -> void:
	if not _sfx.has(name):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_last_sfx.get(name, -10.0)) < min_gap:
		return
	_last_sfx[name] = now
	var a := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	a.stream = _sfx[name]
	a.volume_db = volume_db
	a.pitch_scale = pitch * randf_range(0.95, 1.05)
	a.play()

func _hook() -> void:
	if player:
		player.connect(&"jumped", func() -> void: sfx("jump", -8.0))
		player.connect(&"landed", func() -> void: sfx("land", -14.0, 1.0, 0.15))
		player.connect(&"died", func() -> void: sfx("death", -2.0))
		player.connect(&"state_changed", func(_from: StringName, to: StringName) -> void:
			if to in [&"Dash", &"AirDash", &"Slide", &"GroundPound", &"Grapple"]:
				sfx("dash", -6.0))
		var h := player.get_node_or_null(^"Health")
		if h:
			h.connect(&"damaged", func(_i: Variant) -> void: sfx("hurt", -3.0, 1.0, 0.2))
		var c: Variant = player.get("attacks")
		if c is Object:
			(c as Object).connect(&"attack_started", func(_a: Variant) -> void: sfx("swing", -9.0))
			(c as Object).connect(&"hit", func(_t: Variant, _i: Variant) -> void: sfx("hit", -5.0))
	if game:
		game.ability_gained.connect(func(_a: String) -> void: sfx("ability", -2.0))
		game.game_saved.connect(func(_p: Node) -> void: sfx("rest", -4.0))
	if kit:
		kit.boss_started.connect(func(_b: String) -> void: sfx("roar", 0.0))
		kit.boss_ended.connect(_on_boss_ended)
		kit.currency_changed.connect(func(_t: int) -> void: sfx("pickup", -16.0, 1.3, 0.06))
		kit.item_changed.connect(func(id: String, _c: int) -> void:
			if id in ["health_fragment", "mana_fragment", "heart_ember"]:
				sfx("shard", -4.0))

func lanterns_lit() -> int:
	var n := 0
	for L in Levels.LIST:
		if game and game.is_boss_defeated(L.demon):
			n += 1
	return n

func _on_boss_ended(boss: String, won: bool) -> void:
	if not won:
		return
	sfx("lantern", 0.0)
	var n := lanterns_lit()
	var i := Levels.index_of_demon(boss)
	var sin_name: String = Levels.LIST[i].sin if i >= 0 else ""
	if kit:
		kit.notice.emit("The lantern of %s burns again   (%d / 7)" % [sin_name, n])

# --- Test hook -----------------------------------------------------------------------------------

func _arg(key: String) -> String:
	return Session.arg(key)

func _warp(room: String) -> void:
	if not game or not game.world or not game.world.has_room(room):
		push_warning("No room " + room)
		return
	var popups := kit.show_ability_popups if kit else false
	if kit:
		kit.show_ability_popups = false
	if _arg("abilities") == "all":
		for a in Story.ABILITIES:
			game.grant_ability(a[0])
	else:
		for a in _arg("abilities").split(",", false):
			game.grant_ability(a)
	if kit:
		kit.show_ability_popups = popups
	var gates: Dictionary = game.world.get_gates(room)
	game.load_room(room, "left1" if gates.has("left1") else "")
