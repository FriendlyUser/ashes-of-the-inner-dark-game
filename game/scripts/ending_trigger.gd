extends Area2D
## In the Dawn room: when Wren lands, Pip's last words play, then the ending.

var _done := false

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = MDSGameplaySetup.player_detect_mask()
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(260, 200)
	cs.shape = r
	add_child(cs)
	body_entered.connect(_on_body)

func _on_body(b: Node) -> void:
	if _done or not b.is_in_group(&"player"):
		return
	_done = true
	await get_tree().create_timer(1.2).timeout
	var game := MDSWorldGame.instance
	var kit := MDSGameplay.find(game) if game else null
	Session.record_end(game, kit)
	if game:
		game.save_game()
	var box := get_tree().get_first_node_in_group(&"mds_dialogue_box")
	if box and box.has_method(&"start"):
		var d := Story.dialogue(Story.DAWN, "dawn")
		for line in d.lines:
			if not line.from_player:
				line.portrait = Sheets.portrait(line.speaker)
		box.call(&"start", d, null)
		if box.call(&"is_open"):
			await box.finished
	var fade := ColorRect.new()
	fade.color = Color(1.0, 0.92, 0.8, 0.0)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := CanvasLayer.new()
	layer.layer = 100
	layer.add_child(fade)
	get_tree().root.add_child(layer)
	var tw := layer.create_tween()
	tw.tween_property(fade, "color:a", 1.0, 2.0)
	await tw.finished
	get_tree().change_scene_to_file("res://game/screens/ending.tscn")
	layer.queue_free()
