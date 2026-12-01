# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name SandContainer
extends Polygon2D


signal polygon_changed
signal filled_volume_changed
signal excess_volume_added(volume:float)


const Y_VOLUME_MAP_INTERVAL:float = 1


# References:
@onready var _sand_static_body:StaticBody2D:
	get:
		if not _sand_static_body:
			_sand_static_body = StaticBody2D.new()
			add_child(_sand_static_body)
			_sand_static_body.collision_mask = 0
			_sand_static_body.collision_layer = 0
			_sand_static_body.set_collision_layer_value(6, true)
		return _sand_static_body
@onready var _sand_collision_shape:CollisionShape2D:
	get:
		if not _sand_collision_shape and _sand_static_body:
			_sand_collision_shape = CollisionShape2D.new()
			_sand_static_body.add_child(_sand_collision_shape)
		return _sand_collision_shape
@onready var _sand_shape:RectangleShape2D:
	get:
		if not _sand_shape and _sand_collision_shape and not _sand_collision_shape.shape is RectangleShape2D:
			_sand_collision_shape.shape = RectangleShape2D.new()
			_sand_shape = _sand_collision_shape.shape
		return _sand_shape
@onready var _shader_material:ShaderMaterial:
	get:
		if not _shader_material and material is ShaderMaterial:
			_shader_material = material
		return _shader_material


# Parameters:
@export_custom(PROPERTY_HINT_NONE, "", PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_READ_ONLY)
var _total_volume:float:
	set(value):
		_total_volume = value
		if _filled_volume > _total_volume:
			_filled_volume = _filled_volume

@export var _filled_volume:float = 0:
	set(value):
		_filled_volume = clampf(value, 0, _total_volume)
		var corresponding_y_level := _polygon_data.get_y_bounding_area(_filled_volume)
		if not filled_y_level == corresponding_y_level:
			filled_y_level = corresponding_y_level
		var corresponding_filled_percentage:float = _filled_volume / _total_volume
		if not _filled_percentage == corresponding_filled_percentage:
			_filled_percentage = corresponding_filled_percentage
		if not _filled_volume == _polygon_data.get_area_up_to_y(filled_y_level):
			filled_y_level = _polygon_data.get_y_bounding_area(_filled_volume)
		filled_volume_changed.emit()
		if value > _total_volume:
			excess_volume_added.emit(value - _total_volume)
@export var filled_y_level:float:
	set(value):
		filled_y_level = clampf(value, _polygon_data.get_top_y(), _polygon_data.get_bottom_y())
		if not filled_y_level == _polygon_data.get_y_bounding_area(_filled_volume):
			_filled_volume = _polygon_data.get_area_up_to_y(filled_y_level)
		if _sand_collision_shape:
			_sand_shape.size.y = _polygon_data.get_bottom_y() - filled_y_level
			_sand_collision_shape.global_position.y = get_global_filled_y_level() + _sand_shape.size.y * 0.5
		if _shader_material:
			_shader_material.set_shader_parameter("filled_y_level", filled_y_level)
func get_filled_y_level() -> float:
	return filled_y_level
func get_global_filled_y_level() -> float:
	return to_global(Vector2.ONE * filled_y_level).y
@export var _filled_percentage:float:
	set(value):
		_filled_percentage = clampf(value, 0, 1)
		var corresponding_volume := _total_volume * _filled_percentage
		if not _filled_volume == corresponding_volume:
			_filled_volume = corresponding_volume
func is_full() -> bool:
	return _filled_percentage == 1
@export var _sand_fill_color:Color = Color.WHEAT:
	set(value):
		_sand_fill_color = value
		if _shader_material:
			_shader_material.set_shader_parameter("fill_color", _sand_fill_color)

# Members
@onready var _polygon_data:PolygonData:
	set(value):
		_polygon_data = value
		if _polygon_data:
			_total_volume = _polygon_data.get_area()
			_sand_shape.size.x = _polygon_data.get_rect().size.x
			_sand_collision_shape.global_position.x = _polygon_data.get_global_rect().position.x + _sand_shape.size.x  * 0.5
		if not _polygon_data == value:
			polygon_changed.emit()
	get:
		if not _polygon_data:
			_polygon_data = PolygonData.new(polygon, self)
		return _polygon_data
func get_polygon_data() -> PolygonData:
	return _polygon_data

func _ready() -> void:
	_filled_percentage = _filled_percentage
	if not Engine.is_editor_hint():
		color = Color.TRANSPARENT

func _process(_delta: float) -> void:
	if _polygon_data and not _polygon_data.get_hash() == hash(polygon):
		_polygon_data = PolygonData.new(polygon, self)

func get_total_volume() -> float:
	return _total_volume
 
func get_free_volume() -> float:
	return _total_volume - _filled_volume

func get_filled_volume() -> float:
	return _filled_volume

func get_fillable_volume(requesting_volume:float) -> float:
	return maxf(0, minf(get_free_volume(), requesting_volume))

func add_volume(volume:float) -> float:
	var added_volume:float = clampf(volume, 0, get_free_volume())
	if not added_volume == volume:
		push_warning("Some volume requesting to be added was lost!")
	_filled_volume += added_volume
	return added_volume

func drain_volume(volume:float) -> float:
	var removing_volume:float = clampf(volume, 0, _filled_volume)
	_filled_volume -= removing_volume
	return removing_volume

func change_volume(delta_volume:float) -> float:
	if delta_volume > 0:
		return add_volume(delta_volume)
	else:
		return drain_volume(absf(delta_volume))
