# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name SandPixelSimulator
extends Node2D


const MAX_SOURCE_POSITIONS:int = 512

@export var _reference_container_polygon:Polygon2D:
	set(value):
		_reference_container_polygon = value
		if _container_polygon:
			_container_polygon.polygon = _reference_container_polygon.polygon
			_container_rect = _get_polygon_rect(_container_polygon.polygon)
var source_positions:Array[Vector2]
@export var _sand_color:Color = Color.SANDY_BROWN

@onready var _container_polygon:Polygon2D = %ContainerPolygon2D
var _container_rect:Rect2:
	set(value):
		_container_rect = value
		if _container_rect.get_area() == 0:
			return
		if _container_mask_sub_viewport:
			_container_mask_sub_viewport.size = _container_rect.size
		if _simulation_sub_viewport:
			_simulation_sub_viewport.size = _container_rect.size
		if _simulation_shader_material:
			_simulation_shader_material.set_shader_parameter("container_mask", _container_mask)
@onready var _container_mask_sub_viewport:SubViewport = %ContainerMaskSubViewport
@onready var _container_mask:ViewportTexture:
	get:
		if not _container_mask and _container_mask_sub_viewport:
			_container_mask = _container_mask_sub_viewport.get_texture() 
		return _container_mask
@onready var _simulation_sub_viewport:SubViewport = %SimulationSubViewport
@onready var _simulation_color_rect:ColorRect = %SimulationColorRect
@onready var _simulation_shader_material:ShaderMaterial:
	get:
		if not _simulation_shader_material and _simulation_color_rect and _simulation_color_rect.material is ShaderMaterial:
			_simulation_shader_material = _simulation_color_rect.material
		return _simulation_shader_material

var _previous_state_texture:Texture2D


func _ready() -> void:
	_update_previous_state_texture()


func _get_polygon_rect(polygon:Array[Vector2]) -> Rect2:
	var max_point:Vector2 = -Vector2.INF
	var min_point:Vector2 = Vector2.INF
	for point in polygon:
		if point.x < min_point.x:
			min_point.x = point.x
		if point.y < min_point.y:
			min_point.y = point.y
		if point.x > max_point.x:
			max_point.x = point.x
		if point.y > max_point.y:
			max_point.y = point.y
	return Rect2(min_point, max_point - min_point)


func do_simulation_tick() -> void:
	_place_source_pixels()
	_simulation_shader_material.set_shader_parameter("previous_state_texture", _previous_state_texture)
	_simulation_shader_material.set_shader_parameter("sand_color", _sand_color)
	_simulation_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	_update_previous_state_texture()


func _place_source_pixels() -> void:
	var image := _previous_state_texture.get_image()
	for source_position in source_positions:
		var coords := Vector2i(source_position - _container_rect.position)
		image.set_pixel(coords.x, coords.y, _sand_color)
	_previous_state_texture = ImageTexture.create_from_image(image)


func _update_previous_state_texture() -> void:
	if not _simulation_sub_viewport:
		return
	var image := _simulation_sub_viewport.get_texture().get_image()
	_previous_state_texture = ImageTexture.create_from_image(image)
