extends "res://game/screens/slides.gd"
## The dawn, and the credits.

func _init() -> void:
	next_scene = "res://main.tscn"
	music_path = "res://game/audio/music/dawn.ogg"
	var all := []
	for who in ["dread", "murmur", "wrath", "lament", "vesper", "archivist", "hollow"]:
		all.append({"who": who, "lit": true})
	var st: Dictionary = Session.stats
	var stats_line := ""
	if not st.is_empty():
		stats_line = "\n\nJourney: %s   ·   Falls: %d" % [Session.time_text(float(st.get("time", 0.0))), int(st.get("deaths", 0))]
	slides = [
		{"set": "set04", "tint": Color(0.7, 0.6, 0.9), "ember": Color(1.0, 0.75, 0.4),
			"text": "Fear. Doubt. Anger. Grief. Shame. Regret. Guilt. Seven lanterns burned again in the Inner Dark.",
			"portraits": all},
		{"set": "set10", "tint": Color(1.0, 0.85, 0.7), "ember": Color(1.0, 0.85, 0.5),
			"text": "Wren woke at dawn by the hearth. It had gone cold in the night, so she lit it again.",
			"figures": [{"sheet": "wren", "anim": "idle", "x": 0.5, "y": 0.66, "scale": 4.0}]},
		{"set": "set03", "tint": Color(1.0, 0.8, 0.6), "ember": Color(1.0, 0.8, 0.45),
			"text": "That evening she lit the lamp on Mill Lane. And every evening after. Sometimes, in the flame, she hears a laugh.",
			"figures": [{"sheet": "wren", "anim": "idle", "x": 0.44, "y": 0.66, "scale": 4.0},
				{"sheet": "pip", "anim": "idle", "x": 0.56, "y": 0.5, "scale": 2.0}]},
		{"set": "set10", "tint": Color(0.6, 0.6, 0.75), "ember": Color(1.0, 0.85, 0.6),
			"text": "ASHES OF THE INNER DARK\nMade with Godot and the Metroidvania Developer System (MIT, Arun Soundararajan). Terrain and backgrounds from its Mossgrove, Sunken Gardens and Painted Parallax packs. Cast painted with the Mossgrove painting rig. Music and sound synthesized for this game." + stats_line,
			"figures": []},
	]
