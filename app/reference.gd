extends Node3D

const ARM = preload("res://assets/arm.glb")
var model: Node3D
var skeleton: Skeleton3D
var mesh: MeshInstance3D
var elbow: int

func _ready() -> void:
	model = ARM.instantiate()
	add_child(model)
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	mesh = model.find_children("*", "MeshInstance3D", true, false)[0]
	elbow = skeleton.find_bone("Forearm")

func rotate_elbow(degrees: float) -> void:
	skeleton.set_bone_pose_rotation(elbow, Quaternion(Vector3.BACK, deg_to_rad(degrees)))

func reset_pose() -> void:
	skeleton.reset_bone_poses()
