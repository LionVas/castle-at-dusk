@tool
extends Node2D

@export var room_size := Vector2(1800, 900)
@export var wall_color := Color("#1b282e")
@export_enum("Подвал", "Караульное крыло", "Галерея", "Башня", "Тронный зал") var theme: int


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, room_size), wall_color)
	# Keep the mortar subtle so the walkable edges and the huntress stay readable.
	for row in range(ceili(room_size.y / 23.0)):
		var y := row * 23.0
		for column in range(-1, ceili(room_size.x / 62.0)):
			var x := column * 62.0 + (row % 2) * 31.0
			var variation := float(posmod(row * 7 + column * 13, 8)) / 95.0 - 0.028
			var brick := Rect2(maxf(x, 0.0), y + 1.0, minf(x + 60.0, room_size.x) - maxf(x, 0.0), 21.0)
			if brick.size.x > 0.0:
				draw_rect(brick, wall_color.lightened(variation))
				draw_line(brick.position, brick.position + Vector2(brick.size.x, 0), Color(1, 1, 1, 0.028))

	match theme:
		0:
			_arch(Vector2(78, 973), Vector2(112, 144))
			_arch(Vector2(625, 813), Vector2(136, 136))
			_arch(Vector2(1300, 610), Vector2(124, 128))
			_arch(Vector2(1710, 540), Vector2(113, 138))
			_arch(Vector2(2010, 709), Vector2(302, 465))
			_arch(Vector2(2451, 335), Vector2(108, 128))
		1:
			for x in [131.0, 341.0, 720.0, 1173.0, 1637.0, 1882.0]:
				_arch(Vector2(x, 441.0 if x < 536.0 else (480.0 if x < 1400.0 else 400.0)), Vector2(89, 130))
			_arch(Vector2(2000, 447), Vector2(112, 145))
			_arch(Vector2(2278, 639), Vector2(232, 263))
			_arch(Vector2(2790, 382), Vector2(169, 218))
		2:
			for x in [144.0, 405.0, 741.0, 1010.0, 1338.0, 1730.0, 2018.0, 2215.0, 2489.0, 2725.0, 3000.0]:
				_arch(Vector2(x, 578), Vector2(128, 165))
			draw_rect(Rect2(0, 150, room_size.x, 4), wall_color.lightened(0.11))
		3:
			draw_rect(Rect2(430, 519, 2166, 576), Color(0.025, 0.037, 0.066, 0.26))
			for x in [440.0, 594.0, 878.0, 1140.0, 1388.0, 1650.0, 2126.0, 2424.0, 2588.0]:
				draw_rect(Rect2(x, 460, 10, 520), wall_color.darkened(0.28))
			_arch(Vector2(1863, 588), Vector2(240, 272))
			draw_rect(Rect2(1668, 324, 316, 12), wall_color.lightened(0.13))
			_arch(Vector2(2363, 673), Vector2(337, 431))
			_arch(Vector2(2909, 313), Vector2(263, 273))
			draw_rect(Rect2(2772, 49, 278, 9), wall_color.lightened(0.14))
		4:
			draw_rect(Rect2(818, 86, room_size.x - 818, 5), wall_color.lightened(0.15))
			draw_rect(Rect2(810, 105, 12, 420), wall_color.darkened(0.34))
			_arch(Vector2(165, 470), Vector2(136, 234))
			_arch(Vector2(375, 471), Vector2(128, 355))
			_arch(Vector2(563, 470), Vector2(158, 209))
			_arch(Vector2(710, 479), Vector2(128, 279))
			_arch(Vector2(1884, 470), Vector2(144, 228))


func _arch(base: Vector2, size: Vector2) -> void:
	var top := base.y - size.y
	var left := base.x - size.x * 0.5
	var points := PackedVector2Array([
		Vector2(left, base.y), Vector2(left, top + size.x * 0.48),
		Vector2(left + size.x * 0.15, top + size.x * 0.22), Vector2(base.x, top),
		Vector2(left + size.x * 0.85, top + size.x * 0.22),
		Vector2(left + size.x, top + size.x * 0.48), Vector2(left + size.x, base.y),
	])
	draw_colored_polygon(points, wall_color.darkened(0.26))
	draw_polyline(points, wall_color.lightened(0.09), 6)
	draw_polyline(points, wall_color.darkened(0.10), 2)
