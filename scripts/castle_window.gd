@tool
extends Node2D

const SHADER := preload("res://shaders/window_view.gdshader")
const CLOUDS := preload("res://assets/game/castle/clouds.png")
const MOUNTAINS := preload("res://assets/game/castle/mountains.png")
const FOREST := preload("res://assets/game/castle/forest.png")
const DAY_LIGHT := Color("#ffdbac")
const NIGHT_LIGHT := Color("#8baafa")

@export var opening := Vector2(102, 174)
@export_enum("Двор", "Лес и горы", "Крыши", "Небо") var view_kind: int
@export var view_shift := 0.0
@export var show_moon := false
@export var light_offset := Vector2(0, 46)
@export var light_size := Vector2(270, 228)
@export var bars := true

var _sky := ColorRect.new()
var _trim := Node2D.new()
var _lamp := PointLight2D.new()


func _ready() -> void:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = SHADER
	shader_material.set_shader_parameter("view_kind", view_kind)
	shader_material.set_shader_parameter("view_shift", view_shift)
	shader_material.set_shader_parameter("show_moon", show_moon)
	shader_material.set_shader_parameter("opening_ratio", opening.x / opening.y)
	shader_material.set_shader_parameter("cloud_art", CLOUDS)
	shader_material.set_shader_parameter("hill_art", MOUNTAINS)
	shader_material.set_shader_parameter("wood_art", FOREST)
	_sky.position = Vector2(-opening.x * 0.5, -opening.y)
	_sky.size = opening
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.material = shader_material
	add_child(_sky)

	_trim.draw.connect(_draw_trim)
	add_child(_trim)

	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.47, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.43), Color(1, 1, 1, 0)])
	var glow := GradientTexture2D.new()
	glow.gradient = gradient
	glow.width = int(light_size.x)
	glow.height = int(light_size.y)
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	_lamp.texture = glow
	_lamp.position = light_offset
	_lamp.range_z_min = -4
	_lamp.range_z_max = 5
	add_child(_lamp)
	set_night(0.0)
	if not Engine.is_editor_hint():
		CastleClock.light_changed.connect(set_night)
		set_night(CastleClock.night)


func set_night(night: float) -> void:
	(_sky.material as ShaderMaterial).set_shader_parameter("night", night)
	_lamp.color = DAY_LIGHT.lerp(NIGHT_LIGHT, night)
	_lamp.energy = lerpf(1.28, 0.27, night)


func _draw() -> void:
	var rim := _arch()
	draw_polyline(rim, Color("#111a23"), 27)
	draw_polyline(rim, Color("#4c5a5f"), 20)
	draw_polyline(rim, Color("#687575"), 9)


func _draw_trim() -> void:
	_trim.draw_polyline(_arch(), Color("#212c35"), 4)
	_trim.draw_rect(Rect2(-opening.x * 0.5 - 13, -4, opening.x + 26, 8), Color("#717974"))
	_trim.draw_rect(Rect2(-opening.x * 0.5 - 9, 4, opening.x + 18, 4), Color("#353f47"))
	if bars:
		_trim.draw_line(Vector2(0, -opening.y + 5), Vector2(0, -3), Color("#354951"), 3)
		_trim.draw_line(Vector2(-opening.x * 0.5, -opening.y * 0.38), Vector2(opening.x * 0.5, -opening.y * 0.38), Color("#354951"), 3)


func _arch() -> PackedVector2Array:
	var half := opening.x * 0.5
	var top := -opening.y
	var depth := minf(opening.y * 0.46, opening.x * 0.72)
	var shape := PackedVector2Array([Vector2(-half, 0)])
	for i in range(17):
		var x := float(i) / 16.0
		var edge := absf(x - 0.5)
		var y := clampf(edge * 2.0 - 0.36 * sin(edge * TAU), 0.0, 1.0)
		shape.append(Vector2(lerpf(-half, half, x), top + y * depth))
	shape.append(Vector2(half, 0))
	return shape
