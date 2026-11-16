@tool
extends Node2D

const STONE := preload("res://assets/game/castle/old_castle_tiles.png")
const PROPS := preload("res://assets/game/castle/gothic_props.png")
const STONE_TILES := [Vector2(320, 176), Vector2(368, 176), Vector2(272, 176)]
const TURRET_WINDOW := Rect2(213, 64, 37, 64)

@export var size := Vector2(160, 37)
@export var roof_height := 0.0
@export var slit_window := true


func _draw() -> void:
	if roof_height > 0.0:
		_turret()
	else:
		_parapet()


func _parapet() -> void:
	_stone(Rect2(0, -size.y, size.x, size.y + 2.0))
	for x in range(6, floori(size.x) - 21, 43):
		_stone(Rect2(x, -size.y - 19.0, 23, 20))
		draw_rect(Rect2(x - 2, -size.y - 21.0, 27, 3), Color("626768"))
	draw_rect(Rect2(0, -size.y, size.x, 3), Color("555d61"))
	draw_rect(Rect2(0, -4, size.x, 4), Color("151c27"))


func _turret() -> void:
	_stone(Rect2(0, -size.y, size.x, size.y))
	draw_rect(Rect2(0, -size.y, 4, size.y), Color("55595e"))
	draw_rect(Rect2(size.x - 9.0, -size.y, 9, size.y), Color("191e28"))
	draw_rect(Rect2(-4, -size.y + 8.0, size.x + 8.0, 6), Color("474955"))
	if slit_window:
		draw_texture_rect_region(PROPS, Rect2(size.x * 0.5 - 13.0, -size.y + 21.0, 26, 46),
			TURRET_WINDOW, Color(0.91, 0.87, 1.05))
	_draw_roof()


func _draw_roof() -> void:
	var middle := size.x * 0.5
	var end_width := middle + 13.0
	var top := -size.y - roof_height
	var rows := ceili(roof_height / 8.0)
	for row in range(rows):
		var fraction := float(row + 1) / rows
		var extent := floorf(lerpf(3.0, end_width, fraction) * 0.5) * 2.0
		var y := top + roof_height * row / rows
		var height := roof_height / rows + 0.5
		var band := Rect2(middle - extent, y, extent * 2.0, height)
		draw_rect(band, Color("3c2d49") if row % 2 == 0 else Color("4a354e"))
		draw_rect(Rect2(middle - extent, y, extent, 1), Color("886070"))
		draw_rect(Rect2(middle, y, extent, height), Color(0.10, 0.12, 0.20, 0.34))
		for x in range(9 + row % 2 * 7, int(band.size.x) - 4, 15):
			draw_rect(Rect2(band.position + Vector2(x, 1), Vector2(1, height - 1)), Color("30263d"))
	draw_rect(Rect2(-15, -size.y, size.x + 30, 5), Color("282333"))


func _stone(bounds: Rect2) -> void:
	draw_rect(bounds, Color("323842"))
	for y in range(0, ceili(bounds.size.y), 20):
		for x in range(0, ceili(bounds.size.x), 24):
			var tile_size := Vector2(minf(24.0, bounds.size.x - x), minf(20.0, bounds.size.y - y))
			var source: Vector2 = STONE_TILES[(x / 24 + y / 20) % STONE_TILES.size()]
			draw_texture_rect_region(STONE, Rect2(bounds.position + Vector2(x, y), tile_size),
				Rect2(source, tile_size * Vector2(1.25, 1.4)), Color(0.87, 0.94, 1.08, 0.82))
