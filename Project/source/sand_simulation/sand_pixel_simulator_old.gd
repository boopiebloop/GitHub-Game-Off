# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


class_name SandPixelSimulatorOLD
extends Node2D


enum TileType{
	OUT_OF_BOUNDS = -1,
	EMPTY = 0,
	SAND = 1,
	SAND_SETTLED = 2,
}


@export var _source:Line2D
@export var _container:Polygon2D
const CELLS_SIMULATED_PER_CHUNK:int = 64
var _container_cells_bounding_box:Rect2i
var _container_cell_data:Array[PackedInt32Array]
var _source_cells:Array[Vector2i] = []


func _ready() -> void:
	_container_cells_bounding_box = _get_polygon_cell_bounding_box(_container.polygon)
	for y in range(_container_cells_bounding_box.end.y + 1, _container_cells_bounding_box.position.y, -1):
		var row_cells:Array[int] = []
		for x in range(_container_cells_bounding_box.position.x, _container_cells_bounding_box.end.x + 1):
			var cell := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(cell, _container.polygon):
				row_cells.append(TileType.EMPTY)
			else:
				row_cells.append(TileType.OUT_OF_BOUNDS)
		_container_cell_data.append(PackedInt32Array(row_cells))
	for i in range(_source.points.size() - 1):
		var start_pos:Vector2 = _source.points[i]
		var target_pos:Vector2 = _source.points[i+1]
		var weight:float = 0
		var weight_step:float = 1 / start_pos.distance_to(target_pos)
		while weight <= 1:
			var current_tile_pos:Vector2i = to_local(start_pos.lerp(target_pos, weight))
			if not _source_cells.has(current_tile_pos):
				_source_cells.append(current_tile_pos)
			weight += weight_step


func _get_polygon_cell_bounding_box(polygon:Array[Vector2]) -> Rect2i:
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
	return Rect2i(min_point, max_point - min_point)


func _set_cell_type(cell:Vector2i, type:TileType) -> void:
	var indexes := _get_cell_indexes(cell)
	if indexes == Vector2i.MIN:
		push_error("Invalid cell!")
		return
	_container_cell_data[indexes.y][indexes.x] = type


func _physics_process(_delta: float) -> void:
	for cell in _source_cells:
		_set_cell_type(cell, TileType.SAND)


func _simulate_cell(cell:Vector2i) -> void:
	if not _get_cell_type(cell) == TileType.SAND:
		return
	var below_cell := cell + Vector2i.DOWN
	match _get_cell_type(below_cell):
		TileType.EMPTY:
			_move_cell(cell, below_cell)
		TileType.SAND_SETTLED, TileType.OUT_OF_BOUNDS:
			_set_cell_type(cell, TileType.SAND_SETTLED)


func _simulate_chunk(index:int) -> void:
	var row_size := _container_cell_data[0].size()
	var start_j:int = floori((index * CELLS_SIMULATED_PER_CHUNK) / float(row_size))
	var start_i:int = (index * CELLS_SIMULATED_PER_CHUNK) % row_size
	var cells_simulated:int = 0
	while cells_simulated < CELLS_SIMULATED_PER_CHUNK:
		var j := floori((start_j + cells_simulated) / float(row_size))
		var i := (start_i + cells_simulated) % row_size
		var cell := Vector2i(_container_cells_bounding_box.position.x + i, 
			_container_cells_bounding_box.end.y - j)
		_simulate_cell(cell)
		cells_simulated += 1


func _get_cell_indexes(cell:Vector2i) -> Vector2i:
	if not _container_cells_bounding_box.has_point(cell):
		return Vector2i.MIN
	else:
		return Vector2i(cell.x - _container_cells_bounding_box.position.x, 
			_container_cells_bounding_box.end.y - cell.y)


func _get_cell_type(cell:Vector2i) -> TileType:
	if not _container_cells_bounding_box.has_point(cell):
		return TileType.OUT_OF_BOUNDS
	else:
		var i := cell.x - _container_cells_bounding_box.position.x
		var j := _container_cells_bounding_box.end.y - cell.y
		return _container_cell_data[j][i] as TileType


func _move_cell(current_cell:Vector2i, target_cell:Vector2i) -> void:
	if not _get_cell_type(current_cell) == TileType.SAND and _get_cell_type(target_cell) == TileType.EMPTY:
		push_error("Moving cells must be sand with its target cell being empty!")
	else:
		_set_cell_type(current_cell, TileType.EMPTY)
		_set_cell_type(target_cell, TileType.SAND)
