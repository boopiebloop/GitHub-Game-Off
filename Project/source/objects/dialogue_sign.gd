# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


class_name DialogueSign
extends Node2D


@export var _dialogic_timeline:DialogicTimeline
var _playing_dialogue:bool = false

func show_dialogue() -> void:
	if not _dialogic_timeline:
		push_error("No dialogic timeline set!")
	elif _playing_dialogue or Dialogic.current_timeline:
		return
	else:
		_playing_dialogue = true
		Dialogic.start(_dialogic_timeline)
		await Dialogic.timeline_ended
		_playing_dialogue = false

func _on_detection_lost() -> void:
	if _playing_dialogue:
		Dialogic.end_timeline(true)
