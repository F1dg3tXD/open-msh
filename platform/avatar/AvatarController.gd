extends Node3D

signal animation_state_changed(new_state: String)

@export var animation_tree: AnimationTree = null

var current_state: String = "idle"
var velocity: Vector3 = Vector3.ZERO
var is_on_ground: bool = true

var _last_state: String = "idle"

func _ready() -> void:
	pass

func update_movement(velocity_input: Vector3, is_grounded: bool, is_sprinting: bool = false, is_crouching: bool = false) -> void:
	is_on_ground = is_grounded
	velocity = velocity_input
	
	var speed = velocity_input.length()
	
	_update_animation_state(speed, is_grounded, is_sprinting, is_crouching)

func _update_animation_state(speed: float, is_grounded: bool, is_sprinting: bool, is_crouching: bool) -> void:
	var new_state: String = "idle"
	
	if not is_grounded:
		if velocity.y > 0:
			new_state = "jump"
		else:
			new_state = "fall"
	elif is_crouching:
		new_state = "crouch"
	elif speed > 0.1:
		if is_sprinting:
			new_state = "run"
		else:
			new_state = "walk"
	
	_set_animation_parameters(speed, is_sprinting, is_crouching)
	
	if new_state != _last_state:
		current_state = new_state
		animation_state_changed.emit(new_state)
		_last_state = new_state

func _set_animation_parameters(speed: float, is_sprinting: bool, is_crouching: bool) -> void:
	if animation_tree == null:
		return
	
	var walk_pos = 0.0
	var run_pos = 0.0
	var crouch_pos = 0.0
	var idle_walk_blend = 0.0
	var walk2run = 0.0
	
	if is_crouching:
		crouch_pos = 1.0 if speed > 0.1 else 0.0
		idle_walk_blend = -1.0
	elif speed > 0.1:
		walk_pos = 1.0
		walk2run = 1.0 if is_sprinting else 0.0
		idle_walk_blend = 1.0 if is_sprinting else 0.0
	
	animation_tree.set("parameters/walkBlendSpace/blend_position", walk_pos)
	animation_tree.set("parameters/runBlendSpace/blend_position", run_pos)
	animation_tree.set("parameters/crouchBlendSpace/blend_position", crouch_pos)
	animation_tree.set("parameters/crouch->idle->walk/blend_amount", idle_walk_blend)
	animation_tree.set("parameters/walk2run/blend_amount", walk2run)

func set_animation_state(state: String) -> void:
	if current_state != state:
		current_state = state
		animation_state_changed.emit(state)

func get_current_animation() -> String:
	return current_state
