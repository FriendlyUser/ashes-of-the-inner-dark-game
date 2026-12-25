extends SceneTree
## Each lair: the fight starts when Wren walks in, the demon wears its skin, defeating it opens the
## lantern gate, and the hole behind it drops into the next level.
##   godot --headless --path . --script res://tools/debug/boss_tests.gd -- <level index>

var game: MDSWorldGame
var player: MDSPlayer
var _held := {}

func _init() -> void:
	await process_frame
	var k := int(OS.get_cmdline_user_args()[0])
	game = (load("res://game/game.tscn") as PackedScene).instantiate() as MDSWorldGame
	game.load_on_start = false
	game.save_file = ""
	game.exploration_file = ""
	root.add_child(game)
	await create_timer(1.0).timeout
	player = game.player as MDSPlayer
	var kit := MDSGameplay.find(game)
	kit.show_ability_popups = false
	var h := player.get_node("Health")
	h.damaged.connect(func(_i: Variant) -> void: h.heal_full())
	var L: Dictionary = Levels.LIST[k]
	var room: String = L.key + "_Lair"
	game.load_room(room)
	var w := 0
	while (game.changing_room or game.current_room != room) and w < 600:
		await physics_frame
		w += 1
	await create_timer(0.5).timeout
	var o := game.world.get_origin(room)
	player.global_position = o + Vector2(500, 700)
	await create_timer(1.5).timeout
	_close_dialogue()
	await create_timer(1.0).timeout
	var boss: MDSBoss = null
	for b in get_nodes_in_group(&"boss"):
		boss = b
	var skin := boss.get_node_or_null("Visual") if boss else null
	var state := String(boss.machine.get_state()) if boss and boss.machine else "?"
	print("  boss=", boss.boss_name if boss else null, " hp=", boss.health.current if boss else -1, " state=", state, " skin=", skin.get("sheet") if skin else null)
	for i in 16:
		for b in get_nodes_in_group(&"boss"):
			if b.health and b.health.current > 0:
				b.health.take_damage(9999)
		await create_timer(0.5).timeout
		_close_dialogue()
	var defeated := game.is_boss_defeated(L.demon)
	# Walk through the lantern gate and drop down the hole.
	_close_dialogue()
	player.global_position = o + Vector2(1300, 700)
	Input.action_press(&"move_right")
	var next: String = "Dawn" if k == 6 else Levels.LIST[k + 1].key + "_Threshold"
	var t := 0
	while game.current_room != next and t < 400:
		await physics_frame
		t += 1
		_close_dialogue()
		if (player.global_position - o).x > 1490:
			Input.action_release(&"move_right")
	Input.action_release(&"move_right")
	print("RESULT %s started=%s defeated=%s next=%s (now in %s)" % [L.key, state != "Dormant", defeated, game.current_room == next, game.current_room])
	quit(0)

func _close_dialogue() -> void:
	var box := get_first_node_in_group(&"mds_dialogue_box")
	if box and box.call(&"is_open"):
		box.call(&"end")
	paused = false
