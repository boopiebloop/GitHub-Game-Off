# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name Ruins
extends Node2D


signal player_died

@export var _player:Node

func _on_child_exiting_tree(child:Node) -> void:
	if child == _player:
		player_died.emit(true)
