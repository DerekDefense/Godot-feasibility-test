extends SceneTree

const Reference = preload("res://reference.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS ", label)
	else:
		printerr("FAIL ", label)
		failures += 1

func run() -> void:
	var reference := Reference.new()
	root.add_child(reference)
	var rig := reference.skeleton
	check(rig.get_bone_count() == 2 and rig.get_bone_name(0) == "UpperArm" and
		rig.get_bone_name(1) == "Forearm" and rig.get_bone_parent(0) == -1 and
		rig.get_bone_parent(1) == 0, "imported two-bone hierarchy")
	check(rig.get_bone_rest(0).is_equal_approx(Transform3D(Basis.IDENTITY, Vector3(-.95, 0, 0))),
		"shoulder rest transform")
	check(rig.get_bone_rest(1).is_equal_approx(Transform3D(Basis.IDENTITY, Vector3(.95, 0, 0))),
		"forearm rest transform")
	check(reference.mesh.skin != null and reference.mesh.skin.get_bind_count() == 2 and
		reference.mesh.get_node(reference.mesh.skeleton) == rig and
		reference.mesh.mesh.get_surface_count() >= 3, "imported mesh and two skin binds")
	reference.rotate_elbow(90)
	var rotated := rig.get_bone_pose_rotation(1) * Vector3.RIGHT
	check(rotated.is_equal_approx(Vector3.UP), "local +Z rotation maps +X to +Y")
	check(rig.get_bone_global_pose(1).origin.is_equal_approx(Vector3.ZERO),
		"rotation preserves elbow pivot")
	check(rig.get_bone_pose_rotation(0).is_equal_approx(Quaternion.IDENTITY),
		"rotation preserves upper arm pose")
	reference.reset_pose()
	check(rig.get_bone_pose_rotation(1).is_equal_approx(Quaternion.IDENTITY), "reset restores rest pose")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		await capture_poses(reference, args[0])
	quit(1 if failures else 0)

func capture_poses(reference: Node3D, output: String) -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.position = Vector3(0, 2.35, 4)
	camera.look_at(Vector3(0, .35, 0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.1
	camera.current = true
	for angle in [0, 90]:
		reference.rotate_elbow(angle)
		for frame in range(3):
			await RenderingServer.frame_post_draw
		var status := root.get_texture().get_image().save_png(output.path_join("rig-%d.png" % angle))
		check(status == OK, "capture rig at %d degrees" % angle)

