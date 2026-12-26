extends Node

# Autoload: progreso del jugador. Hay SLOT_COUNT partidas, cada una en su archivo; se guarda al desbloquear un nivel, acabar el tutorial, etc.
const SLOT_COUNT: int = 3
const SAVE_DIR: String = "user://saves/"
# Archivo del progreso de antes de las ranuras: se migra a la ranura 1.
const LEGACY_PATH: String = "user://progress.cfg"
const SECTION: String = "progress"
# Estrellas máximas que da un nivel ganado.
const MAX_STARS: int = 3
## Sector que hay que ganar para desbloquear cada poder (sale desde el nivel siguiente).
const POWER_UNLOCK_SECTORS: Dictionary[Powers.Power, int] = {
	Powers.Power.METEOR: 3,
	Powers.Power.ORBITAL: 5,
	Powers.Power.FREEZE: 7,
}
## Fracción de vida por encima de la cual se ganan 2 estrellas (25 %).
const TWO_STARS_HEALTH_FRACTION: float = 0.25

signal progress_reset

const TOAST_TIME: float = 3.0
# Hueco del aviso de logro con el borde derecho (o la barra del nivel). Arriba no hay: cuelga del borde.
const TOAST_GAP: float = 12.0
# Fases de un logro. Los de una sola fase se consiguen directamente en oro.
const PHASE_NONE: int = 0
const PHASE_BRONZE: int = 1
const PHASE_SILVER: int = 2
const PHASE_GOLD: int = 3
const PHASE_NAMES: Array[String] = ["", "ACH_PHASE_BRONZE", "ACH_PHASE_SILVER", "ACH_PHASE_GOLD"]
# Color del texto de cada fase (aviso y lista de logros).
const PHASE_COLORS: Array[Color] = [Color("606a7c"), Color("e08a4a"), Color("c8d2e0"), Color("ecb23c")]
# Meta que vale "todas" las torretas o "todos" los demás logros: ver get_goals().
const GOAL_ALL: int = -1
# Logro de tener todos los demás en oro. En ACHIEVEMENTS va el sexto para que quede en el centro de la vitrina.
const MASTER_ACHIEVEMENT: String = "grand_admiral"
# Logros por orden: id -> [clave del nombre, clave de la descripción, metas]. Metas: 3 (bronce, plata y
# oro) o 1 (oro). La descripción lleva %d con la meta; si la meta es 1 se usa la clave con _ONE detrás.
# Qué cuenta cada uno está en get_progress(); hacker no tiene contador (unlock_hacker).
const ACHIEVEMENTS: Dictionary = {
	"wins": ["ACH_WINS_NAME", "ACH_WINS_DESC", [1, 5, 10]],
	"three_stars": ["ACH_THREE_STARS_NAME", "ACH_THREE_STARS_DESC", [1, 5, 10]],
	"kills": ["ACH_KILLS_NAME", "ACH_KILLS_DESC", [1000, 2500, 5000]],
	"turrets": ["ACH_TURRETS_NAME", "ACH_TURRETS_DESC", [250, 500, 1000]],
	"upgrades": ["ACH_UPGRADES_NAME", "ACH_UPGRADES_DESC", [50, 100, 150]],
	MASTER_ACHIEVEMENT: ["ACH_GRAND_ADMIRAL_NAME", "ACH_GRAND_ADMIRAL_DESC", [GOAL_ALL]],
	"max_turrets": ["ACH_MAX_TURRETS_NAME", "ACH_MAX_TURRETS_DESC", [GOAL_ALL]],
	"sold": ["ACH_SOLD_NAME", "ACH_SOLD_DESC", [50, 100, 250]],
	"powers": ["ACH_POWERS_NAME", "ACH_POWERS_DESC", [100, 250, 500]],
	"perfect_waves": ["ACH_PERFECT_WAVES_NAME", "ACH_PERFECT_WAVES_DESC", [50, 100, 150]],
	"hacker": ["ACH_HACKER_NAME", "ACH_HACKER_DESC", [1]],
}
## Logros secretos: hasta conseguirlos, la vitrina tampoco enseña su descripción.
const SECRET_ACHIEVEMENTS: Array[String] = ["hacker"]
# Logros de antes de las fases (lista `unlocked` de las ranuras viejas): id viejo -> [id nuevo, fase mínima].
# Los que no están aquí ya no existen y se ignoran.
const LEGACY_ACHIEVEMENTS: Dictionary = {
	"wins_5": ["wins", PHASE_BRONZE],
	"kills_100": ["kills", PHASE_BRONZE],
	"kills_1000": ["kills", PHASE_SILVER],
	"towers_50": ["turrets", PHASE_BRONZE],
	"turrets_50": ["turrets", PHASE_BRONZE],
	"power_first": ["powers", PHASE_BRONZE],
	"perfect_10": ["perfect_waves", PHASE_BRONZE],
}

# Número (desde 1) del nivel más alto desbloqueado.
var current_level: int = 1
# El nivel de emergencia (el nivel de prueba con el tutorial) ya se ha hecho, saltado o abandonado.
var tutorial_done: bool = false
# Cómo acabó el nivel de emergencia: true si se ganó (salió su pantalla de victoria); false si se saltó o se abandonó.
var tutorial_won: bool = false
# El tutorial de la oficina (al llegar a ella después del nivel de emergencia) ya se ha hecho.
var office_tutorial_done: bool = false
## El mini tutorial de los poderes (al tener el primero) ya ha salido.
var powers_tutorial_done: bool = false
# Enemigos que ya han salido en una partida, por nombre de archivo del EnemyData.
var seen_enemies: Array[String] = []
# Contadores acumulados entre partidas: wins, kills, turrets, powers, perfect_waves, sold, spent, built_<torreta> y
# upgraded_<mejora>.
var stats: Dictionary = {}
# Niveles 2 construidos alguna vez, por nombre de archivo, en partidas de antes de contar `upgraded_`. Solo
# se lee (knows_turret).
var fused_turrets: Array[String] = []
# Fase conseguida de cada logro: id -> PHASE_BRONZE..PHASE_GOLD (los que faltan no están).
var achievement_phases: Dictionary[String, int] = {}
# Mejor marca de estrellas (1..MAX_STARS) de cada nivel ganado: número de nivel (desde 1) -> estrellas.
var level_stars: Dictionary[int, int] = {}
# Segundos jugados en niveles, en tiempo real.
var play_time: float = 0.0
# Ranura de la partida en curso (1..SLOT_COUNT). 0 = ninguna: mientras tanto no se guarda nada.
var active_slot: int = 0
## Registro de partidas de la ranura activa (null sin ranura). Va en su propio archivo.
var run_log: RunLog
# Registros abiertos desde que arrancó el juego: volver a entrar en la misma ranura sigue la misma sesión.
var _run_logs: Dictionary[int, RunLog] = {}

## Ancho que ocupa por la derecha la barra del nivel: los avisos salen a su izquierda (0 fuera del nivel).
var toast_right_margin: float = 0.0:
	set(value):
		toast_right_margin = value
		_place_toasts()

var _toasts: VBoxContainer
# Avisos pendientes de salir; el primero es el que se está viendo.
var _toast_queue: Array[AchievementToast] = []

func _ready() -> void:
	_make_toast_layer()
	_migrate_legacy_save()

## Carga la ranura (partida nueva con los valores por defecto si no tiene archivo) y la deja activa.
func load_slot(slot: int) -> void:
	if slot < 1 or slot > SLOT_COUNT:
		return
	_set_defaults()
	active_slot = slot
	run_log = _open_run_log(slot)
	var file: ConfigFile = ConfigFile.new()
	if file.load(_slot_path(slot)) != OK:
		return
	var progress: Dictionary = _read_progress(file)
	for key: String in progress:
		if key != "saved_at":
			set(key if key != "achievements" else "achievement_phases", progress[key])
	# Las ranuras de antes de las fases se recalculan con los contadores, sin avisos, y se guardan ya.
	if _update_phases(false) or not file.has_section_key(SECTION, "achievements"):
		_save()

# Progreso guardado en el archivo de una ranura, con las claves y los tipos de _save(). El archivo lo puede
# editar cualquiera: lo que no es del tipo que toca se queda con su valor por defecto.
func _read_progress(file: ConfigFile) -> Dictionary:
	var level: Variant = file.get_value(SECTION, "current_level", 1)
	var done: bool = _read_bool(file, "tutorial_done", false)
	var time: Variant = file.get_value(SECTION, "play_time", 0.0)
	var saved_at: Variant = file.get_value(SECTION, "saved_at", 0)
	var counts: Dictionary = {}
	var counters: Variant = file.get_value(SECTION, "stats", {})
	if typeof(counters) == TYPE_DICTIONARY:
		for key: Variant in counters:
			if typeof(key) == TYPE_STRING and typeof(counters[key]) == TYPE_INT:
				counts[key] = counters[key]
	# El progreso guardado antes del cambio de tower a turret usa los nombres antiguos: se pasan a los nuevos.
	var fused_key: String = "fused_turrets" if file.has_section_key(SECTION, "fused_turrets") else "fused_towers"
	if counts.has("towers"):
		counts["turrets"] = counts.get("turrets", 0) + counts["towers"]
		counts.erase("towers")
	# Las partidas de antes de las estrellas no tienen esta clave: se quedan sin estrellas.
	var best_stars: Dictionary[int, int] = {}
	var stars: Variant = file.get_value(SECTION, "level_stars", {})
	if typeof(stars) == TYPE_DICTIONARY:
		for key: Variant in stars:
			var value_stars: Variant = stars[key]
			if typeof(key) == TYPE_INT and key >= 1 and typeof(value_stars) == TYPE_INT \
					and value_stars >= 1 and value_stars <= MAX_STARS:
				best_stars[key] = value_stars
	return {
		"current_level": level if typeof(level) == TYPE_INT and level >= 1 else 1,
		"tutorial_done": done,
		"tutorial_won": _read_bool(file, "tutorial_won", false),
		# Las partidas de antes del tutorial de la oficina no lo tienen: si ya pasaron el nivel de emergencia, ya conocen la oficina.
		"office_tutorial_done": _read_bool(file, "office_tutorial_done", done),
		"powers_tutorial_done": _read_bool(file, "powers_tutorial_done", false),
		"seen_enemies": _read_list(file, "seen_enemies"),
		"stats": counts,
		"fused_turrets": _read_list(file, fused_key),
		"achievements": _read_phases(file),
		"play_time": time if typeof(time) == TYPE_FLOAT and time >= 0.0 else 0.0,
		"level_stars": best_stars,
		"saved_at": saved_at if typeof(saved_at) == TYPE_INT else 0,
	}

func _read_bool(file: ConfigFile, key: String, default: bool) -> bool:
	var value: Variant = file.get_value(SECTION, key, default)
	return value if typeof(value) == TYPE_BOOL else default

func _read_list(file: ConfigFile, key: String) -> Array[String]:
	var result: Array[String] = []
	var list: Variant = file.get_value(SECTION, key, [])
	if typeof(list) == TYPE_ARRAY:
		for item: Variant in list:
			if typeof(item) == TYPE_STRING:
				result.append(item)
	return result

func has_save(slot: int) -> bool:
	return slot >= 1 and slot <= SLOT_COUNT and FileAccess.file_exists(_slot_path(slot))

## Borra la partida de la ranura. Si era la activa, se queda sin ranura y con los valores por defecto.
func delete_slot(slot: int) -> void:
	if slot < 1 or slot > SLOT_COUNT:
		return
	if FileAccess.file_exists(_slot_path(slot)):
		DirAccess.remove_absolute(_slot_path(slot))
	_delete_run_log(slot)
	if slot == active_slot:
		active_slot = 0
		run_log = null
		_set_defaults()

## Escribe en `path` la partida de la ranura y su registro, para cargarla en otro juego con import_slot().
func export_slot(slot: int, path: String) -> SaveTransfer.Result:
	var file: ConfigFile = ConfigFile.new()
	if not has_save(slot) or file.load(_slot_path(slot)) != OK:
		return SaveTransfer.Result.UNREADABLE
	if _run_logs.has(slot):
		_run_logs[slot].flush()
	var text: String = SaveTransfer.make_text(_read_progress(file), RunLog.read_json(_runs_path(slot)))
	var out: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if out == null or not out.store_string(text):
		return SaveTransfer.Result.WRITE_FAILED
	# Con el disco lleno, el fallo sale al vaciar lo que queda por escribir.
	out.flush()
	return SaveTransfer.Result.OK if out.get_error() == OK else SaveTransfer.Result.WRITE_FAILED

## Carga en la ranura, que tiene que estar vacía, la partida exportada en `path`. Si algo va mal, sigue vacía.
func import_slot(slot: int, path: String) -> SaveTransfer.Result:
	if slot < 1 or slot > SLOT_COUNT or has_save(slot):
		return SaveTransfer.Result.WRITE_FAILED
	var save: SaveTransfer.Save = SaveTransfer.read(path)
	if save.result != SaveTransfer.Result.OK:
		return save.result
	# Quita lo que quedara de una partida anterior en esta ranura (un registro suelto o abierto).
	delete_slot(slot)
	# El progreso va el último: hasta que no está, la ranura cuenta como vacía.
	if not RunLog.create_file(_runs_path(slot), save.runs, save.sessions) or not _write_progress(slot, save.progress):
		delete_slot(slot)
		return SaveTransfer.Result.WRITE_FAILED
	return SaveTransfer.Result.OK

## Resumen de la ranura sin cargarla en la partida activa. Vacío si no hay partida.
func get_slot_summary(slot: int) -> Dictionary:
	var file: ConfigFile = ConfigFile.new()
	if not has_save(slot) or file.load(_slot_path(slot)) != OK:
		return {}
	var progress: Dictionary = _read_progress(file)
	var phases: Dictionary[String, int] = progress["achievements"]
	var count: int = 0
	for id: String in phases:
		count += _goals_for(id, phases[id])
	return {
		"saved_at": progress["saved_at"],
		"play_time": progress["play_time"],
		"sector": progress["current_level"],
		"achievements": count,
		"achievements_total": total_phase_count(),
	}

# i es el índice (desde 0) del nivel en GameData.levels.
func is_unlocked(i: int) -> bool:
	# Temporal: todos los niveles abiertos para probar mientras el juego no está terminado.
	# Para volver a la progresión normal: `return i < current_level`.
	return true

## Se llama al ganar el nivel número `number` (desde 1): si era el más alto desbloqueado, abre el siguiente.
## Devuelve lo que se desbloquea, en orden, para enseñarlo en la victoria; vacío si no hay nada nuevo.
func complete_level(number: int) -> Array[UnlockInfo]:
	var unlocks: Array[UnlockInfo] = []
	if number != current_level or number >= GameData.levels.size():
		return unlocks
	current_level += 1
	_save()
	# Los desbloqueos van un sector por delante: ganar el nivel N da la torreta N + 2 (índice N + 1), que
	# sale desde el nivel N + 1.
	_add_turret_unlock(unlocks, number + 1)
	# El poder de este sector va entre la torreta y el sector.
	for power: Powers.Power in POWER_UNLOCK_SECTORS:
		if POWER_UNLOCK_SECTORS[power] == number:
			unlocks.append(UnlockInfo.from_power(power))
	unlocks.append(UnlockInfo.from_sector(current_level))
	return unlocks

## Torretas que se pueden usar en el nivel `data`: solo las que tocan en su sector. En el sector N (desde 1)
## son las N + 1 primeras de `GameData.turret_order`, también al repetirlo con el progreso más adelantado;
## si el progreso va por detrás (`current_level` menor que N), cuenta el progreso. El nivel de emergencia
## solo usa las suyas.
func available_turrets(data: LevelData) -> Array[TurretData]:
	if data == GameData.emergency_level:
		return data.turrets.duplicate()
	var sector: int = GameData.levels.find(data) + 1
	if sector < 1:
		return data.turrets.duplicate()
	var result: Array[TurretData] = []
	for index: int in mini(mini(sector, current_level) + 1, GameData.turret_order.size()):
		result.append(GameData.turret_order[index])
	return result

## La Navedex enseña esta torreta: una base, si ya está desbloqueada con el progreso (como en
## `available_turrets`); una mejora, si se ha construido alguna vez en esta partida.
func knows_turret(data: TurretData) -> bool:
	var index: int = GameData.turret_order.find(data)
	if index >= 0:
		return index <= current_level
	var file: String = data.resource_path.get_file()
	# `fused_turrets` cubre los niveles 2 de partidas guardadas antes de contar `upgraded_`.
	return stats.has("upgraded_" + file.get_basename()) or file in fused_turrets

## Lo que desbloquea ganar el nivel de emergencia (el sector 0): la segunda torreta, que ya sale en el
## nivel 1. Solo la primera vez (antes de darlo por hecho con `complete_tutorial`).
func complete_emergency() -> Array[UnlockInfo]:
	var unlocks: Array[UnlockInfo] = []
	if not tutorial_done:
		_add_turret_unlock(unlocks, 1)
	return unlocks

# Añade la torreta de índice `index` de `GameData.turret_order`, si existe.
func _add_turret_unlock(unlocks: Array[UnlockInfo], index: int) -> void:
	if index < GameData.turret_order.size():
		unlocks.append(UnlockInfo.from_turret(GameData.turret_order[index]))

## Estrellas que da ganar con la estación a `health` de `max_health`: 3 sin daño, 2 con más del 25 % de la vida, 1 si no.
func stars_for_health(health: int, max_health: int) -> int:
	if health >= max_health:
		return MAX_STARS
	if float(health) > float(max_health) * TWO_STARS_HEALTH_FRACTION:
		return 2
	return 1

## Mejor marca de estrellas del nivel número `number` (desde 1). 0 si no se ha ganado nunca.
func get_level_stars(number: int) -> int:
	return level_stars.get(number, 0)

## Anota las estrellas de una victoria en el nivel `number` (desde 1). Solo guarda si mejora la marca.
func record_level_stars(number: int, stars: int) -> void:
	if number < 1 or stars <= get_level_stars(number):
		return
	level_stars[number] = clampi(stars, 1, MAX_STARS)
	_save()

## El nivel de emergencia se ha acabado, saltado o abandonado: no vuelve a salir. `won`: si se ganó.
func complete_tutorial(won: bool) -> void:
	tutorial_done = true
	tutorial_won = won
	_save()

## Poderes que se pueden usar en el nivel número `level_number` (desde 1; 0 el nivel de emergencia, que no
## lleva). Como las torretas, solo valen los que tocan en ese sector: los que se ganan en uno anterior,
## sin pasar del progreso (`current_level`).
func unlocked_powers(level_number: int) -> Array[Powers.Power]:
	var result: Array[Powers.Power] = []
	if level_number < 1:
		return result
	var reached: int = mini(level_number, current_level)
	for power: Powers.Power in POWER_UNLOCK_SECTORS:
		if reached > POWER_UNLOCK_SECTORS[power]:
			result.append(power)
	return result

## El mini tutorial de los poderes ha salido: no vuelve a salir.
func complete_powers_tutorial() -> void:
	powers_tutorial_done = true
	_save()

## El tutorial de la oficina se ha hecho: no vuelve a salir.
func complete_office_tutorial() -> void:
	office_tutorial_done = true
	_save()

func has_seen_enemy(data: EnemyData) -> bool:
	return data.resource_path.get_file() in seen_enemies

## Marca el enemigo como visto y guarda solo la primera vez.
func mark_enemy_seen(data: EnemyData) -> void:
	if has_seen_enemy(data):
		return
	seen_enemies.append(data.resource_path.get_file())
	_save()

## Suma `amount` a un contador (ver `stats`) y da los logros que toquen. No guarda: ver flush().
func add_stat(key: String, amount: int = 1) -> void:
	stats[key] = stats.get(key, 0) + amount
	_check_achievements()

## Da el logro secreto del panel de acceso (con su aviso, si no se tenía).
func unlock_hacker() -> void:
	_unlock("hacker")

## Suma segundos jugados. No guarda: ver flush().
func add_play_time(seconds: float) -> void:
	play_time += seconds

## Torreta más construida: su nombre de archivo sin extensión, o "" si no se ha construido ninguna.
func favorite_turret() -> String:
	var best: String = ""
	var best_count: int = 0
	for key: String in stats:
		if key.begins_with("built_") and stats[key] > best_count:
			best = key.trim_prefix("built_")
			best_count = stats[key]
	return best

## Se ha ganado un nivel. Se llama con sus estrellas ya anotadas (record_level_stars): de ahí salen los
## logros de sectores.
func register_win() -> void:
	add_stat("wins")
	flush()

## Guarda los contadores (se llama al acabar oleadas y niveles, no a cada baja).
func flush() -> void:
	_save()

## Fase conseguida del logro (PHASE_NONE si ninguna).
func get_phase(id: String) -> int:
	return achievement_phases.get(id, PHASE_NONE)

## Fases que tiene el logro: 3 (bronce, plata y oro) o 1 (oro).
func phase_count(id: String) -> int:
	return (ACHIEVEMENTS[id][2] as Array).size()

## Fases de todos los logros juntos (el total de las ranuras).
func total_phase_count() -> int:
	var total: int = 0
	for id: String in ACHIEVEMENTS:
		total += phase_count(id)
	return total

## Metas de cada fase del logro, con GOAL_ALL ya cambiado por el total que toca.
func get_goals(id: String) -> Array[int]:
	var goals: Array[int] = []
	for goal: int in ACHIEVEMENTS[id][2]:
		goals.append(_goal_all(id) if goal == GOAL_ALL else goal)
	return goals

## Valor actual del contador del logro; -1 si no tiene (hacker).
func get_progress(id: String) -> int:
	match id:
		# Sectores distintos: repetir uno ya ganado no suma.
		"wins": return level_stars.size()
		"three_stars": return level_stars.values().count(MAX_STARS)
		"kills": return stats.get("kills", 0)
		"turrets": return stats.get("turrets", 0)
		# Cada mejora suma, a nivel 2 o a nivel 3.
		"upgrades":
			var count: int = 0
			for key: String in stats:
				if key.begins_with("upgraded_"):
					count += stats[key]
			return count
		"max_turrets": return GameData.turret_order.filter(_is_maxed).size()
		MASTER_ACHIEVEMENT:
			var count: int = 0
			for other: String in ACHIEVEMENTS:
				if other != MASTER_ACHIEVEMENT and get_phase(other) == PHASE_GOLD:
					count += 1
			return count
		"sold": return stats.get("sold", 0)
		"powers": return stats.get("powers", 0)
		"perfect_waves": return stats.get("perfect_waves", 0)
	return -1

## Meta de la siguiente fase por conseguir (o la del oro si ya está).
func next_goal(id: String) -> int:
	var goals: Array[int] = get_goals(id)
	return goals[mini(_goals_for(id, get_phase(id)), goals.size() - 1)]

## Descripción traducida con la meta de la siguiente fase.
func achievement_description(id: String) -> String:
	var key: String = ACHIEVEMENTS[id][1]
	var goal: int = next_goal(id)
	if goal == 1 and tr(key + "_ONE") != key + "_ONE":
		return tr(key + "_ONE")
	var text: String = tr(key)
	return text % goal if "%d" in text else text

## Nombre traducido de la fase ("Bronce", "Plata", "Oro"); "" si ninguna.
func phase_name(phase: int) -> String:
	return tr(PHASE_NAMES[phase]) if phase > PHASE_NONE else ""

# Total para la meta GOAL_ALL del logro.
func _goal_all(id: String) -> int:
	return ACHIEVEMENTS.size() - 1 if id == MASTER_ACHIEVEMENT else GameData.turret_order.size()

# La torreta base `data` está desbloqueada y se ha mejorado alguna vez hasta su último nivel. A las que no
# tienen mejoras les basta con estar desbloqueadas.
func _is_maxed(data: TurretData) -> bool:
	var last: TurretData = data
	while last.fusion != null:
		last = last.fusion
	return knows_turret(data) and knows_turret(last)

# Fase que toca por haber cumplido `reached` metas de un logro de `count` fases. 3 fases: 1 bronce,
# 2 plata, 3 oro. 1 fase: oro.
func _phase_for(reached: int, count: int) -> int:
	return PHASE_NONE if reached <= 0 else PHASE_GOLD - count + reached

# Metas cumplidas del logro con la fase `phase` (lo contrario de _phase_for).
func _goals_for(id: String, phase: int) -> int:
	return 0 if phase == PHASE_NONE else phase - (PHASE_GOLD - phase_count(id))

# Sube la fase de los logros con contador que hayan llegado a otra meta. Con `notify` sale el aviso
# (solo de la fase más alta, si se salta alguna). Devuelve si cambió alguno; no guarda.
func _update_phases(notify: bool) -> bool:
	var changed: bool = false
	# El de tener todos los demás en oro se mira el último, con los otros ya al día.
	var ids: Array = ACHIEVEMENTS.keys()
	ids.erase(MASTER_ACHIEVEMENT)
	ids.append(MASTER_ACHIEVEMENT)
	for id: String in ids:
		var progress: int = get_progress(id)
		if progress < 0:
			continue
		var reached: int = 0
		for goal: int in get_goals(id):
			if progress >= goal:
				reached += 1
		var phase: int = _phase_for(reached, phase_count(id))
		if phase > get_phase(id):
			achievement_phases[id] = phase
			changed = true
			if notify:
				_show_toast(id, phase)
	return changed

func _check_achievements() -> void:
	if _update_phases(true):
		_save()

# Da el oro de un logro de una fase sin contador (hacker).
func _unlock(id: String) -> void:
	if get_phase(id) == PHASE_GOLD:
		return
	achievement_phases[id] = PHASE_GOLD
	_save()
	_show_toast(id, PHASE_GOLD)
	# Puede ser el último que faltaba en oro.
	_check_achievements()

# Fases guardadas en el archivo de una ranura. Las ranuras viejas tienen la lista `unlocked` con los
# ids de antes: cada uno cuenta como mínimo para la fase que le toca (LEGACY_ACHIEVEMENTS).
func _read_phases(file: ConfigFile) -> Dictionary[String, int]:
	var phases: Dictionary[String, int] = {}
	var saved: Variant = file.get_value(SECTION, "achievements", {})
	if typeof(saved) == TYPE_DICTIONARY:
		for id: Variant in saved:
			var phase: Variant = saved[id]
			if typeof(id) == TYPE_STRING and ACHIEVEMENTS.has(id) and typeof(phase) == TYPE_INT \
					and phase >= PHASE_BRONZE and phase <= PHASE_GOLD:
				phases[id] = phase
	var old: Variant = file.get_value(SECTION, "unlocked", [])
	if typeof(old) == TYPE_ARRAY:
		for old_id: Variant in old:
			if typeof(old_id) == TYPE_STRING and LEGACY_ACHIEVEMENTS.has(old_id):
				var entry: Array = LEGACY_ACHIEVEMENTS[old_id]
				phases[entry[0]] = maxi(phases.get(entry[0], PHASE_NONE), entry[1])
	return phases

func _make_toast_layer() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 200
	add_child(layer)
	_toasts = VBoxContainer.new()
	_toasts.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toasts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place_toasts()
	layer.add_child(_toasts)

func _place_toasts() -> void:
	_toasts.offset_left = -TOAST_GAP - toast_right_margin
	_toasts.offset_right = _toasts.offset_left
	_toasts.offset_top = 0.0

# Aviso arriba a la derecha: la medalla del logro con su fase (ver AchievementToast). Salen de uno en
# uno: si ya hay uno, espera a que se vaya.
func _show_toast(id: String, phase: int) -> void:
	var toast: AchievementToast = AchievementToast.new()
	toast.setup(id, tr(ACHIEVEMENTS[id][0]), phase, phase_name(phase), PHASE_COLORS[phase], TOAST_TIME)
	# Diferida: no se puede añadir el siguiente mientras el anterior aún está saliendo del árbol.
	toast.tree_exited.connect(_show_next_toast, CONNECT_DEFERRED)
	_toast_queue.append(toast)
	if _toast_queue.size() == 1:
		_toasts.add_child(toast)

func _show_next_toast() -> void:
	_toast_queue.pop_front()
	if not _toast_queue.is_empty():
		_toasts.add_child(_toast_queue.front())

# Vuelve al nivel 1 (con el nivel de emergencia otra vez), guarda y avisa para que el menú de niveles se reconstruya.
func reset_progress() -> void:
	_set_defaults()
	_save()
	progress_reset.emit()

func _set_defaults() -> void:
	current_level = 1
	tutorial_done = false
	tutorial_won = false
	office_tutorial_done = false
	powers_tutorial_done = false
	seen_enemies.clear()
	stats.clear()
	fused_turrets.clear()
	achievement_phases.clear()
	level_stars.clear()
	play_time = 0.0

func _slot_path(slot: int) -> String:
	return SAVE_DIR + "slot_%d.cfg" % slot

func _runs_path(slot: int) -> String:
	return SAVE_DIR + "slot_%d_runs.json" % slot

func _open_run_log(slot: int) -> RunLog:
	# Sin partida, un registro que hubiera sería de otra ya borrada.
	if not has_save(slot):
		_delete_run_log(slot)
	if not _run_logs.has(slot):
		_run_logs[slot] = RunLog.new(_runs_path(slot))
	return _run_logs[slot]

func _delete_run_log(slot: int) -> void:
	if _run_logs.has(slot):
		_run_logs[slot].flush()
		_run_logs.erase(slot)
	if FileAccess.file_exists(_runs_path(slot)):
		DirAccess.remove_absolute(_runs_path(slot))

# Si existe el progress.cfg de antes de las ranuras y no hay ninguna ranura, pasa a la 1 y se borra el antiguo.
func _migrate_legacy_save() -> void:
	if not FileAccess.file_exists(LEGACY_PATH):
		return
	for slot: int in range(1, SLOT_COUNT + 1):
		if has_save(slot):
			return
	var file: ConfigFile = ConfigFile.new()
	if file.load(LEGACY_PATH) != OK:
		return
	file.set_value(SECTION, "saved_at", int(Time.get_unix_time_from_system()))
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	if file.save(_slot_path(1)) == OK:
		DirAccess.remove_absolute(LEGACY_PATH)
	else:
		push_warning("GameState: no se pudo migrar " + LEGACY_PATH)

func _save() -> void:
	if active_slot == 0:
		return
	_write_progress(active_slot, {
		"current_level": current_level,
		"tutorial_done": tutorial_done,
		"tutorial_won": tutorial_won,
		"office_tutorial_done": office_tutorial_done,
		"powers_tutorial_done": powers_tutorial_done,
		"seen_enemies": seen_enemies,
		"stats": stats,
		"fused_turrets": fused_turrets,
		"achievements": achievement_phases,
		"play_time": play_time,
		"level_stars": level_stars,
		"saved_at": int(Time.get_unix_time_from_system()),
	})

func _write_progress(slot: int, progress: Dictionary) -> bool:
	var file: ConfigFile = ConfigFile.new()
	for key: String in progress:
		file.set_value(SECTION, key, progress[key])
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	if file.save(_slot_path(slot)) != OK:
		push_warning("GameState: no se pudo guardar " + _slot_path(slot))
		return false
	return true
