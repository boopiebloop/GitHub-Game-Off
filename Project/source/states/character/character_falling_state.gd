# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name CharacterFallingState
extends CharacterState


@export var _landed_animation_name:String = "landed"


func _get_default_animation_name() -> String:
	return "fall"

func can_run() -> bool:
	if character_body.is_on_floor():
		return false
	elif character_body.velocity.y <= 0:
		return false
	else:
		return true

func _finish_up_running() -> void:
	_play_animation(_landed_animation_name)
