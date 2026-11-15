@tool
extends StaticBody2D

const OLD_TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const GOTHIC_TILES := preload("res://assets/game/castle/gothic_tiles.png")
const OLD_FACE := [Vector2(320, 176), Vector2(368, 176), Vector2(272, 176)]
const GOTHIC_FACE := [Vector2(192, 192), Vector2(240, 192), Vector2(288, 192)]
const OLD_CAP := [Vector2(320, 152), Vector2(368, 152)]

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
	draw_rect(rect, Color("#14130e") if gothic else Color("#101c1b"))
	var texture := GOTHIC_TILES if gothic else OLD_TILES
	var faces := GOTHIC_FACE if gothic else OLD_FACE
	var columns := ceili(rect.size.x / 32.0)
	var ledge_height := minf(27.0 if gothic else 23.0, rect.size.y)
	for row in range(ceili((rect.size.y - ledge_height) / 32.0)):
		var y := ledge_height + row * 32.0
		var height := minf(32.0, rect.size.y - y)
		for column in range(columns):
			var x := column * 32.0
			var cell := Vector2(minf(32.0, rect.size.x - x), height)
			var source: Vector2 = faces[posmod(column + row * 2 + int(rect.position.x / 24.0), faces.size())]
			var shade := 0.54 if gothic else 0.88
			shade *= lerpf(1.0, 0.53, y / maxf(rect.size.y, 32.0))
			draw_texture_rect_region(texture, Rect2(rect.position + Vector2(x, y), cell),
				Rect2(source, cell), Color(shade, shade, shade, 1.0))
	for column in range(columns):
		var x := column * 32.0
		var cap := Vector2(minf(32.0, rect.size.x - x), ledge_height)
		var source := Vector2(32, 32)
		if not gothic:
			source = OLD_CAP[posmod(column + int(rect.position.x / 24.0), OLD_CAP.size())]
		draw_texture_rect_region(texture, Rect2(rect.position + Vector2(x, 0), cap),
			Rect2(source, cap), Color(1.14, 1.12, 1.05))
	if carpet:
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 5)), Color("#692433"))
		draw_rect(Rect2(rect.position + Vector2(0, 4), Vector2(rect.size.x, 1)), Color("#ad9051"))
		for x in range(6, floori(rect.size.x) - 3, 16):
			draw_rect(Rect2(rect.position + Vector2(x, 1), Vector2(3, 2)), Color("#ac7856"))
