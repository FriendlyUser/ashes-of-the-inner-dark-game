extends Control
## A painted backdrop for the story screens: layers of the painted parallax pack, each scaled to a
## share of the screen's height, standing on the bottom edge and drifting sideways at its own speed.
## Plus embers (or motes) rising, and a tint.

const LAYERS := "res://asset_packs/painted_parallax/layers/"

var layers: Array[Dictionary] = []
var tint := Color.WHITE
var ember_color := Color(1.0, 0.6, 0.25)
var ember_count := 60
var ember_rise := 40.0
var _t := 0.0
var _embers: Array[Vector4] = []

func use_set(set_name: String, p_tint := Color.WHITE) -> void:
	tint = p_tint
	layers.clear()
	var dir := LAYERS + set_name + "/"
	var i := 1
	while ResourceLoader.exists(dir + "layer%d.webp" % i):
		var tex := load(dir + "layer%d.webp" % i) as Texture2D
		var h := 1.0 if i == 1 else 0.55 + 0.1 * i
		layers.append({"tex": tex, "speed": 3.0 + 7.0 * i, "h": minf(h, 1.0), "tint": Color(1, 1, 1).darkened(0.08 * (i - 1))})
		i += 1
	queue_redraw()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for k in ember_count:
		_embers.append(Vector4(r.randf(), r.randf(), r.randf_range(0.5, 1.5), r.randf() * TAU))

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var s := size
	draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.03, 0.05))
	for i in layers.size():
		var L: Dictionary = layers[i]
		var tex: Texture2D = L.tex
		var scale := (s.y * float(L.h)) / tex.get_height()
		if i == 0:
			scale = maxf(scale, s.x / tex.get_width())
		var w := tex.get_width() * scale
		var h := tex.get_height() * scale
		var y := s.y - h
		var off := fmod(_t * float(L.speed), w)
		var x := -off
		while x < s.x:
			draw_texture_rect(tex, Rect2(x, y, w + 1.0, h), false, tint * (L.tint as Color))
			x += w
	for e in _embers:
		var px := fposmod(e.x * s.x + sin(_t * 0.6 + e.w) * 30.0, s.x)
		var py := fposmod(e.y * s.y - _t * ember_rise * e.z, s.y + 40.0) - 20.0
		var a := 0.35 + 0.35 * sin(_t * 3.0 * e.z + e.w)
		draw_circle(Vector2(px, py), 1.4 * e.z + 0.6, Color(ember_color, a))
		draw_circle(Vector2(px, py), 5.0 * e.z, Color(ember_color, a * 0.12))
