extends CanvasLayer
class_name LevelUI

# Estado de la UI: decide qué pantalla se ve y si el árbol está en pausa.
enum UiState { PLAYING, PAUSED, LOST, WON }
# Peticiones que la UI pasa a Game.
enum Action { RESTART, QUIT }

signal action_requested(action: Action)

# Cámara lenta de la derrota, en segundos de tiempo real: el juego se frena hasta
# SLOW_MOTION_MIN_SCALE en SLOW_MOTION_RAMP_TIME, se queda ahí SLOW_MOTION_HOLD_TIME y se pausa.
const SLOW_MOTION_MIN_SCALE: float = 0.2
const SLOW_MOTION_RAMP_TIME: float = 1.1
const SLOW_MOTION_HOLD_TIME: float = 0.2
# Respiro de la victoria, en segundos de tiempo real: el juego sigue a velocidad normal (se ve
# explotar al último enemigo) antes de pausarse y enseñar la pantalla.
const VICTORY_BREATH_TIME: float = 0.6
# Valores de Engine.time_scale que recorre la fila de velocidad (×1, ×2, ×4).
const NORMAL_SPEED: float = 1.0
const FAST_SPEED: float = 2.0
const FASTEST_SPEED: float = 4.0
const SPEEDS: Array[float] = [NORMAL_SPEED, FAST_SPEED, FASTEST_SPEED]
# Viñeta roja de vida baja: se enciende con Sidebar.is_station_in_danger() y late entre estas intensidades.
const VIGNETTE_MIN_INTENSITY: float = 0.25
const VIGNETTE_MAX_INTENSITY: float = 0.8
const VIGNETTE_PULSE_TIME: float = 0.5
# Texto de la opción de salir de la pausa: normal y en el nivel de emergencia, donde salir es saltarlo.
const QUIT_TEXT: String = "BTN_SURRENDER"
const SKIP_TEXT: String = "TUTORIAL_SKIP"
# Acción del tutorial que corresponde a cada poder.
const POWER_ACTIONS: Dictionary[Powers.Power, TutorialHints.Action] = {
	Powers.Power.METEOR: TutorialHints.Action.POWER_METEOR,
	Powers.Power.FREEZE: TutorialHints.Action.POWER_FREEZE,
	Powers.Power.ORBITAL: TutorialHints.Action.POWER_ORBITAL,
}
# Propiedad de InfoPanel con el botón de cada poder.
const POWER_BUTTONS: Dictionary[Powers.Power, StringName] = {
	Powers.Power.METEOR: &"meteor_button",
	Powers.Power.FREEZE: &"freeze_button",
	Powers.Power.ORBITAL: &"orbital_button",
}

@onready var game_over_screen: GameOverScreen = %GameOverScreen
@onready var victory_screen: VictoryScreen = %VictoryScreen
@onready var pause_menu: OverlayScreen = %PauseMenu
@onready var sidebar: Sidebar = %Sidebar
@onready var level_indicator: LevelIndicator = %LevelIndicator
@onready var info_panel: InfoPanel = %InfoPanel
@onready var turret_actions: TurretActions = %TurretActions
@onready var boss_alert: BossAlert = %BossAlert
@onready var wave_announcer: WaveAnnouncer = %WaveAnnouncer
@onready var low_health_vignette: ColorRect = %LowHealthVignette
@onready var fps_label: Label = %FpsLabel
@onready var tutorial_hints: TutorialHints = %TutorialHints
# Pantalla de cada estado; un estado sin entrada no enseña ninguna. Cada pantalla va en un solo estado.
@onready var _screens_by_state: Dictionary[UiState, OverlayScreen] = {
	UiState.PAUSED: pause_menu,
	UiState.LOST: game_over_screen,
	UiState.WON: victory_screen,
}

var _ui_state: UiState = UiState.PLAYING
var _level_state: LevelState
var _spawner: Spawner
var _powers: Powers
# Secuencia en curso antes de enseñar la pantalla (cámara lenta de LOST o respiro de WON); null si no hay.
var _screen_delay: Tween
# Velocidad elegida en la barra (×1, ×2 o ×4); vuelve a ×1 al perder, ganar, reiniciar o salir.
var _speed: float = NORMAL_SPEED
# El tutorial del nivel de emergencia ha congelado el juego (a mitad de la oleada 1, hasta que se pone
# el tercer cañón): jugando, la velocidad es 0 hasta que lo suelte.
var _frozen: bool = false
# Latido de la viñeta; null si está apagada.
var _vignette_pulse: Tween
# Poderes desbloqueados en este nivel: los únicos que se ven y se pueden usar.
var _unlocked_powers: Array[Powers.Power] = []

func _exit_tree() -> void:
	GameState.toast_right_margin = 0.0

func _ready() -> void:
	GameState.toast_right_margin = sidebar.custom_minimum_size.x
	_update_fps_label()
	Settings.changed.connect(_update_fps_label.unbind(1))
	for screen: OverlayScreen in _screens_by_state.values():
		screen.option_chosen.connect(_on_option_chosen)
	sidebar.turret_selected.connect(_on_turret_selected)
	sidebar.inspect_requested.connect(_on_inspect_requested)
	turret_actions.sell_requested.connect(_on_sell_requested)
	turret_actions.upgrade_requested.connect(_on_upgrade_requested)
	sidebar.next_wave_requested.connect(_on_next_wave_requested)
	sidebar.auto_waves_toggled.connect(_on_auto_waves_toggled)
	sidebar.speed_change_requested.connect(_on_speed_change_requested)
	info_panel.meteor_button.pressed.connect(_use_power.bind(Powers.Power.METEOR))
	info_panel.freeze_button.pressed.connect(_use_power.bind(Powers.Power.FREEZE))
	info_panel.orbital_button.pressed.connect(_use_power.bind(Powers.Power.ORBITAL))
	tutorial_hints.sidebar = sidebar
	tutorial_hints.info_panel = info_panel
	tutorial_hints.turret_actions = turret_actions
	tutorial_hints.game_area = %GameArea
	sidebar.tutorial_hints = tutorial_hints
	turret_actions.tutorial_hints = tutorial_hints
	tutorial_hints.freeze_requested.connect(_on_freeze_requested)
	sidebar.speed_down_arrow.pressed.connect(tutorial_hints.on_speed_arrow_pressed)
	sidebar.speed_up_arrow.pressed.connect(tutorial_hints.on_speed_arrow_pressed)
	set_state(UiState.PLAYING)

# El contador de FPS solo se ve (y solo se actualiza) con la opción show_fps activada.
func _update_fps_label() -> void:
	fps_label.visible = Settings.get_value(&"show_fps")
	set_process(fps_label.visible)

func _process(_delta: float) -> void:
	fps_label.text = "%d FPS" % Engine.get_frames_per_second()

func setup(state: LevelState, turrets: Array[TurretData], level_number: int, sector_name: String, spawner: Spawner, base: Base) -> void:
	level_indicator.set_level_number(level_number)
	level_indicator.set_sector_name(sector_name)
	_connect_spawner(spawner)
	# La base es nueva en cada nivel o reinicio, así que no hay conexión anterior que quitar.
	base.health_changed.connect(sidebar.set_station_health)
	base.health_changed.connect(_update_low_health_vignette)
	_update_low_health_vignette(base.health, base.max_health)
	sidebar.set_station_health(base.health, base.max_health)
	if is_instance_valid(_level_state):
		if _level_state.money_changed.is_connected(sidebar.set_money):
			_level_state.money_changed.disconnect(sidebar.set_money)
		if _level_state.selected_turret_changed.is_connected(sidebar.show_selected):
			_level_state.selected_turret_changed.disconnect(sidebar.show_selected)
		if _level_state.inspected_changed.is_connected(info_panel.show_inspected):
			_level_state.inspected_changed.disconnect(info_panel.show_inspected)
		if _level_state.sellable_turret_changed.is_connected(info_panel.show_sellable):
			_level_state.sellable_turret_changed.disconnect(info_panel.show_sellable)
		if _level_state.sellable_turret_changed.is_connected(_on_sellable_turret_changed):
			_level_state.sellable_turret_changed.disconnect(_on_sellable_turret_changed)
		if _level_state.money_changed.is_connected(turret_actions.set_money):
			_level_state.money_changed.disconnect(turret_actions.set_money)
	_level_state = state
	state.money_changed.connect(sidebar.set_money)
	state.selected_turret_changed.connect(sidebar.show_selected)
	state.inspected_changed.connect(info_panel.show_inspected)
	state.sellable_turret_changed.connect(info_panel.show_sellable)
	state.sellable_turret_changed.connect(_on_sellable_turret_changed)
	state.money_changed.connect(turret_actions.set_money)
	sidebar.build_buttons(turrets)
	sidebar.set_money(state.money)
	# Un LevelState nuevo (al empezar o reiniciar) no tiene nada inspeccionado: la ficha vuelve al escáner.
	info_panel.show_inspected(state.inspected)
	info_panel.show_sellable(state.sellable_turret)
	turret_actions.show_for(state.sellable_turret, state.money)
	# El tutorial del nivel de emergencia lo arranca después start_emergency, y el de los poderes, start_powers_tutorial.
	tutorial_hints.stop()
	_frozen = false
	_set_unlocked_powers(GameState.unlocked_powers(level_number))
	pause_menu.set_option_text(OverlayScreen.Option.QUIT, QUIT_TEXT)

## Monta el nivel de emergencia (el nivel de prueba) sobre lo que dejó setup: rótulo "SECTOR 0", sin poderes
## y con el tutorial de NOVA. Game lo llama justo después de setup.
func start_emergency(level: Level) -> void:
	level_indicator.set_title(tr("HUD_EMERGENCY"), "HUD_EMERGENCY_NAME")
	var no_powers: Array[Powers.Power] = []
	_set_unlocked_powers(no_powers)
	# En la pausa, "Salir" es "Saltar": sale del nivel de emergencia y lo da por hecho (Game._quit_to_menu).
	pause_menu.set_option_text(OverlayScreen.Option.QUIT, SKIP_TEXT)
	tutorial_hints.start(level)

## Si ya hay algún poder desbloqueado y NOVA aún no los ha explicado, arranca su mini tutorial (una vez
## por partida guardada). Game lo llama justo después de setup en los sectores.
func start_powers_tutorial(level: Level) -> void:
	if _unlocked_powers.is_empty() or GameState.powers_tutorial_done:
		return
	GameState.complete_powers_tutorial()
	tutorial_hints.start_powers(level)

# Solo se ven los botones de los poderes desbloqueados; sin ninguno, ni la fila ni su cabecera "PODERES".
func _set_unlocked_powers(powers: Array[Powers.Power]) -> void:
	_unlocked_powers = powers
	for power: Powers.Power in POWER_BUTTONS:
		(info_panel.get(POWER_BUTTONS[power]) as Control).visible = power in powers
	info_panel.meteor_button.get_parent().visible = not powers.is_empty()
	info_panel.powers_header.visible = not powers.is_empty()

## Powers es nuevo en cada nivel o reinicio: los botones pasan a leer el nuevo. Va antes que setup.
func setup_powers(powers: Powers) -> void:
	_powers = powers
	info_panel.meteor_button.powers = powers
	info_panel.freeze_button.powers = powers
	info_panel.orbital_button.powers = powers

# Enciende la viñeta si la vida está por debajo del umbral y la apaga si no (solo jugando).
func _update_low_health_vignette(current: int, maximum: int) -> void:
	_set_vignette(_ui_state == UiState.PLAYING and current > 0 and Sidebar.is_station_in_danger(current, maximum))

func _set_vignette(active: bool) -> void:
	low_health_vignette.visible = active
	if active == (_vignette_pulse != null):
		return
	if not active:
		_vignette_pulse.kill()
		_vignette_pulse = null
		return
	var material: ShaderMaterial = low_health_vignette.material as ShaderMaterial
	_vignette_pulse = create_tween().set_loops().set_ignore_time_scale().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_vignette_pulse.tween_method(func(value: float) -> void: material.set_shader_parameter(&"intensity", value),
			VIGNETTE_MIN_INTENSITY, VIGNETTE_MAX_INTENSITY, VIGNETTE_PULSE_TIME).set_trans(Tween.TRANS_SINE)
	_vignette_pulse.tween_method(func(value: float) -> void: material.set_shader_parameter(&"intensity", value),
			VIGNETTE_MAX_INTENSITY, VIGNETTE_MIN_INTENSITY, VIGNETTE_PULSE_TIME).set_trans(Tween.TRANS_SINE)

# Los poderes solo se usan jugando y si están desbloqueados (en el nivel de emergencia no hay ninguno).
func _use_power(power: Powers.Power) -> void:
	if power in _unlocked_powers and is_instance_valid(_powers) and _ui_state == UiState.PLAYING and tutorial_hints.allows(POWER_ACTIONS[power]):
		_powers.use(power)

# Cualquier clic sobre la interfaz suelta la torreta colocada, menos en el recuadro de Mejorar y Vender:
# los botones actúan al soltar el clic y necesitan la torreta (Mejorar la suelta después, y al vender
# desaparece). Los clics sobre el mapa no pasan por aquí (los atiende BuildManager).
func _input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null or not click.pressed or not is_instance_valid(_level_state):
		return
	var hovered: Control = get_viewport().gui_get_hovered_control()
	if hovered != null and hovered != turret_actions and not turret_actions.is_ancestor_of(hovered):
		_level_state.set_deferred("sellable_turret", null)

# Elegir una torreta de la tienda; soltarla no se bloquea (también la pide el botón al quedarse sin dinero).
func _on_turret_selected(data: TurretData) -> void:
	if data != null and not tutorial_hints.allows(TutorialHints.Action.SELECT_TURRET):
		return
	if is_instance_valid(_level_state):
		_level_state.selected_turret = data

# El recuadro de Mejorar y Vender sale sobre la torreta colocada seleccionada y se cierra al soltarla.
func _on_sellable_turret_changed(turret: Turret) -> void:
	turret_actions.show_for(turret, _level_state.money)

func _on_inspect_requested(data: Resource) -> void:
	if is_instance_valid(_level_state):
		_level_state.inspected = data

# Solo se vende jugando: con pausa, derrota o victoria el botón no hace nada.
func _on_sell_requested() -> void:
	if is_instance_valid(_level_state) and _ui_state == UiState.PLAYING:
		_level_state.sell_selected_turret()

# Solo se mejora jugando, igual que vender. Después de mejorar se suelta la torreta.
func _on_upgrade_requested() -> void:
	if is_instance_valid(_level_state) and _ui_state == UiState.PLAYING:
		_level_state.upgrade_requested.emit()
		_level_state.sellable_turret = null

# Cambia el Spawner que sigue la pestaña Oleadas, desconectando el anterior.
func _connect_spawner(spawner: Spawner) -> void:
	if is_instance_valid(_spawner):
		for connection: Array in _spawner_connections(_spawner):
			if connection[0].is_connected(connection[1]):
				connection[0].disconnect(connection[1])
	_spawner = spawner
	sidebar.build_waves(spawner.waves)
	sidebar.set_current_wave(spawner.get_wave_index())
	sidebar.show_auto_waves(spawner.auto_waves)
	_refresh_wave_controls()
	for connection: Array in _spawner_connections(spawner):
		connection[0].connect(connection[1])

func _spawner_connections(spawner: Spawner) -> Array[Array]:
	return [
		[spawner.wave_started, _on_wave_started],
		[spawner.wave_cleared, _on_wave_cleared],
		[spawner.auto_waves_changed, sidebar.show_auto_waves],
	]

func _on_wave_started(index: int, total: int) -> void:
	var boss: EnemyData = _spawner.get_wave_boss(index)
	if boss != null:
		boss_alert.show_alert(boss.get_inspect_name())
	else:
		wave_announcer.show_wave(index + 1, total)
	sidebar.set_current_wave(index)
	_refresh_wave_controls()

func _on_wave_cleared(index: int) -> void:
	# Si quedan oleadas, la vista pasa a la siguiente, que es la que se va a lanzar.
	if _spawner.has_waves_left():
		sidebar.view_wave(index + 1)
	_refresh_wave_controls()

func _refresh_wave_controls() -> void:
	# Antes de la primera oleada el botón parpadea para invitar a empezar.
	sidebar.set_next_wave_available(_spawner.can_start_next_wave(), _spawner.get_wave_index() < 0)
	var index: int = _spawner.get_wave_index()
	var total: int = _spawner.waves.size()
	if not _spawner.is_clear():
		sidebar.set_wave_status(Sidebar.WaveStatus.IN_PROGRESS, index + 1, total)
	elif _spawner.has_waves_left():
		sidebar.set_wave_status(Sidebar.WaveStatus.READY, index + 2, total)
	else:
		sidebar.set_wave_status(Sidebar.WaveStatus.COMPLETE, index + 1, total)

func _on_next_wave_requested() -> void:
	if is_instance_valid(_spawner):
		_spawner.start_next_wave()

func _on_auto_waves_toggled(enabled: bool) -> void:
	if is_instance_valid(_spawner):
		_spawner.auto_waves = enabled

# La fila de velocidad solo cambia la velocidad jugando; set_state sigue siendo quien escribe Engine.time_scale.
func _on_speed_change_requested(speed: float) -> void:
	_set_speed(speed)
	if _ui_state == UiState.PLAYING:
		set_state(UiState.PLAYING)

func _on_freeze_requested(frozen: bool) -> void:
	_frozen = frozen
	if _ui_state == UiState.PLAYING:
		set_state(UiState.PLAYING)

func _set_speed(speed: float) -> void:
	_speed = speed
	sidebar.show_speed(speed)

## Pasa el resumen de la partida a las pantallas de derrota y victoria. Game lo llama antes de
## set_state(LOST) o set_state(WON).
func show_run_stats(stats: RunStats) -> void:
	game_over_screen.show_run_stats(stats)

## Estrellas ganadas en esta victoria y lo que desbloquea, para la pantalla de victoria. Game lo llama
## antes de set_state(WON).
func show_victory(stars: int, unlocks: Array[UnlockInfo]) -> void:
	victory_screen.set_stars(stars)
	victory_screen.set_unlocks(unlocks)

# Única función que cambia qué pantalla se ve, la pausa del árbol y Engine.time_scale.
func set_state(new_state: UiState) -> void:
	_ui_state = new_state
	# Al perder o ganar la viñeta se apaga; al reiniciar vuelve a evaluarse con la vida nueva.
	if new_state == UiState.LOST or new_state == UiState.WON:
		_set_vignette(false)
	# Cualquier cambio de estado corta la cámara lenta o el respiro que hubiera y devuelve la velocidad normal.
	if _screen_delay != null:
		_screen_delay.kill()
		_screen_delay = null
	# La derrota y la victoria devuelven la velocidad a ×1; la pausa la conserva para volver a ella.
	if new_state == UiState.LOST or new_state == UiState.WON:
		_set_speed(NORMAL_SPEED)
	GameSpeed.apply((0.0 if _frozen else _speed) if new_state == UiState.PLAYING else NORMAL_SPEED)
	# Con cualquier pantalla abierta (o en camino, durante la cámara lenta o el respiro) no se puede
	# seleccionar torreta.
	sidebar.set_selection_locked(new_state != UiState.PLAYING)
	# Tampoco se sigue apuntando el meteorito.
	if new_state != UiState.PLAYING and is_instance_valid(_powers):
		_powers.cancel_aiming()
	if new_state == UiState.LOST or new_state == UiState.WON:
		# Sin pantalla ni pausa todavía: el juego sigue un momento y, al acabar, entra la pantalla.
		_show_screen(null)
		tutorial_hints.visible = false
		get_tree().paused = false
		# Tiempo real y activo en pausa, para que la cámara lenta no se frene a sí misma.
		_screen_delay = create_tween().set_ignore_time_scale().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		if new_state == UiState.LOST:
			# Cámara lenta: el juego se frena hasta casi pararse.
			_screen_delay.tween_method(GameSpeed.apply,
					1.0, SLOW_MOTION_MIN_SCALE, SLOW_MOTION_RAMP_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_screen_delay.tween_interval(SLOW_MOTION_HOLD_TIME)
		else:
			# Respiro: el juego sigue a velocidad normal.
			_screen_delay.tween_interval(VICTORY_BREATH_TIME)
		var screen: OverlayScreen = _screens_by_state[new_state]
		_screen_delay.tween_callback(func() -> void:
			_screen_delay = null
			GameSpeed.apply(NORMAL_SPEED)
			get_tree().paused = true
			_show_screen(screen))
		return
	_show_screen(_screens_by_state.get(new_state))
	# Con una pantalla abierta el tutorial no se ve: la pausa ya oscurece toda la pantalla igual.
	tutorial_hints.visible = new_state == UiState.PLAYING
	# La pausa deshabilita todo: las barras no reciben el ratón, pero siguen animándose (botones, escáner).
	var panels_mouse: Control.MouseBehaviorRecursive = (Control.MOUSE_BEHAVIOR_DISABLED if new_state == UiState.PAUSED
			else Control.MOUSE_BEHAVIOR_INHERITED)
	sidebar.mouse_behavior_recursive = panels_mouse
	info_panel.mouse_behavior_recursive = panels_mouse
	get_tree().paused = new_state != UiState.PLAYING

## Abre la pausa solo si se está jugando; en pausa, derrota o victoria no hace nada.
func pause_if_playing() -> void:
	if _ui_state == UiState.PLAYING:
		set_state(UiState.PAUSED)

func _show_screen(shown: OverlayScreen) -> void:
	for screen: OverlayScreen in _screens_by_state.values():
		screen.visible = screen == shown

func _unhandled_input(event: InputEvent) -> void:
	if _ui_state == UiState.PLAYING and _handle_shortcut(event):
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("ui_cancel"):
		return
	match _ui_state:
		UiState.PLAYING:
			set_state(UiState.PAUSED)
		UiState.PAUSED:
			set_state(UiState.PLAYING)
		_:
			# En derrota y victoria Escape no hace nada.
			return
	get_viewport().set_input_as_handled()

# Atajos de teclado: pasan por los mismos botones que el ratón. Solo se llaman jugando.
func _handle_shortcut(event: InputEvent) -> bool:
	for i: int in Sidebar.TURRET_SHORTCUT_COUNT:
		if event.is_action_pressed("select_turret_%d" % (i + 1)):
			sidebar.press_turret_button(i)
			return true
	if event.is_action_pressed("next_wave"):
		sidebar.press_next_wave()
	elif event.is_action_pressed("toggle_auto"):
		sidebar.auto_wave_button.button_pressed = not sidebar.auto_wave_button.button_pressed
	elif event.is_action_pressed("speed_up"):
		sidebar.step_speed(1)
	elif event.is_action_pressed("speed_down"):
		sidebar.step_speed(-1)
	elif event.is_action_pressed("power_meteor"):
		_use_power(Powers.Power.METEOR)
	elif event.is_action_pressed("power_freeze"):
		_use_power(Powers.Power.FREEZE)
	elif event.is_action_pressed("power_orbital"):
		_use_power(Powers.Power.ORBITAL)
	else:
		return false
	return true

func _on_option_chosen(option: OverlayScreen.Option) -> void:
	match option:
		OverlayScreen.Option.RESUME:
			set_state(UiState.PLAYING)
		OverlayScreen.Option.RESTART:
			_request_action(Action.RESTART)
		OverlayScreen.Option.QUIT:
			_request_action(Action.QUIT)
		OverlayScreen.Option.SETTINGS:
			# Las opciones las abre PauseScreen dentro de la propia pausa: LevelUI sigue en PAUSED.
			pass

# Quita la pausa y la pantalla antes de avisar a Game.
func _request_action(action: Action) -> void:
	# Reiniciar o salir suelta también la congelación del tutorial: si no, la oficina seguiría a velocidad 0.
	_frozen = false
	_set_speed(NORMAL_SPEED)
	set_state(UiState.PLAYING)
	action_requested.emit(action)
