extends SceneTree
func _init() -> void:
	var id: String = OS.get_cmdline_user_args()[0]
	var path := "res://game/rooms/%s.tscn" % id.to_lower()
	var p := MDSRoomPainter.open(path, TileSet.new())
	print("items_root=", p.items_root, " path=", p.items_root.get_path() if p.items_root else "")
	var shapes := MDSFreeform.shapes_in(p.items_root)
	print("shapes=", shapes.size())
	var c := 0
	for f in shapes:
		if f.is_collider():
			c += 1
	print("colliders=", c)
	p.free_instance()
	quit(0)
