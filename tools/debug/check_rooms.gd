extends SceneTree
## Runs MDS's physics room checks on every room: open gates, landable platforms, objects standing
## on ground, climbs with a plain jump (abilities aren't modelled, so ability rooms report climbs).
func _init() -> void:
	await process_frame
	var world := MDSWorld.load_world("res://game/world.mdsworld.json")
	var host := SubViewport.new()
	root.add_child(host)
	var only: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	for id in world.get_room_ids():
		if not only.is_empty() and not id.begins_with(only):
			continue
		var scene: Node = load(world.get_scene_path(id)).instantiate()
		var check := MDSRoomCheck.new({"size": [28.0, 60.0], "jump_velocity": 520.0, "gravity": 1500.0, "run_speed": 260.0, "head_clearance": 70.0})
		check.passages = MDSRoomCheck.passages_from_world(world, id)
		check.room_rects = world.get_local_rects(id)
		check.build_from_scene(scene, host)
		var issues: Array = check.run()
		check.free_proxy()
		scene.free()
		var kinds := {}
		for i in issues:
			kinds[i.kind] = kinds.get(i.kind, 0) + 1
		print(id, ": ", kinds if not issues.is_empty() else "ok")
		for i in issues:
			if i.kind != "climb":
				print("    ", i.kind, " ", i.message, " @", i.pos)
	quit(0)
