# ---------------------------------------------------------------------------------------------- #
##
# ---------------------------------------------------------------------------------------------- #


@tool
class_name CharacterSuffocatingState
extends CharacterState


# Dependencies:
@export var _health_component:HealthComponent:
	set(value):
		_health_component = value
		update_configuration_warnings()
@export var _disabling_nodes:Array[Node]

# Parameters:
@export var _suffocation_damage_per_second:float = 20

# Members:
var _touching_sand:bool = false
var _suffocating:bool = false
var _suffocation_global_position:Vector2


func can_run() -> bool:
	if _suffocating:
		return true
	else:
		return false

func is_suffocating() -> bool:
	if _suffocating:
		return true
	elif not _touching_sand:
		return false
	elif not character_body.is_on_ceiling():
		return false
	else:
		return true

func is_touching_sand() -> bool:
	if character_body.is_on_floor():
		var last_collision := character_body.get_last_slide_collision()
		if not last_collision:
			return false
		var collider := last_collision.get_collider()
		if not collider is StaticBody2D:
			return false
		var static_body:StaticBody2D = collider
		return static_body.get_collision_layer_value(6)
	return false

func do_suffocation(delta:float) -> void:
	if not _suffocating:
		for node in _disabling_nodes:
			node.process_mode = Node.PROCESS_MODE_DISABLED
		_suffocating = true
		_suffocation_global_position = character_body.global_position
	character_body.collision_mask = 0
	character_body.velocity = Vector2.ZERO
	character_body.move_and_slide()
	character_body.global_position = _suffocation_global_position
	var damage := maxi(1, floori(_suffocation_damage_per_second * delta))
	_health_component.apply_damage(damage)

func _ready() -> void:
	if not character_body:
		push_warning("No character_body set!")
	if not _health_component:
		push_warning("No _health_component set!")

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not character_body or not _health_component:
		return
	elif is_suffocating():
		do_suffocation(delta)
	elif not _touching_sand and is_touching_sand():
		_touching_sand = true
	elif _touching_sand and not character_body.is_on_floor():
		_touching_sand = false

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := []
	if not character_body:
		warnings.append("No character_body set!")
	if not _health_component:
		warnings.append("No _health_component set!")
	return warnings
