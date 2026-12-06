extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		var angle := Vector3.RIGHT.rotated(Vector3.UP, PI / 2)
		var passed := angle.is_equal_approx(Vector3.FORWARD)
		print("Gate GDScript vector check: ", passed)
		quit(0 if passed else 1)
		return

	var box := MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color(0.95, 0.2, 0.08)
	box.material_override = paint
	root.add_child(box)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.position = Vector3(2, 2, 4)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	for frame in range(3):
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(args[0])
	print("Gate render capture: ", result)
	quit(0 if result == OK else 1)
