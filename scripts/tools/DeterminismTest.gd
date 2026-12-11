extends Node2D
## Prueba automática: el mismo setup tiene que dar siempre el mismo resultado.
##
## Juega las mismas oleadas con las mismas torretas cambiando solo lo que no debe importar: los fps, la
## velocidad (×1, ×2, ×4), la espera antes de lanzar cada oleada y el orden en que se construyó. De cada
## variante compara, oleada a oleada, bajas, vida de la estación y dinero, y además en qué punto exacto del
## camino ha muerto cada nave y el daño de cada torreta. Cada variante va en su propio proceso de Godot
## (`--fixed-fps` simula los fps y corre lo más rápido posible; la de fps irregulares va en tiempo real).
##
##   godot --headless res://scenes/tests/DeterminismTest.tscn
##   godot --headless res://scenes/tests/DeterminismTest.tscn -- --setup=nivel1   (solo ese setup)
##
## Sale con código 1 si algo cambia.

const LEVEL_SCENE: PackedScene = preload("res://scenes/Level.tscn")
const RESULT_MARK: String = "RESULT "
# Vida de la estación: de sobra, para que ninguna variante acabe antes que otra.
const STATION_HEALTH: int = 100000
const TURRET_REACH: float = 70.0
# Procesos a la vez.
const MAX_JOBS: int = 6

# Oleadas `first` a `last` (desde 1) del nivel `level` con esas torretas, en los huecos con más camino a tiro.
# Con "+" se construye y se mejora enseguida (con la espera corta, la oleada se lanza durante la transformación).
const SETUPS: Dictionary[String, Dictionary] = {
	"nivel1": {"level": 1, "first": 1, "last": 4, "turrets": ["turret", "turret", "turret"]},
	"nivel2": {"level": 2, "first": 1, "last": 4, "turrets": ["turret", "turret", "turret", "minigun"]},
	"basicas": {"level": 5, "first": 6, "last": 7, "turrets": ["turret", "rocket_launcher", "minigun", "cryo", "tesla", "orbiter", "rail", "disintegrator", "miner", "amplifier"]},
	"mejoradas": {"level": 8, "first": 6, "last": 7, "turrets": ["turret_fusion", "rocket_launcher_level3", "minigun_fusion", "cryo_level3", "tesla_fusion", "orbiter_fusion", "rail_fusion", "disintegrator_fusion", "amplifier"]},
	"al_mejorar": {"level": 6, "first": 5, "last": 6, "turrets": ["turret+", "rocket_launcher+", "minigun+", "cryo+", "tesla+", "orbiter+", "rail+", "disintegrator+"]},
	"naves": {"level": 9, "first": 8, "last": 9, "turrets": ["turret_level3", "rocket_launcher_fusion", "minigun", "cryo_fusion", "tesla_level3", "orbiter_level3", "rail", "disintegrator_level3"]},
}

# fps 0 = tiempo real con fps irregulares.
const VARIANTS: Array[Dictionary] = [
	{"fps": 60, "speed": 1, "wait": 5.0, "reverse": false},
	{"fps": 60, "speed": 1, "wait": 0.1, "reverse": false},
	{"fps": 60, "speed": 1, "wait": 5.13, "reverse": false},
	{"fps": 60, "speed": 1, "wait": 8.37, "reverse": false},
	{"fps": 60, "speed": 2, "wait": 5.0, "reverse": false},
	{"fps": 60, "speed": 4, "wait": 5.0, "reverse": false},
	{"fps": 144, "speed": 1, "wait": 5.0, "reverse": false},
	{"fps": 37, "speed": 1, "wait": 5.0, "reverse": false},
	{"fps": 144, "speed": 4, "wait": 2.71, "reverse": false},
	{"fps": 37, "speed": 4, "wait": 6.3, "reverse": false},
	{"fps": 18, "speed": 4, "wait": 5.0, "reverse": false},
	{"fps": 60, "speed": 1, "wait": 5.0, "reverse": true},
	{"fps": 0, "speed": 4, "wait": 3.3, "reverse": true},
]

var _level: Level
var _setup: Dictionary
var _speed: float = 1.0
var _wait: float = 0.0
var _wait_left: float = 0.0
var _irregular: bool = false
var _turrets: Array[Turret] = []
var _kills: int = 0
# Punto del camino en que ha muerto cada nave de la oleada.
var _deaths: Array[String] = []
var _waves: Array[Dictionary] = []

func _ready() -> void:
	set_process(false)
	if DevLaunch.get_arg("run") != "":
		_play(SETUPS[DevLaunch.get_arg("run")])
	else:
		_compare_all.call_deferred()

# --- Una variante: juega el setup y saca el resultado de cada oleada ---

func _play(setup: Dictionary) -> void:
	_setup = setup
	_speed = DevLaunch.get_arg("speed").to_float()
	_wait = DevLaunch.get_arg("wait").to_float()
	_irregular = DevLaunch.get_arg("irregular") != ""
	if _irregular:
		Engine.max_fps = 120
	get_tree().node_added.connect(_on_node_added)
	_level = LEVEL_SCENE.instantiate()
	add_child(_level)
	_level.setup(GameData.levels[setup["level"] - 1])
	_level.base.max_health = STATION_HEALTH
	_level.base.health = STATION_HEALTH
	_level.spawner.skip_waves(setup["first"] - 1)
	_level.spawner.enemy_died.connect(func(_reward: int) -> void: _kills += 1)
	# Al final del frame, para que Level ya haya dado el premio de la oleada.
	_level.spawner.wave_cleared.connect(_on_wave_cleared, CONNECT_DEFERRED)
	_build(DevLaunch.get_arg("reverse") != "")
	GameSpeed.apply(_speed)
	_wait_left = _wait
	set_process(true)

func _build(reverse: bool) -> void:
	var slots: Array[Vector2i] = _best_slots()
	var order: Array = range(_setup["turrets"].size())
	if reverse:
		order.reverse()
	_turrets.resize(order.size())
	for i: int in order:
		var file: String = _setup["turrets"][i]
		var data: TurretData = load("res://resources/turret_data/%s.tres" % file.trim_suffix("+"))
		_level.game_state.money = data.cost
		_level.game_state.selected_turret = data
		_level.build_manager._try_place(_level.grid.center(slots[i]))
		if file.ends_with("+"):
			_level.game_state.money = data.fusion.cost
			_level.game_state.inspect_placed(_level.grid.turrets[slots[i]])
			_level.build_manager.upgrade_selected()
		_turrets[i] = _level.grid.turrets[slots[i]]
	_level.game_state.money = 0

# Huecos de más a menos camino a tiro (a igualdad, por casilla).
func _best_slots() -> Array[Vector2i]:
	var points: PackedVector2Array = []
	for path: Path2D in _level.map.get_paths():
		for distance: int in range(0, int(path.curve.get_baked_length()), 8):
			points.append(path.to_global(path.curve.sample_baked(distance)))
	var scored: Array[Array] = []
	for cell: Vector2i in _level.grid.slot_cells:
		var score: int = 0
		for point: Vector2 in points:
			if point.distance_to(_level.grid.center(cell)) <= TURRET_REACH:
				score -= 1
		scored.append([score, cell])
	scored.sort()
	var slots: Array[Vector2i] = []
	for entry: Array in scored:
		slots.append(entry[1])
	return slots

func _process(delta: float) -> void:
	if _irregular:
		OS.delay_msec(randi_range(0, 45))
	if _wait_left < 0.0:
		return
	_wait_left -= delta
	if _wait_left < 0.0:
		_level.spawner.start_next_wave()

func _on_node_added(node: Node) -> void:
	if node is Enemy:
		var enemy: Enemy = node
		enemy.died.connect(func(_reward: int) -> void: _deaths.append("%s@%.4f" % [enemy.data.resource_path.get_file().get_basename(), enemy.progress]))

func _on_wave_cleared(index: int) -> void:
	var damage: Array[String] = []
	for turret: Turret in _turrets:
		damage.append("%.4f" % turret.damage_dealt)
	# Dos naves que mueren a la vez pueden avisar en cualquier orden.
	_deaths.sort()
	_waves.append({
		"wave": index + 1, "kills": _kills, "health": _level.base.health - STATION_HEALTH,
		"money": _level.game_state.money, "damage": damage, "deaths": _deaths.duplicate(),
	})
	_kills = 0
	_deaths.clear()
	if index + 1 < _setup["last"] and _level.spawner.has_waves_left():
		_wait_left = _wait
		return
	print(RESULT_MARK + JSON.stringify(_waves))
	get_tree().quit()

# --- Todas las variantes: las lanza y compara ---

func _compare_all() -> void:
	var only: String = DevLaunch.get_arg("setup")
	var jobs: Array[Array] = []
	for setup: String in SETUPS:
		if only == "" or only == setup:
			for variant: Dictionary in VARIANTS:
				jobs.append([setup, variant])
	var results: Array[Array] = []
	results.resize(jobs.size())
	var run: Callable = func(i: int) -> void: results[i] = _run_variant(jobs[i][0], jobs[i][1])
	var group: int = WorkerThreadPool.add_group_task(run, jobs.size(), MAX_JOBS)
	while not WorkerThreadPool.is_group_task_completed(group):
		await get_tree().create_timer(0.5).timeout
	WorkerThreadPool.wait_for_group_task_completion(group)
	var failed: bool = false
	var setup_name: String = ""
	var expected: Array = []
	for i: int in jobs.size():
		if jobs[i][0] != setup_name:
			setup_name = jobs[i][0]
			expected = results[i]
			print("\n== %s" % setup_name)
		var same: bool = not results[i].is_empty() and results[i] == expected
		failed = failed or not same
		print("%s  %s" % ["igual   " if same else "DISTINTO", _describe(jobs[i][1], results[i])])
	print("\n%s" % ("HAY RESULTADOS DISTINTOS" if failed else "TODO IGUAL"))
	get_tree().quit(1 if failed else 0)

func _run_variant(setup: String, variant: Dictionary) -> Array:
	var args: PackedStringArray = ["--headless", "--path", ProjectSettings.globalize_path("res://")]
	if variant["fps"] > 0:
		args.append_array(["--fixed-fps", str(variant["fps"])])
	args.append_array(["res://scenes/tests/DeterminismTest.tscn", "--", "--run=" + setup,
			"--speed=%d" % variant["speed"], "--wait=%f" % variant["wait"]])
	if variant["reverse"]:
		args.append("--reverse")
	if variant["fps"] == 0:
		args.append("--irregular")
	var output: Array = []
	OS.execute(OS.get_executable_path(), args, output, true)
	var text: String = output[0]
	var start: int = text.find(RESULT_MARK)
	if start < 0:
		print(text.right(2000))
		return []
	return JSON.parse_string(text.substr(start + RESULT_MARK.length()).get_slice("\n", 0))

func _describe(variant: Dictionary, waves: Array) -> String:
	var fps: String = "irreg." if variant["fps"] == 0 else str(variant["fps"])
	var text: String = "fps %-6s ×%d espera %-5.2f %s" % [fps, variant["speed"], variant["wait"], "orden inverso" if variant["reverse"] else "             "]
	for wave: Dictionary in waves:
		text += " | o%d: %d bajas, vida %d, %d €" % [wave["wave"], wave["kills"], wave["health"], wave["money"]]
	return text
