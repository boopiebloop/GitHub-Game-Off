# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


class_name PolygonData
extends RefCounted


static func polygon_rect(polygon:Array[Vector2]) -> Rect2:
	var max_point := -Vector2.INF
	var min_point := Vector2.INF
	for point in polygon:
		if point.x > max_point.x:
			max_point.x = point.x
		if point.y > max_point.y:
			max_point.y = point.y
		if point.x < min_point.x:
			min_point.x = point.x
		if point.y < min_point.y:
			min_point.y = point.y
	return Rect2(min_point, max_point - min_point)

static func polygon_area(points:Array[Vector2]) -> float:
	var twice_area := 0.0
	for i in range(points.size()):
		twice_area += points[i].cross(points[(i + 1) % points.size()])
	return abs(twice_area) * 0.5

static func rect_polygon(rect:Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		rect.position, 
		rect.position + (rect.size * Vector2(1, 0)),
		rect.end,
		rect.end - (rect.size * Vector2(1, 0))
	])

static func rect_polygon_intersecting_area(rect:Rect2, polygon:PackedVector2Array) -> float:
	var intersections := rect_polygon_intersections(rect, polygon)
	if intersections.is_empty():
		return 0
	elif intersections.size() > 1:
		push_warning("More than one intersection! Only returning the area of the first")
	return polygon_area(intersections[0])

static func rect_polygon_intersections(rect:Rect2, polygon:PackedVector2Array) -> Array[PackedVector2Array]:
	return Geometry2D.intersect_polygons(rect_polygon(rect), polygon)

static func polygon_area_upto_y(polygon:PackedVector2Array, rect:Rect2, y:float) -> float:
	var y_bounded_rect := bound_rect_with_y(rect, y)
	return rect_polygon_intersecting_area(y_bounded_rect, polygon)

static func polygon_to_global(polygon:PackedVector2Array, node:Node2D) -> PackedVector2Array:
	var global_polygon:PackedVector2Array = polygon.duplicate()
	for i in range(global_polygon.size()):
		global_polygon[i] = node.to_global(global_polygon[i])
	return global_polygon

static func bound_rect_with_y(rect:Rect2, y:float) -> Rect2:
	var height:float = rect.size.y
	var bottom_y:float = rect.end.y
	var y_relative:float = bottom_y - y
	var y_height_percentage:float = clampf(y_relative / height, 0, 1)
	var bounded_rect := rect
	bounded_rect.size *= Vector2(1, y_height_percentage)
	bounded_rect.position.y += height * (1 - y_height_percentage)
	return bounded_rect


const Y_AREA_MAP_INTERVAL:float = 0.1
const Y_BOUNDING_AREA_PRECISION:float = 0.01


var _polygon:PackedVector2Array
func get_polygon() -> PackedVector2Array:
	return _polygon
var _hash:int
func get_hash() -> int:
	return _hash
var _area:float
func get_area() -> float:
	return _area
var _global_polygon:PackedVector2Array
func get_global_polygon() -> PackedVector2Array:
	return _global_polygon
var _rect:Rect2
func get_rect() -> Rect2:
	return _rect
func get_height() -> float:
	return _rect.size.y
func get_top_y() -> float:
	return _rect.position.y
func get_bottom_y() -> float:
	return _rect.end.y
func get_y_bounded_rect(y:float) -> Rect2:
	return bound_rect_with_y(_rect, y)
var _top_y:float:
	get:
		return get_top_y()
var _bottom_y:float:
	get:
		return get_bottom_y()
var _global_rect:Rect2
func get_global_rect() -> Rect2:
	return _global_rect


func _init(new_polygon:PackedVector2Array, node:Node2D) -> void:
	_polygon = new_polygon
	_hash = hash(_polygon)
	_area = polygon_area(_polygon)
	_global_polygon = polygon_to_global(_polygon, node)
	_rect = polygon_rect(_polygon)
	_global_rect = Rect2(node.to_global(_rect.position), _rect.size)

func get_area_between_y_interval(y1:float, y2:float) -> float:
	return absf(get_area_up_to_y(y1) - get_area_up_to_y(y2))

func get_area_between_global_y_interval(y1:float, y2:float) -> float:
	return absf(get_area_up_to_y(y1) - get_area_up_to_y(y2))

func get_area_up_to_y(y:float) -> float:
	if y < _top_y:
		return _area
	elif y > _bottom_y:
		return 0
	else:
		return polygon_area_upto_y(_polygon, _rect, y)

func get_y_bounding_area(area:float) -> float:
	if area >= _area:
		return _top_y
	elif area <= 0:
		return _bottom_y
	var interval_bottom_y:float = _bottom_y
	var interval_top_y:float = _top_y
	var interval_y:float
	var interval_area:float = _area
	while absf(interval_area - area) > Y_BOUNDING_AREA_PRECISION:
		interval_y = lerpf(interval_bottom_y, interval_top_y, 0.5)
		interval_area = get_area_up_to_y(interval_y)
		if interval_area > area:
			interval_top_y = interval_y
		else:
			interval_bottom_y = interval_y
	return interval_y

func get_shared_edge_with(polygon_data:PolygonData) -> PackedVector2Array:
	var edges:Array[PackedVector2Array] = []
	for i in range(_global_polygon.size() - 1):
		if _global_polygon[i] < _global_polygon[i+1]:
			edges.append(PackedVector2Array([_global_polygon[i], _global_polygon[i+1]]))
		else:
			edges.append(PackedVector2Array([_global_polygon[i+1], _global_polygon[i]]))
	var global_polygon := polygon_data.get_global_polygon()
	for i in range(global_polygon.size() - 1):
		var edge:PackedVector2Array
		if global_polygon[i] < global_polygon[i+1]:
			edge = PackedVector2Array([global_polygon[i], global_polygon[i+1]])
		else:
			edge = PackedVector2Array([global_polygon[i+1], global_polygon[i]])
		if edges.has(edge):
			return edge
	return PackedVector2Array()

func has_shared_edge_with(polygon_data:PolygonData) -> bool:
	return not get_shared_edge_with(polygon_data).is_empty()
