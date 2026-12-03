class_name AchievementToast
extends Control
## Aviso de logro: una medalla pequeña que baja colgada de un hilo, se balancea con destellos y lleva
## debajo una placa con el nombre y la fase. Ocupa su hueco en la pila de avisos; lo que se mueve es
## su hijo `_body`, pintado en código. Se borra solo.

const FONT: Font = preload("res://assets/fonts/Monogram.ttf")
const FONT_SIZE: int = 16
const MEDAL_PATH: String = "res://assets/sprites/office/medal_%s.png"
const ICON_PATH: String = "res://assets/ui/achievements/%s.png"
const INK: Color = Color("#0c0e16")
const NAME_COLOR: Color = Color("#dcecff")
const THREAD_COLOR: Color = Color("#606a7c")
const MIN_WIDTH: int = 132
const HEIGHT: int = 82
const PLATE_TOP: int = 41
const PLATE_HEIGHT: int = 37
const MEDAL_CENTER_Y: int = 27
const MEDAL_RADIUS: int = 13
# Columnas de la cinta de la medalla grande de donde salen los tres tonos de la pequeña, y su fila.
const RIBBON_SAMPLES: Array[int] = [11, 15, 20]
const RIBBON_SAMPLE_Y: int = 20
const DROP_TIME: float = 0.55
const DROP_DISTANCE: float = 100.0
const RISE_TIME: float = 0.5
const SWING_DEGREES: float = 7.0
const SWING_SPEED: float = 7.0
const SWING_FADE_TIME: float = 1.8
const SPARK_END: float = 1.1
const SPARKS: Array[Vector2i] = [Vector2i(-22, 20), Vector2i(20, 14), Vector2i(16, 34), Vector2i(-18, 36)]

var _title: String
var _subtitle: String
var _color: Color
var _icon: Texture2D
var _ribbon: Array[Color] = []
var _hold_time: float
var _time: float = 0.0
var _body: Control = Control.new()

## `hold_time`: segundos que se queda antes de volver a subir.
func setup(id: String, title: String, phase: int, phase_text: String, color: Color, hold_time: float) -> void:
	_title = title
	_subtitle = "- %s -" % phase_text.to_upper()
	_color = color
	_hold_time = hold_time
	_icon = _make_icon(id, phase)
	var medal: Image = _read_image(load(MEDAL_PATH % id) as Texture2D)
	for x: int in RIBBON_SAMPLES:
		_ribbon.append(medal.get_pixel(x, RIBBON_SAMPLE_Y))

func _ready() -> void:
	var text_width: float = FONT.get_string_size(_title, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	custom_minimum_size = Vector2(maxi(MIN_WIDTH, ceili(text_width) + 16), HEIGHT)
	size_flags_horizontal = Control.SIZE_SHRINK_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.size = custom_minimum_size
	_body.pivot_offset = Vector2(custom_minimum_size.x / 2.0, 0.0)
	_body.draw.connect(_draw_body)
	add_child(_body)
	_set_time(0.0)
	var total: float = _hold_time + RISE_TIME
	# Aviso de interfaz: tiempo real, no sigue el ×2 ni el ×4.
	var tween: Tween = create_tween().set_ignore_time_scale()
	tween.tween_method(_set_time, 0.0, total, total)
	tween.tween_callback(queue_free)

# El hilo, del borde de arriba del hueco a la cinta; no se balancea.
func _draw() -> void:
	var length: float = _body.position.y + 2.0
	if length > 0.0:
		draw_rect(Rect2(floorf(size.x / 2.0) - 1.0, 0.0, 2.0, length), THREAD_COLOR)

func _set_time(time: float) -> void:
	_time = time
	var drop: float
	if time < _hold_time:
		# Cae pasándose un poco y vuelve (curva "back").
		var t: float = minf(time / DROP_TIME, 1.0) - 1.0
		drop = 1.0 + 2.7 * t * t * t + 1.7 * t * t
	else:
		var leaving: float = minf((time - _hold_time) / RISE_TIME, 1.0)
		drop = pow(1.0 - leaving, 3.0)
		modulate.a = 1.0 - leaving
	_body.position = Vector2(0.0, roundf(DROP_DISTANCE * (drop - 1.0)))
	_body.rotation_degrees = sin(time * SWING_SPEED) * maxf(0.0, 1.0 - time / SWING_FADE_TIME) * SWING_DEGREES
	_body.queue_redraw()
	queue_redraw()

func _draw_body() -> void:
	var center: int = floori(_body.size.x / 2.0)
	_draw_ribbon(center)
	_draw_medal(Vector2i(center, MEDAL_CENTER_Y))
	var item: RID = _body.get_canvas_item()
	var plate: Rect2i = Rect2i(0, PLATE_TOP, int(_body.size.x), PLATE_HEIGHT)
	ClippedBoxStyle.fill_inside(item, plate, 4, TurretButton.BG_COLOR)
	ClippedBoxStyle.draw_outline(item, plate, 4, _color)
	ClippedBoxStyle.draw_outline(item, plate.grow(-2), 3, _color.darkened(0.65))
	_draw_line_of_text(_title, PLATE_TOP + 14, NAME_COLOR)
	_draw_line_of_text(_subtitle, PLATE_TOP + 30, _color)
	if _time > DROP_TIME and _time < SPARK_END:
		var frame: int = int((_time - DROP_TIME) * 40.0)
		var arm: int = maxi(0, 3 - absi(frame - 6) / 2)
		for offset: Vector2i in SPARKS:
			var spark: Vector2i = Vector2i(center, 0) + offset
			_body.draw_rect(Rect2(spark.x - arm, spark.y, arm * 2 + 1, 1), _color.lightened(0.4))
			_body.draw_rect(Rect2(spark.x, spark.y - arm, 1, arm * 2 + 1), _color.lightened(0.4))

func _draw_line_of_text(text: String, baseline: int, color: Color) -> void:
	var width: float = _body.size.x
	_body.draw_string(FONT, Vector2(1, baseline + 1), text, HORIZONTAL_ALIGNMENT_CENTER, width, FONT_SIZE, INK)
	_body.draw_string(FONT, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, width, FONT_SIZE, color)

# Pasador del color de la fase y debajo la cinta, con los colores de la medalla del logro.
func _draw_ribbon(center: int) -> void:
	_body.draw_rect(Rect2(center - 8, 0, 16, 4), INK)
	_body.draw_rect(Rect2(center - 7, 1, 14, 2), _color)
	_body.draw_rect(Rect2(center - 6, 4, 12, 12), INK)
	_body.draw_rect(Rect2(center - 5, 4, 10, 11), _ribbon[0])
	_body.draw_rect(Rect2(center - 4, 4, 8, 11), _ribbon[1])
	_body.draw_rect(Rect2(center - 2, 4, 4, 11), _ribbon[2])

# Disco píxel a píxel (sin antialiasing): contorno, aro con luz arriba a la izquierda y esmalte oscuro.
func _draw_medal(center: Vector2i) -> void:
	for y: int in range(-MEDAL_RADIUS, MEDAL_RADIUS):
		for x: int in range(-MEDAL_RADIUS, MEDAL_RADIUS):
			var distance: float = Vector2(x + 0.5, y + 0.5).length()
			if distance > MEDAL_RADIUS:
				continue
			var color: Color = TurretButton.BG_COLOR
			if distance > MEDAL_RADIUS - 1:
				color = INK
			elif distance > MEDAL_RADIUS - 2:
				color = _color.lightened(0.4) if x + y < 0 else _color.darkened(0.35)
			elif distance > MEDAL_RADIUS - 3:
				color = _color
			elif distance > MEDAL_RADIUS - 4:
				color = _color.darkened(0.65)
			_body.draw_rect(Rect2(center.x + x, center.y + y, 1, 1), color)
	_body.draw_texture(_icon, Vector2(center) - _icon.get_size() / 2.0)

# El icono del logro en el metal de la fase y sin su placa gris: solo el símbolo.
func _make_icon(id: String, phase: int) -> Texture2D:
	var image: Image = _read_image(AchievementTint.tint(load(ICON_PATH % id) as Texture2D, phase))
	for y: int in image.get_height():
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			# Grises (poca saturación y no casi blancos): la placa.
			if color.s < 0.35 and color.v < 0.8:
				image.set_pixel(x, y, Color.TRANSPARENT)
	return ImageTexture.create_from_image(image)

func _read_image(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image
