# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name TeleporterLinker
extends Resource


signal links_changed


@export var _teleporter_path_links:Dictionary[NodePath, NodePath] = {}:
	set(value):
		_teleporter_path_links = value
		links_changed.emit()


func update(teleporters:Array[Teleporter], owner:Node) -> void:
	for teleporter_path:NodePath in _teleporter_path_links.keys():
		if _get_teleporter(teleporter_path, owner):
			continue
		else:
			_teleporter_path_links.erase(teleporter_path)
	for teleporter in teleporters:
		await _update_link(teleporter, owner)

func _update_link(teleporter:Teleporter, owner:Node) -> void:
	var teleporter_path := teleporter.get_path()
	if not _teleporter_path_links.has(teleporter_path):
		_teleporter_path_links[teleporter_path] = await teleporter.get_destination_path()
	var destination := _get_destination(_teleporter_path_links[teleporter_path], owner)
	teleporter.destination = destination
	_teleporter_path_links[teleporter_path] = await teleporter.get_destination_path()

func _get_node(path:NodePath, owner:Node) -> Node:
	if not owner.has_node(path):
		return null
	else:
		return owner.get_node(path)

func _get_teleporter(path:NodePath, owner:Node) -> Teleporter:
	var node := _get_node(path, owner)
	if not node is Teleporter:
		return null
	else:
		var teleporter:Teleporter = node
		return teleporter

func _get_destination(path:NodePath, owner:Node) -> TeleporterDestination:
	var node := _get_node(path, owner)
	if not node is TeleporterDestination:
		return null
	else:
		var destination:TeleporterDestination = node
		return destination
