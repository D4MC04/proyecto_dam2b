class_name TurretSilhouette
## Silueta de una torreta que aún no se ha construido: la forma de su base y su cañón en reposo, sin nada
## de lo de dentro. La enseña la ficha en los niveles sin ver.

const EDGE_COLOR: Color = Color("#40e0f0")
const FILL_COLOR: Color = Color("#16506a")
## Líneas de barrido, una fila sí y otra no, como un holograma.
const SCAN_COLOR: Color = Color("#0c2c40")
## Colores lisos de la silueta que asoma a un lado, más apagada.
const SIDE_EDGE_COLOR: Color = Color("#2f7f9c")
const SIDE_FILL_COLOR: Color = Color("#12324a")
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

# Ya construidas, por torreta: [holograma, la que asoma a un lado].
static var _cache: Dictionary[TurretData, Array] = {}

## Silueta de `data`: el holograma o, con `side`, la que asoma a un lado. Si pinta más de `max_height` px
## de alto, se recorta a lo que pinta, para que quede centrada como en IdlePreview.
static func get_texture(data: TurretData, side: bool, max_height: int) -> Texture2D:
	if not _cache.has(data):
		var shape: Image = _compose(data, max_height)
		_cache[data] = [
			ImageTexture.create_from_image(_paint(shape, EDGE_COLOR, FILL_COLOR, SCAN_COLOR)),
			ImageTexture.create_from_image(_paint(shape, SIDE_EDGE_COLOR, SIDE_FILL_COLOR, SIDE_FILL_COLOR)),
		]
	return _cache[data][1 if side else 0]

# Primer frame del reposo de cada capa, centradas en el mismo punto, en una sola imagen.
static func _compose(data: TurretData, max_height: int) -> Image:
	var layers: Array[Image] = []
	var side: int = 1
	for frames: SpriteFrames in data.get_inspect_frames():
		var animation: StringName = IdlePreview.idle_animation(frames)
		if animation == &"":
			continue
		var image: Image = frames.get_frame_texture(animation, 0).get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		layers.append(image)
		side = maxi(side, maxi(image.get_width(), image.get_height()))
	var shape: Image = Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for image: Image in layers:
		@warning_ignore("integer_division")
		shape.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), (shape.get_size() - image.get_size()) / 2)
	var used: Rect2i = shape.get_used_rect()
	if used.size.y > max_height:
		shape = shape.get_region(Rect2i(0, used.position.y, side, used.size.y))
	return shape

static func _paint(shape: Image, edge: Color, fill: Color, scan: Color) -> Image:
	var size: Vector2i = shape.get_size()
	var result: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in size.y:
		for x: int in size.x:
			var cell: Vector2i = Vector2i(x, y)
			if not _is_solid(shape, cell):
				continue
			var border: bool = SIDES.any(func(step: Vector2i) -> bool: return not _is_solid(shape, cell + step))
			result.set_pixelv(cell, edge if border else (fill if y % 2 == 0 else scan))
	return result

static func _is_solid(shape: Image, cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, shape.get_size()).has_point(cell) and shape.get_pixelv(cell).a >= 0.5
