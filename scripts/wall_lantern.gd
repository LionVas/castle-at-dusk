@tool
extends Node2D

const CASTLE_PROPS := preload("res://assets/game/castle/gothic_props.png")
const SOURCE_CENTER := Vector2(142, 103)
const IRONWORK := [
	Vector2(137, 90), Vector2(147, 90), Vector2(148, 94), Vector2(147, 99),
	Vector2(148, 107), Vector2(150, 109), Vector2(145, 113), Vector2(144, 115),
	Vector2(140, 115), Vector2(139, 112), Vector2(135, 109), Vector2(137, 105),
	Vector2(138, 98), Vector2(136, 95),
]

@onready var light: PointLight2D = $Light
@onready var _steady_energy := light.energy
@onready var _flame_position := light.position
@onready var _phase := fposmod(global_position.dot(Vector2(0.043, 0.081)), TAU)

var _time := 0.0
var _flicker := 0.0
var _outline := PackedVector2Array()
var _uv := PackedVector2Array()


func _ready() -> void:
	for point: Vector2 in IRONWORK:
		_outline.append((point - SOURCE_CENTER) * 1.6)
		_uv.append(point / CASTLE_PROPS.get_size())
	set_process(not Engine.is_editor_hint())


func _process(delta: float) -> void:
	_time += delta
	var drift := sin(_time * 3.2 + _phase)
	_flicker = 0.62 * sin(_time * 9.1 + _phase * 2.0) + 0.38 * sin(_time * 17.3 + _phase)
	light.energy = _steady_energy * (1.0 + 0.13 * drift + 0.09 * _flicker)
	light.position = _flame_position + Vector2(_flicker * 1.35, -drift * 0.7)
	queue_redraw()


func _draw() -> void:
	# Cut just the fixture out of the atlas. The live lamp lights the wall around it.
	var flame := 1.28 + 0.12 * _flicker
	draw_polygon(_outline, PackedColorArray([Color(flame, flame, flame, 1.0)]), _uv, CASTLE_PROPS)
