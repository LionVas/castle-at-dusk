extends CharacterBody2D

const Player := preload("res://scripts/player.gd")
const TERRAIN_MASK := 1
const MAX_HEALTH := 50
const DAMAGE := 15
const GRAVITY := 1320.0
const PATROL_SPEED := 48.0
const CHASE_SPEED := 104.0
const ALERT_REACH := 146.0
const START_ATTACK_REACH := 42.0
const STRIKE_REACH := 50.0
const VERTICAL_REACH := 27.0
const ATTACK_FPS := 12.0
const STRIKE_TIME := 3.0 / ATTACK_FPS
const ATTACK_DURATION := 5.0 / ATTACK_FPS
const RECOVERY := 0.58
const HURT_DURATION := 0.20
const DEATH_DURATION := 0.8
const SPRITES := {
	&"idle": preload("res://assets/game/huntress/idle.png"),
	&"run": preload("res://assets/game/huntress/run.png"),
	&"attack": preload("res://assets/game/huntress/attack.png"),
	&"hurt": preload("res://assets/game/huntress/hurt.png"),
	&"death": preload("res://assets/game/huntress/death.png"),
}

enum State { GUARD, ATTACK, HURT, DEFEATED }

@export_range(0.0, 220.0, 1.0) var patrol_radius := 60.0

var health := MAX_HEALTH
var _state := State.GUARD
var _elapsed := 0.0
var _cooldown := 0.0
var _facing := -1.0
var _patrol_direction := -1.0
var _animation: StringName
var _animation_time := 0.0

@onready var _spawn_x := global_position.x
@onready var _player := get_tree().get_first_node_in_group("player") as Player
@onready var _sprite: Sprite2D = $Sprite


func _physics_process(delta: float) -> void:
	var previous_elapsed := _elapsed
	_elapsed += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	velocity.x = 0.0
	match _state:
		State.GUARD:
			if is_on_floor():
				_guard(delta)
		State.ATTACK:
			# Only the frame with the spear arc deals damage. Facing is locked during the swing.
			if previous_elapsed < STRIKE_TIME and _elapsed >= STRIKE_TIME:
				_strike()
			if _elapsed >= ATTACK_DURATION:
				_state = State.GUARD
				_cooldown = RECOVERY
		State.HURT:
			if _elapsed >= HURT_DURATION:
				_state = State.GUARD
		State.DEFEATED:
			if _elapsed >= DEATH_DURATION and is_on_floor():
				set_physics_process(false)

	if not is_on_floor():
		velocity.y = minf(900.0, velocity.y + GRAVITY * delta)
	move_and_slide()
	_animate(delta)


func take_damage(amount: int) -> void:
	if health == 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	_elapsed = 0.0
	if health == 0:
		_state = State.DEFEATED
		set_deferred("collision_layer", 0)
	else:
		_state = State.HURT
		_cooldown = maxf(_cooldown, HURT_DURATION + 0.12)


func _guard(delta: float) -> void:
	var left := _spawn_x - patrol_radius
	var right := _spawn_x + patrol_radius
	if _can_reach_player(ALERT_REACH):
		var distance := _player.global_position.x - global_position.x
		if absf(distance) > 1.0:
			_facing = signf(distance)
		if absf(distance) <= START_ATTACK_REACH:
			if _cooldown == 0.0:
				_state = State.ATTACK
				_elapsed = 0.0
			return
		_walk(clampf(_player.global_position.x, left, right), CHASE_SPEED, delta)
		return

	var endpoint := left if _patrol_direction < 0.0 else right
	if absf(global_position.x - endpoint) <= 0.1 or is_on_wall():
		_patrol_direction = -_patrol_direction
		endpoint = left if _patrol_direction < 0.0 else right
	if not _walk(endpoint, PATROL_SPEED, delta):
		_patrol_direction = -_patrol_direction


func _walk(target_x: float, speed: float, delta: float) -> bool:
	var distance := target_x - global_position.x
	if absf(distance) <= 0.1:
		return true
	var direction := signf(distance)
	var edge := global_position + Vector2(direction * 15.0, -6.0)
	if not _terrain_between(edge, edge + Vector2(0, 23)):
		return false
	_facing = direction
	velocity.x = clampf(distance / delta, -speed, speed)
	return true


func _strike() -> void:
	if not _can_reach_player(STRIKE_REACH):
		return
	var distance := _player.global_position.x - global_position.x
	if distance * _facing >= -5.0:
		_player.take_damage(DAMAGE)


func _can_reach_player(reach: float) -> bool:
	if not is_instance_valid(_player) or _player.health <= 0 or not _player.is_physics_processing():
		return false
	var offset := _player.global_position - global_position
	if absf(offset.x) > reach or absf(offset.y) > VERTICAL_REACH:
		return false
	var chest := Vector2(0, -21)
	return not _terrain_between(global_position + chest, _player.global_position + chest)


func _terrain_between(start: Vector2, end: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(start, end, TERRAIN_MASK)
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _animate(delta: float) -> void:
	var animation: StringName = &"run" if absf(velocity.x) > 1.0 else &"idle"
	var fps := 12.0 if animation == &"run" else 7.0
	match _state:
		State.ATTACK:
			animation = &"attack"
			fps = ATTACK_FPS
		State.HURT:
			animation = &"hurt"
			fps = 15.0
		State.DEFEATED:
			animation = &"death"
			fps = 10.0
	if _animation != animation:
		_animation = animation
		_animation_time = 0.0
		_sprite.texture = SPRITES[animation]
		_sprite.hframes = roundi(_sprite.texture.get_width() / 150.0)
	_animation_time += delta
	var time := _elapsed if _state != State.GUARD else _animation_time
	var frame := floori(time * fps)
	_sprite.frame = frame % _sprite.hframes if _state == State.GUARD else mini(frame, _sprite.hframes - 1)
	_sprite.flip_h = _facing < 0.0
