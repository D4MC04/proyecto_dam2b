class_name OfficeTutorial
extends Control
## Tutorial de la oficina: la última fase del tutorial de una partida nueva. Sale la primera vez que se
## llega a la oficina después del nivel de emergencia (ganado, saltado o abandonado). NOVA, con el mismo
## recuadro y el mismo foco que en el nivel de emergencia (se oscurece todo menos su recuadro y lo que
## señala), enseña la oficina con una frase por objeto: primero la vista central, después el lado al que
## el jugador decida girar, luego el otro y, de vuelta en el centro, se despide. NOVA no desaparece en
## todo el rato: al girar a un lado su recuadro baja, para no tapar lo que hay allí, y al volver sube.
## No se salta. Hecho, no vuelve a salir en la ranura; si se sale a medias, vuelve a empezar.

enum Step { WELCOME, RADAR, NAVEDEX, OPTIONS, TURN, STATS, DOOR, MEDALS, OTHER_SIDE, BACK, DONE }

# Una clave de textos.csv por paso, con sus pausas y saltos de página (ver DialogText).
const TEXTS: Dictionary[Step, String] = {
	Step.WELCOME: "OFFICE_TUTORIAL_WELCOME",
	Step.RADAR: "OFFICE_TUTORIAL_RADAR",
	Step.NAVEDEX: "OFFICE_TUTORIAL_NAVEDEX",
	Step.OPTIONS: "OFFICE_TUTORIAL_OPTIONS",
	Step.TURN: "OFFICE_TUTORIAL_TURN",
	Step.STATS: "OFFICE_TUTORIAL_STATS",
	Step.DOOR: "OFFICE_TUTORIAL_DOOR",
	Step.MEDALS: "OFFICE_TUTORIAL_MEDALS",
	Step.OTHER_SIDE: "OFFICE_TUTORIAL_OTHER_SIDE",
	Step.BACK: "OFFICE_TUTORIAL_BACK",
	Step.DONE: "OFFICE_TUTORIAL_DONE",
}
# Bienvenida si se ganó el nivel de emergencia: NOVA empieza felicitando.
const WELCOME_WON_TEXT: String = "OFFICE_TUTORIAL_WELCOME_WON"
# Paso al que lleva pasar la última página con un clic. Los de girar no están (esperan al giro), ni el
# último de cada lado (ver _next_step()).
const NEXT_STEP: Dictionary[Step, Step] = {
	Step.WELCOME: Step.RADAR,
	Step.RADAR: Step.NAVEDEX,
	Step.NAVEDEX: Step.OPTIONS,
	Step.OPTIONS: Step.TURN,
	Step.STATS: Step.DOOR,
}
# Pasos que esperan a que el jugador gire la silla; solo en ellos se puede girar.
const TURN_STEPS: Array[Step] = [Step.TURN, Step.OTHER_SIDE, Step.BACK]
# Aire entre el recuadro y el borde de abajo de la pantalla en las vistas de los lados.
const BOX_BOTTOM_MARGIN: float = 12.0
# Ancho del hueco de cada borde de girar: estrecho, para que se vea que hay que llevar el ratón al borde.
const TURN_FOCUS_WIDTH: float = 24.0
# Segundos que se ve la oficina antes de que NOVA empiece a hablar.
const START_DELAY: float = 0.5
# Segundos por carácter del texto que va apareciendo, como si hablara.
const TYPE_TIME_PER_CHAR: float = 0.02
# Fundido del recuadro y del oscurecido.
const FADE_TIME: float = 0.2
const DIM_ALPHA: float = 0.6
const HIGHLIGHT_COLOR: Color = Color("#ecb23c")
# Medio ciclo del parpadeo del borde, en segundos.
const HIGHLIGHT_BLINK_TIME: float = 0.4
# Margen del hueco y de su borde respecto a lo señalado.
const HIGHLIGHT_GROW: float = 2.0
# Flecha de "sigue": triángulo de 7 px de ancho que sube y baja.
const ARROW_COLOR: Color = Color("#ecb23c")
const ARROW_WIDTH: int = 7
const ARROW_ROWS: int = 4
const ARROW_BOB_PX: float = 2.0
const ARROW_BOB_TIME: float = 0.8

@onready var box: Control = $Box
@onready var message_label: Label = $Box/Margin/Row/Column/MessageLabel
@onready var continue_arrow: Control = $ContinueArrow

var _running: bool = false
# El recuadro ya está a la vista y NOVA habla (tras START_DELAY).
var _talking: bool = false
var _step: Step = Step.WELCOME
var _text: DialogText = DialogText.new()
var _won: bool = false
# Objeto de la oficina que señala cada paso.
var _targets: Dictionary[Step, OfficeObject] = {}
# Vistas de los lados ya vistas: izquierda y derecha.
var _seen: Array[bool] = [false, false]
# Vista en la que está la silla: -1 (izquierda), 0 (centro) o 1 (derecha).
var _side: int = 0
# La silla está girando: no se señala nada ni se puede volver a girar.
var _turning: bool = false
# Altura del recuadro en la vista central (la de la escena) y lo que baja la flecha respecto a él.
var _box_top: float = 0.0
var _arrow_offset: float = 0.0
var _typing: Tween
var _box_tween: Tween
var _dim_tween: Tween
var _move_tween: Tween
var _dim_alpha: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	continue_arrow.draw.connect(_draw_continue_arrow)
	_box_top = box.position.y
	_arrow_offset = continue_arrow.position.y - _box_top
	_set_open(false)

## Empieza el tutorial. `won`: si se ganó el nivel de emergencia (NOVA felicita). `targets`: el objeto de
## la oficina que señala cada paso (los pasos que no están no señalan nada).
func start(won: bool, targets: Dictionary[Step, OfficeObject]) -> void:
	_won = won
	_targets = targets
	_running = true
	_talking = false
	_seen = [false, false]
	_side = 0
	_turning = false
	_set_box_y(_box_top)
	_set_open(true)
	continue_arrow.hide()
	message_label.text = ""
	box.modulate.a = 0.0
	await get_tree().create_timer(START_DELAY).timeout
	if not _running:
		return
	_fade_box(1.0)
	_talking = true
	_enter(Step.WELCOME)

## Mientras dura, no se gira la silla salvo cuando NOVA lo pide (ver allows_turn()).
func is_running() -> bool:
	return _running

## Se puede girar la silla hacia `step` (-1 izquierda, 1 derecha): solo en los pasos de girar, hacia donde
## pide NOVA y cuando ha acabado de pedirlo.
func allows_turn(step: int) -> bool:
	return _talking and not _turning and _talk_done() and step in _turn_directions()

## MainMenu avisa al empezar cada giro de la silla, que dura `time` segundos. El recuadro baja con el giro
## a un lado y sube con el de vuelta al centro; de un lado al otro se queda abajo al pasar por el centro.
func on_turn_started(time: float) -> void:
	if not _talking:
		return
	_turning = true
	var target: float = _box_top if _step == Step.BACK else size.y - box.size.y - BOX_BOTTOM_MARGIN
	if _move_tween:
		_move_tween.kill()
	_move_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_move_tween.tween_method(_set_box_y, box.position.y, target, time)

## MainMenu avisa al acabar cada giro de la silla: `side` -1 (vista izquierda), 0 (centro) o 1 (derecha).
## De paso por el centro hacia el otro lado no cambia de paso: NOVA lo sigue pidiendo.
func on_turned(side: int) -> void:
	if not _talking:
		return
	_turning = false
	_side = side
	if side != 0:
		_seen[0 if side < 0 else 1] = true
		_enter(Step.STATS if side < 0 else Step.MEDALS)
	elif _step == Step.BACK:
		_enter(Step.DONE)

func _set_open(open: bool) -> void:
	visible = open
	# Parado el ratón, los objetos de la oficina no se marcan ni se pulsan mientras habla NOVA.
	mouse_filter = Control.MOUSE_FILTER_STOP if open else Control.MOUSE_FILTER_IGNORE
	set_process(open)
	set_process_input(open)

# Hacia dónde pide girar NOVA en el paso actual: -1 (izquierda), 1 (derecha) o las dos.
func _turn_directions() -> Array[int]:
	var directions: Array[int] = []
	match _step:
		Step.TURN:
			directions = [-1, 1]
		Step.OTHER_SIDE:
			directions.append(1 if _seen[0] else -1)
		Step.BACK:
			directions.append(-_side)
	return directions

func _process(delta: float) -> void:
	_time += delta
	if continue_arrow.visible:
		continue_arrow.queue_redraw()
	queue_redraw()

# --- Pasos y páginas -----------------------------------------------------------------------

func _enter(step: Step) -> void:
	_step = step
	var key: String = WELCOME_WON_TEXT if step == Step.WELCOME and _won else TEXTS[step]
	_text = DialogText.new(tr(key))
	_fade_dim(true)
	_type_page()

# Lo que toca aparece letra a letra (tras una pausa, a continuación de lo ya escrito).
func _type_page() -> void:
	continue_arrow.hide()
	if _typing:
		_typing.kill()
	_typing = create_tween()
	_text.type_into(message_label, _typing, TYPE_TIME_PER_CHAR, _on_page_typed)

# Al acabar de escribirse, la flecha si un clic lleva a algo (no al final de un paso de girar).
func _on_page_typed() -> void:
	message_label.visible_ratio = 1.0
	continue_arrow.visible = _text.has_more() or _step not in TURN_STEPS

func _talk_done() -> bool:
	return not _text.has_more() and message_label.visible_ratio >= 1.0

# Paso que sigue al actual con un clic. Al acabar un lado, girar al otro o, vistos los dos, al centro.
func _next_step() -> Step:
	if _step == Step.DOOR or _step == Step.MEDALS:
		return Step.BACK if _seen[0] and _seen[1] else Step.OTHER_SIDE
	return NEXT_STEP[_step]

# Un clic, Intro o Espacio: completa el texto, sigue tras la pausa, pasa de página o de paso. Los de
# girar esperan al giro.
func _advance() -> void:
	if not _talking or _turning:
		return
	if message_label.visible_ratio < 1.0:
		_typing.kill()
		_on_page_typed()
	elif _text.has_more():
		_text.advance()
		_type_page()
	elif _step == Step.DONE:
		_finish()
	elif _step not in TURN_STEPS:
		_enter(_next_step())

# Acaba al pasar la despedida: queda hecho en la ranura.
func _finish() -> void:
	if not _running:
		return
	_running = false
	_talking = false
	GameState.complete_office_tutorial()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(false)
	continue_arrow.hide()
	_fade_dim(false)
	_fade_box(0.0)
	await _box_tween.finished
	_set_open(false)

func _input(event: InputEvent) -> void:
	if not _running:
		return
	# No se salta: Escape no hace nada (ni abre "¿Volver al inicio?").
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		return
	if not ContinueInput.is_pressed(event):
		return
	get_viewport().set_input_as_handled()
	_advance()

# --- Recuadro y foco -----------------------------------------------------------------------

func _fade_box(target: float) -> void:
	if _box_tween:
		_box_tween.kill()
	_box_tween = create_tween()
	_box_tween.tween_property(box, "modulate:a", target, FADE_TIME)

# Altura del recuadro, con su flecha, en píxeles enteros.
func _set_box_y(y: float) -> void:
	box.position.y = roundf(y)
	continue_arrow.position.y = box.position.y + _arrow_offset

func _fade_dim(on: bool) -> void:
	if _dim_tween:
		_dim_tween.kill()
	_dim_tween = create_tween()
	_dim_tween.tween_property(self, "_dim_alpha", DIM_ALPHA if on else 0.0, FADE_TIME)

func _blink_on() -> bool:
	return fmod(_time, HIGHLIGHT_BLINK_TIME * 2.0) < HIGHLIGHT_BLINK_TIME

# Mientras habla NOVA, todo oscuro menos su recuadro (hijo, encima) y lo señalado, con su borde ámbar
# parpadeando. Mientras la silla gira y al acabar, todo oscuro sin huecos.
func _draw() -> void:
	if _dim_alpha <= 0.0:
		return
	var dim: Color = Color(0.0, 0.0, 0.0, _dim_alpha)
	if _talking and not _turning:
		if _step in TURN_STEPS:
			_draw_turn_focus(dim)
			return
		if _targets.has(_step):
			_draw_object_focus(_targets[_step], dim)
			return
	draw_rect(Rect2(Vector2.ZERO, size), dim)

# Girar la silla: una franja estrecha en cada borde hacia el que NOVA pide girar.
func _draw_turn_focus(dim: Color) -> void:
	var edge: float = TURN_FOCUS_WIDTH
	var directions: Array[int] = _turn_directions()
	var left: bool = -1 in directions
	var right: bool = 1 in directions
	var x0: float = edge if left else 0.0
	var x1: float = size.x - edge if right else size.x
	draw_rect(Rect2(x0, 0.0, x1 - x0, size.y), dim)
	if not _blink_on():
		return
	if left:
		draw_rect(Rect2(0.5, 0.5, edge - 1.0, size.y - 1.0), HIGHLIGHT_COLOR, false, 1.0)
	if right:
		draw_rect(Rect2(size.x - edge + 0.5, 0.5, edge - 1.0, size.y - 1.0), HIGHLIGHT_COLOR, false, 1.0)

# Un objeto: hueco con su forma, un rectángulo o, en la consola, su trapecio inclinado (arriba y abajo
# horizontales).
func _draw_object_focus(target: OfficeObject, dim: Color) -> void:
	var quad: PackedVector2Array = _focus_quad(target)
	var top: float = quad[0].y
	var bottom: float = quad[3].y
	draw_rect(Rect2(0.0, 0.0, size.x, top), dim)
	draw_rect(Rect2(0.0, bottom, size.x, size.y - bottom), dim)
	draw_colored_polygon(PackedVector2Array([Vector2(0.0, top), quad[0], quad[3], Vector2(0.0, bottom)]), dim)
	draw_colored_polygon(PackedVector2Array([quad[1], Vector2(size.x, top), Vector2(size.x, bottom), quad[2]]), dim)
	if _blink_on():
		var line: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in quad:
			line.append(point + Vector2(0.5, 0.5))
		line.append(line[0])
		draw_polyline(line, HIGHLIGHT_COLOR, 1.0)

# Contorno del objeto (su trapecio, o su rectángulo) en coordenadas de este control, crecido
# HIGHLIGHT_GROW hacia fuera. Orden: arriba izquierda, arriba derecha, abajo derecha, abajo izquierda.
func _focus_quad(target: OfficeObject) -> PackedVector2Array:
	var corners: PackedVector2Array = target.hover_quad()
	if corners.is_empty():
		var rect: Rect2 = Rect2(target.hover_rect())
		corners = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
				Vector2(rect.position.x, rect.end.y)])
	var to_local: Transform2D = get_global_transform().affine_inverse() * target.get_global_transform()
	var grow: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var quad: PackedVector2Array = PackedVector2Array()
	for i: int in 4:
		quad.append((to_local * corners[i] + grow[i] * HIGHLIGHT_GROW).round())
	# Lo que llega por abajo al recuadro de NOVA (la puerta) se corta antes, para que no se vea el borde detrás.
	if quad[0].y < box.position.y:
		var limit: float = box.position.y - HIGHLIGHT_GROW * 2.0
		quad[2].y = minf(quad[2].y, limit)
		quad[3].y = minf(quad[3].y, limit)
	return quad

# Flecha de "sigue" abajo a la derecha del recuadro: un triángulo que apunta abajo y sube y baja.
func _draw_continue_arrow() -> void:
	var bob: float = roundf((sin(_time * TAU / ARROW_BOB_TIME) + 1.0) / 2.0 * ARROW_BOB_PX)
	for row: int in ARROW_ROWS:
		continue_arrow.draw_rect(Rect2(row, row + bob, ARROW_WIDTH - row * 2, 1), ARROW_COLOR)
