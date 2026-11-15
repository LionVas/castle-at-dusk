@tool
extends Node2D

const GOTHIC := preload("res://assets/game/castle/gothic_props.png")
const OLD := preload("res://assets/game/castle/old_castle_props.png")
const TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const MASK := preload("res://shaders/prop_alpha.gdshader")
const GLOW := preload("res://assets/game/castle/lantern_glow.tres")

@export_enum("Фонарь", "Колонна", "Дверь", "Горгулья", "Люстра", "Знамя", "Трон", "Решётка") var kind: int
@export var accent := Color("#623443")


func _ready() -> void:
	var mask := ShaderMaterial.new()
	mask.shader = MASK
	material = mask
	if kind == 0:
		var lamp := PointLight2D.new()
		lamp.texture = GLOW
		lamp.position = Vector2(0, 12)
		lamp.color = Color("#ffc77e")
		lamp.energy = 0.57
		lamp.range_z_min = -4
		lamp.range_z_max = 5
		add_child(lamp)


func _draw() -> void:
	match kind:
		0:
			# The lantern's own warm lamp is fixed through the day/night cycle.
			draw_texture_rect_region(OLD, Rect2(-58, -44, 116, 90), Rect2(24, 124, 142, 111), Color(0.96, 0.91, 0.81))
			draw_rect(Rect2(-5, -8, 10, 18), Color("#24292d"))
			draw_rect(Rect2(-3, -4, 6, 8), Color("#f7c980"))
			draw_line(Vector2(-7, -6), Vector2(7, -6), Color("#7d6044"), 2)
		1:
			draw_texture_rect_region(GOTHIC, Rect2(-16, -130, 32, 132), Rect2(20, 42, 26, 100), Color(1.26, 1.18, 1.18))
		2:
			draw_colored_polygon(PackedVector2Array([
				Vector2(-39, 0), Vector2(-39, -86), Vector2(-24, -111), Vector2(0, -123),
				Vector2(24, -111), Vector2(39, -86), Vector2(39, 0),
			]), Color("#0b131d"))
			draw_polyline(PackedVector2Array([
				Vector2(-38, 0), Vector2(-38, -86), Vector2(-24, -109), Vector2(0, -122),
				Vector2(24, -109), Vector2(38, -86), Vector2(38, 0),
			]), Color("#657071"), 5)
			draw_texture_rect_region(TILES, Rect2(-31, -86, 62, 86), Rect2(656, 48, 48, 64), Color(1.45, 1.30, 1.20))
			draw_circle(Vector2(17, -33), 3, Color("#d7ae62"))
		3:
			draw_texture_rect_region(GOTHIC, Rect2(-62, -105, 124, 105), Rect2(288, 62, 80, 77), Color(1.3, 1.3, 1.34))
		4:
			draw_texture_rect_region(GOTHIC, Rect2(-45, 0, 90, 85), Rect2(54, 0, 61, 59), Color(1.25, 1.17, 1.10))
		5:
			draw_rect(Rect2(-35, 0, 70, 4), Color("#8e755b"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-28, 4), Vector2(28, 4), Vector2(28, 96), Vector2(0, 112), Vector2(-28, 96),
			]), accent)
			draw_colored_polygon(PackedVector2Array([
				Vector2(0, 30), Vector2(14, 54), Vector2(0, 82), Vector2(-14, 54),
			]), Color("#af885a"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(0, 40), Vector2(8, 54), Vector2(0, 70), Vector2(-8, 54),
			]), accent.darkened(0.32))
		6:
			_throne()
		7:
			draw_texture_rect_region(GOTHIC, Rect2(-30, -80, 60, 80), Rect2(304, 219, 48, 57), Color(1.23, 1.15, 1.12))


func _throne() -> void:
	var silhouette := PackedVector2Array([
		Vector2(-44, -125), Vector2(-30, -106), Vector2(0, -132), Vector2(30, -106),
		Vector2(44, -125), Vector2(43, -10), Vector2(-43, -10),
	])
	draw_colored_polygon(silhouette, Color("#9b784b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34, -98), Vector2(0, -116), Vector2(34, -98),
		Vector2(30, -30), Vector2(-30, -30),
	]), Color("#723246"))
	draw_line(Vector2(0, -103), Vector2(0, -34), Color("#913f52"), 3)
	draw_rect(Rect2(-50, -40, 100, 9), Color("#b18b51"))
	draw_rect(Rect2(-51, -31, 102, 13), Color("#5c2638"))
	draw_rect(Rect2(-49, -18, 12, 18), Color("#8f6e45"))
	draw_rect(Rect2(37, -18, 12, 18), Color("#8f6e45"))
