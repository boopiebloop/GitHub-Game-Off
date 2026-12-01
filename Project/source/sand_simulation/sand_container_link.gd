# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name SandContainerLinker
extends Node


static func containers_compatible(container_1:SandContainer, container_2:SandContainer) -> bool:
	return container_1.get_polygon_data().has_shared_edge_with(container_2.get_polygon_data())

static func to_local_y(global_y:float, node:Node2D) -> float:
	return node.to_local(Vector2.ONE * global_y).y

@export var _container_1:SandContainer:
	set(value):
		if _container_1 and not value == _container_1:
			_disconnect_container(_container_1)
		if value and _container_2 and not containers_compatible(value, _container_2):
			push_error("Incompatible with container 1")
		else:
			_container_1 = value
			if _container_1:
				if _container_2:
					_shared_edge = _container_1.get_polygon_data().get_shared_edge_with(
						_container_2.get_polygon_data())
				_connect_container(_container_1)
@export var _container_2:SandContainer:
	set(value):
		if _container_2 and not value == _container_2:
			_disconnect_container(_container_2)
		if value and _container_1 and not containers_compatible(value, _container_1):
			push_error("Incompatible with container 1")
		else:
			_container_2 = value
			if _container_2:
				if _container_1:
					_shared_edge = _container_1.get_polygon_data().get_shared_edge_with(
						_container_2.get_polygon_data())
				_connect_container(_container_2)
var _bottom_y:float
var _top_y:float
var _shared_edge:PackedVector2Array:
	set(value):
		_shared_edge = value
		if _shared_edge.size() == 2:
			if _shared_edge[0].y < _shared_edge[1].y:
				_top_y = _shared_edge[0].y
				_bottom_y = _shared_edge[1].y
			else:
				_top_y = _shared_edge[1].y
				_bottom_y = _shared_edge[0].y
			_edge_volume = _get_container_edge_volume(_container_1) + _get_container_edge_volume(_container_2)
var _edge_volume:float
var _distributing_volume:bool = false


func is_volume_distributed() -> bool:
	if not _container_1 or not _container_2:
		return true
	elif _container_1.is_full() and _container_2.is_full():
		return true
	var filled_y_level_1 := _container_1.get_global_filled_y_level()
	var filled_y_level_2 := _container_2.get_global_filled_y_level()
	if filled_y_level_1 > _bottom_y and filled_y_level_2 > _bottom_y:
		return true
	elif filled_y_level_1 < _top_y and filled_y_level_2 < _top_y and (_container_1.is_full() or _container_2.is_full()):
		return true
	elif filled_y_level_1 == filled_y_level_2:
		return true
	else:
		return false

func _get_container_edge_volume_offset(container:SandContainer) -> float:
	var height_offset := _bottom_y - container.get_global_filled_y_level()
	var volume_offset := container.get_filled_volume() - container.get_polygon_data().get_area_up_to_y(
		container.get_filled_y_level() + height_offset)
	return volume_offset

func _get_container_edge_volume(container:SandContainer) -> float:
	return container.get_polygon_data().get_area_between_y_interval(to_local_y(_top_y, container),
		to_local_y(_bottom_y, container))

func _distribute_volume() -> void:
	if is_volume_distributed():
		return
	_distributing_volume = true
	var filled_y_level_1 := _container_1.get_global_filled_y_level()
	var filled_y_level_2 := _container_2.get_global_filled_y_level()
	var fuller_container:SandContainer
	var emptier_container:SandContainer
	if filled_y_level_1 > filled_y_level_2:
		emptier_container = _container_1
		fuller_container = _container_2
	else:
		emptier_container = _container_2
		fuller_container = _container_1
	var fuller_polygon_data := fuller_container.get_polygon_data()
	var emptier_polygon_data := emptier_container.get_polygon_data()
	var surplus_volume := _get_container_edge_volume_offset(fuller_container)
	var emptier_edge_volume_offset := _get_container_edge_volume_offset(emptier_container)
	fuller_container.drain_volume(surplus_volume)
	# Case 1: Surplus isn't enough to fill Emptier's deficit, so it's all just transferred to it.
	if emptier_edge_volume_offset < 0 and absf(emptier_edge_volume_offset) > surplus_volume:
		emptier_container.add_volume(surplus_volume)
		_distributing_volume = false
		return
	# Case 3: Emptier's deficit can be completely filled up. Now both y-levels should be equal and 
	# the rest of the surplus can be evenly distributed to maintain that.
	elif emptier_edge_volume_offset < 0 and absf(emptier_edge_volume_offset) <= surplus_volume:
		surplus_volume -= absf(emptier_edge_volume_offset)
	# Case 4: Emptier doesn't have a deficit, but also a surplus. Then it should be drained and added
	# to the overall surplus to be distributed evenly.
	else:
		surplus_volume += absf(emptier_edge_volume_offset)
	var current_y_level:float = _bottom_y
	emptier_container.filled_y_level = emptier_container.to_local(Vector2.ONE * current_y_level).y
	fuller_container.filled_y_level = fuller_container.to_local(Vector2.ONE * current_y_level).y
	var y_level_interval:float = SandContainer.Y_VOLUME_MAP_INTERVAL
	while surplus_volume > 0:
		if emptier_container.is_full():
			fuller_container.add_volume(surplus_volume)
			break
		elif fuller_container.is_full():
			emptier_container.add_volume(surplus_volume)
			break
		var fuller_container_local_y_level := fuller_container.to_local(Vector2.ONE * current_y_level).y
		var emptier_container_local_y_level := emptier_container.to_local(Vector2.ONE * current_y_level).y
		var fuller_container_adding_volume := fuller_polygon_data.get_area_between_y_interval(
			fuller_container_local_y_level, fuller_container_local_y_level + y_level_interval)
		fuller_container.filled_y_level -= y_level_interval
		var emptier_container_adding_volume := emptier_polygon_data.get_area_between_y_interval(
			emptier_container_local_y_level, emptier_container_local_y_level + y_level_interval)
		emptier_container.filled_y_level -= y_level_interval
		surplus_volume -= fuller_container_adding_volume + emptier_container_adding_volume
	_distributing_volume = false

func _distribute_surplus_volume(surplus_volume:float) -> void:
	var current_y_level:float = _bottom_y
	_container_1.filled_y_level = to_local_y(current_y_level, _container_1)
	_container_2.filled_y_level = to_local_y(current_y_level, _container_2)
	var edge_local_y_level_1:float = _container_1.filled_y_level
	var edge_local_y_level_2:float = _container_2.filled_y_level
	var interval_y_level_1:float
	var interval_y_level_2:float
	while absf(interval_y_level_1 - interval_y_level_2) > 0.1:
		pass
	if surplus_volume > _edge_volume:
		_container_1.filled_y_level = to_local_y(_top_y, _container_1)
		_container_2.filled_y_level = to_local_y(_bottom_y, _container_2)
		surplus_volume -= _edge_volume

func _connect_container(container:SandContainer) -> void:
	if not container.filled_volume_changed.is_connected(_on_container_filled_volume_changed):
		container.filled_volume_changed.connect(_on_container_filled_volume_changed)
	if not container.polygon_changed.is_connected(_on_container_polygon_changed.bind(container)):
		container.polygon_changed.connect(_on_container_polygon_changed.bind(container))
	if not container.excess_volume_added.is_connected(_on_container_added_excess_volume.bind(container)):
		container.excess_volume_added.connect(_on_container_added_excess_volume.bind(container))

func _disconnect_container(container:SandContainer) -> void:
	if container.filled_volume_changed.is_connected(_on_container_filled_volume_changed.bind(container)):
		container.filled_volume_changed.disconnect(_on_container_filled_volume_changed.bind(container))
	if container.polygon_changed.is_connected(_on_container_polygon_changed.bind(container)):
		container.polygon_changed.disconnect(_on_container_polygon_changed.bind(container))
	if container.excess_volume_added.is_connected(_on_container_added_excess_volume.bind(container)):
		container.excess_volume_added.disconnect(_on_container_added_excess_volume.bind(container))

func _on_container_filled_volume_changed() -> void:
	if _distributing_volume:
		return
	else:
		_distribute_volume()

func _on_container_added_excess_volume(volume:float, container:SandContainer) -> void:
	if _container_1 == container and _container_2 and not _container_2.is_full():
		_container_2.add_volume(volume)
	elif _container_2 == container and _container_1 and not _container_1.is_full():
		_container_1.add_volume(volume)

func _on_container_polygon_changed(container:SandContainer) -> void:
	if not _container_1 or not _container_2:
		return
	elif containers_compatible(_container_1, _container_2):
		return
	elif container == _container_1:
		_container_1 = null
	else:
		_container_2 = null
