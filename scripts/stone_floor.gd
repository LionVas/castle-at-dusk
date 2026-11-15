@tool
extends StaticBody2D

const OLD_TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const GOTHIC_TILES := preload("res://assets/game/castle/gothic_tiles.png")

@export var size := Vector2(160, 48)
@export var rise := 0.0
@export var gothic := false
@export var carpet := false


func _ready() -> void:
	# Inset the shadow caster slightly so light still reaches the visible rim of the stone.
	var left := 2.0
	var right := size.x - 2.0
	var top := 5.0
	var bottom := maxf(0.0, -rise) + size.y - 2.0
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([
		Vector2(left, top - rise * left / size.x),
		Vector2(right, top - rise * right / size.x),
		Vector2(right, bottom),
		Vector2(left, bottom),
	])
	var occluder := LightOccluder2D.new()
	occluder.name = "StoneShadow"
	occluder.occluder = polygon
	occluder.sdf_collision = false
	add_child(occluder)


func _draw() -> void:
	if is_zero_approx(rise):
		_stone(Rect2(Vector2.ZERO, size))
		return
	var bottom := maxf(0.0, -rise) + size.y
	var steps := ceili(size.x / 24.0)
	for step in range(steps):
		var start := float(step) * size.x / steps
		var end := float(step + 1) * size.x / steps
		var y := -rise * ((start + end) * 0.5) / size.x
		_stone(Rect2(start, roundf(y), end - start, bottom - roundf(y)))


func _stone(rect: Rect2) -> void:
	var face := Color("#203332") if not gothic else Color("#34302e")
	var joint := face.darkened(0.38)
	draw_rect(rect, joint)
	var rows := ceili(rect.size.y / 16.0)
	for row in range(rows):
		var y := row * 16.0
		for column in range(-1, ceili(rect.size.x / 32.0)):
			var x := column * 32.0 + (row % 2) * 16.0
			var left := maxf(0.0, x)
			var right := minf(rect.size.x, x + 31.0)
			if right <= left:
				continue
			var tone := float(posmod(row * 5 + column * 11, 7)) * 0.012 - 0.05
			var brick := Rect2(rect.position + Vector2(left, y + 1.0), Vector2(right - left, minf(14.0, rect.size.y - y - 1.0)))
			if brick.size.y > 0.0:
				draw_rect(brick, face.lightened(tone))
	var texture := GOTHIC_TILES if gothic else OLD_TILES
	var atlas := Vector2(32, 32) if gothic else Vector2(320, 152)
	for column in range(ceili(rect.size.x / 32.0)):
		var x := column * 32.0
		var strip_size := Vector2(minf(32.0, rect.size.x - x), minf(24.0, rect.size.y))
		draw_texture_rect_region(texture, Rect2(rect.position + Vector2(x, 0), strip_size), Rect2(atlas, strip_size), Color(1.10, 1.07, 1.02))
	draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("#746745") if gothic else Color("#5a614c"), 2.0)
	if carpet:
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 6)), Color("#843b47"))
		draw_rect(Rect2(rect.position + Vector2(0, 6), Vector2(rect.size.x, 2)), Color("#b88358"))
