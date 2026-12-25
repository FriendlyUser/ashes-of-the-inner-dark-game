extends "res://game/screens/slides.gd"
## The story so far.

func _init() -> void:
	next_scene = "res://game/game.tscn"
	music_path = "res://game/audio/music/title.ogg"
	slides = [
		{"set": "set02", "tint": Color(1.0, 0.55, 0.4), "ember": Color(1.0, 0.5, 0.2),
			"text": "Seven years ago, the town of Emberfall burned.",
			"figures": []},
		{"set": "set02", "tint": Color(0.55, 0.5, 0.7), "ember": Color(1.0, 0.6, 0.3),
			"text": "Wren was its lamplighter. On the night of the Great Burning she stayed home. She was afraid of the dark lane by the mill.",
			"figures": [{"sheet": "wren", "anim": "rest", "x": 0.5, "y": 0.66, "scale": 4.0}]},
		{"set": "set09", "tint": Color(0.75, 0.45, 0.4), "ember": Color(1.0, 0.45, 0.2),
			"text": "The lanes went unlit. The fire spread unseen. Her little brother, Tamsin, went to the mill for flour, and he never came home.",
			"figures": []},
		{"set": "set04", "tint": Color(0.5, 0.55, 0.75), "ember": Color(0.6, 0.8, 1.0),
			"text": "Wren stopped speaking. She stopped lighting lamps. One night, by a cold hearth, she fell asleep...",
			"figures": [{"sheet": "wren", "anim": "rest", "x": 0.5, "y": 0.66, "scale": 4.0, "tint": Color(0.7, 0.7, 0.85)}]},
		{"set": "set04", "tint": Color(0.35, 0.3, 0.5), "ember": Color(1.0, 0.65, 0.3),
			"text": "...and fell into the Inner Dark, where seven demons had grown around seven lanterns that had gone out.",
			"figures": [{"sheet": "wren", "anim": "fall", "x": 0.5, "y": 0.5, "scale": 4.0, "rot": 0.3},
				{"sheet": "pip", "anim": "idle", "x": 0.62, "y": 0.36, "scale": 2.0}]},
	]
