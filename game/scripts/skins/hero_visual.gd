extends Node2D
## Wren: the player's "Visual" (MDSPlayer calls set_pose every physics frame). Plays the painted
## sheet game/art/wren.png, mirrored by facing, with the attack animation over any state while
## the attack controller swings. The hit-flash material set on this node reaches the sprite.

const STATE_ANIMS := {
	&"Idle": &"idle", &"Run": &"run", &"Jump": &"jump", &"WallJump": &"jump", &"Fall": &"fall",
	&"Glide": &"glide", &"Dash": &"dash", &"AirDash": &"dash", &"Slide": &"dash", &"Grapple": &"dash",
	&"GroundPound": &"dash", &"WallSlide": &"wall_slide", &"LedgeGrab": &"wall_slide", &"LedgeClimb": &"jump",
	&"Climb": &"jump", &"Swim": &"fall", &"Attack": &"attack", &"Hurt": &"hurt", &"Dead": &"hurt",
	&"Rest": &"rest", &"Crouch": &"rest",
}

var sprite: AnimatedSprite2D
var flip: Node2D
var _state: StringName = &"Idle"
var _facing := 1
var _attacking := 0.0
var _player: Node

func _ready() -> void:
	flip = Node2D.new()
	flip.name = "Flip"
	flip.use_parent_material = true
	flip.position = Vector2(0, 30)
	add_child(flip)
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.use_parent_material = true
	sprite.centered = false
	sprite.sprite_frames = Sheets.frames("wren")
	sprite.offset = -Sheets.origin("wren")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	flip.add_child(sprite)
	sprite.play(&"idle")
	_player = get_parent()
	call_deferred("_hook_attacks")

func _hook_attacks() -> void:
	var c: Variant = _player.get("attacks") if _player else null
	if c is Object and (c as Object).has_signal(&"attack_started"):
		(c as Object).connect(&"attack_started", _on_attack)

func _on_attack(_a: Variant) -> void:
	_attacking = 0.28
	sprite.play(&"attack")
	sprite.frame = 0

func set_pose(state: StringName, facing: int, _velocity: Vector2, _height_share: float) -> void:
	_state = state
	_facing = facing

func play(_animation: StringName) -> void:
	pass

func _process(delta: float) -> void:
	if not sprite:
		return
	flip.scale.x = -1.0 if _facing < 0 else 1.0
	_attacking = maxf(0.0, _attacking - delta)
	if _attacking > 0.0 and _state != &"Hurt" and _state != &"Dead":
		return
	var anim: StringName = STATE_ANIMS.get(_state, &"idle")
	if _state == &"Locked":
		return
	if sprite.animation != anim:
		sprite.play(anim)
