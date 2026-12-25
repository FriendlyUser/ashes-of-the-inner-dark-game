extends SceneTree
func _init() -> void:
	await process_frame
	var game := (load("res://game/game.tscn") as PackedScene).instantiate() as MDSWorldGame
	game.load_on_start = false
	game.save_file = ""
	game.exploration_file = ""
	root.add_child(game)
	await create_timer(1.0).timeout
	game.load_room("Dawn")
	await create_timer(1.5).timeout
	game.player.global_position = game.world.get_origin("Dawn") + Vector2(924, 520)
	for i in 30:
		await create_timer(0.4).timeout
		var box := get_first_node_in_group(&"mds_dialogue_box")
		if box and box.call(&"is_open"):
			print("  dialogue line: ", box.get("line_index"))
			box.call(&"end")
		if current_scene and current_scene.name == "Ending":
			break
	print("RESULT ending scene=", current_scene.name if current_scene else null, " stats=", Session.stats)
	quit(0)
