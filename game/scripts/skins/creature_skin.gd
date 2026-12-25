extends Node2D
## The painted look of an enemy, demon or NPC, added by the Director as the creature's "Visual"
## (MDSHealth flashes the node named Visual). The creature's own placeholder drawing is hidden with
## self_modulate; this plays its sheet, mirrored by its facing, with "attack" while it attacks and
## "hurt" while it reels, and a little breathing motion of its own.

## States in which a creature isn't attacking (anything else plays "attack" when the sheet has it).
const CALM := ["Idle", "BossIdle", "Dormant", "Patrol", "Turn", "Chase", "Hover", "Return", "Hidden",
	"Retreat", "Hurt", "Dead", "Stagger", "MoveStagger", "Stunned", "BossDead", "Rest", "Wait", "Fly"]

var sheet := ""
var anchor := "feet" ## feet: the sheet's origin at the body's bottom; center: at the body's centre
var art_scale := 1.0
var tint := Color.WHITE
var bob := 0.0
var flip_with_facing := true
var hide_when_hidden := false

var sprite: AnimatedSprite2D
var flip: Node2D
var body: Node2D
var _t := 0.0
var _last_state := ""
var _idle := &"idle"

func setup(p_sheet: String, p_anchor := "feet", p_scale := 1.0, p_tint := Color.WHITE, p_bob := 0.0) -> void:
	sheet = p_sheet
	anchor = p_anchor
	art_scale = p_scale
	tint = p_tint
	bob = p_bob

func _ready() -> void:
	body = get_parent() as Node2D
	z_index = 3
	_t = randf() * 10.0
	flip = Node2D.new()
	flip.name = "Flip"
	flip.use_parent_material = true
	add_child(flip)
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.use_parent_material = true
	sprite.centered = false
	if has_meta(&"frames"):
		var fm: Array = get_meta(&"frames")
		sprite.sprite_frames = load(fm[0])
		sprite.offset = -(fm[1] as Vector2)
	else:
		sprite.sprite_frames = Sheets.frames(sheet)
		sprite.offset = -Sheets.origin(sheet)
	sprite.modulate = tint
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	flip.add_child(sprite)
	flip.scale = Vector2(art_scale, art_scale)
	if anchor == "feet":
		var size: Variant = body.get("body_size") if body else null
		if size == null:
			size = body.get("size") if body else Vector2(0, 60)
		flip.position.y = (size as Vector2).y * 0.5
	_idle = &"idle" if sprite.sprite_frames.has_animation(&"idle") else sprite.sprite_frames.get_animation_names()[0]
	sprite.play(_idle)

func _process(delta: float) -> void:
	if not is_instance_valid(body) or not sprite:
		return
	_t += delta
	var facing := 1
	var f: Variant = body.get("facing")
	if f != null:
		facing = int(f)
	var sx := art_scale * (-1.0 if flip_with_facing and facing < 0 else 1.0)
	var breathe := 1.0 + sin(_t * 2.4) * 0.015
	flip.scale = Vector2(sx, art_scale * breathe)
	sprite.position.y = sin(_t * 3.0) * bob
	var state := _state()
	if hide_when_hidden:
		sprite.visible = state != "Hidden"
	var frames := sprite.sprite_frames
	var anim := _idle
	if state in ["Hurt", "Stagger", "MoveStagger", "Stunned"] and frames.has_animation(&"hurt"):
		anim = &"hurt"
	elif not state.is_empty() and not state in CALM and frames.has_animation(&"attack"):
		anim = &"attack"
	elif state in ["Run", "Chase", "Charge", "BossCharge"] and frames.has_animation(&"run"):
		anim = &"run"
	if hide_when_hidden and state == "Reveal" and _last_state != "Reveal":
		sprite.play(_idle)
		sprite.frame = 0
	elif sprite.animation != anim:
		sprite.play(anim)
	_last_state = state

func _state() -> String:
	var m: Variant = body.get("machine")
	if m is Object and is_instance_valid(m) and (m as Object).has_method(&"get_state"):
		return String((m as Object).call(&"get_state"))
	return ""
