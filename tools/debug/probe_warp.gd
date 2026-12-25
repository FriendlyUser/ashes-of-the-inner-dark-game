extends SceneTree
func _init() -> void:
	var g: Node = load("res://game/game.tscn").instantiate()
	root.add_child(g)
	for i in 8:
		await create_timer(0.5).timeout
		print(i, " changing=", g.changing_room, " room=", g.current_room, " paused=", paused)
	print("room=", g.current_room, " player=", g.player.global_position, " state=", g.player.machine.get_state())
	var rc: Node = g.get("room_camera")
	print("abilities=", g.get("abilities"))
	quit(0)
