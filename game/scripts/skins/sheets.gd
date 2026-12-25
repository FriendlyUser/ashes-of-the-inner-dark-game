class_name Sheets
extends RefCounted
## Loads the painted sheets in res://game/art (a PNG and its JSON frame table, written by
## tools/art/paint_cast.py) as SpriteFrames, cached.

const ART := "res://game/art/"

static var _frames := {}
static var _meta := {}
static var _portraits := {}

static func meta(sheet: String) -> Dictionary:
	if not _meta.has(sheet):
		var f := FileAccess.open(ART + sheet + ".json", FileAccess.READ)
		_meta[sheet] = JSON.parse_string(f.get_as_text()) if f else {}
	return _meta[sheet]

static func frames(sheet: String) -> SpriteFrames:
	if _frames.has(sheet):
		return _frames[sheet]
	var tex := load(ART + sheet + ".png") as Texture2D
	var m := meta(sheet)
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	var anims: Dictionary = m.get("anims", {})
	for name in anims:
		var a: Dictionary = anims[name]
		sf.add_animation(name)
		sf.set_animation_speed(name, float(a.get("fps", 8)))
		sf.set_animation_loop(name, bool(a.get("loop", true)))
		for r in a.get("frames", []):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(r[0], r[1], r[2], r[3])
			sf.add_frame(name, at)
	_frames[sheet] = sf
	return sf

## The sheet's origin (feet or centre) in frame pixels.
static func origin(sheet: String) -> Vector2:
	var o: Array = meta(sheet).get("origin", [0, 0])
	return Vector2(o[0], o[1])

static func portrait(speaker: String) -> Texture2D:
	var key := speaker.to_lower().replace("the ", "").replace(" ", "_")
	var file: String = {"dread": "dread", "murmur": "murmur", "wrath": "wrath", "lament": "lament", "vesper": "vesper",
		"archivist": "archivist", "hollow": "hollow", "pip": "pip", "brannoc": "brannoc", "wren": "wren"}.get(key, "")
	if file.is_empty():
		return null
	if not _portraits.has(file):
		_portraits[file] = load(ART + "portraits/" + file + ".png")
	return _portraits[file]
