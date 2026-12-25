extends SceneTree
func _init() -> void:
	var t: Control = load("res://main.tscn").instantiate()
	root.add_child(t)
	await process_frame
	await process_frame
	var bg: Control = t.get_child(0)
	print("bg=", bg, " size=", bg.size, " layers=", bg.get("layers").size(), " visible=", bg.visible, " title size=", t.size)
	print(ResourceLoader.exists("res://asset_packs/painted_parallax/layers/set09/layer1.webp"))
	quit(0)
