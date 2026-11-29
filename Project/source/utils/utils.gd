# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name Utils


static func get_children_recursively(parent:Node) -> Array[Node]:
	var children:Array[Node] = parent.get_children()
	for child in children:
		children.append_array(get_children_recursively(child))
	return children

static func get_points_rect(points:Array[Vector2]) -> Rect2:
	var max_point := -Vector2.INF
	var min_point := Vector2.INF
	for point in points:
		if point.x > max_point.x:
			max_point.x = point.x
		if point.y > max_point.y:
			max_point.y = point.y
		if point.x < min_point.x:
			min_point.x = point.x
		if point.y < min_point.y:
			min_point.y = point.y
	return Rect2(min_point, max_point - min_point)

static func get_polygon_area(points:Array[Vector2]) -> float:
	var twice_area := 0.0
	for i in range(points.size()):
		twice_area += points[i].cross(points[(i + 1) % points.size()])
	return abs(twice_area) * 0.5

static func get_rect_polygon(rect:Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		rect.position, 
		rect.position + (rect.size * Vector2(1, 0)),
		rect.end,
		rect.end - (rect.size * Vector2(1, 0))
	])
