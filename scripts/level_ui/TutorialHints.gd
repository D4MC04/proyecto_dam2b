extends Control
class_name TutorialHints
## Tutorial del nivel de emergencia (la estación atacada a la que se llega antes que a la oficina):
## NOVA, desde la sala de control, da instrucciones en un recuadro abajo del área de juego. Cuando
## pide algo, oscurece la pantalla menos lo que hay que tocar (y su recuadro), solo deja hacer eso y
## no se va hasta que se hace. Entre peticiones se juega libre. Va en tiempo real: el ×2 no lo acelera
## y sigue andando con el juego congelado (a mitad de la oleada 1, mientras pide el cuarto cañón).
## También lleva el mini tutorial de los poderes (start_powers), que sale en el primer sector con alguno.

## Pide congelar el juego (true) o seguir (false); LevelUI lo aplica sobre la velocidad de la partida.
signal freeze_requested(frozen: bool)

enum Step { STATION, STATION_BASE, STATION_HEALTH, PREPARE, CREDITS, PICK_TURRET, TURRET_INFO, PLACE_TURRETS,
		OPEN_WAVES, INSPECT_ENEMY, ENEMY_INFO, START_WAVE, FIRST_WAVE, MID_WAVE_BUILD, FIRST_CLEARED,
		SPEED, SECOND_WARNING, SECOND_WAVE, UPGRADE_PICK, UPGRADE_PRESS, DONE, FREE, POWERS_INTRO, POWERS_USE }
# Acciones del jugador que el tutorial puede bloquear; cada sitio donde entran pregunta con allows().
enum Action { SELECT_TURRET, BUILD, RELEASE_TURRET, SELECT_PLACED, TAB_TURRETS, TAB_WAVES, NEXT_WAVE, WAVE_ARROWS,
		TOGGLE_AUTO, TOGGLE_SPEED, UPGRADE, SELL, POWER_METEOR, POWER_FREEZE, POWER_ORBITAL }

# Pasos en los que NOVA pide algo o enseña algo: se oscurece todo menos lo señalado y solo valen las
# acciones de ALLOWED_ACTIONS (un paso sin entrada no deja ninguna). En los demás todo es libre.
const FOCUS_STEPS: Array[Step] = [Step.STATION, Step.STATION_BASE, Step.STATION_HEALTH, Step.PREPARE,
		Step.CREDITS, Step.PICK_TURRET, Step.TURRET_INFO, Step.PLACE_TURRETS, Step.OPEN_WAVES, Step.INSPECT_ENEMY,
		Step.ENEMY_INFO, Step.START_WAVE, Step.MID_WAVE_BUILD, Step.FIRST_CLEARED, Step.SPEED,
		Step.SECOND_WARNING, Step.UPGRADE_PICK, Step.UPGRADE_PRESS, Step.POWERS_INTRO, Step.POWERS_USE]
const ALLOWED_ACTIONS: Dictionary[Step, Array] = {
	Step.PICK_TURRET: [Action.SELECT_TURRET, Action.TAB_TURRETS],
	Step.PLACE_TURRETS: [Action.SELECT_TURRET, Action.BUILD, Action.RELEASE_TURRET, Action.TAB_TURRETS],
	Step.OPEN_WAVES: [Action.TAB_WAVES],
	Step.START_WAVE: [Action.NEXT_WAVE],
	Step.MID_WAVE_BUILD: [Action.SELECT_TURRET, Action.BUILD, Action.RELEASE_TURRET, Action.TAB_TURRETS],
	Step.SPEED: [Action.TOGGLE_SPEED],
	Step.UPGRADE_PICK: [Action.SELECT_PLACED, Action.RELEASE_TURRET],
	Step.UPGRADE_PRESS: [Action.SELECT_PLACED, Action.RELEASE_TURRET, Action.UPGRADE],
}
# Pasos sin recuadro: el jugador juega libre hasta que pase algo.
const HIDDEN_STEPS: Array[Step] = [Step.FIRST_WAVE, Step.SECOND_WAVE, Step.FREE]

const TEXTS: Dictionary[Step, String] = {
	Step.STATION: "TUTORIAL_STATION",
	Step.STATION_BASE: "TUTORIAL_STATION_BASE",
	Step.STATION_HEALTH: "TUTORIAL_STATION_HEALTH",
	Step.PREPARE: "TUTORIAL_PREPARE",
	Step.CREDITS: "TUTORIAL_CREDITS",
	Step.PICK_TURRET: "TUTORIAL_PICK_TURRET",
	Step.TURRET_INFO: "TUTORIAL_TURRET_INFO",
	Step.PLACE_TURRETS: "TUTORIAL_PLACE_TURRETS",
	Step.OPEN_WAVES: "TUTORIAL_OPEN_WAVES",
	Step.INSPECT_ENEMY: "TUTORIAL_INSPECT_ENEMY",
	Step.ENEMY_INFO: "TUTORIAL_ENEMY_INFO",
	Step.START_WAVE: "TUTORIAL_START_WAVE",
	Step.MID_WAVE_BUILD: "TUTORIAL_MID_WAVE_BUILD",
	Step.FIRST_CLEARED: "TUTORIAL_FIRST_CLEARED",
	Step.SPEED: "TUTORIAL_SPEED",
	Step.SECOND_WARNING: "TUTORIAL_SECOND_WARNING",
	Step.UPGRADE_PICK: "TUTORIAL_UPGRADE_PICK",
	Step.UPGRADE_PRESS: "TUTORIAL_UPGRADE_PRESS",
	Step.DONE: "TUTORIAL_DONE",
	Step.POWERS_INTRO: "TUTORIAL_POWERS_INTRO",
	Step.POWERS_USE: "TUTORIAL_POWERS_USE",
}
# Pasos que no esperan una acción del juego: se pasan con un clic en cualquier sitio (o Intro/Espacio).
const INFO_STEPS: Array[Step] = [Step.STATION, Step.STATION_BASE, Step.STATION_HEALTH, Step.PREPARE,
		Step.CREDITS, Step.TURRET_INFO, Step.ENEMY_INFO, Step.FIRST_CLEARED, Step.SPEED,
		Step.SECOND_WARNING, Step.DONE, Step.POWERS_INTRO, Step.POWERS_USE]
# Pasos que piden hacer algo y aun así dejan hacerlo mientras NOVA habla: lo que se pide sigue
# directamente a lo que acaba de hacer el jugador (al elegir una torreta, Mejorar).
const NO_WAIT_STEPS: Array[Step] = [Step.UPGRADE_PRESS]
# Pasos que señalan desde el principio (los demás, desde el último trozo del mensaje): lo señalado es lo
# que el jugador acaba de abrir (la ficha de la torreta o de la nave que ha pulsado). MID_WAVE_BUILD señala
# primero solo las naves y, en el último trozo, solo lo que hay que tocar.
const HIGHLIGHT_NOW_STEPS: Array[Step] = [Step.TURRET_INFO, Step.ENEMY_INFO, Step.MID_WAVE_BUILD]
# Paso al que lleva pasar cada mensaje informativo (SPEED se salta si el jugador ya ha usado sus flechas).
const NEXT_AFTER_OK: Dictionary[Step, Step] = {
	Step.STATION: Step.STATION_BASE,
	Step.STATION_BASE: Step.STATION_HEALTH,
	Step.STATION_HEALTH: Step.PREPARE,
	Step.PREPARE: Step.CREDITS,
	Step.CREDITS: Step.PICK_TURRET,
	Step.TURRET_INFO: Step.PLACE_TURRETS,
	Step.ENEMY_INFO: Step.START_WAVE,
	Step.FIRST_CLEARED: Step.SPEED,
	Step.SPEED: Step.SECOND_WARNING,
	Step.SECOND_WARNING: Step.SECOND_WAVE,
	Step.DONE: Step.FREE,
	Step.POWERS_INTRO: Step.POWERS_USE,
	Step.POWERS_USE: Step.FREE,
}
# Mensajes que se cierran solos tras AUTO_CLOSE_TIME (desde que se acaba de escribir) si no se pasan antes.
const AUTO_CLOSE_STEPS: Array[Step] = [Step.DONE]
const AUTO_CLOSE_TIME: float = 5.0
# Segundos por carácter del texto que va apareciendo, como si hablara.
const TYPE_TIME_PER_CHAR: float = 0.02
# En la oleada 1 NOVA congela el juego y pide el cuarto cañón cuando ya hay para pagarlo (lo que dan las
# naves de antes de la mini oleada que se colaría) y la primera de esa mini oleada lleva recorridos
# estos px: ya ha pasado los otros cañones y va derecha al último hueco. No hay ningún "+€" en el aire y
# el cañón aún llega a tiempo (hasta 985: el margen cubre los pasos que quedan de ese fotograma a ×4; ver
# docs/design/niveles.md).
const MID_WAVE_MONEY: int = 100
const MID_WAVE_PROGRESS: float = 940.0
# Huecos que se llenan al principio, por orden del camino; el siguiente se pide a mitad de la oleada 1.
const FIRST_SLOTS: int = 3

# Segundos reales de respiro antes de que NOVA hable de otra cosa al montar los primeros cañones y al
# acabar una oleada: da tiempo a ver cómo se construye el último cañón y cómo cae la última nave.
const BEAT_TIME: float = 1.0

# Oscurecido de los pasos con foco: negro a esta opacidad, que entra y sale en DIM_FADE_TIME.
const DIM_ALPHA: float = 0.6
const DIM_FADE_TIME: float = 0.2
const HIGHLIGHT_COLOR: Color = Color("#ecb23c")
# Medio ciclo del parpadeo del borde, en segundos.
const HIGHLIGHT_BLINK_TIME: float = 0.4
# Margen del hueco y de su borde respecto a lo señalado de la interfaz.
const HIGHLIGHT_GROW: int = 2
# Flecha de "sigue": triángulo de 7 px de ancho que sube y baja.
const ARROW_COLOR: Color = Color("#ecb23c")
const ARROW_WIDTH: int = 7
const ARROW_ROWS: int = 4
const ARROW_BOB_PX: float = 2.0
const ARROW_BOB_TIME: float = 0.8

@onready var box: Control = %Box
@onready var message_label: Label = %MessageLabel
@onready var continue_arrow: Control = %ContinueArrow
@onready var preview_clip: Control = $PreviewClip
@onready var preview_holder: Node2D = $PreviewClip/PreviewHolder

var sidebar: Sidebar
var info_panel: InfoPanel
var turret_actions: TurretActions
# Área del mapa: la vista previa de construir subida encima del oscurecido se recorta a ella.
var game_area: Control

var _step: TutorialHints.Step = Step.FREE
var _active: bool = false
# En el nivel de emergencia no se vende nada (ni jugando libre): así el dinero y las torretas son
# siempre los que el tutorial espera.
var _no_selling: bool = false
var _level: Level
# Casillas de torreta ordenadas por dónde las encuentra el camino (la primera, la que recibe antes a las naves).
var _path_slots: Array[Vector2i] = []
var _typing: Tween
# El jugador ya ha usado las flechas de velocidad en esta partida: NOVA no se las explica.
var _speed_known: bool = false
# Respiro en marcha antes del paso siguiente (ver _show_step_after_beat).
var _beat: Tween
var _dim_tween: Tween
var _dim_alpha: float = 0.0
# Segundos reales desde que empezó el tutorial: mueven el parpadeo y la flecha.
var _time: float = 0.0
var _last_ticks: int = 0
# La flecha de "sigue" toca (página escrita y algo que pasar); se ve si además se ve el recuadro.
var _arrow_wanted: bool = false
# Mensaje actual, partido por sus pausas y saltos de página (ver DialogText).
var _text: DialogText = DialogText.new()
# Contornos blancos de los sprites del mapa, por textura y región (se calculan una vez y se tiñen al dibujar).
var _outlines: Dictionary[String, ImageTexture] = {}
# Lo señalado este frame (se calcula en _process y se dibuja en _draw).
var _holes: Array[Hole] = []
var _spots: Array[Spotlight] = []
# Los sprites con material (el holograma de construir) se dibujan en un Node2D hijo con ese material,
# uno por material, para que su copia sobre el oscurecido se vea igual que en el mapa.
var _material_layers: Dictionary[Material, Node2D] = {}
var _layer_spots: Dictionary[Node2D, Array] = {}

# Lo que se señala del mapa: un trozo de textura dibujado encima del oscurecido, con o sin contorno.
class Spotlight:
	var texture: Texture2D
	var region: Rect2
	# Dónde se dibuja, en el espacio de `transform`.
	var rect: Rect2
	# De ese espacio a las coordenadas de TutorialHints.
	var transform: Transform2D
	var outlined: bool = true
	# El contorno parpadea (lo que hay que pulsar) o se queda fijo (la torreta ya seleccionada).
	var blinking: bool = true
	# El material del sprite en el mapa (el holograma al construir), o null.
	var material: Material

# Hueco de la interfaz: lo que hay debajo se ve sin oscurecer, con o sin borde.
class Hole:
	var rect: Rect2
	var border: bool
	# El borde parpadea (lo que hay que pulsar) o se queda fijo (el botón de la torreta ya elegida).
	var blinking: bool = true

	func _init(hole_rect: Rect2, has_border: bool) -> void:
		rect = hole_rect
		border = has_border

func _ready() -> void:
	continue_arrow.draw.connect(_draw_continue_arrow)
	_set_active(false)

## Empieza el tutorial con el nivel de emergencia recién montado. Las señales del nivel anterior se van con él.
func start(level: Level) -> void:
	_level = level
	_path_slots = _slots_by_path()
	var state: LevelState = level.game_state
	state.turret_placed.connect(_on_turret_placed)
	state.selected_turret_changed.connect(_on_selected_turret_changed)
	state.inspected_changed.connect(_on_inspected_changed)
	state.sellable_turret_changed.connect(_on_sellable_turret_changed)
	state.upgrade_requested.connect(_on_upgrade_requested)
	level.spawner.wave_started.connect(_on_wave_started.unbind(2))
	level.spawner.wave_cleared.connect(_on_wave_cleared)
	_set_active(true)
	_no_selling = true
	_show_step(Step.STATION)

## Mini tutorial de los poderes: NOVA los presenta con foco en sus botones y luego se juega libre.
func start_powers(level: Level) -> void:
	_level = level
	_set_active(true)
	_show_step(Step.POWERS_INTRO)

## Quita el tutorial (al montar cualquier nivel; el de emergencia y el de los poderes se arrancan después).
func stop() -> void:
	_set_active(false)

## True mientras NOVA guía con foco (pasos que oscurecen y bloquean). Fuera de ellos (jugando libre
## o ya acabado) el resto de la interfaz se comporta como en cualquier sector.
func is_running() -> bool:
	return _active and _step in FOCUS_STEPS

## Si el paso actual deja hacer `action`. Sin tutorial en marcha o fuera de los pasos con foco todo vale
## (menos vender, en todo el nivel de emergencia). En un paso con foco no se deja nada hasta que NOVA acaba
## de hablar (salvo en NO_WAIT_STEPS); lo señalado, en cambio, se ve desde que empieza el último trozo. En el
## respiro entre dos pasos no se deja nada.
func allows(action: Action) -> bool:
	if action == Action.SELL and _no_selling:
		return false
	if _in_beat():
		return false
	if not _active or _step not in FOCUS_STEPS:
		return true
	return not _waiting_for_talk() and action in ALLOWED_ACTIONS.get(_step, [])

## Como allows(), para construir en o seleccionar la torreta de `cell`: en los pasos que piden un hueco o
## una torreta concretos, solo vale ese.
func allows_at(action: Action, cell: Vector2i) -> bool:
	if not allows(action):
		return false
	if not _active:
		return true
	match _step:
		Step.PLACE_TURRETS, Step.MID_WAVE_BUILD:
			return action != Action.BUILD or cell in _target_slots()
		Step.UPGRADE_PICK, Step.UPGRADE_PRESS:
			return action != Action.SELECT_PLACED or cell == _path_slots[0]
	return true

# NOVA aún escribe o le queda algo que decir (tras una pausa o en otra página).
func _is_talking() -> bool:
	return _step not in HIDDEN_STEPS and (_text.has_more() or message_label.visible_ratio < 1.0)

# Un paso que pide hacer algo no deja hacerlo hasta que NOVA acaba de hablar (los de NO_WAIT_STEPS no
# esperan).
func _waiting_for_talk() -> bool:
	return _step not in INFO_STEPS and _step not in NO_WAIT_STEPS and _is_talking()

func _refresh_children() -> void:
	box.visible = _active and _step not in HIDDEN_STEPS
	continue_arrow.visible = box.visible and _arrow_wanted

func _set_active(active: bool) -> void:
	if _step == Step.MID_WAVE_BUILD:
		freeze_requested.emit(false)
	if _beat:
		_beat.kill()
		_beat = null
	_active = active
	_speed_known = false
	_no_selling = false
	_step = Step.FREE
	_arrow_wanted = false
	_refresh_children()
	_dim_alpha = 0.0
	_holes.clear()
	_spots.clear()
	_sync_material_layers()
	_sync_preview()
	_last_ticks = Time.get_ticks_usec()
	set_process(active)
	set_physics_process(active)
	set_process_input(active)
	queue_redraw()

func _show_step(step: Step) -> void:
	var was_focus: bool = _step in FOCUS_STEPS
	_step = step
	_refresh_children()
	if TEXTS.has(step):
		_say(tr(TEXTS[step]))
	var is_focus: bool = step in FOCUS_STEPS
	if is_focus != was_focus:
		_fade_dim(DIM_ALPHA if is_focus else 0.0)
	queue_redraw()

# Como _show_step, tras un respiro en el que ya no se señala nada (todo se desmarca a la vez) y el jugador
# no puede hacer nada (p. ej. lanzar la oleada). Lo oscuro y el recuadro siguen como estaban.
func _show_step_after_beat(step: Step) -> void:
	_beat = create_tween().set_ignore_time_scale()
	_beat.tween_interval(BEAT_TIME)
	_beat.tween_callback(_show_step.bind(step))

func _in_beat() -> bool:
	return _beat != null and _beat.is_running()

# Empieza un mensaje: se parte por sus marcas (solo cortan las del texto) y se escribe el primer trozo.
func _say(message: String) -> void:
	_text = DialogText.new(message)
	_type_page()

# Lo que toca aparece letra a letra, como si NOVA hablara (tras una pausa, sigue tras lo ya escrito).
func _type_page() -> void:
	_set_arrow(false)
	if _typing:
		_typing.kill()
	_typing = create_tween().set_ignore_time_scale()
	_text.type_into(message_label, _typing, TYPE_TIME_PER_CHAR, _on_page_typed)

# Trozo escrito: sale la flecha si queda algo que pasar con un clic; la última despedida se cierra sola.
func _on_page_typed() -> void:
	message_label.visible_ratio = 1.0
	_set_arrow(_text.has_more() or _step in INFO_STEPS)
	if not _text.has_more() and _step in AUTO_CLOSE_STEPS:
		_typing = create_tween().set_ignore_time_scale()
		_typing.tween_interval(AUTO_CLOSE_TIME)
		_typing.tween_callback(_advance_info)

func _set_arrow(wanted: bool) -> void:
	_arrow_wanted = wanted
	_refresh_children()

func _fade_dim(to_alpha: float) -> void:
	if _dim_tween:
		_dim_tween.kill()
	_dim_tween = create_tween().set_ignore_time_scale()
	_dim_tween.tween_property(self, "_dim_alpha", to_alpha, DIM_FADE_TIME)

# Pasa a `next` solo si el tutorial está en `from`.
func _advance_from(from: Step, next: Step) -> void:
	if _active and _step == from:
		_show_step(next)

# Elegir el Cañón de plasma de la tienda abre su ficha: NOVA la explica antes de pedir colocarlo.
func _on_selected_turret_changed(data: TurretData) -> void:
	if data != null:
		_advance_from(Step.PICK_TURRET, Step.TURRET_INFO)

# Colocar acaba cuando están los huecos pedidos: los primeros (FIRST_SLOTS) al principio y el
# siguiente a mitad de la oleada 1 (entonces el juego sigue).
func _on_turret_placed() -> void:
	if not _active or _step not in [Step.PLACE_TURRETS, Step.MID_WAVE_BUILD] or not _target_slots().is_empty():
		return
	_level.game_state.selected_turret = null
	if _step == Step.PLACE_TURRETS:
		_show_step_after_beat(Step.OPEN_WAVES)
	else:
		freeze_requested.emit(false)
		_show_step(Step.FIRST_WAVE)

func _on_inspected_changed(data: Resource) -> void:
	if data is EnemyData:
		_advance_from(Step.INSPECT_ENEMY, Step.ENEMY_INFO)

# Elegir la torreta del mapa lleva a pulsar Mejorar; soltarla (clic en el vacío o en la interfaz)
# vuelve a pedir que se elija.
func _on_sellable_turret_changed(turret: Turret) -> void:
	if turret != null:
		_advance_from(Step.UPGRADE_PICK, Step.UPGRADE_PRESS)
	else:
		_advance_from(Step.UPGRADE_PRESS, Step.UPGRADE_PICK)

# BuildManager mejora antes (se conectó antes a la señal), así que la torreta ya está mejorada.
func _on_upgrade_requested() -> void:
	if not _active or _step != Step.UPGRADE_PRESS:
		return
	var first: Turret = _level.grid.turrets.get(_path_slots[0])
	if is_instance_valid(first) and first.data not in _level.turrets:
		_show_step(Step.DONE)

# A mitad de la oleada 1, con las naves que se colarían ya encima del último hueco, NOVA congela el
# juego y pide el cuarto cañón (si el jugador no lo ha puesto ya por su cuenta). En pasos de física, como
# el combate: salta siempre en el mismo punto, a cualquier velocidad.
func _physics_process(_delta: float) -> void:
	if _step != Step.FIRST_WAVE or _level.game_state.money < MID_WAVE_MONEY or _target_slots().is_empty():
		return
	if not _level.spawner.get_alive().any(func(enemy: Enemy) -> bool: return enemy.progress >= MID_WAVE_PROGRESS):
		return
	# Si estaba eligiendo dónde construir, se suelta: primero se miran solo las naves.
	_level.game_state.selected_turret = null
	freeze_requested.emit(true)
	_show_step(Step.MID_WAVE_BUILD)

# Lanzar la oleada 1 deja jugar libre hasta que acaba.
func _on_wave_started() -> void:
	_advance_from(Step.START_WAVE, Step.FIRST_WAVE)

## El jugador ha pulsado una flecha de velocidad (LevelUI).
func on_speed_arrow_pressed() -> void:
	if allows(Action.TOGGLE_SPEED):
		_speed_known = true

# Al acabar la oleada 1 NOVA enseña la velocidad (si hace falta) y avisa de la 2; al acabar esta, pide
# mejorar el primer cañón.
func _on_wave_cleared(index: int) -> void:
	if not _active:
		return
	var next: Step = Step.FREE
	if index == 0 and _step == Step.FIRST_WAVE:
		next = Step.FIRST_CLEARED
	elif index == 1 and _step == Step.SECOND_WAVE:
		next = Step.UPGRADE_PICK
	else:
		return
	# Con AUTO la oleada siguiente llegaría en plena explicación: se apaga.
	_level.spawner.auto_waves = false
	_show_step_after_beat(next)

# Un clic en cualquier sitio (o Intro/Espacio) pasa los mensajes: el primero acaba de escribir lo que
# toca y el siguiente sigue tras la pausa, pasa de página o, al final de un mensaje informativo, de paso. Se lo come,
# para que no construya ni pulse nada. En los pasos que piden hacer algo, en cuanto NOVA acaba (o
# siempre, en NO_WAIT_STEPS) el clic va al juego. Lo señalado de un informativo que se puede tocar (la
# velocidad) también recibe sus clics, sin pasar el mensaje.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not box.visible:
		return
	if _step not in INFO_STEPS and not _waiting_for_talk():
		return
	if not ContinueInput.is_pressed(event):
		return
	if _step in ALLOWED_ACTIONS and event is InputEventMouseButton and not _waiting_for_talk():
		for hole: Hole in _holes:
			if hole.rect.has_point(get_local_mouse_position()):
				return
	get_viewport().set_input_as_handled()
	if message_label.visible_ratio < 1.0:
		_typing.kill()
		_on_page_typed()
	elif _text.has_more():
		_text.advance()
		_type_page()
	else:
		_advance_info()

func _advance_info() -> void:
	if not NEXT_AFTER_OK.has(_step):
		return
	var next: Step = NEXT_AFTER_OK[_step]
	if next == Step.SPEED and _speed_known:
		next = NEXT_AFTER_OK[Step.SPEED]
	_show_step(next)

func _process(_delta: float) -> void:
	# En tiempo real (ni el ×2 ni el juego congelado cambian el parpadeo ni la flecha).
	var ticks: int = Time.get_ticks_usec()
	_time += (ticks - _last_ticks) / 1000000.0
	_last_ticks = ticks
	# Abrir la pestaña Oleadas no emite nada: se mira aquí.
	if _step == Step.OPEN_WAVES and not _waiting_for_talk() and sidebar.waves_page.visible:
		_show_step(Step.INSPECT_ENEMY)
	_holes.clear()
	_spots.clear()
	if _step == Step.MID_WAVE_BUILD:
		_finish_effects()
	# Lo señalado se ve desde que empieza el último trozo del mensaje, que es el que lo pide (antes, todo
	# oscuro), salvo en HIGHLIGHT_NOW_STEPS, que se ve desde el primero.
	if _step in FOCUS_STEPS and not _in_beat() and (_step in HIGHLIGHT_NOW_STEPS or not _text.has_more()):
		_holes = _focus_holes()
		_spots = _focus_spotlights()
	_sync_material_layers()
	_sync_preview()
	queue_redraw()
	if continue_arrow.visible:
		continue_arrow.queue_redraw()

# Con el juego congelado, los impactos y fogonazos que pilla a medias acaban en vez de quedarse quietos.
func _finish_effects() -> void:
	for node: Node in get_tree().get_nodes_in_group(Effect.GROUP):
		if node is Effect:
			(node as Effect).finish_in_real_time()

func _blink_on() -> bool:
	return fmod(_time, HIGHLIGHT_BLINK_TIME * 2.0) < HIGHLIGHT_BLINK_TIME

# Casillas de torreta ordenadas por el punto del camino que les queda más cerca.
func _slots_by_path() -> Array[Vector2i]:
	var path: Path2D = _level.map.get_paths()[0]
	var cells: Array[Vector2i] = []
	cells.assign(_level.grid.slot_cells.keys())
	var offset: Callable = func(cell: Vector2i) -> float:
		return path.curve.get_closest_offset(path.to_local(_level.grid.center(cell)))
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return offset.call(a) < offset.call(b))
	return cells

# Huecos libres que pide el paso actual: los primeros del camino al principio y el siguiente a
# mitad de la oleada 1.
func _target_slots() -> Array[Vector2i]:
	var wanted: Array[Vector2i] = _path_slots.slice(0, FIRST_SLOTS) if _step == Step.PLACE_TURRETS else _path_slots.slice(FIRST_SLOTS, FIRST_SLOTS + 1)
	return wanted.filter(func(cell: Vector2i) -> bool: return _level.grid.can_build(cell))

# Torretas colocadas en el mapa.
func _placed_turrets() -> Array[Turret]:
	var placed: Array[Turret] = []
	for turret: Turret in _level.grid.turrets.values():
		if is_instance_valid(turret):
			placed.append(turret)
	return placed

# En MID_WAVE_BUILD, NOVA aún avisa de las naves (todo menos el último trozo, que pide el cañón).
func _showing_leaks() -> bool:
	return _step == Step.MID_WAVE_BUILD and _text.has_more()

# Huecos de la interfaz del paso actual, en coordenadas de este control.
func _focus_holes() -> Array[Hole]:
	var holes: Array[Hole] = []
	match _step:
		Step.STATION_HEALTH:
			holes.append(_control_hole(sidebar.station_header, true))
		Step.CREDITS:
			holes.append(_control_hole(sidebar.credits_header, true))
		Step.PICK_TURRET, Step.PLACE_TURRETS, Step.MID_WAVE_BUILD:
			if _showing_leaks():
				return holes
			# Con el cañón ya elegido el botón sigue señalado, con el borde fijo: lo que parpadea es el hueco.
			var button: Hole = _control_hole(sidebar.turret_buttons.get_child(0)
					if sidebar.turrets_page.visible else sidebar.turrets_tab, true)
			button.blinking = _level.game_state.selected_turret == null
			holes.append(button)
		Step.TURRET_INFO, Step.ENEMY_INFO:
			# Un panel entero no se enmarca: basta con que no se oscurezca.
			holes.append(_control_hole(info_panel, false))
		Step.OPEN_WAVES:
			holes.append(_control_hole(sidebar.waves_tab, true))
		Step.INSPECT_ENEMY:
			holes.append(_control_hole(sidebar.get_viewed_wave_block(), true))
		Step.START_WAVE:
			holes.append(_control_hole(sidebar.next_wave_button, true))
		Step.SPEED:
			holes.append(_controls_hole([sidebar.speed_down_arrow, sidebar.speed_label, sidebar.speed_up_arrow]))
		Step.UPGRADE_PRESS:
			if turret_actions.visible:
				holes.append(_control_hole(turret_actions.upgrade_button, true))
		Step.POWERS_INTRO, Step.POWERS_USE:
			holes.append(_control_hole(info_panel.powers_header, false))
			for button: Control in [info_panel.meteor_button, info_panel.orbital_button, info_panel.freeze_button]:
				if button.visible:
					holes.append(_control_hole(button, true))
	return holes

# Lo que se señala del mapa en el paso actual: se dibuja encima del oscurecido.
func _focus_spotlights() -> Array[Spotlight]:
	var spots: Array[Spotlight] = []
	match _step:
		Step.STATION_BASE:
			_add_sprite_spotlight(spots, _level.base)
		Step.MID_WAVE_BUILD:
			# Primero solo las naves que se colarían; al pedir el cañón, solo su hueco.
			if _showing_leaks():
				for enemy: Enemy in _level.spawner.get_alive():
					_add_sprite_spotlight(spots, enemy.sprite)
			else:
				for cell: Vector2i in _target_slots():
					_add_slot_spotlight(spots, cell)
		Step.PLACE_TURRETS:
			for cell: Vector2i in _target_slots():
				_add_slot_spotlight(spots, cell)
			# Las ya colocadas siguen a la vista, sin borde: ya no hay que tocarlas.
			for turret: Turret in _placed_turrets():
				var slot: Spotlight = _add_slot_spotlight(spots, _level.grid.cell(turret.global_position))
				slot.outlined = false
				for sprite: AnimatedSprite2D in [turret.sprite, turret.cannon]:
					var spot: Spotlight = _add_sprite_spotlight(spots, sprite)
					if spot != null:
						spot.outlined = false
		Step.UPGRADE_PICK:
			var first: Turret = _level.grid.turrets.get(_path_slots[0])
			if is_instance_valid(first):
				_add_slot_spotlight(spots, _path_slots[0])
				_add_turret_spotlight(spots, first, true)
		Step.UPGRADE_PRESS:
			# Lo que parpadea es Mejorar: la torreta se ve con el contorno fijo de estar seleccionada.
			var selected: Turret = _level.game_state.sellable_turret
			if is_instance_valid(selected):
				var slot: Spotlight = _add_slot_spotlight(spots, _level.grid.cell(selected.global_position))
				slot.outlined = false
				_add_turret_spotlight(spots, selected, false)
	return spots

func _control_hole(target: Control, border: bool) -> Hole:
	var rect: Rect2 = Rect2(target.global_position - global_position, target.size)
	return Hole.new(rect.grow(HIGHLIGHT_GROW) if border else rect, border)

# Un solo hueco con borde que abarca varios controles (los de la fila de velocidad, sin lo que tengan al lado).
func _controls_hole(targets: Array[Control]) -> Hole:
	var rect: Rect2 = _control_hole(targets[0], false).rect
	for target: Control in targets:
		rect = rect.merge(_control_hole(target, false).rect)
	return Hole.new(rect.grow(HIGHLIGHT_GROW), true)

func _add_turret_spotlight(spots: Array[Spotlight], turret: Turret, blinking: bool) -> void:
	for sprite: AnimatedSprite2D in [turret.sprite, turret.cannon]:
		var spot: Spotlight = _add_sprite_spotlight(spots, sprite)
		if spot != null:
			spot.blinking = blinking

# El frame actual de un AnimatedSprite2D, tal como está en el mapa. Devuelve null si no se ve.
func _add_sprite_spotlight(spots: Array[Spotlight], sprite: AnimatedSprite2D) -> Spotlight:
	if not sprite.visible or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return null
	var texture: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return null
	var spot: Spotlight = Spotlight.new()
	spot.texture = texture
	spot.region = Rect2(Vector2.ZERO, texture.get_size())
	var top_left: Vector2 = sprite.offset - (texture.get_size() / 2.0 if sprite.centered else Vector2.ZERO)
	spot.rect = Rect2(top_left, texture.get_size())
	spot.transform = get_global_transform_with_canvas().affine_inverse() * sprite.get_global_transform_with_canvas()
	spot.material = sprite.material
	spots.append(spot)
	return spot

# El asteroide con plataforma de una casilla de torreta, de la capa TurretSlots del mapa. Devuelve un
# Spotlight vacío (que no se dibuja) si no lo encuentra.
func _add_slot_spotlight(spots: Array[Spotlight], cell: Vector2i) -> Spotlight:
	var spot: Spotlight = Spotlight.new()
	var layer: TileMapLayer = _level.map.get_node_or_null(^"TurretSlots") as TileMapLayer
	if layer == null or layer.get_cell_source_id(cell) < 0:
		return spot
	var source: TileSetAtlasSource = layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
	if source == null:
		return spot
	var coords: Vector2i = layer.get_cell_atlas_coords(cell)
	spot.texture = source.texture
	spot.region = source.get_tile_texture_region(coords)
	var origin: Vector2 = Vector2(source.get_tile_data(coords, layer.get_cell_alternative_tile(cell)).texture_origin)
	spot.rect = Rect2(-spot.region.size / 2.0 - origin, spot.region.size)
	spot.transform = (get_global_transform_with_canvas().affine_inverse() * layer.get_global_transform_with_canvas()
			* Transform2D(0.0, layer.map_to_local(cell)))
	spots.append(spot)
	return spot

func _draw() -> void:
	if not _active or _step in HIDDEN_STEPS or _dim_alpha <= 0.0:
		return
	# Al salir de un paso con foco el oscurecido se desvanece entero, ya sin huecos.
	var holes: Array[Hole] = _holes
	var spots: Array[Spotlight] = _spots
	var rects: Array[Rect2] = []
	for hole: Hole in holes:
		rects.append(hole.rect)
	_draw_dim(rects)
	var blink: bool = _blink_on()
	# Primero lo que no lleva contorno, luego los contornos y encima lo que los lleva: así el contorno
	# rodea solo la silueta de lo señalado (la torreta y su asteroide, juntos). Los que llevan material los
	# dibuja solo su capa hija (_sync_material_layers), encima de esto: si no, se verían por debajo.
	for spot: Spotlight in spots:
		if spot.texture != null and not spot.outlined and spot.material == null:
			_draw_spotlight(spot)
	for spot: Spotlight in spots:
		if spot.texture != null and spot.outlined and (blink or not spot.blinking):
			draw_set_transform_matrix(spot.transform)
			draw_texture(_outline_texture(spot.texture, spot.region), spot.rect.position - Vector2.ONE, HIGHLIGHT_COLOR)
	for spot: Spotlight in spots:
		if spot.texture != null and spot.outlined and spot.material == null:
			_draw_spotlight(spot)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for hole: Hole in holes:
		if hole.border and (blink or not hole.blinking):
			draw_rect(hole.rect, HIGHLIGHT_COLOR, false, 1.0)

func _draw_spotlight(spot: Spotlight) -> void:
	draw_set_transform_matrix(spot.transform)
	draw_texture_rect_region(spot.texture, spot.rect, spot.region)

# Una capa hija por cada material de lo señalado (el holograma de construir de cada torreta), con los
# sprites que lo llevan; las que ya no hacen falta se quitan. Van las primeras entre los hijos, así que
# se pintan encima del oscurecido y debajo del recuadro de NOVA.
func _sync_material_layers() -> void:
	var groups: Dictionary[Material, Array] = {}
	for spot: Spotlight in _spots:
		if spot.texture != null and spot.material != null:
			if not groups.has(spot.material):
				groups[spot.material] = []
			groups[spot.material].append(spot)
	for material: Material in _material_layers.keys():
		if not groups.has(material):
			var old: Node2D = _material_layers[material]
			_layer_spots.erase(old)
			old.queue_free()
			_material_layers.erase(material)
	for material: Material in groups:
		var layer: Node2D = _material_layers.get(material)
		if layer == null:
			layer = Node2D.new()
			add_child(layer)
			move_child(layer, 0)
			# El dibujo va en un hijo: el holograma necesita un grupo, como en el mapa, y el dueño no puede dibujar.
			var pieces: Node2D = Node2D.new()
			pieces.material = material
			pieces.draw.connect(_draw_material_layer.bind(layer, pieces))
			layer.add_child(pieces)
			if Turret.is_hologram(material):
				Turret.set_hologram_group(layer, true)
			_material_layers[material] = layer
		_layer_spots[layer] = groups[material]
		(layer.get_child(0) as Node2D).queue_redraw()

# La vista previa de construir (BuildManager) se pinta en el mundo, debajo del oscurecido. Mientras
# este se ve, se sube a PreviewHolder, que lleva la transformación del mundo y se recorta al área del
# mapa: así se ve con su brillo normal, encima de lo oscuro y debajo del recuadro de NOVA.
func _sync_preview() -> void:
	if not is_instance_valid(_level):
		return
	var lift: bool = _active and _step not in HIDDEN_STEPS and _dim_alpha > 0.0
	_level.build_manager.set_preview_parent(preview_holder if lift else null)
	if lift:
		preview_clip.position = game_area.global_position - global_position
		preview_clip.size = game_area.size
		preview_holder.transform = (preview_clip.get_global_transform_with_canvas().affine_inverse()
				* get_viewport().get_canvas_transform())

func _draw_material_layer(layer: Node2D, pieces: Node2D) -> void:
	for spot: Spotlight in _layer_spots.get(layer, []):
		pieces.draw_set_transform_matrix(spot.transform)
		pieces.draw_texture_rect_region(spot.texture, spot.rect, spot.region)

# Contorno blanco de 1 px alrededor de los píxeles opacos de una región de textura (se tiñe al
# dibujarlo): una imagen 2 px más grande con un píxel en cada transparente que toca uno opaco. Cada
# frame de una animación es su propia textura, así que tiene su propio contorno y lo sigue al animarse.
func _outline_texture(texture: Texture2D, region: Rect2) -> ImageTexture:
	var key: String = "%d|%s" % [texture.get_instance_id(), region]
	if _outlines.has(key):
		return _outlines[key]
	var image: Image = texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var area: Rect2i = Rect2i(region)
	if area.size != image.get_size():
		image = image.get_region(area)
	var width: int = image.get_width()
	var height: int = image.get_height()
	var outline: Image = Image.create_empty(width + 2, height + 2, false, Image.FORMAT_RGBA8)
	for y: int in height + 2:
		for x: int in width + 2:
			if _is_opaque(image, x - 1, y - 1):
				continue
			if (_is_opaque(image, x - 2, y - 1) or _is_opaque(image, x, y - 1)
					or _is_opaque(image, x - 1, y - 2) or _is_opaque(image, x - 1, y)):
				outline.set_pixel(x, y, Color.WHITE)
	var result: ImageTexture = ImageTexture.create_from_image(outline)
	_outlines[key] = result
	return result

func _is_opaque(image: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height() and image.get_pixel(x, y).a > 0.5

# Oscurece todo el control menos los huecos: se parte en franjas horizontales por los bordes de los
# huecos y en cada franja se pintan los tramos que no tapa ninguno. El recuadro de NOVA es hijo, así
# que se pinta encima sin oscurecer.
func _draw_dim(holes: Array[Rect2]) -> void:
	var color: Color = Color(0.0, 0.0, 0.0, _dim_alpha)
	var edges: Array[float] = [0.0, size.y]
	for hole: Rect2 in holes:
		edges.append(clampf(hole.position.y, 0.0, size.y))
		edges.append(clampf(hole.end.y, 0.0, size.y))
	edges.sort()
	for i: int in edges.size() - 1:
		var top: float = edges[i]
		var bottom: float = edges[i + 1]
		if bottom <= top:
			continue
		var spans: Array[Vector2] = []
		for hole: Rect2 in holes:
			if hole.position.y <= top and hole.end.y >= bottom:
				spans.append(Vector2(hole.position.x, hole.end.x))
		spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var x: float = 0.0
		for span: Vector2 in spans:
			if span.x > x:
				draw_rect(Rect2(x, top, span.x - x, bottom - top), color)
			x = maxf(x, span.y)
		if x < size.x:
			draw_rect(Rect2(x, top, size.x - x, bottom - top), color)

# Flecha de "sigue" abajo a la derecha del recuadro: un triángulo que apunta abajo y sube y baja.
func _draw_continue_arrow() -> void:
	var bob: float = roundf((sin(_time * TAU / ARROW_BOB_TIME) + 1.0) / 2.0 * ARROW_BOB_PX)
	for row: int in ARROW_ROWS:
		continue_arrow.draw_rect(Rect2(row, row + bob, ARROW_WIDTH - row * 2, 1), ARROW_COLOR)
