class_name AccessCloseUp
extends Control

# Panel de acceso de cerca: el de junto a la puerta de la oficina (vista izquierda), aumentado.
# MainMenu acerca la oficina al panel (AccessPanel) a BODY_SCALE, y lo que se ve de cerca es ese mismo
# panel: este nodo no pinta nada, aparece encima al final del zoom solo para el ratón y el teclado, y
# AccessPanel pinta su pantallita (draw_screen) y sus teclas (draw_keys). Las 12 teclas se pulsan con el ratón (y
# los números, Retroceso e Intro con el teclado); los dígitos salen en la pantallita (como mucho
# CODE_LENGTH), con un pitido por tecla. Al aceptar, un código de CODES da "ACCESO CONCEDIDO" en verde
# y emite code_accepted (MainMenu hace su efecto y, con show_result, dice cuál ha sido, que sale
# después en la pantallita); otro, "DENEGADO" en rojo parpadeando, y se borra.
# Escape (lo lleva MainMenu) o un clic fuera del panel emiten back_pressed. Lo tecleado y los mensajes
# siguen en la pantallita al alejarse.

signal back_pressed
## Se ha aceptado un código de CODES (cada vez, aunque ya se hubiera usado).
signal code_accepted(code: String)
## Ha acabado de salir lo que ha hecho el código aceptado: MainMenu aleja la vista del panel.
signal result_finished

const VIEW_SIZE: Vector2i = Vector2i(960, 540)
## Aumento del panel de la oficina: el zoom de MainMenu acaba con él a este tamaño.
const BODY_SCALE: int = 4
# Código secreto, sin pistas en el juego: luces de colores y la puerta, y el logro Hacker.
const CODE_LIGHTS: String = "1337"
const CODES: Array[String] = [CODE_LIGHTS]
const CODE_LENGTH: int = 4
# Teclas en el orden de OfficeLayout.LEFT.access.keys (filas de 3): "<" borra y "OK" acepta.
const KEYS: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "<", "0", "OK"]
const KEY_CLEAR: int = 9
const KEY_ACCEPT: int = 11
## Segundos que se ve "ACCESO CONCEDIDO" o "DENEGADO", y después lo que ha hecho el código.
const MESSAGE_TIME: float = 1.4
const RESULT_TIME: float = 2.6
const BLINK_PERIOD: float = 0.25
const PRESS_TIME: float = 0.12
const DIGIT_SIZE: int = 48
const MESSAGE_SIZE: int = 32
# Si un mensaje no cabe a MESSAGE_SIZE, se escribe más pequeño.
const SMALL_MESSAGE_SIZE: int = 16
const KEY_TEXT_SIZE: int = 32
# Alto visible de las cifras y letras de Monogram a KEY_TEXT_SIZE (sin el hueco del descendente).
const KEY_TEXT_CAP_HEIGHT: int = 14
# Hueco que Monogram deja a la derecha de cada letra a KEY_TEXT_SIZE: cuenta en el ancho pero no se ve.
const KEY_TEXT_TRAIL: int = 2
# Borde hundido de la pantallita (en píxeles del panel de la oficina) y verdes de la pantalla.
const SCREEN_RIM: int = 3
const SCREEN_BACK: Color = Color("#0a2216")
const SCREEN_LINE: Color = Color("#071a10")
# Pitidos: frecuencia (Hz) y duración (s).
const BEEP_KEY: Vector2 = Vector2(880.0, 0.06)
const BEEP_GRANTED: Vector2 = Vector2(1320.0, 0.3)
const BEEP_DENIED: Vector2 = Vector2(180.0, 0.4)
const BEEP_RATE: int = 22050
const BEEP_VOLUME: float = 40.0

var _panel: Rect2i
# Marco (el panel entero) y pantallita por dentro del borde, en coordenadas del nodo.
var _body: Rect2i
var _screen: Rect2i
var _keys: Array[Rect2i] = []
var _entered: String = ""
# Mensaje que se ve ("" ninguno), si es el de denegado y cuánto le queda.
var _message: String = ""
var _denied: bool = false
var _message_left: float = 0.0
# Lo que ha hecho el código aceptado, que sale al acabar "ACCESO CONCEDIDO" ("" nada).
var _result: String = ""
# El mensaje que se ve es el de lo que ha hecho el código (al acabar emite result_finished).
var _showing_result: bool = false
var _hovered_key: int = -1
var _pressed_key: int = -1
var _pressed_left: float = 0.0
var _time: float = 0.0
var _beep_player: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var access: Dictionary = OfficeLayout.LEFT.access
	_panel = _rect(access.rect)
	var body_size: Vector2i = _panel.size * BODY_SCALE
	@warning_ignore("integer_division")
	_body = Rect2i((VIEW_SIZE - body_size) / 2, body_size)
	_screen = _to_body(_rect(access.screen).grow(-SCREEN_RIM))
	for key: Array in access.keys:
		_keys.append(_to_body(_rect(key)))
	_beep_player.bus = &"SFX"
	add_child(_beep_player)

## Rectángulo del panel en la vista: el zoom de MainMenu acaba con el de la oficina justo aquí.
func get_body_rect() -> Rect2:
	return Rect2(_body)

# Al irse ninguna tecla queda marcada; lo tecleado y los mensajes siguen (se ven de lejos).
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_hovered_key = -1

# Los mensajes corren también de lejos, con el panel cerrado.
func _process(delta: float) -> void:
	_time += delta
	_pressed_left -= delta
	if _message != "":
		_message_left -= delta
		if _message_left <= 0.0 and _result != "":
			_message = _result
			_result = ""
			_showing_result = true
			_message_left = RESULT_TIME
		elif _message_left <= 0.0:
			_message = ""
			_entered = ""
			if _showing_result:
				_showing_result = false
				result_finished.emit()

# Teclado: números (también los del teclado numérico), Retroceso borra e Intro acepta. Solo con el
# panel de cerca encima (al acabar el zoom).
func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if not is_visible_in_tree() or not key.pressed or key.echo:
		return
	var index: int = -1
	var digit: String = char(key.unicode) if key.unicode > 0 else ""
	if digit.is_valid_int():
		index = KEYS.find(digit)
	elif key.keycode == KEY_BACKSPACE:
		index = KEY_CLEAR
	elif key.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		index = KEY_ACCEPT
	if index >= 0:
		get_viewport().set_input_as_handled()
		_press(index)

func _gui_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion:
		_hovered_key = _key_at(motion.position)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _hovered_key >= 0 else Control.CURSOR_ARROW
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var index: int = _key_at(click.position)
		if index >= 0:
			_press(index)
		elif not _body.has_point(Vector2i(click.position)):
			back_pressed.emit()

# Tecla pulsada: se hunde un momento y pita. Mientras sale un mensaje no hace nada.
func _press(index: int) -> void:
	if _message != "":
		return
	_pressed_key = index
	_pressed_left = PRESS_TIME
	if index == KEY_CLEAR:
		_entered = _entered.left(-1)
	elif index == KEY_ACCEPT:
		_check()
		return
	elif _entered.length() < CODE_LENGTH:
		_entered += KEYS[index]
	_beep(BEEP_KEY)

func _check() -> void:
	_denied = _entered not in CODES
	_message = "ACCESS_DENIED" if _denied else "ACCESS_GRANTED"
	_message_left = MESSAGE_TIME
	_beep(BEEP_DENIED if _denied else BEEP_GRANTED)
	if not _denied:
		code_accepted.emit(_entered)

## Texto (clave de traducción) de lo que ha hecho el código recién aceptado: sale en la pantallita al
## acabar "ACCESO CONCEDIDO". Lo llama MainMenu desde code_accepted.
func show_result(key: String) -> void:
	_result = key

func _key_at(point: Vector2) -> int:
	for i: int in _keys.size():
		if _keys[i].has_point(Vector2i(point)):
			return i
	return -1

# Pitido de onda cuadrada de 8 bits, con un fundido al final para que no chasquee.
func _beep(tone: Vector2) -> void:
	var count: int = roundi(BEEP_RATE * tone.y)
	var data: PackedByteArray = PackedByteArray()
	data.resize(count)
	for i: int in count:
		var level: float = BEEP_VOLUME * (1.0 - float(i) / count)
		data[i] = roundi(level if fmod(i * tone.x / BEEP_RATE, 1.0) < 0.5 else -level) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = BEEP_RATE
	wav.data = data
	_beep_player.stream = wav
	_beep_player.play()

## Pantallita: fondo verde con líneas (roja al parpadear "DENEGADO") y lo tecleado o el mensaje. Se
## pinta en `item` con la esquina de arriba en `origin` y a escala `scale` (AccessPanel la pinta a
## 1 / BODY_SCALE, así que de cerca queda a escala 1).
func draw_screen(item: CanvasItem, origin: Vector2, scale: float) -> void:
	item.draw_set_transform(origin, 0.0, Vector2.ONE * scale)
	var screen: Rect2i = Rect2i(Vector2i.ZERO, _screen.size)
	var blink_on: bool = fmod(MESSAGE_TIME - _message_left, BLINK_PERIOD * 2.0) < BLINK_PERIOD
	var red: bool = _message != "" and _denied and blink_on
	OfficePaint.rect(item, screen, OfficePaint.RED_DARK if red else SCREEN_BACK)
	for y: int in range(BODY_SCALE, screen.end.y, BODY_SCALE * 2):
		OfficePaint.rect(item, Rect2i(0, y, screen.size.x, BODY_SCALE),
				OfficePaint.RED_DARK.darkened(0.3) if red else SCREEN_LINE)
	var center_x: int = screen.get_center().x
	if _message != "":
		var color: Color = OfficePaint.RED_LIGHT if _denied else OfficePaint.GREEN_LIGHT
		if _denied and not blink_on:
			color = OfficePaint.RED
		# Partido en líneas centradas; grande si cabe y, si no, más pequeño.
		var size: int = MESSAGE_SIZE
		var lines: PackedStringArray = _wrap(tr(_message), size)
		var line: int = int(OfficePaint.FONT.get_height(size))
		if line * lines.size() > screen.size.y:
			size = SMALL_MESSAGE_SIZE
			lines = _wrap(tr(_message), size)
			line = int(OfficePaint.FONT.get_height(size))
		@warning_ignore("integer_division")
		var top: int = screen.get_center().y - line * lines.size() / 2
		for i: int in lines.size():
			OfficePaint.text_centered(item, center_x, top + i * line, lines[i], color, size)
	else:
		# Lo tecleado y, detrás, guiones por las cifras que faltan; el cursor parpadea.
		var shown: String = _entered
		if _entered.length() < CODE_LENGTH:
			shown += "_" if fmod(_time, 1.0) < 0.5 else " "
		shown = shown.rpad(CODE_LENGTH, "-")
		@warning_ignore("integer_division")
		var y: int = screen.get_center().y - int(OfficePaint.FONT.get_height(DIGIT_SIZE)) / 2
		OfficePaint.text_centered(item, center_x, y, shown, OfficePaint.GREEN_LIGHT, DIGIT_SIZE)
	item.draw_set_transform(Vector2.ZERO)

# Parte `value` en líneas que caben en el ancho de la pantallita, por palabras.
func _wrap(value: String, size: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for word: String in value.split(" "):
		var candidate: String = word if lines.is_empty() else lines[lines.size() - 1] + " " + word
		if not lines.is_empty() and OfficePaint.text_width(candidate, size) <= _screen.size.x - BODY_SCALE * 2:
			lines[lines.size() - 1] = candidate
		else:
			lines.append(word)
	return lines

## Teclas: sus rótulos y, con el panel de cerca encima, la tecla hundida.
## Se pinta en `item` con la esquina del panel en `origin`, a escala `scale` (como draw_screen) y
## con los rótulos a opacidad `labels_alpha` (de lejos no se ven).
func draw_keys(item: CanvasItem, origin: Vector2, scale: float, labels_alpha: float) -> void:
	item.draw_set_transform(origin - Vector2(_body.position) * scale, 0.0, Vector2.ONE * scale)
	for i: int in _keys.size():
		_draw_key(item, i, labels_alpha)
	item.draw_set_transform(Vector2.ZERO)

# Tecla: su rótulo encima del PNG; pulsada se ve hundida (más oscura y el rótulo un poco más abajo).
func _draw_key(item: CanvasItem, index: int, labels_alpha: float) -> void:
	var r: Rect2i = _keys[index]
	var face: Rect2i = r.grow(-BODY_SCALE)
	var pressed: bool = index == _pressed_key and _pressed_left > 0.0
	if pressed:
		OfficePaint.rect(item, face, Color(OfficePaint.OUTLINE, 0.45))
	var color: Color = OfficePaint.METAL_SHINE
	if index == KEY_CLEAR:
		color = OfficePaint.AMBER
	elif index == KEY_ACCEPT:
		color = OfficePaint.GREEN_LIGHT
	color.a *= labels_alpha
	# Centrado por lo que se ve de las cifras (de la línea base hacia arriba), no por el alto de la
	# línea, que cuenta el descendente y las dejaba caídas hacia abajo.
	@warning_ignore("integer_division")
	var baseline: int = face.get_center().y + KEY_TEXT_CAP_HEIGHT / 2 + (BODY_SCALE if pressed else 0)
	var y: int = baseline - int(OfficePaint.FONT.get_ascent(KEY_TEXT_SIZE))
	# En horizontal, igual: por lo que se ve, sin el hueco de detrás de la última letra.
	var visible_width: int = OfficePaint.text_width(KEYS[index], KEY_TEXT_SIZE) - KEY_TEXT_TRAIL
	@warning_ignore("integer_division")
	OfficePaint.text(item, Vector2i(face.get_center().x - visible_width / 2, y), KEYS[index], color, KEY_TEXT_SIZE)

# Rectángulo de la vista de la oficina, aumentado al sitio que le toca en el panel de cerca.
func _to_body(r: Rect2i) -> Rect2i:
	return Rect2i(_body.position + (r.position - _panel.position) * BODY_SCALE, r.size * BODY_SCALE)

static func _rect(values: Array) -> Rect2i:
	return Rect2i(values[0], values[1], values[2], values[3])
