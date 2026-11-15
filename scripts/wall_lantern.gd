@tool
extends Node2D

@onready var light: PointLight2D = $Light
@onready var _steady_energy := light.energy
@onready var _flame_position := light.position
@onready var _phase := fposmod(global_position.dot(Vector2(0.043, 0.081)), TAU)

var _time := 0.0
var _flicker := 0.0


func _ready() -> void:
	set_process(not Engine.is_editor_hint())


func _process(delta: float) -> void:
	_time += delta
	var drift := sin(_time * 3.2 + _phase)
	_flicker = 0.62 * sin(_time * 9.1 + _phase * 2.0) + 0.38 * sin(_time * 17.3 + _phase)
	light.energy = _steady_energy * (1.0 + 0.13 * drift + 0.09 * _flicker)
	light.position = _flame_position + Vector2(_flicker * 1.35, -drift * 0.7)
	queue_redraw()


func _draw() -> void:
	# Iron plate, glass and a flame. The PointLight2D supplies the light outside the fixture.
	draw_rect(Rect2(-4, 5, 8, 13), Color("#22252b"))
	draw_rect(Rect2(-11, -9, 22, 19), Color("#25272b"))
	draw_rect(Rect2(-8, -7, 16, 14), Color("#743a25"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, 6), Vector2(-5, 0), Vector2(-2, -2), Vector2(roundf(_flicker * 2.0), -7.0),
		Vector2(4, -2), Vector2(5, 4), Vector2(3, 6),
	]), Color("#ffb04e"))
	draw_rect(Rect2(-2, -1, 4, 7), Color("#fff3bf"))
	draw_rect(Rect2(-1, -7, 2, 15), Color(0.24, 0.14, 0.12, 0.48))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -9), Vector2(-7, -13), Vector2(7, -13), Vector2(12, -9),
	]), Color("#64574e"))
	draw_rect(Rect2(-11, 8, 22, 3), Color("#6e5546"))
	draw_rect(Rect2(-2, -18, 4, 5), Color("#63574f"))
