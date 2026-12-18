extends Node
class_name RunRecorder
## Apunta lo que pasa en una partida (un intento de un nivel) y lo guarda en el registro de la ranura (RunLog)
## al acabar cada oleada y al acabar la partida. Solo escucha: no cambia nada del combate. Lo crea
## Level.start_recording. El formato está en docs/design/flujo.md › "Registro de partidas".

## Cómo acabó la partida. CLOSED vale también mientras se juega: es lo que queda si el juego se cierra.
enum Result { WON, LOST, RESTARTED, SURRENDERED, CLOSED }

## Segundos sin tocar ratón ni teclado, fuera del combate, a partir de los que todo ese rato cuenta como ausente.
const AWAY_TIME: float = 60.0
# Tope de lo que suma un fotograma: si el equipo se suspende, ese rato no es juego.
const MAX_FRAME_TIME: float = 1.0
const DECIMALS: float = 0.1
const CELL_DECIMALS: float = 0.01

var _level: Level
var _log: RunLog
# La partida tal y como se guarda.
var _run: Dictionary = {}
var _turrets: Dictionary[DamageRecord, Dictionary] = {}
var _powers: Dictionary[DamageRecord, Dictionary] = {}
# Oleada en curso o que se está preparando (la última de `_run`).
var _wave: Dictionary = {}
var _in_combat: bool = false
# Segundos de juego (a ×1) desde que empezó la fase: la preparación o el combate.
var _phase_time: float = 0.0
var _last_ticks: int = 0
var _health: int = 0
# Rato fuera del combate desde la última vez que se tocó algo: aún no se sabe si es ausente.
var _idle_prep: float = 0.0
var _idle_pause: float = 0.0
var _finished: bool = false

func setup(level: Level, run_log: RunLog, sector: int) -> void:
	_level = level
	_log = run_log
	_health = level.base.health
	_run = {
		"version": ProjectSettings.get_setting("application/config/version", ""),
		"balance": BalanceFingerprint.get_code(),
		"session": run_log.sessions,
		"session_time": snappedf(run_log.session_time(), DECIMALS),
		"sector": sector,
		"result": "",
		"wave": 0,
		"health": _health,
		"waves": [],
		"turrets": [],
		"powers": [],
	}
	_open_wave()
	level.spawner.wave_started.connect(_on_wave_started.unbind(2))
	level.spawner.wave_cleared.connect(_on_wave_cleared.unbind(1))
	level.base.health_changed.connect(_on_health_changed.unbind(1))
	level.build_manager.turret_built.connect(_on_turret_built)
	level.build_manager.turret_upgraded.connect(_on_turret_upgraded)
	level.game_state.turret_sold.connect(_on_turret_sold)
	level.powers.power_launched.connect(_on_power_launched)

func _ready() -> void:
	# También en pausa, para medirla.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_ticks = Time.get_ticks_usec()
	# La ventana avisa de toda la entrada, aunque la gestione la interfaz.
	get_window().window_input.connect(_on_window_input)

## Cierra la partida y la guarda. Solo cuenta la primera vez: salir tras perder no cambia el resultado.
func finish(result: Result) -> void:
	if _finished:
		return
	_settle_idle()
	_save(result, true)
	_finished = true
	set_process(false)
	set_physics_process(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		finish(Result.CLOSED)

func _exit_tree() -> void:
	finish(Result.CLOSED)
	_log.flush()

# Tiempo real, con la velocidad que lleve el juego.
func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var elapsed: float = minf((now - _last_ticks) / 1000000.0, MAX_FRAME_TIME)
	_last_ticks = now
	if get_tree().paused:
		_idle_pause += elapsed
	elif _in_combat:
		_settle_idle()
		_wave["time"]["combat"] += elapsed
	else:
		_idle_prep += elapsed

func _physics_process(delta: float) -> void:
	if not get_tree().paused:
		_phase_time += delta

func _on_window_input(_event: InputEvent) -> void:
	_settle_idle()

# Reparte el rato sin tocar nada: ausente si ha sido largo y, si no, lo que fuera (preparación o pausa).
func _settle_idle() -> void:
	if _finished:
		return
	var time: Dictionary = _wave["time"]
	if _idle_prep + _idle_pause >= AWAY_TIME:
		time["away"] += _idle_prep + _idle_pause
	else:
		time["prep"] += _idle_prep
		time["pause"] += _idle_pause
	_idle_prep = 0.0
	_idle_pause = 0.0

func _open_wave() -> void:
	_wave = {
		"wave": _run["waves"].size() + 1,
		"time": {"prep": 0.0, "combat": 0.0, "pause": 0.0, "away": 0.0},
		"damage": 0,
		"leaks": [],
	}
	_run["waves"].append(_wave)

# Oleada y momento de algo que acaba de pasar, con lo que se quiera añadir.
func _moment(extra: Dictionary = {}) -> Dictionary:
	var moment: Dictionary = {
		"wave": _wave["wave"],
		"phase": "combat" if _in_combat else "prep",
		"t": snappedf(_phase_time, DECIMALS),
	}
	moment.merge(extra)
	return moment

func _on_wave_started() -> void:
	if _finished:
		return
	_settle_idle()
	_run["wave"] = _wave["wave"]
	_in_combat = true
	_phase_time = 0.0

func _on_wave_cleared() -> void:
	if _finished:
		return
	_settle_idle()
	_save(Result.CLOSED, false)
	_in_combat = false
	_phase_time = 0.0
	if _level.spawner.has_waves_left():
		_open_wave()

# La nave es la última que ha llegado: el Spawner la apunta antes de avisar del daño.
func _on_health_changed(health: int) -> void:
	if _finished:
		return
	var damage: int = _health - health
	_health = health
	_wave["damage"] += damage
	var ship: String = _file_name(_level.spawner.last_leaker)
	for leak: Dictionary in _wave["leaks"]:
		if leak["ship"] == ship:
			leak["count"] += 1
			leak["damage"] += damage
			return
	_wave["leaks"].append({"ship": ship, "count": 1, "damage": damage})

func _on_turret_built(turret: Turret, cell: Vector2i) -> void:
	if _finished:
		return
	turret.damage_record = DamageRecord.new()
	var entry: Dictionary = {
		"type": _file_name(turret.data),
		"cell": [cell.x, cell.y],
		"built": _moment(),
		"upgrades": [],
		"sold": null,
		"waves": [],
	}
	_turrets[turret.damage_record] = entry
	_run["turrets"].append(entry)

# La mejorada es otro nodo, pero hereda el DamageRecord: sigue siendo la misma torreta.
func _on_turret_upgraded(turret: Turret) -> void:
	if not _finished and _turrets.has(turret.damage_record):
		_turrets[turret.damage_record]["upgrades"].append(_moment({"type": _file_name(turret.data)}))

func _on_turret_sold(turret: Turret) -> void:
	if not _finished and _turrets.has(turret.damage_record):
		_turrets[turret.damage_record]["sold"] = _moment()

func _on_power_launched(power: Powers.Power, point: Vector2, record: DamageRecord) -> void:
	if _finished:
		return
	var entry: Dictionary = _moment({"power": (Powers.Power.find_key(power) as String).to_lower()})
	# En casillas del mapa, con decimales: se compara directamente con la casilla de las torretas.
	var logic_map: TileMapLayer = _level.map.logic_map
	var spot: Vector2 = logic_map.to_local(point) / Vector2(logic_map.tile_set.tile_size)
	match power:
		Powers.Power.METEOR:
			entry["at"] = [snappedf(spot.x, CELL_DECIMALS), snappedf(spot.y, CELL_DECIMALS)]
		Powers.Power.ORBITAL:
			entry["row"] = snappedf(spot.y, CELL_DECIMALS)
	_powers[record] = entry
	_run["powers"].append(entry)

func _save(result: Result, final: bool) -> void:
	# Lo hecho por cada torreta desde el último guardado es todo de esta oleada: entre oleadas no hay naves.
	for record: DamageRecord in _turrets:
		if record.damage > 0.0 or record.kills > 0:
			_turrets[record]["waves"].append({
				"wave": _wave["wave"], "damage": snappedf(record.damage, DECIMALS), "kills": record.kills,
			})
			record.reset()
	for record: DamageRecord in _powers:
		_powers[record]["damage"] = snappedf(record.damage, DECIMALS)
		_powers[record]["kills"] = record.kills
	for key: String in _wave["time"]:
		_wave["time"][key] = snappedf(_wave["time"][key], DECIMALS)
	_run["result"] = (Result.find_key(result) as String).to_lower()
	_run["health"] = _health
	_log.save_run(_run, final)

static func _file_name(data: Resource) -> String:
	return data.resource_path.get_file().get_basename() if data != null else ""
