class_name Table
extends Control

@export var animated_rotation: AnimatedRotation
@export var table_texture: TextureRect

@export var radius: float = 100.0


func _ready() -> void:
	animated_rotation.set_rotating_object(self)


func draw_table() -> void:
	var table_texture_scale: ShaderMaterial = table_texture.material
	var texture_size: Vector2 = table_texture.texture.get_size()
	var new_texture_scale: float = size.x / (max(texture_size.x, texture_size.y))
	table_texture_scale.set_shader_parameter("node_size", new_texture_scale)
	table_texture.size = size
	table_texture.set_position(Vector2.ZERO)


func set_radius(new_radius: float):
	size = Vector2(new_radius * 2, new_radius * 2)
	global_position -= size / 2
	pivot_offset = size / 2
	radius = new_radius
	draw_table()


func rotate_by(angle_delta: float):
	animated_rotation.rotate_by(angle_delta)
