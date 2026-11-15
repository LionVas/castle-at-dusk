@tool
extends Node2D

const GOTHIC := preload("res://assets/game/castle/gothic_props.png")
const TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const MASK := preload("res://shaders/prop_alpha.gdshader")
const WALL_LANTERN := preload("res://scenes/props/wall_lantern.tscn")
const BANNER := 5
const BANNER_NIGHT := Color(0.45, 0.52, 0.69)
const EMBROIDERY := [
	"++.............++",
	"++++....+....++++",
	".+##+..+#+..+##+.",
	"..+##++###++##+..",
	"...+#########+...",
	"....++#####++....",
	"......+###+......",
	".......+#+.......",
	"........+........",
]

@export_enum("Фонарь", "Колонна", "Дверь", "Горгулья", "Люстра", "Знамя", "Трон", "Решётка", "Обломки", "Лестница в глубине") var kind: int
@export var accent := Color("#623039")


func _ready() -> void:
	var mask := ShaderMaterial.new()
	mask.shader = MASK
	material = mask
	if kind == 0:
		add_child(WALL_LANTERN.instantiate())
	elif kind == BANNER and not Engine.is_editor_hint():
		CastleClock.light_changed.connect(_set_banner_light)
		_set_banner_light(CastleClock.night)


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
		BANNER:
			_banner()
		6:
			_throne()
		7:
			draw_texture_rect_region(GOTHIC, Rect2(-30, -80, 60, 80), Rect2(304, 219, 48, 57), Color(1.61, 1.53, 1.48))
		8:
			draw_texture_rect_region(GOTHIC, Rect2(-63, -58, 126, 58), Rect2(16, 213, 144, 62), Color(1.43, 1.42, 1.36))
		9:
			draw_texture_rect_region(GOTHIC, Rect2(-54, -83, 108, 83), Rect2(23, 76, 94, 70), Color(1.5, 1.42, 1.22))


func _set_banner_light(night: float) -> void:
	# The cloth still receives local light from windows and lanterns.
	self_modulate = Color.WHITE.lerp(BANNER_NIGHT, night)


func _banner() -> void:
	var brass := Color("#94774a")
	var old_gold := Color("#695033")
	var cloth_edge := accent.darkened(0.54)
	var highlights := [accent.darkened(0.29), accent, accent.darkened(0.2), accent.lightened(0.06), accent.darkened(0.36)]
	var fold_ends := [-16, -8, 2, 12, 28]

	# Draw in two-pixel bands to give the cloth a stepped hem and keep the folds inside it.
	for y in range(6, 112, 2):
		var inset := maxi(0, y - 88)
		var left := -28 + inset
		var right := 28 - inset
		draw_rect(Rect2(left, y, right - left, 2), cloth_edge)
		var fold_start := -28
		for i in range(fold_ends.size()):
			var start := maxi(fold_start, left + 2)
			var end := mini(fold_ends[i], right - 2)
			if end > start:
				draw_rect(Rect2(start, y, end - start, 2), highlights[i])
			fold_start = fold_ends[i]
		if y < 12:
			draw_rect(Rect2(left + 2, y, right - left - 4, 2), old_gold)
		elif y > 90:
			draw_rect(Rect2(left + 2, y, 2, 2), old_gold)
			draw_rect(Rect2(right - 4, y, 2, 2), brass)
		elif y % 6 == 0:
			draw_rect(Rect2(left + 4, y, 2, 2), brass)
			draw_rect(Rect2(right - 6, y, 2, 2), old_gold)

	for y in range(16, 90, 6):
		var x := -18 + posmod(y * 7, 36)
		draw_rect(Rect2(x, y, 4, 2), Color(0.59, 0.33, 0.33, 0.19))
		draw_rect(Rect2(-x - 4, y + 2, 4, 2), Color(0.08, 0.03, 0.04, 0.23))

	# A small embroidered bat in muted brass.
	for y in range(EMBROIDERY.size()):
		var row: String = EMBROIDERY[y]
		for x in range(row.length()):
			if row[x] == ".":
				continue
			var thread := brass if row[x] == "#" else old_gold
			draw_rect(Rect2(x * 2 - 17, y * 2 + 43, 2, 2), thread)

	draw_rect(Rect2(-34, 1, 68, 5), Color("#382d27"))
	draw_rect(Rect2(-32, 1, 64, 2), brass)
	for x in [-34, 30]:
		draw_rect(Rect2(x, 0, 4, 7), old_gold)
		draw_rect(Rect2(x, 1, 4, 2), brass)
	for x in [-22, -8, 8, 22]:
		draw_rect(Rect2(x - 2, 2, 4, 7), cloth_edge)
		draw_rect(Rect2(x - 2, 2, 2, 5), accent.lightened(0.08))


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
