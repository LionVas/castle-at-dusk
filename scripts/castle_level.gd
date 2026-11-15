extends Node2D

const FIRST_LEVEL := "res://scenes/levels/01_basement.tscn"
const Player := preload("res://scripts/player.gd")

@export var chapter := 1
@export var level_title := "Подвал"
@export var objective := ""
@export var world_size := Vector2i(1780, 1050)
@export_file("*.tscn") var next_level: String
@export var has_windows := false

var finished := false
var _changing_scene := false

@onready var player: Player = $Vampire
@onready var exit_area: Area2D = $Exit


func _ready() -> void:
	var camera: Camera2D = player.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = world_size.x
	camera.limit_bottom = world_size.y
	camera.reset_smoothing()
	$HUD.configure(chapter, level_title, objective, has_windows)
	player.health_changed.connect($HUD.update_health)
	player.defeated.connect(_restart_after_defeat)
	$HUD.update_health(player.health, Player.MAX_HEALTH)
	exit_area.body_entered.connect(_reach_exit)


func _process(_delta: float) -> void:
	if _changing_scene or finished:
		return
	if player.position.y > world_size.y + 132.0:
		_load_level(scene_file_path)
	player.position.x = clampf(player.position.x, 15.0, world_size.x - 15.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		_load_level(scene_file_path)
	elif event.is_action_pressed(&"toggle_night") and has_windows:
		CastleClock.toggle()
	elif event.is_action_pressed(&"ui_accept") and finished:
		_load_level(FIRST_LEVEL)


func _reach_exit(body: Node2D) -> void:
	if body != player or _changing_scene or finished or player.health == 0:
		return
	if not next_level.is_empty():
		_load_level(next_level)
		return
	finished = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	$HUD.show_finish()


func _restart_after_defeat() -> void:
	if not finished:
		player.set_physics_process(false)
		_load_level(scene_file_path)


func _load_level(path: String) -> void:
	if _changing_scene:
		return
	_changing_scene = true
	_switch_scene.call_deferred(path)


func _switch_scene(path: String) -> void:
	var result := get_tree().change_scene_to_file(path)
	if result != OK:
		push_error("Could not open level %s (error %d)" % [path, result])
		_changing_scene = false
