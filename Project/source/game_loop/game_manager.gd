# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name GameManager
extends Node


@onready var _cutscene_player:CutscenePlayer = %CutscenePlayer
@onready var _loop_manager:LoopManager = %LoopManager

var _game_looping:bool = false

func _do_game_loop() -> void:
	if _game_looping:
		push_error("Already running game loop!")
		return
	var game_loop_ended:bool = false
	_game_looping = true
	await _cutscene_player.play_cutsceene(CutscenePlayer.Type.INTRODUCTION)
	while not game_loop_ended and _game_looping:
		await _cutscene_player.play_cutsceene(CutscenePlayer.Type.NEW_LOOP)
		var loop_successful:bool = await _loop_manager.run_ruins()
		if not loop_successful:
			await _cutscene_player.play_cutsceene(CutscenePlayer.Type.DEATH)
		else:
			game_loop_ended = true
	await _cutscene_player.play_cutsceene(CutscenePlayer.Type.ENDING)
	_game_looping = false
