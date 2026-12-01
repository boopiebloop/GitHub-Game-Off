# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name LoopManager
extends Node


signal loop_ended(player_died:bool)

@export var _ruins_packed_scene:PackedScene

var _current_ruins:Ruins

func _ready() -> void:
	if Engine.is_editor_hint():
		_instance_ruins()

func is_running_ruins() -> bool:
	return not _current_ruins == null

func _instance_ruins() -> void:
	for child in get_children():
		child.queue_free()
	_current_ruins = _ruins_packed_scene.instantiate()
	_current_ruins.player_died.connect(_on_player_died)
	add_child(_current_ruins)
	_current_ruins.owner = owner

func run_ruins() -> bool:
	_instance_ruins()
	var player_died:bool = await loop_ended
	if player_died:
		return false
	else:
		return true

func _on_player_died() -> void:
	loop_ended.emit(true)
