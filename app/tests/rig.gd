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
	verify_skin_weights(reference.mesh)
	reference.rotate_elbow(90)
	var rotated := rig.get_bone_pose_rotation(1) * Vector3.RIGHT
	check(rotated.is_equal_approx(Vector3.UP), "local +Z rotation maps +X to +Y")
	check(rig.get_bone_global_pose(1).origin.is_equal_approx(Vector3.ZERO),
		"rotation preserves elbow pivot")
	check(rig.get_bone_pose_rotation(0).is_equal_approx(Quaternion.IDENTITY),
		"rotation preserves upper arm pose")
	reference.reset_pose()
	check(rig.get_bone_pose_rotation(1).is_equal_approx(Quaternion.IDENTITY), "reset restores rest pose")
	verify_views_and_samples(reference)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		await capture_poses(reference, args[0])
	quit(1 if failures else 0)

func capture_poses(reference: Node3D, output: String) -> void:
	for angle in [0, 90]:
		reference.rotate_elbow(angle)
		for frame in range(3):
			await RenderingServer.frame_post_draw
		var status := root.get_texture().get_image().save_png(output.path_join("rig-%d.png" % angle))
		check(status == OK, "capture rig at %d degrees" % angle)


func verify_views_and_samples(reference: Node3D) -> void:
	var rig: Skeleton3D = reference.skeleton
	var mesh: MeshInstance3D = reference.mesh
	var player: AnimationPlayer = reference.player
	var animation := player.get_animation(&"bend")
	check(animation.get_track_count() == 1 and animation.track_get_key_count(0) == 2 and
		animation.track_get_interpolation_type(0) == Animation.INTERPOLATION_LINEAR,
		"AnimationPlayer has two linear endpoint keys")
	for index in range(4):
		reference.sample(index)
		var axis := rig.get_bone_pose_rotation(1) * Vector3.RIGHT
		var angle := rad_to_deg(atan2(axis.y, axis.x))
		var expected: float = [0.0, 30.0, 60.0, 90.0][index]
		check(absf(angle - expected) < .05, "sample %d expected %.0f°, got %.4f°" %
			[index + 1, expected, angle])
	var expected_camera_positions := [Vector3(0, 2.35, 4), Vector3(-4, 2.35, 0), Vector3(0, 2.35, -4)]
	var camera: Camera3D = reference.camera
	for index in range(3):
		reference.set_direction(index)
		check(camera.projection == Camera3D.PROJECTION_ORTHOGONAL and is_equal_approx(camera.size, 3.1)
			and camera.position.is_equal_approx(expected_camera_positions[index])
			and camera.global_basis.z.dot((camera.position - Vector3(0, .35, 0)).normalized()) > .999,
			"camera %d preserves elevation, scale and target" % index)
		check(reference.skeleton == rig and reference.mesh == mesh and reference.player == player
			and (rig.get_bone_pose_rotation(1) * Vector3.RIGHT).is_equal_approx(Vector3.UP),
			"camera %d reuses posed model and animation instances" % index)
	reference.set_direction(0)

func verify_skin_weights(mesh: MeshInstance3D) -> void:
	var skin := mesh.skin
	check(skin.get_bind_pose(0).is_equal_approx(Transform3D(Basis.IDENTITY, Vector3(.95, 0, 0)))
		and skin.get_bind_pose(1).is_equal_approx(Transform3D.IDENTITY), "inverse bind transforms")
	var vertices_by_joint := [0, 0]
	var valid := true
	for surface in range(mesh.mesh.get_surface_count()):
		var arrays := mesh.mesh.surface_get_arrays(surface)
		var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if joints.size() != vertices.size() * 4 or weights.size() != joints.size():
			valid = false
			continue
		for vertex in range(vertices.size()):
			var offset := vertex * 4
			var joint := joints[offset]
			if joint not in [0, 1] or not is_equal_approx(weights[offset], 1.0):
				valid = false
				continue
			vertices_by_joint[joint] += 1
			for slot in range(1, 4):
				if not is_zero_approx(weights[offset + slot]):
					valid = false
	check(valid and vertices_by_joint[0] > 0 and vertices_by_joint[1] > 0,
		"normalized weights on both joints (%s vertices)" % str(vertices_by_joint))
