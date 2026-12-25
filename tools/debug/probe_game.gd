extends SceneTree
func _init() -> void:
	var g: Node = load("res://game/game.tscn").instantiate()
	root.add_child(g)
	for i in 90:
		await process_frame
	var room: Node = null
	for c in g.get_children():
		if c.name.begins_with("Cinder"):
			room = c
	for n in ["Pip", "PipIntro", "Memory0", "Bench"]:
		var x := room.get_node_or_null(n)
		print(n, " -> ", x, " children=", x.get_children() if x else [], " self_mod=", x.self_modulate if x else null, " pos=", x.global_position if x else null)
	var box := get_first_node_in_group(&"mds_dialogue_box")
	print("box open=", box.call(&"is_open") if box else null)
	quit(0)
