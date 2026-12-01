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

static func normalise_polygon(polygon:PackedVector2Array, polygon_rect:Rect2) -> PackedVector2Array:
	var normalised_polygon := polygon.duplicate()
	for i in range(polygon.size()):
		normalised_polygon[i] = normalised_polygon[i] - polygon_rect.position
	return normalised_polygon

static func get_float_bounds(array:Array[float], value:float) -> PackedFloat64Array:
	var closest_value_below:float
	var closest_value_below_offset:float = -INF
	var closest_value_above:float
	var closest_value_above_offset:float = INF
	for i in range(array.size()):
		var checking_value:float = array[i]
		var checking_value_offset:float = checking_value - value
		if checking_value_offset < 0 and checking_value_offset > closest_value_below_offset:
			closest_value_below = checking_value
			closest_value_below_offset = checking_value_offset
		elif checking_value_offset > 0 and checking_value_offset < closest_value_above_offset:
			closest_value_above = checking_value
			closest_value_above_offset = checking_value_offset
	return PackedFloat64Array([closest_value_below, closest_value_above])
