extends Node

signal input_moved(direction: Vector2)
signal input_jumped()
signal input_interacted()
signal input_crouch_changed(crouching: bool)
signal input_sprint_changed(sprinting: bool)

var move_direction: Vector2 = Vector2.ZERO
var is_jumping: bool = false
var is_crouching: bool = false
var is_sprinting: bool = false
var is_interacting: bool = false

var input_enabled: bool = true

func _ready() -> void:
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if not input_enabled:
		return
	
	if event.is_action_pressed("move_Up") or event.is_action_pressed("move_Down") or \
	   event.is_action_pressed("move_Left") or event.is_action_pressed("move_Right"):
		_update_move_direction()
		input_moved.emit(move_direction)
	
	if event.is_action_released("move_Up") or event.is_action_released("move_Down") or \
	   event.is_action_released("move_Left") or event.is_action_released("move_Right"):
		_update_move_direction()
	
	if event.is_action_pressed("jump"):
		is_jumping = true
		input_jumped.emit()
	
	if event.is_action_pressed("crouch"):
		is_crouching = not is_crouching
		input_crouch_changed.emit(is_crouching)
	
	if event.is_action_pressed("sprint"):
		is_sprinting = not is_sprinting
		input_sprint_changed.emit(is_sprinting)
	
	if event.is_action_pressed("interact"):
		is_interacting = true
		input_interacted.emit()
	
	if event.is_action_released("interact"):
		is_interacting = false

func _update_move_direction() -> void:
	var up = Input.get_action_strength("move_Up")
	var down = Input.get_action_strength("move_Down")
	var left = Input.get_action_strength("move_Left")
	var right = Input.get_action_strength("move_Right")
	
	var raw_dir = Vector2(right - left, down - up)
	if raw_dir.length() > 0.1:
		move_direction = raw_dir.normalized()
	else:
		move_direction = Vector2.ZERO

func get_movement_input() -> Vector2:
	return move_direction

func get_camera_input() -> Vector2:
	var cam_x = Input.get_action_strength("look_right") - Input.get_action_strength("look_Left")
	var cam_y = Input.get_action_strength("look_Down") - Input.get_action_strength("look_Up")
	return Vector2(cam_x, cam_y)

func is_jump_pressed() -> bool:
	return Input.is_action_pressed("jump")

func is_crouch_pressed() -> bool:
	return is_crouching

func is_sprint_pressed() -> bool:
	return is_sprinting

func is_interact_pressed() -> bool:
	return is_interacting

func enable_input() -> void:
	input_enabled = true

func disable_input() -> void:
	input_enabled = false
	move_direction = Vector2.ZERO

func reset() -> void:
	move_direction = Vector2.ZERO
	is_jumping = false
	is_crouching = false
	is_sprinting = false
	is_interacting = false