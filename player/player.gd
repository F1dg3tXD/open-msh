extends CharacterBody3D

# Things that should be customizable.
@onready var player_mesh: Node3D = $PlayerMesh # Where the custom player mesh replaces default if set by user.

# Default body meshes
@onready var body: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/body  # Low poly body
@onready var body_high: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/bodyHigh # High poly body
@onready var bone_arm_r: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneArmR # Default right arm
@onready var bone_armr_l: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneArmrL # Default left arm
@onready var bone_leg_l: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneLegL # Default left leg
@onready var bone_leg_r: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/boneLegR # default right leg
@onready var light: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/light # Default lightbulb mesh
@onready var head: MeshInstance3D = $PlayerMesh/playerModel/Armature/Skeleton3D/head # Default face and head mesh

# AnimationPlayer
@onready var animation_player: AnimationPlayer = $PlayerMesh/playerModel/AnimationPlayer

# Third Person Camera
@onready var camera_holder: Node3D = $CameraHolder
@onready var spring_arm_3d: SpringArm3D = $CameraHolder/SpringArm3D
@onready var camera_3d: Camera3D = $CameraHolder/SpringArm3D/Camera3D

# Player Colider
@onready var player_colision_shape: CollisionShape3D = $PlayerColisionShape

const SPEED = 5.0
const JUMP_VELOCITY = 4.5


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
