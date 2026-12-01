# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name CutscenePlayer
extends AnimationPlayer


enum Type{
	INTRODUCTION,
	NEW_LOOP,
	DEATH,
	ENDING,
}

@export var _cutscene_animation_name_map:Dictionary[Type, String] = {}
@export var _debug_custom_speed:float = 1

func play_cutsceene(type:Type) -> void:
	if not _cutscene_animation_name_map.has(type):
		push_error("No animation for this cutscene type: %s" % Type.keys()[type])
	else:
		await _play_animation("fade_background_in")
		await _play_animation(_cutscene_animation_name_map[type])
		await _play_animation("fade_background_out")
		_play_animation("RESET")

func _play_animation(animation_name:String) -> void:
	play(animation_name, -1, _debug_custom_speed)
	if is_playing():
		await animation_finished
