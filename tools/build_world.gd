@tool
extends SceneTree
## Builds Ashes of the Inner Dark's world: game/world.mdsworld.json, game/rooms/*.tscn, game/data/*.tres
## and game/game.tscn. Each room is blocked out with straight-edged freeform shapes and the Gameplay
## Kit's objects, then dressed with MDS's Convert to freeform and Decorate freeform (fixed seeds).
##
##   godot --headless --path . --script res://tools/build_world.gd            (everything)
##   godot --headless --path . --script res://tools/build_world.gd -- Cinder  (rooms whose id starts so)
##
## Coordinates are room-local. Standard rooms are 648 px tall with their floor at y 560; lairs are
## 1728 x 864 with their floor at 768. Movement (MDSMovementConfig defaults): a jump of ~90 px
## (~160 px across), a double jump ~180 px, a ground dash 96 px, grapple range 260 px.

const GAME_DIR := "res://game"
const ROOMS_DIR := "res://game/rooms"
const DATA_DIR := "res://game/data"
const WORLD_PATH := "res://game/world.mdsworld.json"
const GAME_PATH := "res://game/game.tscn"
const TEMPLATES := "res://addons/MetroidvaniaDeveloperSystem/gameplay/enemies/templates/mds_%s.tscn"
const H := 648.0
const F := 560.0
const LAIR := Vector2(1728, 864)
const LF := 768.0
const ROW_W := 7488.0
const SEED := 21
const GROWTH := 0.75

var _only := ""

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_only = args[0]
	DirAccess.make_dir_recursive_absolute(ROOMS_DIR)
	DirAccess.make_dir_recursive_absolute(DATA_DIR)
	_build_data()
	var world := _build_world()
	for id in world.get_room_ids():
		if _only.is_empty() or id.begins_with(_only):
			_build_room(world, id)
	_build_game_scene(world)
	print("Ashes of the Inner Dark: world built (%d rooms)" % world.get_room_ids().size())
	quit(0)

# --- Data ----------------------------------------------------------------------------------------

func _build_data() -> void:
	for a in Story.ABILITIES:
		var base := load("res://addons/MetroidvaniaDeveloperSystem/gameplay/data/%s.tres" % a[0]) as MDSAbilityData
		var d := base.duplicate() as MDSAbilityData
		d.display_name = a[1]
		d.description = a[2]
		ResourceSaver.save(d, "%s/%s.tres" % [DATA_DIR, a[0]])
	var oil := MDSItemData.new()
	oil.id = "lamp_oil"
	oil.display_name = "Lamp Oil"
	oil.description = "Brannoc's best. Use it to restore 3 health."
	oil.category = MDSItemData.Category.CONSUMABLE
	oil.max_stack = 9
	oil.value = 30
	var heal := MDSHealEffect.new()
	heal.amount = 3
	oil.effect = heal
	ResourceSaver.save(oil, DATA_DIR + "/lamp_oil.tres")
	var ember := MDSItemData.new()
	ember.id = "heart_ember"
	ember.display_name = "Heart Ember"
	ember.description = "A coal from a lantern you lit. One more health, for good."
	ember.category = MDSItemData.Category.UPGRADE
	ember.value = 220
	var up := MDSMaxHealthEffect.new()
	up.amount = 1
	ember.effect = up
	ResourceSaver.save(ember, DATA_DIR + "/heart_ember.tres")

# --- World ---------------------------------------------------------------------------------------

func _origin(k: int) -> Vector2:
	return Vector2(k * ROW_W, k * H)

func _build_world() -> MDSWorld:
	var w := MDSWorld.new()
	w.path = WORLD_PATH
	w.data.name = "Ashes of the Inner Dark"
	w.data.format = "mds_world"
	w.data.version = 1
	w.data.settings = {"default_room_size": [1152, 648], "grid": 64, "save_distance_warn": 5}
	for k in Levels.LIST.size():
		var L: Dictionary = Levels.LIST[k]
		w.data.areas[L.area] = {
			"title": L.area, "subtitle": L.subtitle, "color": L.color, "weather": L.weather,
			"parallax": L.parallax, "background": L.background, "boss_background": L.boss_background,
			"darkness": L.darkness, "music": "res://game/audio/music/%s.ogg" % L.music,
			"boss_music": "res://game/audio/music/%s.ogg" % ("final_boss" if k == 6 else "boss"),
			"objective": "Relight the lantern of %s" % L.sin, "objective_done_when": "boss:" + L.demon,
		}
	var D := Levels.DAWN
	w.data.areas[D.area] = {"title": D.area, "subtitle": D.subtitle, "color": D.color, "weather": D.weather,
		"parallax": D.parallax, "background": D.background, "music": "res://game/audio/music/dawn.ogg"}
	for k in Levels.LIST.size():
		var L: Dictionary = Levels.LIST[k]
		var o := _origin(k)
		var key: String = L.key
		_room(w, key + "_Threshold", Rect2(o.x, o.y, 1152, H), L.area)
		_room(w, key + "_Path", Rect2(o.x + 1152, o.y, 2304, H), L.area)
		_room(w, key + "_Shrine", Rect2(o.x + 3456, o.y, 1152, H), L.area)
		_room(w, key + "_Trial", Rect2(o.x + 4608, o.y, 2304, H), L.area)
		_room(w, key + "_Lair", Rect2(o.x + 6912, o.y - 216, LAIR.x, LAIR.y), L.area)
		w.set_room_value(key + "_Lair", "boss", L.demon)
		w.set_room_value(key + "_Lair", "type", "boss")
		if k > 0:
			_gate(w, key + "_Threshold", "top1", Vector2(924, 0), "top")
		_gate(w, key + "_Threshold", "right1", Vector2(1152, F - 60), "right")
		_gate(w, key + "_Path", "left1", Vector2(0, F - 60), "left")
		_gate(w, key + "_Path", "right1", Vector2(2304, F - 60), "right")
		_gate(w, key + "_Shrine", "left1", Vector2(0, F - 60), "left")
		_gate(w, key + "_Shrine", "right1", Vector2(1152, F - 60), "right")
		_gate(w, key + "_Trial", "left1", Vector2(0, _trial_entry_floor(k) - 60), "left")
		_gate(w, key + "_Trial", "right1", Vector2(2304, _trial_exit_floor(k) - 60), "right", [L.ability])
		_gate(w, key + "_Lair", "left1", Vector2(0, LF - 60), "left")
		_gate(w, key + "_Lair", "bot1", Vector2(1500, LAIR.y), "bot", ["boss:" + L.demon])
		w.connect_gates(key + "_Threshold", "right1", key + "_Path", "left1")
		w.connect_gates(key + "_Path", "right1", key + "_Shrine", "left1")
		w.connect_gates(key + "_Shrine", "right1", key + "_Trial", "left1")
		w.connect_gates(key + "_Trial", "right1", key + "_Lair", "left1")
	for k in Levels.LIST.size():
		var key: String = Levels.LIST[k].key
		var next: String = "Dawn" if k == Levels.LIST.size() - 1 else Levels.LIST[k + 1].key + "_Threshold"
		w.connect_gates(key + "_Lair", "bot1", next, "top1")
	var od := _origin(Levels.LIST.size())
	_room(w, "Dawn", Rect2(od.x, od.y, 1152, H), D.area)
	_gate(w, "Dawn", "top1", Vector2(924, 0), "top")
	w.connect_gates(Levels.LIST[6].key + "_Lair", "bot1", "Dawn", "top1")
	w.set_start_room("Cinder_Threshold")
	w.save()
	MDSWorld._cache.erase(WORLD_PATH)
	return w

func _room(w: MDSWorld, id: String, r: Rect2, area: String) -> void:
	w.add_room(id, r, 0, area)
	w.set_room_scene(id, "%s/%s.tscn" % [ROOMS_DIR, id.to_lower()])

func _gate(w: MDSWorld, id: String, gate: String, pos: Vector2, side: String, requires := []) -> void:
	var g := {"pos": [pos.x, pos.y], "side": side}
	if not requires.is_empty():
		g["requires"] = requires
	w.get_gates(id)[gate] = g

func _trial_entry_floor(k: int) -> float:
	return 360.0 if k == 6 else F

func _trial_exit_floor(k: int) -> float:
	match k:
		1: return 290.0
		2: return 200.0
		5: return 250.0
	return F

# --- Rooms ---------------------------------------------------------------------------------------

## A room under construction: rock rectangles, one-way ledges, keep-clear areas, floor/ceiling
## holes and wall openings, and objects to add.
class Plan:
	var size := Vector2(1152, 648)
	var floor_y := F
	var ceil_h := 64.0
	var rock: Array[Rect2] = []
	var ledges: Array[Rect2] = []
	var keep: Array[Rect2] = []
	var floor_holes: Array[Vector2] = [] ## x ranges
	var ceil_holes: Array[Vector2] = []
	var left_open: Array[Vector2] = [] ## y ranges
	var right_open: Array[Vector2] = []
	var objects: Array[Dictionary] = []

	func shell() -> void:
		var w := size.x
		var h := size.y
		_span_x(floor_holes, floor_y, h - floor_y, w)
		_span_x(ceil_holes, 0.0, ceil_h, w)
		_span_y(left_open, 0.0, h)
		_span_y(right_open, w - 64.0, h)

	func _span_x(holes: Array[Vector2], y: float, hh: float, w: float) -> void:
		var x := 0.0
		var hs := holes.duplicate()
		hs.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		for hole: Vector2 in hs:
			if hole.x > x:
				rock.append(Rect2(x, y, hole.x - x, hh))
			x = maxf(x, hole.y)
		if x < w:
			rock.append(Rect2(x, y, w - x, hh))

	func _span_y(opens: Array[Vector2], x: float, h: float) -> void:
		var y := 0.0
		var os := opens.duplicate()
		os.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		for o: Vector2 in os:
			if o.x > y:
				rock.append(Rect2(x, y, 64, o.x - y))
			y = maxf(y, o.y)
		if y < h:
			rock.append(Rect2(x, y, 64, h - y))

	func add(type: String, pos: Vector2, extra := {}) -> void:
		var d := extra.duplicate()
		d["t"] = type
		d["p"] = pos
		objects.append(d)

func _level_of(id: String) -> int:
	for k in Levels.LIST.size():
		if id.begins_with(Levels.LIST[k].key + "_"):
			return k
	return 7

func _build_room(world: MDSWorld, id: String) -> void:
	var k := _level_of(id)
	var part := id.get_slice("_", 1) if k < 7 else "Dawn"
	var plan := Plan.new()
	match part:
		"Threshold": _threshold(plan, k)
		"Path": _path(plan, k)
		"Shrine": _shrine(plan, k)
		"Trial": _trial(plan, k)
		"Lair": _lair(plan, k)
		"Dawn": _dawn(plan)
	plan.shell()
	var scene_path := "%s/%s.tscn" % [ROOMS_DIR, id.to_lower()]
	var root := _make_root(world, id, plan, k)
	MDSWorldSceneTools.apply_gate_nodes(world, id, root, true)
	_own(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, scene_path)
	root.free()
	_dress(world, id, scene_path, k)
	print("  room ", id)

# Each room's layout -----------------------------------------------------------------------------

func _threshold(p: Plan, k: int) -> void:
	p.right_open.append(Vector2(F - 140, F))
	if k > 0:
		p.ceil_holes.append(Vector2(860, 988))
		p.keep.append(Rect2(860, 0, 128, 300))
	p.ledges.append_array([Rect2(420, 440, 150, 20), Rect2(640, 350, 140, 20)])
	p.add("bench", Vector2(300, F))
	p.add("pip", Vector2(560, F - 22), {"k": k})
	p.add("lore", Vector2(780, F - 24), {"k": k, "i": 0})
	if k > 0:
		p.add("brannoc", Vector2(150, F - 40), {"k": k})
	var spot := Vector2(300, F) if k == 0 else Vector2(924, F)
	p.add("intro", spot, {"k": k})

func _path(p: Plan, k: int) -> void:
	p.size = Vector2(2304, H)
	p.left_open.append(Vector2(F - 140, F))
	p.right_open.append(Vector2(F - 140, F))
	var kinds: Array = Levels.ENEMIES[k]
	match k:
		0:
			_seg_pit(p, 384)
			_seg_steps(p, 768, k)
			_enemy(p, kinds[0], Vector2(1300, F - 18), k)
			_seg_pit(p, 1536)
			_enemy(p, "flyer", Vector2(1150, 300), k)
			_enemy(p, kinds[0], Vector2(2000, F - 18), k)
		1:
			_seg_dash_tunnel(p, 384)
			_seg_pit(p, 1152)
			_seg_steps(p, 1536, k)
			_enemy(p, "ambusher", Vector2(1000, F - 20), k)
			_enemy(p, "flyer", Vector2(1400, 280), k)
			_enemy(p, "walker", Vector2(2000, F - 18), k)
		2:
			_seg_dj_cliff(p, 384)
			_seg_pit(p, 768)
			_seg_dash_tunnel(p, 1152)
			_enemy(p, "charger", Vector2(2050, F - 24), k)
			_enemy(p, "turret", Vector2(600, 150), k)
			_enemy(p, "walker", Vector2(1000, F - 18), k)
		3:
			_seg_wj_chimney(p, 384)
			_seg_pit(p, 768)
			_seg_dj_cliff(p, 1152)
			_seg_steps(p, 1536, k)
			_enemy(p, "flyer", Vector2(1000, 260), k)
			_enemy(p, "ambusher", Vector2(1450, F - 20), k)
			_enemy(p, "walker", Vector2(2000, F - 18), k)
		4:
			_seg_glide_gap(p, 384)
			_seg_wj_chimney(p, 1152)
			_seg_pit(p, 1536)
			_enemy(p, "turret", Vector2(800, 140), k)
			_enemy(p, "flyer", Vector2(1100, 260), k)
			_enemy(p, "charger", Vector2(2050, F - 24), k)
		5:
			# Shift the mirror wall 24 px left: its overhead block must end clear of the glide-gap rock,
			# or the block's right edge overlaps the rock face and the double jump bonks the ceiling.
			_seg_mirror_wall(p, 360)
			_seg_glide_gap(p, 768)
			_seg_pit(p, 1536)
			_enemy(p, "charger", Vector2(1650, F - 24), k)
			_enemy(p, "ambusher", Vector2(2050, F - 20), k)
			_enemy(p, "turret", Vector2(1150, 150), k)
		6:
			_seg_grapple_ledge(p, 384)
			_seg_pit(p, 768)
			_seg_mirror_wall(p, 1152)
			_seg_wj_chimney(p, 1536)
			_enemy(p, "flyer", Vector2(900, 260), k)
			_enemy(p, "charger", Vector2(2050, F - 24), k)
			_enemy(p, "ambusher", Vector2(1450, F - 20), k)

func _shrine(p: Plan, k: int) -> void:
	p.left_open.append(Vector2(F - 140, F))
	p.right_open.append(Vector2(F - 140, F))
	p.rock.append(Rect2(496, 480, 160, 80))
	p.ledges.append_array([Rect2(180, 420, 140, 20), Rect2(830, 420, 140, 20)])
	p.keep.append(Rect2(470, 380, 212, 100))
	p.add("ability", Vector2(576, 440), {"k": k})
	p.add("lore", Vector2(330, F - 24), {"k": k, "i": 1})
	p.add("mana", Vector2(900, 395))

func _trial(p: Plan, k: int) -> void:
	p.size = Vector2(2304, H)
	var entry := _trial_entry_floor(k)
	var exit := _trial_exit_floor(k)
	p.left_open.append(Vector2(entry - 140, entry))
	p.right_open.append(Vector2(maxf(p.ceil_h, exit - 140), exit))
	var x0 := 1150.0
	var kinds: Array = Levels.ENEMIES[k]
	if k != 6:
		# The secret cellar: a cracked plate in the floor (any attack breaks it), a mana shard below.
		p.floor_holes.append(Vector2(352, 448))
		p.rock.append(Rect2(352, 624, 96, 24))
		p.add("plate", Vector2(400, F + 16))
		p.add("shard", Vector2(400, 600))
		_enemy(p, kinds[0], Vector2(700, F - 20), k)
		_enemy(p, kinds[1 % kinds.size()], Vector2(950, F - 20) if kinds[1 % kinds.size()] != "flyer" and kinds[1 % kinds.size()] != "turret" else Vector2(950, 260), k)
		p.add("checkpoint", Vector2(1080, F))
	match k:
		0:
			_seg_dash_tunnel(p, x0 + 100)
			_enemy(p, "walker", Vector2(2050, F - 18), k)
		1:
			p.rock.append(Rect2(x0 + 150, 420, 350, 140))
			p.rock.append(Rect2(x0 + 500, 290, 2240 - (x0 + 500), 270))
			p.keep.append(Rect2(x0 + 60, 300, 90, 260))
			p.keep.append(Rect2(x0 + 400, 150, 100, 270))
			_enemy(p, "walker", Vector2(x0 + 300, 402), k)
			_enemy(p, "flyer", Vector2(x0 + 800, 180), k)
		2:
			p.rock.append(Rect2(x0 + 150, 64, 128, 300))
			p.rock.append(Rect2(x0 + 406, 200, 2240 - (x0 + 406), 360))
			p.keep.append(Rect2(x0 + 278, 64, 128, 496))
			_enemy(p, "turret", Vector2(x0 + 600, 110), k)
		3:
			p.rock.append(Rect2(x0 + 50, 400, 200, 160))
			p.floor_holes.append(Vector2(x0 + 250, x0 + 850))
			p.rock.append(Rect2(x0 + 250, 624, 600, 24))
			p.add("thorns", Vector2(x0 + 550, 606), {"s": Vector2(600, 36)})
			p.add("checkpoint", Vector2(x0 + 120, 400))
			p.keep.append(Rect2(x0 + 230, 120, 640, 440))
			_enemy(p, "flyer", Vector2(x0 + 1000, 300), k)
		4:
			p.rock.append(Rect2(x0 + 100, 64, 800, 296))
			p.add("mirror", Vector2(x0 + 350, 460))
			p.add("mirror", Vector2(x0 + 700, 460))
			p.keep.append(Rect2(x0 + 100, 360, 800, 200))
			_enemy(p, "charger", Vector2(x0 + 1000, F - 24), k)
		5:
			p.rock.append(Rect2(x0 + 500, 250, 2240 - (x0 + 500), 310))
			p.add("thorns_wall", Vector2(x0 + 490, 405), {"s": Vector2(20, 300)})
			p.add("ring", Vector2(x0 + 470, 190))
			p.keep.append(Rect2(x0 + 300, 150, 200, 410))
			_enemy(p, "turret", Vector2(x0 + 200, 140), k)
		6:
			# Two storeys: the upper floor (y 360) runs the whole room; a cracked floor drops to the
			# lower hall and the exit. Only a ground pound breaks it.
			p.rock.append(Rect2(64, 360, x0 + 500 - 64, 60))
			p.rock.append(Rect2(x0 + 628, 360, 2240 - (x0 + 628), 60))
			p.add("cracked", Vector2(x0 + 564, 390))
			p.keep.append(Rect2(x0 + 470, 300, 316, 260))
			_enemy(p, "walker", Vector2(600, 340), k)
			_enemy(p, "charger", Vector2(1000, 336), k)
			_enemy(p, "ambusher", Vector2(x0 + 900, F - 20), k)
			_enemy(p, "flyer", Vector2(x0 + 300, 250), k)

func _lair(p: Plan, k: int) -> void:
	p.size = LAIR
	p.floor_y = LF
	p.ceil_h = 96.0
	p.left_open.append(Vector2(LF - 140, LF))
	p.floor_holes.append(Vector2(1436, 1564))
	p.rock.append(Rect2(1360, 96, 50, 540))
	p.ledges.append_array([Rect2(300, 560, 180, 20), Rect2(1000, 560, 180, 20)])
	p.keep.append(Rect2(100, 300, 1250, 468))
	p.keep.append(Rect2(1410, 600, 254, 168))
	p.add("boss", Vector2(1000, LF), {"k": k})
	p.add("heart", Vector2(1610, 730))

func _dawn(p: Plan) -> void:
	p.ceil_holes.append(Vector2(860, 988))
	p.keep.append(Rect2(860, 0, 128, 300))
	p.add("bench", Vector2(300, F))
	p.add("ending", Vector2(924, F - 90))

# Segments (384 px wide unless noted) ------------------------------------------------------------

func _seg_pit(p: Plan, sx: float) -> void:
	p.floor_holes.append(Vector2(sx + 136, sx + 248))
	p.rock.append(Rect2(sx + 136, 624, 112, 24))
	p.add("spikes", Vector2(sx + 192, 608), {"s": Vector2(112, 32)})
	p.keep.append(Rect2(sx + 120, 440, 144, 184))

func _seg_steps(p: Plan, sx: float, k: int) -> void:
	p.rock.append(Rect2(sx + 96, 480, 192, 80))
	_enemy(p, "walker", Vector2(sx + 192, 462), k)

## 768 wide: a lava crawlway 72 px high over stepping stones 128 px wide, 80 px apart: only a
## dash (96 px) crosses; the stones give time for its cooldown.
func _seg_dash_tunnel(p: Plan, sx: float) -> void:
	for hole in [Vector2(100, 180), Vector2(308, 388), Vector2(516, 596)]:
		p.floor_holes.append(Vector2(sx + hole.x, sx + hole.y))
	p.rock.append(Rect2(sx + 100, 630, 496, 18))
	p.rock.append(Rect2(sx + 60, 64, 600, 424))
	p.keep.append(Rect2(sx + 30, 488, 660, 72))
	p.add("lava", Vector2(sx + 100, 610), {"s": Vector2(496, 60)})

## A cliff 140 px high: the double jump.
func _seg_dj_cliff(p: Plan, sx: float) -> void:
	p.rock.append(Rect2(sx + 150, 420, 234, 140))
	p.keep.append(Rect2(sx + 40, 280, 110, 280))

## A chimney 128 px wide between a hanging pillar and a 360 px wall: wall jumps.
func _seg_wj_chimney(p: Plan, sx: float) -> void:
	p.rock.append(Rect2(sx + 24, 64, 48, 300))
	p.rock.append(Rect2(sx + 200, 200, 184, 360))
	p.keep.append(Rect2(sx + 72, 64, 128, 496))

## 768 wide: a raised ledge, then a 540 px chasm of thorns: the glide.
func _seg_glide_gap(p: Plan, sx: float) -> void:
	p.rock.append(Rect2(sx, 400, 160, 160))
	p.floor_holes.append(Vector2(sx + 160, sx + 700))
	p.rock.append(Rect2(sx + 160, 624, 540, 24))
	p.add("thorns", Vector2(sx + 430, 606), {"s": Vector2(540, 36)})
	p.add("checkpoint", Vector2(sx + 60, 400))
	p.keep.append(Rect2(sx + 150, 120, 560, 440))

## A low passage shut by a mirrored (reinforced) wall: the super attack.
func _seg_mirror_wall(p: Plan, sx: float) -> void:
	p.rock.append(Rect2(sx + 60, 64, 300, 296))
	p.add("mirror", Vector2(sx + 210, 460))
	p.keep.append(Rect2(sx + 60, 360, 300, 200))

## A 310 px block with thorns on its face and a grapple ring before it.
func _seg_grapple_ledge(p: Plan, sx: float) -> void:
	p.rock.append(Rect2(sx + 200, 250, 184, 310))
	p.add("thorns_wall", Vector2(sx + 190, 405), {"s": Vector2(20, 300)})
	p.add("ring", Vector2(sx + 170, 190))
	p.keep.append(Rect2(sx + 40, 120, 160, 440))

func _enemy(p: Plan, kind: String, pos: Vector2, k: int) -> void:
	p.add("enemy", pos, {"kind": kind, "k": k})

# Nodes ------------------------------------------------------------------------------------------

func _pack(k: int) -> Dictionary:
	var L: Dictionary = Levels.LIST[mini(k, 6)] if k < 7 else Levels.LIST[3]
	if k == 7:
		L = {"rock": "res://asset_packs/sunken_gardens/freeform/styles/garden_limestone.freeform.tres", "pack": "gardens"}
	if L.pack == "gardens":
		var sg := "res://asset_packs/sunken_gardens/freeform/"
		return {"rock": L.rock, "ledge": sg + "styles/garden_ledge.freeform.tres", "stamps": sg + "sunken_gardens.stamps.tres",
			"hanging": "ivy", "floor": PackedStringArray(["grass", "fern"] if k != 0 else ["moss"]),
			"structure": sg + "styles/sunken_ruin.freeform.tres",
			"structure_kinds": [MDSShapeGenerators.Kind.COLUMN, MDSShapeGenerators.Kind.ARCH],
			"leaf": "leaf_bg", "front": sg + "styles/garden_foreground.freeform.tres"}
	var mg := "res://asset_packs/mossgrove/freeform/"
	return {"rock": L.rock, "ledge": "", "stamps": mg + "mossgrove.stamps.tres", "hanging": "hanging",
		"floor": PackedStringArray(["moss", "fern"]), "structure": mg + "styles/jungle_foliage.freeform.tres",
		"structure_kinds": [MDSShapeGenerators.Kind.MOUND, MDSShapeGenerators.Kind.STALACTITES],
		"leaf": "leaf", "front": mg + "styles/foreground_silhouette.freeform.tres"}

func _make_root(world: MDSWorld, id: String, plan: Plan, k: int) -> Node2D:
	var root := Node2D.new()
	root.name = id.to_pascal_case()
	var bounds := Node2D.new()
	bounds.name = "MapBounds"
	root.add_child(bounds)
	var rect := ReferenceRect.new()
	rect.name = "Rect1"
	rect.editor_only = true
	rect.size = plan.size
	bounds.add_child(rect)
	var style: MDSFreeformStyle = load(_pack(k).rock)
	var group := Node2D.new()
	group.name = "Freeform"
	group.z_index = MDSRoomPainter.ITEM_GROUPS["Freeform"]
	root.add_child(group)
	var n := 0
	for r in plan.rock:
		if r.size.x <= 0.5 or r.size.y <= 0.5:
			continue
		n += 1
		_shape(group, "Rock%d" % n, r, style, false)
	n = 0
	for r in plan.ledges:
		n += 1
		_shape(group, "Ledge%d" % n, r, style, true)
	if not plan.keep.is_empty():
		var keep := Node2D.new()
		keep.name = "KeepClear"
		root.add_child(keep)
		n = 0
		for r in plan.keep:
			n += 1
			var area := ReferenceRect.new()
			area.name = "Area%d" % n
			area.editor_only = true
			area.position = r.position
			area.size = r.size
			area.add_to_group(&"mds_protected", true)
			keep.add_child(area)
	var effects := Node2D.new()
	effects.name = "Effects"
	root.add_child(effects)
	n = 0
	for o in plan.objects:
		n += 1
		_object(root, effects, o, n, id)
	return root

func _object(root: Node2D, effects: Node2D, o: Dictionary, n: int, room_id: String) -> void:
	var pos: Vector2 = o.p
	var k: int = o.get("k", _level_of(room_id))
	match o.t:
		"bench":
			var b := MDSBench.new()
			b.name = "Bench"
			b.position = pos
			root.add_child(b)
		"pip":
			var pip := MDSNPC.new()
			pip.name = "Pip"
			pip.npc_name = "Pip"
			pip.size = Vector2(28, 44)
			pip.dialogue = Story.dialogue(Story.PIP_TALK[k], "pip_%d" % k)
			pip.position = pos
			root.add_child(pip)
		"brannoc":
			var shop := MDSShop.new()
			shop.name = "Brannoc"
			shop.npc_name = "Brannoc"
			shop.shop_id = "brannoc_%d" % k
			shop.size = Vector2(36, 80)
			shop.dialogue = Story.dialogue(Story.BRANNOC[k], "brannoc_%d" % k)
			var inv := MDSShopInventory.new()
			inv.entries = [
				{"item": load(DATA_DIR + "/lamp_oil.tres"), "price": 30, "stock": -1, "condition": ""},
				{"item": load(DATA_DIR + "/heart_ember.tres"), "price": 160 + 40 * k, "stock": 1, "condition": ""},
			]
			shop.inventory = inv
			shop.position = pos
			root.add_child(shop)
		"lore":
			var t := MDSLoreTablet.new()
			t.name = "Memory%d" % o.i
			var lore: Array = Story.LORE[k][o.i]
			t.tablet_id = "%s_%d" % [Levels.LIST[k].key.to_lower(), o.i]
			t.title = lore[0]
			t.text = lore[1]
			t.prompt = "Remember"
			t.position = pos
			root.add_child(t)
		"intro":
			var tr := MDSDialogueTrigger.new()
			tr.name = "PipIntro"
			tr.dialogue = Story.dialogue(Story.PIP_INTRO[k], "intro_%d" % k)
			tr.trigger = MDSDialogueTrigger.Trigger.TOUCH
			tr.once = true
			tr.speaker_name = "Pip"
			tr.size = Vector2(260, 220)
			tr.position = pos
			root.add_child(tr)
		"ability":
			var a := MDSAbilityPickup.new()
			a.name = "Ability_" + Levels.LIST[k].ability
			a.ability = load("%s/%s.tres" % [DATA_DIR, Levels.LIST[k].ability])
			a.glow_color = Color(1.0, 0.7, 0.35)
			a.position = pos
			root.add_child(a)
		"mana":
			var m := MDSManaUpgrade.new()
			m.name = "SparkShard"
			m.position = pos
			root.add_child(m)
		"shard":
			var s := MDSManaUpgrade.new()
			s.name = "HiddenShard"
			s.position = pos
			root.add_child(s)
		"plate":
			var pl := MDSBreakable.new()
			pl.name = "CrackedPlate"
			pl.kind = "wall"
			pl.size = Vector2(96, 32)
			pl.color = Color(0.36, 0.32, 0.3)
			pl.position = pos
			root.add_child(pl)
		"cracked":
			var c := MDSBreakable.new()
			c.name = "CrackedFloor"
			c.kind = "cracked_floor"
			c.size = Vector2(128, 60)
			c.color = Color(0.3, 0.24, 0.38)
			c.position = pos
			root.add_child(c)
		"mirror":
			var mw := MDSBreakable.new()
			mw.name = "MirrorWall%d" % n
			mw.kind = "reinforced"
			mw.hits = 3
			mw.size = Vector2(48, 200)
			mw.color = Color(0.62, 0.55, 0.85)
			mw.position = pos
			root.add_child(mw)
		"checkpoint":
			var cp := MDSCheckpoint.new()
			cp.name = "Checkpoint%d" % n
			cp.position = pos
			root.add_child(cp)
		"spikes", "thorns", "thorns_wall":
			var hz := MDSHazard.new()
			hz.name = "Hazard%d" % n
			hz.look = MDSHazard.Look.SPIKES if o.t == "spikes" else MDSHazard.Look.THORNS
			hz.mode = MDSHazard.Mode.DAMAGE if o.t == "thorns_wall" else MDSHazard.Mode.RESPAWN
			hz.size = o.s
			hz.color = Color(0.7, 0.68, 0.74) if o.t == "spikes" else Color(0.3, 0.42, 0.26)
			hz.position = pos
			root.add_child(hz)
		"lava":
			var lava := MDSLava.new()
			lava.name = "Lava%d" % n
			lava.position = pos
			lava.size = o.s
			lava.damage = 1.0
			if k == 1:
				lava.liquid = MDSLava.Liquid.ACID
			elif k >= 5:
				lava.liquid = MDSLava.Liquid.CURSED
			effects.add_child(lava)
		"ring":
			var g := MDSGrapplePoint.new()
			g.name = "Ring%d" % n
			g.color = Color(1.0, 0.8, 0.45)
			g.position = pos
			root.add_child(g)
		"enemy":
			_add_enemy(root, o.kind, pos, k, n)
		"boss":
			_add_boss(root, k, pos)
		"heart":
			var h := MDSHealthUpgrade.new()
			h.name = "HeartEmber"
			h.fragments_per_upgrade = 1
			h.position = pos
			root.add_child(h)
		"ending":
			var e := Area2D.new()
			e.name = "EndingTrigger"
			e.set_script(load("res://game/scripts/ending_trigger.gd"))
			e.position = pos
			root.add_child(e)

func _add_enemy(root: Node2D, kind: String, pos: Vector2, k: int, n: int) -> void:
	var scene := load(TEMPLATES % kind) as PackedScene
	var e := scene.instantiate() as MDSEnemy
	e.name = "%s%d" % [kind.capitalize(), n]
	var d := MDSEnemyData.new()
	d.id = "%s_%d" % [kind, k]
	d.display_name = _enemy_name(kind)
	var hp := 3 + k
	if kind == "charger":
		hp += 2
	elif kind == "turret":
		hp = 2 + k / 2
	d.stats = MDSCombatStats.make(hp, 0, 1 if k < 4 else 2)
	d.currency_drop = Vector2i(3 + k * 2, 6 + k * 3)
	d.bestiary_text = _enemy_lore(kind)
	e.data = d
	e.position = pos
	root.add_child(e, true)

func _enemy_name(kind: String) -> String:
	return {"walker": "Ash Crawler", "flyer": "Lantern Moth", "charger": "Horned Shade", "turret": "Gloom Eye", "ambusher": "Grasping Hand"}.get(kind, kind)

func _enemy_lore(kind: String) -> String:
	return {
		"walker": "Little worries that crawl in circles. They never get anywhere, but they never stop.",
		"flyer": "Moths drawn to Wren's lantern. They mean no harm; they just can't help themselves.",
		"charger": "A thought that rushes in headfirst. Step aside and it will break itself on the wall.",
		"turret": "An eye that watches from the walls. It sees everything and understands nothing.",
		"ambusher": "Memories that grab when you least expect them.",
	}.get(kind, "")

func _add_boss(root: Node2D, k: int, floor_pos: Vector2) -> void:
	var L: Dictionary = Levels.LIST[k]
	var boss: MDSBoss
	var lift := 50.0
	if str(L.recipe).is_empty():
		boss = MDSBoss.new()
		boss.body_size = Vector2(120, 84)
		boss.attack_damage = 1
		boss.rest_time = 1.0
		boss.volley_count = 4
		var p1 := MDSBossPhase.new()
		p1.health_threshold = 1.0
		p1.attack_states = PackedStringArray(["Charge", "Swipe"])
		var p2 := MDSBossPhase.new()
		p2.health_threshold = 0.5
		p2.attack_states = PackedStringArray(["Slam", "Charge", "Volley"])
		p2.speed_multiplier = 1.25
		boss.phases = [p1, p2]
		lift = 42.0
	else:
		var mb := MDSMoveBoss.new()
		mb.recipe = L.recipe
		boss = mb
		lift = {"swooper": 300.0, "twin_swooper": 300.0, "hanging_matriarch": 480.0}.get(L.recipe, 60.0)
	boss.name = "Demon"
	boss.boss_name = L.demon
	var d := MDSEnemyData.new()
	d.id = "demon_%d" % k
	d.display_name = L.title
	d.stats = MDSCombatStats.make(L.boss_hp, 0, 1 if k < 3 else 2)
	d.currency_drop = Vector2i(60 + 20 * k, 90 + 30 * k)
	d.bestiary_text = "The demon of %s." % L.sin
	boss.data = d
	boss.intro_dialogue = Story.dialogue(Story.BOSS_INTRO[k], "boss_intro_%d" % k)
	boss.defeat_dialogue = Story.dialogue(Story.BOSS_DEFEAT[k], "boss_defeat_%d" % k)
	boss.position = floor_pos - Vector2(0, lift)
	root.add_child(boss)
	var door := MDSArenaDoor.new()
	door.name = "ArenaDoor"
	door.size = Vector2(40, 150)
	door.position = Vector2(110, LF - 75)
	root.add_child(door)
	var arena := MDSBossArena.new()
	arena.name = "Arena"
	arena.position = Vector2(820, 470)
	arena.size = Vector2(1100, 600)
	arena.frame_area = Rect2(64, 96, 1300, 672)
	root.add_child(arena)
	arena.boss = boss
	arena.doors = [door]
	var barrier := MDSGateBarrier.new()
	barrier.name = "LanternGate"
	barrier.requires = PackedStringArray(["boss:" + L.demon])
	barrier.bar_color = Color(0.3, 0.22, 0.26)
	barrier.position = Vector2(1385, LF - 66)
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 132)
	cs.shape = shape
	barrier.add_child(cs)
	root.add_child(barrier)

func _shape(parent: Node2D, shape_name: String, r: Rect2, style: MDSFreeformStyle, ledge: bool) -> void:
	var f := MDSFreeform.new()
	f.name = shape_name
	f.style = style
	f.smooth = false
	f.points = MDSGeometry.rect_polygon(r)
	if ledge:
		f.set_collision_override(MDSFreeformStyle.Role.PLATFORM, true)
	parent.add_child(f)

func _dress(world: MDSWorld, id: String, path: String, k: int) -> void:
	var pack := _pack(k)
	var painter := MDSRoomPainter.open(path, TileSet.new())
	if not painter:
		push_error("can't open " + path)
		return
	var conv := MDSFreeformConverter.new()
	conv.rock_style = load(pack.rock)
	if not str(pack.ledge).is_empty():
		conv.ledge_style = load(pack.ledge)
	conv.growth = GROWTH
	conv.seed_value = SEED + k
	conv.keep_old = false
	conv.use_world_room(world, id)
	var report := conv.convert(painter)
	if not str(report.error).is_empty():
		push_error("%s: %s" % [id, report.error])
	var deco := MDSFreeformDecorator.new()
	deco.stamp_set = load(pack.stamps)
	deco.hanging_category = pack.hanging
	deco.floor_categories = pack.floor
	deco.structure_style = load(pack.structure)
	deco.structure_kinds.assign(pack.structure_kinds)
	deco.leaf_category = pack.leaf
	deco.foreground_style = load(pack.front)
	deco.seed_value = SEED + k
	deco.use_world_room(world, id)
	deco.decorate(painter)
	var terrain := painter.root.get_node_or_null(^"Freeform") as CanvasItem
	if terrain and k < 7:
		terrain.modulate = Levels.LIST[k].get("rock_tint", Color.WHITE)
	var err := painter.save()
	for attempt in 6:
		if err == OK:
			break
		OS.delay_msec(500)
		err = painter.save()
	painter.free_instance()
	if err != OK:
		push_error("%s: save failed %s" % [id, error_string(err)])

# --- Game scene ----------------------------------------------------------------------------------

func _build_game_scene(world: MDSWorld) -> void:
	var err := MDSWorldSceneTools.create_game_scene(world, GAME_PATH, true)
	if err != OK:
		push_error("game scene: %s" % error_string(err))
		return
	var game := (load(GAME_PATH) as PackedScene).instantiate() as MDSWorldGame
	game.save_file = "user://ashes_save.json"
	game.exploration_file = "user://ashes_exploration.json"
	game.starting_room = "Cinder_Threshold"
	var visual := game.get_node("Player/Visual")
	visual.set_script(load("res://game/scripts/skins/hero_visual.gd"))
	var kit := game.get_node("Gameplay") as MDSGameplay
	kit.fragments_per_upgrade = 1
	kit.mana_fragments_per_upgrade = 3
	var abilities: Array[MDSAbilityData] = []
	for a in Story.ABILITIES:
		abilities.append(load("%s/%s.tres" % [DATA_DIR, a[0]]))
	kit.abilities_database = abilities
	var items: Array[MDSItemData] = [load(DATA_DIR + "/lamp_oil.tres"), load(DATA_DIR + "/heart_ember.tres")]
	kit.items_database = items
	var director := Node.new()
	director.name = "Director"
	director.set_script(load("res://game/scripts/director.gd"))
	game.add_child(director)
	director.owner = game
	var packed := PackedScene.new()
	packed.pack(game)
	var err2 := ResourceSaver.save(packed, GAME_PATH)
	for attempt in 6:
		if err2 == OK:
			break
		OS.delay_msec(500)
		err2 = ResourceSaver.save(packed, GAME_PATH)
	game.free()

static func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		if not c.owner and c != root:
			c.owner = root
		_own(c, root)
