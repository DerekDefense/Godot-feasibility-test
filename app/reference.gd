extends Node3D

enum Direction { UP, LEFT, DOWN }
const CAMERA_TARGET := Vector3(0, .35, 0)
const CAMERA_OFFSETS := [Vector3(0, 2, 4), Vector3(-4, 2, 0), Vector3(0, 2, -4)]
const SAMPLE_TIMES := [0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0]

const ARM = preload("res://assets/arm.glb")
var model: Node3D
var skeleton: Skeleton3D
var mesh: MeshInstance3D
var elbow: int
var camera: Camera3D
var player: AnimationPlayer

func _ready() -> void:
	model = ARM.instantiate()
	add_child(model)
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	mesh = model.find_children("*", "MeshInstance3D", true, false)[0]
	elbow = skeleton.find_bone("Forearm")
	camera = Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.1
	camera.current = true
	set_direction(Direction.UP)
	create_animation()

func set_direction(direction: Direction) -> void:
	camera.position = CAMERA_TARGET + CAMERA_OFFSETS[direction]
	camera.look_at(CAMERA_TARGET)

func create_animation() -> void:
	var animation := Animation.new()
	animation.length = 1.0
	var track := animation.add_track(Animation.TYPE_ROTATION_3D)
	animation.track_set_path(track, NodePath("%s:Forearm" % get_path_to(skeleton)))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	animation.rotation_track_insert_key(track, 0.0, Quaternion.IDENTITY)
	animation.rotation_track_insert_key(track, 1.0, Quaternion(Vector3.BACK, PI / 2.0))
	var library := AnimationLibrary.new()
	library.add_animation(&"bend", animation)
	player = AnimationPlayer.new()
	add_child(player)
	player.add_animation_library(&"", library)

func sample(index: int) -> void:
	player.play(&"bend")
	player.pause()
	player.seek(SAMPLE_TIMES[index], true, true)

func rotate_elbow(degrees: float) -> void:
	skeleton.set_bone_pose_rotation(elbow, Quaternion(Vector3.BACK, deg_to_rad(degrees)))

func reset_pose() -> void:
	skeleton.reset_bone_poses()
