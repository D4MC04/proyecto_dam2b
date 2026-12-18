extends Node
class_name Level

signal lost
signal won

# Centro del área de juego: en horizontal, barra izquierda de 128 px más la mitad de 704;
# en vertical, la mitad de los 540 px de alto.
const GAME_AREA_CENTER: Vector2 = Vector2(480.0, 270.0)
# Área de juego completa: entre las dos barras de 128 px.
# Temblor al llegar una nave: 2 px (más con más daño) durante 0,15 s.
const SHAKE_AMPLITUDE: float = 2.0
const SHAKE_TIME: float = 0.15
const SHAKE_REFERENCE_DAMAGE: float = 40.0
# Al morir un jefe tiembla como un golpe de 80 de daño (6 px).
const BOSS_SHAKE_DAMAGE: int = 80
const GAME_AREA_RECT: Rect2 = Rect2(128.0, 0.0, 704.0, 540.0)

var map: Map
var turrets: Array[TurretData]
var base: Base
var _shake_tween: Tween
# Un nivel acaba una sola vez: tras emitir lost o won no se emite ninguna de las dos.
var _finished: bool = false
# Enemigos que han llegado a la estación en la oleada actual (para el contador de oleadas perfectas).
var _leaks_this_wave: int = 0
# Enemigo que dio el golpe que destruyó la estación; null hasta entonces.
var _killer: EnemyData
# Apunta la partida en la ranura; null si no se registra (pruebas).
var _recorder: RunRecorder

@onready var grid: Grid = $Grid
@onready var spawner: Spawner = $Spawner
@onready var build_manager: BuildManager = $BuildManager
@onready var game_state: LevelState = $LevelState
@onready var powers: Powers = $Powers

func _ready() -> void:
	build_manager.state = game_state
	game_state.upgrade_requested.connect(build_manager.upgrade_selected)
	spawner.enemy_died.connect(game_state.add_money)
	spawner.all_waves_cleared.connect(_win)
	spawner.wave_started.connect(func(_index: int, _total: int) -> void:
		_leaks_this_wave = 0
		game_state.wave_in_progress = true)
	spawner.wave_started.connect(_on_wave_started.unbind(2))
	spawner.wave_entering.connect(_on_wave_entering.unbind(1))
	spawner.wave_cleared.connect(func(_index: int) -> void: game_state.wave_in_progress = false)
	spawner.enemy_reached_end.connect(func(_damage: int) -> void: _leaks_this_wave += 1)
	spawner.wave_cleared.connect(_on_wave_cleared)
	spawner.enemy_died.connect(func(_reward: int) -> void: GameState.add_stat("kills"))
	game_state.turret_placed.connect(func() -> void: GameState.add_stat("turrets"))
	powers.power_used.connect(func(_power: Powers.Power) -> void: GameState.add_stat("powers"))

func _process(delta: float) -> void:
	# En tiempo real: delta ya viene multiplicado por la velocidad del juego.
	GameState.add_play_time(delta / maxf(Engine.time_scale, 0.01))

func setup(data: LevelData) -> void:
	map = data.map.instantiate()
	map.name = "Map"
	turrets = GameState.available_turrets(data)
	# Las explosiones generadas al tamaño del área se hacen ahora, no en el primer impacto.
	ExplosionCache.warm_up(turrets)
	game_state.money = data.starting_money
	add_child(map)
	move_child(map, 0)
	_center_map()
	map.set_background_palette(BackgroundPalette.for_level(data))
	grid.setup(map.logic_map)
	spawner.setup(map.get_paths(), data.waves)
	base = map.get_node("SpaceStation")
	spawner.enemy_reached_end.connect(base.take_damage)
	spawner.enemy_reached_end.connect(shake_map)
	spawner.boss_died.connect(shake_map.bind(BOSS_SHAKE_DAMAGE))
	base.destroyed.connect(_lose)

## Empieza a apuntar esta partida en el registro de la ranura. `sector` es el número del nivel (0, emergencia).
func start_recording(run_log: RunLog, sector: int) -> void:
	_recorder = RunRecorder.new()
	_recorder.name = "RunRecorder"
	_recorder.setup(self, run_log, sector)
	add_child(_recorder)

## Cierra el registro de la partida, si lo hay. Si ya se había cerrado (ganada o perdida) no cambia nada.
func finish_recording(result: RunRecorder.Result) -> void:
	if _recorder != null:
		_recorder.finish(result)

## Resumen de la derrota: oleada alcanzada, total de oleadas y el enemigo que acabó con la estación.
func get_run_stats() -> RunStats:
	var killer_name: String = _killer.name if _killer != null else ""
	return RunStats.new(spawner.get_wave_index() + 1, spawner.waves.size(), killer_name)

# Desplaza el mapa para que su rectángulo útil quede centrado en el área de juego en los dos ejes.
func _center_map() -> void:
	var used_center: Vector2 = map.position + map.get_used_rect().get_center()
	map.position += (GAME_AREA_CENTER - used_center).round()
	map.place_background(GAME_AREA_RECT)

# Las torretas empiezan cada oleada en el mismo estado, se haya esperado lo que se haya esperado para
# lanzarla: se preparan durante la espera y quedan listas cuando va a salir la primera nave.
func _on_wave_started() -> void:
	for turret: Turret in grid.turrets.values():
		turret.start_wave()

func _on_wave_entering() -> void:
	for child: Node in build_manager.get_children():
		if child is Turret:
			(child as Turret).get_ready()
		elif child is Bullet:
			# Perdida de la oleada anterior.
			child.queue_free()

# Sacude el mapa (no la UI) con un temblor que decae, en píxeles enteros. Solo su dibujo: si se moviera el
# nodo, las naves se acercarían y se alejarían de las torretas y cambiaría a quién alcanzan.
# Los tweens siguen Engine.time_scale, así que respeta la velocidad del juego.
func shake_map(damage: int) -> void:
	if _finished or not Settings.get_value(&"screen_shake"):
		return
	if _shake_tween:
		_shake_tween.kill()
	var amplitude: float = SHAKE_AMPLITUDE * (1.0 + damage / SHAKE_REFERENCE_DAMAGE)
	_shake_tween = create_tween()
	_shake_tween.tween_method(func(t: float) -> void:
		var wave: float = sin(t * TAU * 3.0) * (1.0 - t) * amplitude
		_draw_map_at(Vector2(wave, wave * 0.5).round()), 0.0, 1.0, SHAKE_TIME)
	_shake_tween.finished.connect(_draw_map_at.bind(Vector2.ZERO))

func _draw_map_at(offset: Vector2) -> void:
	RenderingServer.canvas_item_set_transform(map.get_canvas_item(), map.transform.translated(offset))

# Al limpiar una oleada (menos la última) sin que entre nadie, cuenta una oleada perfecta (sin dinero).
func _on_wave_cleared(_index: int) -> void:
	GameState.flush()
	if _finished or not spawner.has_waves_left():
		return
	if _leaks_this_wave == 0:
		GameState.add_stat("perfect_waves")

func _lose() -> void:
	if _finished:
		return
	_finished = true
	_killer = spawner.last_leaker
	finish_recording(RunRecorder.Result.LOST)
	# Durante la cámara lenta de la derrota el juego sigue corriendo: el nivel deja de construir ya.
	build_manager.stop_building()
	# Se pierde al acabar la explosión de la base: el game over pausa el juego y la cortaría
	await base.animation_finished
	lost.emit()

func _win() -> void:
	if _finished:
		return
	_finished = true
	# Durante el respiro de la victoria el juego sigue corriendo: el nivel deja de construir ya.
	build_manager.stop_building()
	finish_recording(RunRecorder.Result.WON)
	won.emit()
