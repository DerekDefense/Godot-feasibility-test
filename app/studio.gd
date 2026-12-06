extends Control

const Reference = preload("res://reference.gd")
const PixelCanvas = preload("res://pixel_canvas.gd")
const CANVAS_RECT := Rect2(32, 56, 480, 480)
const EXPORT_PATH := "user://pixel-art.png"

var reference: Reference
var canvas: PixelCanvas
var proxy: TextureRect
var viewport: SubViewport
var rotation_slider: HSlider
var angle_label: Label
var export_status: Label

func _ready() -> void:
	build_canvas()
	build_controls()

func build_canvas() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color("202b3b")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(backdrop, CANVAS_RECT.grow(1))
	var background := ColorRect.new()
	background.color = Color("172131")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(background, CANVAS_RECT)
	viewport = SubViewport.new()
	viewport.size = Vector2i(640, 640)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	reference = Reference.new()
	viewport.add_child(reference)
	proxy = TextureRect.new()
	proxy.texture = viewport.get_texture()
	proxy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	proxy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	proxy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(proxy, CANVAS_RECT)
	canvas = PixelCanvas.new()
	canvas.mouse_default_cursor_shape = Control.CURSOR_CROSS
	place(canvas, CANVAS_RECT)

func build_controls() -> void:
	label("Pixel Reference Lab", Rect2(32, 12, 480, 32), 22)
	label("16 × 16 artwork", Rect2(32, 539, 480, 23), 14)

	label("View direction", Rect2(548, 56, 216, 24))
	var directions := ButtonGroup.new()
	for index in range(3):
		var title: String = ["Up", "Left", "Down"][index]
		var direction := button(title, Rect2(548 + index * 72, 84, 66, 34), directions)
		direction.pressed.connect(reference.set_direction.bind(index))
		direction.button_pressed = index == 0

	angle_label = label("Elbow · 0°", Rect2(548, 132, 216, 24))
	rotation_slider = slider(Rect2(548, 161, 210, 28), 90, 1, 0)
	rotation_slider.value_changed.connect(rotate_manually)
	button("Reset pose", Rect2(548, 197, 210, 34)).pressed.connect(reset_pose)

	label("Animation sample", Rect2(548, 244, 216, 24))
	for index in range(4):
		var sample_button := button(str(index + 1), Rect2(548 + index * 54, 272, 48, 34))
		sample_button.tooltip_text = "Sample %d" % (index + 1)
		sample_button.pressed.connect(select_sample.bind(index))

	label("Proxy opacity", Rect2(548, 319, 216, 24))
	var opacity := slider(Rect2(548, 346, 210, 28), 100, 1, 100)
	opacity.value_changed.connect(func(value: float) -> void: proxy.modulate.a = value / 100.0)
	var visibility := CheckButton.new()
	visibility.text = "Show proxy"
	visibility.button_pressed = true
	visibility.toggled.connect(proxy.set_visible)
	place(visibility, Rect2(548, 381, 210, 34))

	var tools := ButtonGroup.new()
	var draw_button := button("Draw", Rect2(548, 439, 101, 34), tools)
	draw_button.button_pressed = true
	draw_button.pressed.connect(func() -> void: canvas.erase = false)
	button("Erase", Rect2(657, 439, 101, 34), tools).pressed.connect(
		func() -> void: canvas.erase = true)
	button("Export PNG", Rect2(548, 484, 210, 34)).pressed.connect(export_artwork)
	export_status = label("", Rect2(548, 523, 216, 24), 13)

func place(control: Control, bounds: Rect2) -> void:
	add_child(control)
	control.position = bounds.position
	control.size = bounds.size

func label(title: String, bounds: Rect2, font_size := 16) -> Label:
	var result := Label.new()
	result.text = title
	result.add_theme_font_size_override("font_size", font_size)
	place(result, bounds)
	return result

func button(title: String, bounds: Rect2, group: ButtonGroup = null) -> Button:
	var result := Button.new()
	result.text = title
	if group != null:
		result.toggle_mode = true
		result.button_group = group
	place(result, bounds)
	return result

func slider(bounds: Rect2, maximum: float, increment: float, initial: float) -> HSlider:
	var result := HSlider.new()
	result.max_value = maximum
	result.step = increment
	result.value = initial
	place(result, bounds)
	return result

func rotate_manually(degrees: float) -> void:
	reference.rotate_elbow(degrees)
	show_angle(degrees)

func reset_pose() -> void:
	reference.reset_pose()
	show_angle(0)

func select_sample(index: int) -> void:
	reference.sample(index)
	var axis := reference.skeleton.get_bone_pose_rotation(reference.elbow) * Vector3.RIGHT
	show_angle(rad_to_deg(atan2(axis.y, axis.x)))

func show_angle(degrees: float) -> void:
	rotation_slider.set_value_no_signal(degrees)
	angle_label.text = "Elbow · %d°" % roundi(degrees)

func export_artwork() -> void:
	var result := canvas.save_artwork(EXPORT_PATH)
	export_status.text = "Saved pixel-art.png" if result == OK else error_string(result)
