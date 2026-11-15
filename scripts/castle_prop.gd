@tool
extends Node2D

const GOTHIC := preload("res://assets/game/castle/gothic_props.png")
const TILES := preload("res://assets/game/castle/old_castle_tiles.png")
const MASK := preload("res://shaders/prop_alpha.gdshader")
const WALL_LANTERN := preload("res://scenes/props/wall_lantern.tscn")
const BANNER := 5
const THRONE := 6
const DECOR_NIGHT := Color(0.45, 0.52, 0.69)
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
	elif (kind == BANNER or kind == THRONE) and not Engine.is_editor_hint():
		CastleClock.light_changed.connect(_set_decor_light)
		_set_decor_light(CastleClock.night)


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
		THRONE:
			_throne()
		7:
			draw_texture_rect_region(GOTHIC, Rect2(-30, -80, 60, 80), Rect2(304, 219, 48, 57), Color(1.61, 1.53, 1.48))
		8:
			draw_texture_rect_region(GOTHIC, Rect2(-63, -58, 126, 58), Rect2(16, 213, 144, 62), Color(1.43, 1.42, 1.36))
		9:
			draw_texture_rect_region(GOTHIC, Rect2(-54, -83, 108, 83), Rect2(23, 76, 94, 70), Color(1.5, 1.42, 1.22))


func _set_decor_light(night: float) -> void:
	# The prop still receives local light from windows and lanterns.
	self_modulate = Color.WHITE.lerp(DECOR_NIGHT, night)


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

	_bat_emblem(Vector2(-17, 43), brass, old_gold)

	draw_rect(Rect2(-34, 1, 68, 5), Color("#382d27"))
	draw_rect(Rect2(-32, 1, 64, 2), brass)
	for x in [-34, 30]:
		draw_rect(Rect2(x, 0, 4, 7), old_gold)
		draw_rect(Rect2(x, 1, 4, 2), brass)
	for x in [-22, -8, 8, 22]:
		draw_rect(Rect2(x - 2, 2, 4, 7), cloth_edge)
		draw_rect(Rect2(x - 2, 2, 2, 5), accent.lightened(0.08))


func _bat_emblem(origin: Vector2, bright: Color, muted: Color) -> void:
	for y in range(EMBROIDERY.size()):
		var row: String = EMBROIDERY[y]
		for x in range(row.length()):
			if row[x] != ".":
				var thread := bright if row[x] == "#" else muted
				draw_rect(Rect2(origin + Vector2(x * 2, y * 2), Vector2(2, 2)), thread)


func _throne() -> void:
	var frame := Color("#32262a")
	var bronze := Color("#66503a")
	var brass := Color("#987a4a")
	var brass_edge := Color("#b09864")
	var velvet := accent
	var velvet_shadow := velvet.darkened(0.45)

	# The stepped arch, narrow ribs and brasswork echo the castle window frames.
	_throne_arch(37, -130, -29, frame)
	_throne_arch(34, -126, -32, bronze)
	_throne_arch(32, -124, -35, brass)
	_throne_arch(28, -120, -36, velvet_shadow)
	_throne_arch(26, -118, -38, velvet)
	draw_rect(Rect2(-24, -94, 5, 52), velvet.darkened(0.25))
	draw_rect(Rect2(16, -96, 7, 56), velvet.lightened(0.045))
	_bat_emblem(Vector2(-17, -98), brass_edge, bronze)
	for y in range(-72, -42, 8):
		var offset := 4 if posmod(y, 16) == 8 else 0
		for x in range(-17 + offset, 21, 10):
			draw_rect(Rect2(x, y, 4, 2), velvet_shadow)
			draw_rect(Rect2(x + 1, y - 1, 2, 1), velvet.lightened(0.18))
	for x in [-35, 30]:
		for y in range(-104, -45, 10):
			draw_rect(Rect2(x + 1, y, 3, 2), brass_edge)

	# A shaded seat, carved armrests and a stone plinth at floor level.
	draw_rect(Rect2(-44, -38, 88, 22), frame)
	draw_rect(Rect2(-38, -36, 76, 8), velvet.lightened(0.12))
	draw_rect(Rect2(-40, -28, 80, 6), velvet_shadow)
	draw_rect(Rect2(-41, -23, 82, 3), bronze)
	draw_rect(Rect2(-38, -23, 76, 1), brass)
	for x in [-45, 34]:
		draw_rect(Rect2(x + 1, -49, 10, 40), frame)
		draw_rect(Rect2(x + 3, -48, 5, 36), bronze)
		draw_rect(Rect2(x + 3, -44, 2, 26), brass)
		draw_rect(Rect2(x - 2, -49, 15, 5), brass)
		draw_rect(Rect2(x, -50, 11, 2), brass_edge)
	draw_rect(Rect2(-49, -10, 98, 10), Color("#172220"))
	draw_texture_rect_region(TILES, Rect2(-46, -9, 92, 9), Rect2(320, 176, 32, 12), Color(1.19, 1.17, 1.12))
	draw_rect(Rect2(-47, -10, 94, 2), Color("#55543c"))


func _throne_arch(half_span: int, top: int, bottom: int, tint: Color) -> void:
	var left_edge := PackedVector2Array([
		Vector2(-half_span, bottom), Vector2(-half_span, top + 22),
		Vector2(-half_span + 6, top + 22), Vector2(-half_span + 6, top + 14),
		Vector2(-half_span + 13, top + 14), Vector2(-half_span + 13, top + 8),
		Vector2(-7, top + 8), Vector2(-7, top),
	])
	var points := left_edge.duplicate()
	for index in range(left_edge.size() - 1, -1, -1):
		var point := left_edge[index]
		points.append(Vector2(-point.x, point.y))
	draw_colored_polygon(points, tint)
