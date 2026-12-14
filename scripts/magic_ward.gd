extends Node2D

signal expired

const DURATION := 4.0
const CYAN := Color("78edff")
const WHITE := Color("daffff")

var _time := 0.0
var _broken := false


func _ready() -> void:
	z_index = 2


func shatter() -> void:
	_broken = true
	_time = 0.0
	expired.emit()
	queue_redraw()


func _physics_process(delta: float) -> void:
	_time += delta
	if _broken:
		if _time >= 0.24:
			queue_free()
	elif _time >= DURATION:
		expired.emit()
		queue_free()
	queue_redraw()


func _draw() -> void:
	if _broken:
		var progress := _time / 0.24
		for i in 12:
			var dir := Vector2.from_angle(i * TAU / 12)
			var pos := dir * (26.0 + (15 + i % 3 * 5) * progress)
			draw_line(pos, pos + dir.rotated(0.7) * 7, Color(WHITE, 1.0 - progress), 2)
		return

	var radius := 27.0 + sin(_time * 5) * 0.8
	var opacity := clampf((DURATION - _time) * 2.5, 0.0, 1.0)
	var flash := 1.0 - smoothstep(0.0, 0.3, _time)
	draw_circle(Vector2.ZERO, radius, Color("49bfff", opacity * (0.13 + flash * 0.4)))
	draw_circle(Vector2.ZERO, radius, Color("3188ef", 0.45 * opacity), false, 4)
	draw_circle(Vector2.ZERO, radius, Color(CYAN, opacity), false, 1)
	for i in 4:
		var a := i * PI / 2 + _time * 0.7
		draw_arc(Vector2.ZERO, radius - 3, a + 0.24, a + 1.05, 12, Color(CYAN, opacity * 0.8), 1)
		var pos := Vector2.from_angle(a) * radius
		var gem := PackedVector2Array([pos + Vector2.UP * 5, pos + Vector2.RIGHT * 3,
			pos + Vector2.DOWN * 5, pos + Vector2.LEFT * 3])
		draw_colored_polygon(gem, Color(WHITE, opacity))
