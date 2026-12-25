extends SceneTree
## Plays each level's ability gate with simulated input, with and without the ability:
##   godot --headless --path . --script res://tools/debug/gate_tests.gd [-- <filter>]
## Each case: the room, where the player starts (room coordinates), the abilities it has, the
## inputs, and a check on where it ends up. Enemies are cleared first.

var game: MDSWorldGame
var player: MDSPlayer
var kit: MDSGameplay
var _held := {}
var _hurt := 0

const ALL := ["dash", "double_jump", "wall_jump", "glide", "super_attack", "grapple", "ground_pound"]

func _init() -> void:
	await process_frame
	game = (load("res://game/game.tscn") as PackedScene).instantiate() as MDSWorldGame
	game.load_on_start = false
	game.save_file = ""
	game.exploration_file = ""
	root.add_child(game)
	await create_timer(1.0).timeout
	player = game.player as MDSPlayer
	kit = MDSGameplay.find(game)
	kit.show_ability_popups = false
	var h := player.get_node("Health")
	h.damaged.connect(func(_i: Variant) -> void:
		_hurt += 1
		h.heal_full())
	var args := OS.get_cmdline_user_args()
	var k := int(args[0])
	var with_it := args.size() < 2 or args[1] != "without"
	var ok: bool = await _case(k, ALL.slice(0, k + 1) if with_it else ALL.slice(0, k))
	print("RESULT %s %s %s" % [Levels.LIST[k].key, "with" if with_it else "without", ok])
	quit(0)

func _case(k: int, abilities: Array) -> bool:
	var key: String = Levels.LIST[k].key
	var room := key + "_Trial"
	game.abilities.clear()
	for a in abilities:
		game.abilities[a] = true
	if game.current_room != room:
		game.load_room(room)
		var waited := 0
		while (game.changing_room or game.current_room != room) and waited < 600:
			await physics_frame
			waited += 1
		await create_timer(0.4).timeout
	for e in get_nodes_in_group(&"enemy"):
		e.queue_free()
	await physics_frame
	var x0 := 1150.0
	var starts := [Vector2(x0 + 140, 530), Vector2(x0 + 60, 530), Vector2(x0 + 340, 530), Vector2(x0 + 150, 368),
		Vector2(x0 + 150, 530), Vector2(x0 + 380, 530), Vector2(x0 + 564, 328)]
	_place(starts[k])
	player.get_node("Health").revive()
	player.get_node("Health").heal_full()
	_hurt = 0
	await create_timer(0.3).timeout
	var ok := false
	match k:
		0:
			for i in 400:
				if _pos().x > x0 + 760:
					break
				if player.is_on_floor() and not _floor_ahead(18.0):
					_steer(0)
					await create_timer(0.36).timeout
					_steer(1)
					await _tap(&"dash")
					await create_timer(0.25).timeout
				else:
					_steer(1)
					await physics_frame
			_steer(1)
			await create_timer(0.5).timeout
			ok = _pos().x > x0 + 760 and _hurt == 0
		1:
			_steer(1)
			for i in 5:
				await _tap(&"jump", 0.3)
				await create_timer(0.05).timeout
				await _tap(&"jump", 0.3)
				await create_timer(0.5).timeout
			ok = _pos().y < 300 and _pos().x > x0 + 520
		2:
			await _tap(&"jump", 0.3)
			await create_timer(0.02).timeout
			await _tap(&"jump", 0.3)
			var dir := 1
			for i in 16:
				_steer(dir)
				var t := 0.0
				while t < 0.35 and not player.is_on_wall():
					await physics_frame
					t += 1.0 / 60.0
				_press(&"jump")
				dir = -dir
				_steer(dir)
				await create_timer(0.22).timeout
				_let_go(&"jump")
				if _pos().y < 150:
					break
			_steer(1)
			await create_timer(1.0).timeout
			ok = _pos().y < 200 and _pos().x > x0 + 410
		3:
			_steer(1)
			await _tap(&"jump", 0.3)
			await create_timer(0.02).timeout
			_press(&"jump")
			await create_timer(3.2).timeout
			_let_go(&"jump")
			ok = _pos().x > x0 + 860 and _hurt == 0
		4:
			_steer(1)
			for i in 30:
				await _tap(&"attack")
				await create_timer(0.22).timeout
			ok = _pos().x > x0 + 800
		5:
			await _tap(&"jump", 0.3)
			await create_timer(0.02).timeout
			await _tap(&"jump", 0.25)
			await _tap(&"grapple")
			_steer(1)
			await create_timer(1.6).timeout
			ok = _pos().y < 250 and _pos().x > x0 + 500
		6:
			await _tap(&"jump", 0.2)
			await create_timer(0.25).timeout
			_hold(&"move_down")
			await _tap(&"dash")
			await create_timer(0.2).timeout
			_let_go(&"move_down")
			await create_timer(1.0).timeout
			ok = _pos().y > 430
	if game.current_room != room:
		ok = true # went through the exit into the next room
	print("  %s with %s -> pos %s hurt %d ok=%s" % [room, abilities.back() if not abilities.is_empty() else "-", _pos().round(), _hurt, ok])
	_let_go_all()
	await create_timer(0.3).timeout
	return ok

func _place(p: Vector2) -> void:
	player.global_position = game.world.get_origin(game.current_room) + p
	player.velocity = Vector2.ZERO

func _pos() -> Vector2:
	return player.global_position - game.world.get_origin(game.current_room)

func _hold(action: StringName) -> void:
	Input.action_press(action)
	_held[action] = true

func _let_go(action: StringName) -> void:
	if _held.has(action):
		Input.action_release(action)
		_held.erase(action)

func _let_go_all() -> void:
	for a in _held.keys():
		Input.action_release(a)
	_held.clear()

func _press(action: StringName) -> void:
	_hold(action)
	player.buffer.press(String(action))

func _tap(action: StringName, hold := 0.0) -> void:
	_press(action)
	await physics_frame
	await physics_frame
	if hold > 0.0:
		await create_timer(hold).timeout
	_let_go(action)

## Whether there is floor just ahead of the player's feet (to the right).
func _floor_ahead(dx: float) -> bool:
	var from := player.global_position + Vector2(14.0 + dx, 20.0)
	var q := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 40), 1)
	return not player.get_world_2d().direct_space_state.intersect_ray(q).is_empty()

func _steer(dir: int) -> void:
	if dir < 0:
		_hold(&"move_left")
	else:
		_let_go(&"move_left")
	if dir > 0:
		_hold(&"move_right")
	else:
		_let_go(&"move_right")
