extends SceneTree
func _init() -> void:
	var g: Node = load("res://game/game.tscn").instantiate()
	root.add_child(g)
	await create_timer(2.5).timeout
	var room: Node = null
	for c in g.get_children():
		if c.name.begins_with("Cinder"):
			room = c
	var pip := room.get_node("Pip")
	var v := pip.get_node("Visual")
	var spr: AnimatedSprite2D = v.get("sprite")
	print("skin z=", v.z_index, " vis=", v.visible, " sprite=", spr, " anim=", spr.animation, " frames=", spr.sprite_frames.get_frame_count(spr.animation), " gpos=", spr.global_position, " offset=", spr.offset, " scale=", v.get("flip").scale, " modulate=", spr.modulate, " playing=", spr.is_playing())
	var tex := spr.sprite_frames.get_frame_texture(spr.animation, 0)
	print("tex=", tex, " size=", tex.get_size() if tex else null)
	var box := get_first_node_in_group(&"mds_dialogue_box")
	print("box open=", box.call(&"is_open"), " paused=", paused)
	quit(0)
