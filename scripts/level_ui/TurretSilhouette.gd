class_name TurretSilhouette
## Lo que se enseña en lugar de una torreta sin desbloquear, en la ficha y en la tienda: un octógono de
## holograma con la forma de la placa (TurretButton.in_silhouette), igual para todas, con el candado.

const EDGE_COLOR: Color = Color("#40e0f0")
const FILL_COLOR: Color = Color("#16506a")
## Líneas de barrido, una fila sí y otra no, como un holograma.
const SCAN_COLOR: Color = Color("#0c2c40")
## La que asoma a un lado de la ficha: lisa, más apagada y sin candado (la flecha va encima).
const SIDE_EDGE_COLOR: Color = Color("#2f7f9c")
const SIDE_FILL_COLOR: Color = Color("#12324a")

# Ya construidas; clave: si es la que asoma a un lado.
static var _textures: Dictionary[bool, ImageTexture] = {}

## El octógono con candado o, con `side`, el que asoma a un lado.
static func get_texture(side: bool) -> ImageTexture:
	if not _textures.has(side):
		_textures[side] = ImageTexture.create_from_image(build_image(side))
	return _textures[side]

static func build_image(side: bool) -> Image:
	var edge: Color = SIDE_EDGE_COLOR if side else EDGE_COLOR
	var fill: Color = SIDE_FILL_COLOR if side else FILL_COLOR
	var scan: Color = SIDE_FILL_COLOR if side else SCAN_COLOR
	var size: Vector2i = TurretButton.LOCKED_SILHOUETTE_SIZE
	var rect: Rect2i = Rect2i(Vector2i.ZERO, size)
	var image: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in size.y:
		for x: int in size.x:
			if not TurretButton.in_silhouette(rect, x, y):
				continue
			var inner: bool = (TurretButton.in_silhouette(rect, x - 1, y) and TurretButton.in_silhouette(rect, x + 1, y)
					and TurretButton.in_silhouette(rect, x, y - 1) and TurretButton.in_silhouette(rect, x, y + 1))
			image.set_pixel(x, y, (fill if y % 2 == 0 else scan) if inner else edge)
	if not side:
		TurretButton.draw_lock_pixels(image, size)
	return image
