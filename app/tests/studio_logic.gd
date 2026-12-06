extends SceneTree

const StudioScene = preload("res://studio.tscn")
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
	var studio := StudioScene.instantiate()
	root.add_child(studio)
	await process_frame
	var canvas: Control = studio.canvas
	var image: Image = canvas.artwork
	check(image.get_size() == Vector2i(16, 16) and image.get_format() == Image.FORMAT_RGBA8
		and image.get_data().count(0) == 1024, "16 × 16 RGBA canvas begins transparent")
	var points := [Vector2(0, 0), Vector2(29.99, 29.99), Vector2(30, 30),
		Vector2(479.99, 479.99), Vector2(480, 479), Vector2(-.1, 7), Vector2(479, 480)]
	var cells := [Vector2i(0, 0), Vector2i(0, 0), Vector2i(1, 1),
		Vector2i(15, 15), Vector2i(-1, -1), Vector2i(-1, -1), Vector2i(-1, -1)]
	for index in range(points.size()):
		check(canvas.cell_at(points[index]) == cells[index], "pixel coordinate %s" % points[index])
	check(canvas.artwork_layer.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and
		studio.viewport.size == Vector2i(640, 640) and studio.proxy.get_rect() == canvas.get_rect(),
		"nearest artwork filter and registered 640 × 640 proxy")
	canvas.stroke(Vector2(75, 105))
	canvas.stroke(Vector2(165, 105))
	canvas.previous_cell = Vector2i(-1, -1)
	canvas.erase = true
	canvas.stroke(Vector2(105, 105))
	var ink := Color8(255, 71, 148)
	var transparent := Color(0, 0, 0, 0)
	for y in range(16):
		for x in range(16):
			var expected := ink if y == 3 and x in [2, 4, 5] else transparent
			if not image.get_pixel(x, y).is_equal_approx(expected):
				check(false, "unexpected artwork at (%d, %d)" % [x, y])
	check(image.get_data().count(255) == 6, "three authored pixels have exact RGBA bytes")
	var before := image.get_data()
	studio.proxy.modulate.a = .25
	studio.proxy.hide()
	studio.reference.set_direction(1)
	studio.reference.sample(3)
	check(image.get_data() == before, "proxy opacity, visibility, direction and pose preserve artwork bytes")
	var args := OS.get_cmdline_user_args()
	var path := args[0] if not args.is_empty() else "user://logic-art.png"
	check(canvas.save_artwork(path) == OK, "export writes PNG")
	var decoded := Image.load_from_file(path)
	check(decoded != null and decoded.get_size() == Vector2i(16, 16), "export dimensions")
	check(decoded != null and decoded.get_data() == before, "export matches exact RGBA bytes")
	quit(1 if failures else 0)
