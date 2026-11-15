@tool
extends Node2D

const GOTHIC := preload("res://assets/game/castle/gothic_props.png")
const TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const MASK := preload("res://shaders/prop_alpha.gdshader")
const WALL_LANTERN := preload("res://scenes/props/wall_lantern.tscn")

@export_enum("Фонарь", "Колонна", "Дверь", "Горгулья", "Люстра", "Знамя", "Трон", "Решётка", "Обломки", "Лестница в глубине") var kind: int
@export var accent := Color("#623443")


func _ready() -> void:
	var mask := ShaderMaterial.new()
	mask.shader = MASK
	material = mask
	if kind == 0:
		add_child(WALL_LANTERN.instantiate())


func _draw() -> void:
	match kind:
		1:
			draw_texture_rect_region(GOTHIC, Rect2(-15, -134, 30, 134), Rect2(20, 42, 24, 100), Color(1.7, 1.65, 1.61))
		2:
			draw_texture_rect_region(TILES, Rect2(-32, -92, 64, 92), Rect2(656, 48, 48, 64), Color(1.85, 1.68, 1.43))
		3:
			draw_texture_rect_region(GOTHIC, Rect2(-44, -102, 88, 102), Rect2(302, 62, 55, 77), Color(1.7, 1.65, 1.62))
		4:
			draw_texture_rect_region(GOTHIC, Rect2(-38, 0, 76, 80), Rect2(54, 0, 61, 59), Color(1.6, 1.51, 1.29))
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
			draw_texture_rect_region(GOTHIC, Rect2(-30, -80, 60, 80), Rect2(304, 219, 48, 57), Color(1.61, 1.53, 1.48))
		8:
			draw_texture_rect_region(GOTHIC, Rect2(-63, -58, 126, 58), Rect2(16, 213, 144, 62), Color(1.43, 1.42, 1.36))
		9:
			draw_texture_rect_region(GOTHIC, Rect2(-54, -83, 108, 83), Rect2(23, 76, 94, 70), Color(1.5, 1.42, 1.22))


func _throne() -> void:
	var crown := PackedVector2Array([
		Vector2(-36, -106), Vector2(-27, -106), Vector2(-27, -112), Vector2(-13, -112),
		Vector2(-13, -118), Vector2(-5, -118), Vector2(-5, -124), Vector2(5, -124),
		Vector2(5, -118), Vector2(13, -118), Vector2(13, -112), Vector2(27, -112),
		Vector2(27, -106), Vector2(36, -106), Vector2(36, -24), Vector2(-36, -24),
	])
	draw_colored_polygon(crown, Color("#705536"))
	draw_rect(Rect2(-29, -102, 58, 67), Color("#351b25"))
	for row in range(4):
		for column in range(3):
			var i := Rect2(-23 + column * 15 + (row % 2) * 5, -95 + row * 13, 9, 7)
			draw_rect(i, Color("#562835"))
			draw_rect(Rect2(i.position + Vector2(2, 0), Vector2(5, 1)), Color("#81414a"))
	draw_rect(Rect2(-44, -39, 88, 10), Color("#69482d"))
	draw_rect(Rect2(-44, -40, 88, 2), Color("#b58a46"))
	draw_rect(Rect2(-37, -33, 74, 8), Color("#632839"))
	draw_texture_rect_region(TILES, Rect2(-49, -22, 98, 22), Rect2(320, 152, 32, 24), Color(1.18, 0.89, 0.63))
	for x in [-39, 34]:
		draw_rect(Rect2(x, -107, 5, 68), Color("#a67b3e"))
		draw_rect(Rect2(x - 1, -112, 7, 5), Color("#bf9a5f"))
