extends SceneTree
## Boceto "Armadillo" (descartado para la Shell, guardado porque gustó): nave de 32x32 mirando hacia arriba.
## Uso: godot --headless --path . -s assets/pending/naves/armadillo/make_armadillo.gd -- --preview=<carpeta>
const SIZE: int = 32
const OUTLINE: Color = Color("#0a0810")
const HULL: Array[Color] = [Color("#140c1e"), Color("#221632"), Color("#462c62"), Color("#785096"), Color("#a882c8")]
const RED: Array[Color] = [Color("#2a0a1a"), Color("#561428"), Color("#8a2238"), Color("#c0384e")]
const LIGHT: Color = Color("#f0323c")
const METAL: Array[Color] = [Color("#2c303e"), Color("#545c6e"), Color("#8c96aa"), Color("#d2dceb")]
const FLAME: Array[Color] = [Color("#fff4dc"), Color("#ffdc78"), Color("#ff8c5a"), Color("#f0323c")]
const FLAMES: Array[Array] = [[1, 2, 3], [1, 1, 2, 3], [1, 2]]
const HOT: Array[Array] = [[0, 1, 2, 3], [0, 1, 1, 2, 3], [0, 1, 2]]
var _image: Image

func _initialize() -> void:
	var folder: String = OS.get_cmdline_user_args()[0].get_slice("=", 1)
	for frame: int in 3:
		_image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		_armadillo(frame)
		_image.save_png(folder.path_join("armadillo_%d.png" % frame))
	quit()

func _armadillo(frame: int) -> void:
	_rect(13, 24, 3, 3, METAL[1], METAL[0])
	_rect(5, 21, 4, 4, RED[2], RED[1])
	_rect(6, 25, 2, 1, METAL[2], METAL[1])
	var widths: Array[int] = [6, 9, 11, 11, 9]
	for i: int in range(4, -1, -1):
		var top: int = 4 + i * 4
		for x: int in 16:
			var u: int = 15 - x
			if u >= widths[i]:
				continue
			var drop: int = 0 if u < 3 else (1 if u < 6 else (2 if u < 9 else 3))
			for k: int in 4:
				var c: Array = [OUTLINE, OUTLINE]
				if k < 4:
					c = [METAL[3 - mini(k, 2)], METAL[maxi(2 - k, 0)]]
					if u >= widths[i] - 2: c = [RED[3 - mini(k, 2)], RED[2 - mini(k, 1)]]
					if k == 3: c = [OUTLINE, OUTLINE]
				if i == 4 and k > 2: continue
				_pixel_pair(x, top + drop + k, c[0], c[1])
	_poly_pair([Vector2(16, 1), Vector2(14, 1), Vector2(12, 3), Vector2(12, 6), Vector2(14, 5), Vector2(16, 5)], HULL[3], HULL[2])
	_rect(15, 2, 1, 2, LIGHT, LIGHT)
	_outline()
	_flame(14, 27, frame, FLAMES); _flame(15, 27, frame, HOT)
	_flame(7, 26, frame, FLAMES)

func _rect(x: int, y: int, w: int, h: int, lit: Color, shade: Color) -> void:
	_rect_pair(Rect2i(x, y, w, h), lit, shade)

func _flame(x: int, y: int, frame: int, flames: Array[Array]) -> void:
	var flame: Array = flames[frame]
	for i: int in flame.size():
		_pixel_pair(x, y + i, FLAME[flame[i]], FLAME[flame[i]])

# Píxel del lado izquierdo y su espejo en sombra.
func _pixel_pair(x: int, y: int, lit: Color, shade: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE and y < SIZE:
		_image.set_pixel(x, y, lit)
		_image.set_pixel(SIZE - 1 - x, y, shade)


func _rect_pair(rect: Rect2i, lit: Color, shade: Color) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			_pixel_pair(x, y, lit, shade)


# Polígono del lado izquierdo y su espejo en sombra.
func _poly_pair(points: PackedVector2Array, lit: Color, shade: Color) -> void:
	for y: int in SIZE:
		for x: int in SIZE / 2:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				_pixel_pair(x, y, lit, shade)


# Contorno de 1 px alrededor de todo lo pintado (las llamas se pintan después, sin contorno).
func _outline() -> void:
	var source: Image = _image.duplicate()
	for y: int in SIZE:
		for x: int in SIZE:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = Vector2i(x, y) + offset
				if Rect2i(0, 0, SIZE, SIZE).has_point(neighbor) and source.get_pixelv(neighbor).a > 0.0:
					_image.set_pixel(x, y, OUTLINE)
					break


