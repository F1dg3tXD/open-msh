extends CharacterBody3D
@onready var player_mesh: Node3D = $PlayerMesh
@onready var body: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/body
@onready var body_high: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/bodyHigh
@onready var bone_arm_r: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneArmR
@onready var bone_armr_l: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneArmrL
@onready var bone_leg_l: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneLegL
@onready var bone_leg_r: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneLegR
@onready var light: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/light
@onready var head: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/head
@onready var animation_player: AnimationPlayer = $PlayerMesh/playerModel/AnimationPlayer
@onready var animation_tree: AnimationTree = $PlayerMesh/playerModel/AnimationTree
@onready var camera_holder: Node3D = $CameraHolder
@onready var spring_arm_3d: SpringArm3D = $CameraHolder/SpringArm3D
@onready var camera_3d: Camera3D = $CameraHolder/SpringArm3D/Camera3D
@onready var player_collision_shape: CollisionShape3D = $PlayerColisionShape
var input_controller: Node = null
var avatar_controller: Node3D = null

@export var can_move: bool = true
@export var can_sprint: bool = true
@export var move_speed: float = 5.0
@export var move_speed_sprint: float = 10.0
@export var move_sprint: bool = false
@export var move_acceleration: float = 25.0
@export var move_deacceleration: float = 35.0
@export var jump_speed: float = 4.5
@export var allow_fall_input: bool = true
@export var gravity_value: float = 9.81

@export var mouse_sensitivity_x: float = 0.003
@export var mouse_sensitivity_y: float = 0.003
@export var mouse_max_pitch: float = 1.2

var is_sprinting: bool = false
var is_crouching: bool = false
var is_mouse_locked: bool = false
var gravity_vector: Vector3 = Vector3(0, -1, 0)
var floor_normal: Vector3 = Vector3(0, 1, 0)
var jump_vector: Vector3 = Vector3(0, 1, 0)
var camera_yaw: float = 0.0
var camera_pitch: float = -0.35

func _ready() -> void:
	spring_arm_3d.spring_length = 4.0
	
	input_controller = Node.new() as Node
	input_controller.set_script(load("res://platform/avatar/InputController.gd"))
	input_controller.name = "InputController"
	add_child(input_controller)

	avatar_controller = Node3D.new()
	avatar_controller.set_script(load("res://platform/avatar/AvatarController.gd"))
	avatar_controller.name = "AvatarController"
	add_child(avatar_controller)
	
	if animation_tree:
		animation_tree.active = true
		avatar_controller.animation_tree = animation_tree

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_toggle_mouse_lock()
	
	if event is InputEventMouseMotion and is_mouse_locked:
		camera_yaw -= event.relative.x * mouse_sensitivity_x
		camera_pitch -= event.relative.y * mouse_sensitivity_y
		camera_pitch = clampf(camera_pitch, -mouse_max_pitch, mouse_max_pitch)
		
		camera_holder.rotation.y = camera_yaw
		spring_arm_3d.rotation.x = camera_pitch

func _toggle_mouse_lock() -> void:
	is_mouse_locked = not is_mouse_locked
	if is_mouse_locked:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	var move_dir := Vector3.ZERO
	
	if can_move and (is_on_floor() or allow_fall_input):
		var input_dir = input_controller.get_movement_input()
		if input_dir.length() > 0.1:
			move_dir.x = input_dir.x
			move_dir.z = -input_dir.y
		
		if input_controller.is_jump_pressed() and is_on_floor():
			velocity.y = jump_speed
		
		if can_sprint and input_controller.is_sprint_pressed() and is_on_floor():
			move_sprint = true
		elif not input_controller.is_sprint_pressed():
			move_sprint = false
	
	var speed = move_speed_sprint if move_sprint else move_speed
	
	if move_dir.length() > 0.1:
		var cam_basis = camera_holder.global_transform.basis
		var forward = cam_basis.z
		var right = cam_basis.x
		forward.y = 0
		right.y = 0
		forward = forward.normalized()
		right = right.normalized()
		
		var target_velocity = (forward * -move_dir.z + right * move_dir.x) * speed
		velocity.x = lerp(velocity.x, target_velocity.x, move_acceleration * delta)
		velocity.z = lerp(velocity.z, target_velocity.z, move_acceleration * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, move_deacceleration * delta)
		velocity.z = lerp(velocity.z, 0.0, move_deacceleration * delta)
	
	if not is_on_floor():
		velocity.y -= gravity_value * delta
	
	move_and_slide()
	
	avatar_controller.update_movement(velocity, is_on_floor(), move_sprint, is_crouching)

func customize_avatar(part_name: String, mesh_instance: MeshInstance3D) -> void:
	match part_name:
		"body":
			if body: body.queue_free()
			body = mesh_instance
		"body_high":
			if body_high: body_high.queue_free()
			body_high = mesh_instance
		"head":
			if head: head.queue_free()
			head = mesh_instance
		"arm_r":
			if bone_arm_r: bone_arm_r.queue_free()
			bone_arm_r = mesh_instance
		"arm_l":
			if bone_armr_l: bone_armr_l.queue_free()
			bone_armr_l = mesh_instance
		"leg_l":
			if bone_leg_l: bone_leg_l.queue_free()
			bone_leg_l = mesh_instance
		"leg_r":
			if bone_leg_r: bone_leg_r.queue_free()
			bone_leg_r = mesh_instance
