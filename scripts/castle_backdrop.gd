@tool
extends Node2D

const CASTLE_WALL := preload("res://assets/game/castle/gothic_props.png")
const MASK := preload("res://shaders/prop_alpha.gdshader")
const BRICK_FALL := Rect2(161, 211, 94, 59)

@export var room_size := Vector2(1800, 900)
@export var wall_color := Color("#101c20")
@export var masonry_patches: Array[Rect2] = []


func _ready() -> void:
	var palette_mask := ShaderMaterial.new()
	palette_mask.shader = MASK
	material = palette_mask


func _draw() -> void:
	var extent := PackedVector2Array([
		Vector2.ZERO, Vector2(room_size.x, 0), room_size, Vector2(0, room_size.y),
	])
	draw_polygon(extent, PackedColorArray([
		wall_color.darkened(0.47), wall_color.darkened(0.38), wall_color, wall_color,
	]))
	for patch in masonry_patches:
		draw_texture_rect_region(CASTLE_WALL, patch, BRICK_FALL, Color(0.9, 0.92, 0.96, 0.75))
