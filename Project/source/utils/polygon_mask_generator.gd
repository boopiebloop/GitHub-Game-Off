# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
extends Node


@onready var _sub_viewport:SubViewport = %SubViewport
@onready var _container_polygon:Polygon2D = %ContainerPolygon2D
@onready var _viewport_texture:ViewportTexture

var _generating:bool = false

func generate_polygon_mask(polygon:PackedVector2Array, polygon_rect:Rect2) -> Texture2D:
	if _generating:
		push_error("Already generating another mask!")
		return null
	_sub_viewport.size = polygon_rect.size
	_container_polygon.polygon = polygon
	_container_polygon.position = -polygon_rect.position
	_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_generating = true
	await RenderingServer.frame_post_draw
	_generating = false
	var texture := ImageTexture.create_from_image(_viewport_texture.get_image())
	return texture
