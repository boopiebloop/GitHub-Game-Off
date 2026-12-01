# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name SymbolDefinition
extends Node2D


@export var _hover_label:Label

func _ready() -> void:
	if _hover_label and not Engine.is_editor_hint():
		_hover_label.visible = false

func _on_started_hovering() -> void:
	if _hover_label:
		_hover_label.visible = true

func _on_stopped_hovering() -> void:
	if _hover_label:
		_hover_label.visible = false
