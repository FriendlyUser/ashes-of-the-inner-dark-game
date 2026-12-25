extends SceneTree
func _init() -> void:
	for p in ["res://asset_packs/mossgrove/freeform/styles/mossy_rock.freeform.tres", "res://asset_packs/mossgrove/freeform/styles/pale_shell.freeform.tres", "res://asset_packs/mossgrove/freeform/styles/deep_crystal.freeform.tres", "res://asset_packs/mossgrove/freeform/styles/jungle_foliage.freeform.tres", "res://asset_packs/sunken_gardens/freeform/styles/garden_limestone.freeform.tres", "res://asset_packs/sunken_gardens/freeform/styles/sunken_ruin.freeform.tres", "res://asset_packs/sunken_gardens/freeform/styles/sunken_deep.freeform.tres", "res://asset_packs/sunken_gardens/freeform/styles/garden_ledge.freeform.tres"]:
		var s: MDSFreeformStyle = load(p)
		print(p.get_file(), " role=", s.get("role"), " collision=", s.get("collision"), " fill_color=", s.get("fill_color"))
	quit(0)
