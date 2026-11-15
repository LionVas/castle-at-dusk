extends CharacterBody2D

const Sound := preload("res://scripts/castle_audio.gd")

const SPEED := 238.0
const ACCELERATION := 2400.0
const JUMP_SPEED := 452.0
const GRAVITY := 1320.0
const JUMP_GRACE := 0.10
const MAX_HEALTH := 100
const ATTACK_DAMAGE := 25
const ATTACK_FPS := 13.0
const FIRST_STRIKE_FRAME := 2
const ATTACK_REACH := 29.0
const FRAMES := {
	"idle": [0, 1, 2, 3, 4, 5],
	"run": [12, 13, 14, 15, 16],
	"jump": [22, 23, 24],
	"fall": [24, 25, 26],
	"attack": [8, 9, 10, 11],
}
# The source jump frames already move vertically inside their cells.
# Reanchor them at the feet because the body supplies the actual jump motion.
const AIR_FRAME_OFFSET := {22: 68.0, 23: 111.0, 24: 118.0, 25: 26.0, 26: -2.0}

signal health_changed(current: int, maximum: int)
signal defeated

var health := MAX_HEALTH
var _coyote_time := 0.0
var _jump_buffer := 0.0
var _animation := ""
var _animation_time := 0.0
var _facing := 1
var _attack_time := -1.0
var _attack_hits := {}
var _step_distance := 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var strike: ShapeCast2D = $Strike
@onready var _audio := get_node("/root/CastleAudio") as Sound


func _physics_process(delta: float) -> void:
	var was_grounded := is_on_floor()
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
	var fall_speed := velocity.y
	move_and_slide()
	if was_grounded and is_on_floor() and absf(velocity.x) > 40.0:
		_step_distance += absf(get_position_delta().x)
		if _step_distance >= 42.0:
			_step_distance = 0.0
			_audio.play_at(global_position, Sound.STEPS.pick_random(), -17.0)
	else:
		_step_distance = 0.0
	if not was_grounded and is_on_floor() and fall_speed >= 150.0:
		_audio.play_at(global_position, Sound.LANDING, -18.0)

	if _attack_time < 0.0:
		if axis != 0.0:
			_facing = 1 if axis > 0.0 else -1
		if Input.is_action_just_pressed(&"attack") and health > 0:
			_attack_time = 0.0
			_attack_hits.clear()
			strike.position.x = _facing * ATTACK_REACH
			_audio.play_at(global_position, Sound.WEAPON_READY, -22.0)
	if _attack_time >= 0.0:
		var frame_index := floori(_attack_time * ATTACK_FPS)
		if frame_index < FRAMES["attack"].size():
			_show_frame(FRAMES["attack"][frame_index])
			if frame_index >= FIRST_STRIKE_FRAME:
				_hit_targets()
			_attack_time += delta
			return
		_attack_time = -1.0
		_animation = ""
	_animate(delta)


func take_damage(amount: int) -> void:
	var remaining := maxi(0, health - maxi(0, amount))
	if remaining != health:
		health = remaining
		_audio.play_at(global_position, Sound.BODY_HIT, -12.0)
		health_changed.emit(health, MAX_HEALTH)
		if health == 0:
			defeated.emit()


func _hit_targets() -> void:
	strike.force_shapecast_update()
	for index in range(strike.get_collision_count()):
		var target := strike.get_collider(index)
		if not is_instance_valid(target) or not target.has_method("take_damage"):
			continue
		var id := target.get_instance_id()
		if not _attack_hits.has(id):
			_attack_hits[id] = true
			target.take_damage(ATTACK_DAMAGE)


func _animate(delta: float) -> void:
	var state := "idle"
	if not is_on_floor():
		state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 10.0:
		state = "run"
	if state != _animation:
		_animation = state
		_animation_time = 0.0
	_animation_time += delta
	var fps := 14.0 if state == "run" else 9.0
	var frames: Array = FRAMES[state]
	var index := floori(_animation_time * fps)
	if state == "jump" or state == "fall":
		index = mini(index, frames.size() - 1)
	else:
		index %= frames.size()
	_show_frame(frames[index])


func _show_frame(frame: int) -> void:
	sprite.flip_h = _facing < 0
	sprite.position.x = _facing * 5.0
	sprite.offset.y = AIR_FRAME_OFFSET.get(frame, 0.0)
	sprite.frame = frame
