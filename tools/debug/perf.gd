extends SceneTree
func _init() -> void:
	await process_frame
	var game := (load("res://game/game.tscn") as PackedScene).instantiate() as MDSWorldGame
	game.load_on_start = false
	game.save_file = ""
	game.exploration_file = ""
	root.add_child(game)
	await create_timer(1.0).timeout
	for room in ["Cinder_Lair", "Root_Path", "Mirror_Trial"]:
		game.load_room(room, "left1")
		await create_timer(1.5).timeout
		var t0 := Time.get_ticks_usec()
		for i in 120:
			await process_frame
		var ms := (Time.get_ticks_usec() - t0) / 120000.0
		print("%s: %.2f ms/frame (process %.2f ms, physics %.2f ms)" % [room, ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	quit(0)
