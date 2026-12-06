extends Control

const SIDE := 16
const INK := Color8(255, 71, 148)

var artwork := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGBA8)
var artwork_texture: ImageTexture
var erase := false
var previous_cell := Vector2i(-1, -1)
var artwork_layer: TextureRect

func _ready() -> void:
	artwork.fill(Color(0, 0, 0, 0))
	artwork_texture = ImageTexture.create_from_image(artwork)
	artwork_layer = TextureRect.new()
	artwork_layer.texture = artwork_texture
	artwork_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	artwork_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(artwork_layer)
	artwork_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _draw() -> void:
	var cell_size := size / float(SIDE)
	for index in range(1, SIDE):
		var x := cell_size.x * index
		var y := cell_size.y * index
		var line := Color(0.72, 0.78, 0.89, 0.20)
		draw_line(Vector2(x, 0), Vector2(x, size.y), line)
		draw_line(Vector2(0, y), Vector2(size.x, y), line)

func cell_at(point: Vector2) -> Vector2i:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return Vector2i(-1, -1)
	return Vector2i((point / size * SIDE).floor())

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		previous_cell = Vector2i(-1, -1)
		if event.pressed:
			stroke(event.position)
		accept_event()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		stroke(event.position)
		accept_event()

func stroke(point: Vector2) -> void:
	var cell := cell_at(point)
	if cell.x < 0:
		previous_cell = cell
		return
	var start := previous_cell if previous_cell.x >= 0 else cell
	var distance := maxi(absi(cell.x - start.x), absi(cell.y - start.y))
	var color := Color(0, 0, 0, 0) if erase else INK
	for step in range(distance + 1):
		var fraction := float(step) / maxf(distance, 1)
		var pixel := Vector2i(Vector2(start).lerp(Vector2(cell), fraction).round())
		artwork.set_pixelv(pixel, color)
	previous_cell = cell
	artwork_texture.update(artwork)

func save_artwork(path: String) -> Error:
	return artwork.save_png(path)
