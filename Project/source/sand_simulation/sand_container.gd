# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name SandContainer
extends Polygon2D


signal polygon_changed
signal filled_volume_changed(delta_volume:float)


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
		var corresonding_fill_percentage := _filled_volume / _total_volume
		if not _filled_percentage == corresonding_fill_percentage:
			_filled_percentage = corresonding_fill_percentage
@export var _filled_volume:float = 0:
	set(value):
		_filled_volume = clampf(value, 0, _total_volume)
		var corresponding_percentage := _filled_volume / _total_volume
		if not _filled_percentage == corresponding_percentage:
			_filled_percentage = _filled_volume / _total_volume
@export var _filled_percentage:float = 0:
	set(value):
		_filled_percentage = clampf(value, 0, 1)
		var corresponding_volume := _total_volume * _filled_percentage
		if not _filled_volume == corresponding_volume:
			_filled_volume = corresponding_volume
		if _shader_material:
			_shader_material.set_shader_parameter("fill_percentage", _filled_percentage)
		if _sand_collision_shape:
			_sand_collision_shape.global_position.y = to_global(_rect.end).y - (_rect.size.y * 0.5) * _filled_percentage 
			_sand_shape.size.y = _rect.size.y * _filled_percentage
@export var _sand_fill_color:Color = Color.WHEAT:
	set(value):
		_sand_fill_color = value
		if _shader_material:
			_shader_material.set_shader_parameter("fill_color", _sand_fill_color)

# Members
var global_polygon:PackedVector2Array
var _previous_polygon_hash:int
var _rect:Rect2:
	set(value):
		_rect = value
		if _shader_material:
			_shader_material.set_shader_parameter("min_y", _rect.position.y)
			_shader_material.set_shader_parameter("max_y", _rect.end.y)
		if _sand_collision_shape:
			_sand_collision_shape.global_position.x = to_global(_rect.position).x + _rect.size.x * 0.5
			_sand_shape.size.x = _rect.size.x
			_filled_percentage = _filled_percentage
func get_rect() -> Rect2:
	return _rect


func _ready() -> void:
	_update_polygon_rect()
	_filled_percentage = _filled_percentage
	polygon_changed.connect(_on_polygon_changed)
	if not Engine.is_editor_hint():
		color = Color.TRANSPARENT

func _update_polygon_rect() -> void:
	var new_max_point := -Vector2.INF
	var new_min_point := Vector2.INF
	for point in polygon:
		if point.x > new_max_point.x:
			new_max_point.x = point.x
		if point.y > new_max_point.y:
			new_max_point.y = point.y
		if point.x < new_min_point.x:
			new_min_point.x = point.x
		if point.y < new_min_point.y:
			new_min_point.y = point.y
	_rect = Rect2(new_min_point, new_max_point - new_min_point)

func _process(_delta:float) -> void:
	var new_polygon_hash:int = hash(polygon)
	if not _previous_polygon_hash == new_polygon_hash:
		_previous_polygon_hash = new_polygon_hash
		polygon_changed.emit()

func _on_polygon_changed() -> void:
	_total_volume = Utils.get_polygon_area(polygon)
	_update_global_polygon()
	_update_polygon_rect()

func get_total_volume() -> float:
	return _total_volume
 
func get_free_volume() -> float:
	return _total_volume - _filled_volume

func get_filled_volume() -> float:
	return _filled_volume

func get_fillable_volume(requesting_volume:float) -> float:
	return maxf(0, minf(get_free_volume(), requesting_volume))

func get_volume_to_fill_to(global_y:float) -> float:
	var local_y := clampf(to_local(Vector2.ONE * global_y).y, _rect.end.y, _rect.position.y)
	var required_percentage := (_rect.end.y - local_y) / _rect.size.y
	var filling_rect := Rect2(Vector2(_rect.position.x, local_y), Vector2(_rect.size.x, _rect.size.y * required_percentage))
	var filling_polygon:PackedVector2Array = Geometry2D.intersect_polygons(Utils.get_rect_polygon(filling_rect),
		polygon).front()
	return Utils.get_polygon_area(filling_polygon)

func add_volume(volume:float) -> float:
	var added_volume:float = min(volume, _total_volume - _filled_volume)
	if not added_volume == volume:
		push_warning("Some volume requesting to be added was lost!")
	_filled_volume += added_volume
	filled_volume_changed.emit(added_volume)
	return added_volume

func drain_volume(volume:float) -> float:
	var removing_volume:float = max(0, _filled_volume - volume)
	_filled_volume -= removing_volume
	filled_volume_changed.emit(-removing_volume)
	return removing_volume

func change_volume(delta_volume:float) -> float:
	if delta_volume > 0:
		return add_volume(delta_volume)
	else:
		return drain_volume(absf(delta_volume))

func _update_global_polygon() -> PackedVector2Array:
	global_polygon = polygon.duplicate()
	for i in range(global_polygon.size()):
		global_polygon[i] = to_global(global_polygon[i])
	return global_polygon
