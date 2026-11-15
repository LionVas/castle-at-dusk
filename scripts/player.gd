extends CharacterBody2D

const SPEED := 238.0
const ACCELERATION := 2400.0
const JUMP_SPEED := 452.0
const GRAVITY := 1320.0
const JUMP_GRACE := 0.10
const SPRITES := {
	"idle": preload("res://assets/game/huntress/idle.png"),
	"run": preload("res://assets/game/huntress/run.png"),
	"jump": preload("res://assets/game/huntress/jump.png"),
	"fall": preload("res://assets/game/huntress/fall.png"),
}

var _coyote_time := 0.0
var _jump_buffer := 0.0
var _animation := ""
var _animation_time := 0.0

@onready var sprite: Sprite2D = $Sprite


func _physics_process(delta: float) -> void:
	var axis := Input.get_axis(&"move_left", &"move_right")
	velocity.x = move_toward(velocity.x, axis * SPEED, ACCELERATION * delta)
	_coyote_time = JUMP_GRACE if is_on_floor() else maxf(0.0, _coyote_time - delta)
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
	_jump_buffer = JUMP_GRACE if Input.is_action_just_pressed(&"jump") else maxf(0.0, _jump_buffer - delta)
	if _jump_buffer > 0.0 and _coyote_time > 0.0:
		velocity.y = -JUMP_SPEED
		_jump_buffer = 0.0
		_coyote_time = 0.0
	# Releasing jump early gives a shorter jump over narrow breaks.
	if Input.is_action_just_released(&"jump") and velocity.y < -210.0:
		velocity.y = -210.0
	move_and_slide()
	_animate(axis, delta)


func _animate(axis: float, delta: float) -> void:
	var state := "idle"
	if not is_on_floor():
		state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 10.0:
		state = "run"
	if axis != 0.0:
		sprite.flip_h = axis < 0.0
	if state != _animation:
		_animation = state
		_animation_time = 0.0
		sprite.texture = SPRITES[state]
		sprite.hframes = roundi(sprite.texture.get_width() / 150.0)
	_animation_time += delta
	var fps := 14.0 if state == "run" else 9.0
	sprite.frame = int(_animation_time * fps) % sprite.hframes
