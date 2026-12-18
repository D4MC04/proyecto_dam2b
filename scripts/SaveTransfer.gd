class_name SaveTransfer
## Archivo para pasar una partida de un juego a otro (formato en docs/design/flujo.md › "Exportar e
## importar"): un JSON con el progreso de la ranura y su registro de partidas. Lo manda otra persona, así
## que no es de fiar: solo se lee como JSON y se comprueba campo a campo. Aquí no se toca ninguna ranura:
## eso lo hace GameState.export_slot() e import_slot().

enum Result { OK, UNREADABLE, NOT_A_SAVE, BROKEN, NEWER, WRITE_FAILED }

const FORMAT: int = 1
const GAME_ID: String = "astro-artillery"
const EXTENSION: String = "json"
# Muy por encima de un registro con miles de partidas: solo evita cargar archivos enormes.
const MAX_FILE_SIZE: int = 64 * 1024 * 1024

# Topes de lo que se acepta: holgados para cualquier partida de verdad.
const MAX_LEVEL: int = 1000
const MAX_COUNT: float = 1e12
const MAX_SECONDS: float = 1e10
const MAX_SIGNED: float = 1e9
const MAX_NAMES: int = 1000
const MAX_NAME_LENGTH: int = 64
const MAX_RUN_DEPTH: int = 12
# Hasta el año 9999, para que la fecha de la tarjeta siempre se pueda pintar.
const MAX_UNIX_TIME: float = 253402300799.0

const RUN_RESULTS: Array[String] = ["won", "lost", "restarted", "surrendered", "closed"]
# Campos de una partida del registro. "int", "number" y "name" son valores sueltos; un Array es una lista de
# lo que lleva dentro y un Dictionary, un objeto con esos campos.
const MOMENT: Dictionary = {"wave": "int", "phase": "name", "t": "number"}
const UPGRADE: Dictionary = {"wave": "int", "phase": "name", "t": "number", "type": "name"}
const RUN_FIELDS: Dictionary = {
	"version": "name", "balance": "name", "session": "int", "session_time": "number",
	"sector": "int", "result": "name", "wave": "int", "health": "int",
	"waves": [{
		"wave": "int", "damage": "int",
		"time": {"prep": "number", "combat": "number", "pause": "number", "away": "number"},
		"leaks": [{"ship": "name", "count": "int", "damage": "int"}],
	}],
	"turrets": [{
		"type": "name", "cell": ["int"], "built": MOMENT, "upgrades": [UPGRADE], "sold": MOMENT,
		"waves": [{"wave": "int", "damage": "number", "kills": "int"}],
	}],
	"powers": [{
		"wave": "int", "phase": "name", "t": "number", "power": "name", "at": ["number"], "row": "number",
		"damage": "number", "kills": "int",
	}],
}
# Los que tiene que llevar cualquier partida; los demás pueden faltar (si se añaden campos más adelante).
const RUN_REQUIRED: Array[String] = ["session", "sector", "result"]

## Resultado de parse(): `result` y, si es OK, el progreso (con los tipos de GameState), las partidas y las sesiones.
class Save:
	var result: Result = Result.OK
	var progress: Dictionary = {}
	var runs: Array[Dictionary] = []
	var sessions: int = 0

	func _init(p_result: Result = Result.OK) -> void:
		result = p_result

## Texto del archivo. `runs_json` es el registro de partidas tal cual (un objeto JSON).
static func make_text(progress: Dictionary, runs_json: String) -> String:
	var header: Dictionary = {
		"game": GAME_ID,
		"format": FORMAT,
		"version": ProjectSettings.get_setting("application/config/version", ""),
		"progress": progress,
	}
	return JSON.stringify(header, "", false, true).trim_suffix("}") + ",\n\"runs\":" + runs_json.strip_edges() + "}\n"

## Lee el archivo que ha elegido el jugador y lo comprueba entero.
static func read(path: String) -> Save:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return Save.new(Result.UNREADABLE)
	if file.get_length() > MAX_FILE_SIZE:
		return Save.new(Result.NOT_A_SAVE)
	return parse(file.get_buffer(file.get_length()))

static func parse(bytes: PackedByteArray) -> Save:
	# Una foto u otro archivo binario ni se intenta leer como texto.
	if bytes.is_empty() or bytes[0] != 0x7B or bytes.has(0):
		return Save.new(Result.NOT_A_SAVE)
	var text: String = bytes.get_string_from_utf8()
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		# Cortado o estropeado: si empieza como los nuestros, es una partida rota.
		return Save.new(Result.BROKEN if text.begins_with("{\"game\":\"%s\"" % GAME_ID) else Result.NOT_A_SAVE)
	var data: Dictionary = json.data if json.data is Dictionary else {}
	if data.get("game") is not String or data["game"] != GAME_ID:
		return Save.new(Result.NOT_A_SAVE)
	if not _is_int(data.get("format"), 1):
		return Save.new(Result.BROKEN)
	if data["format"] > FORMAT:
		return Save.new(Result.NEWER)
	if data.get("progress") is not Dictionary or data.get("runs") is not Dictionary:
		return Save.new(Result.BROKEN)
	var save: Save = Save.new()
	save.result = _parse_runs(data["runs"], save)
	if save.result == Result.OK and not _parse_progress(data["progress"], save.progress):
		save.result = Result.BROKEN
	return save

# Pasa el progreso a `into` con los tipos de GameState. Los campos que falten se quedan con su valor por
# defecto al cargar la ranura; si uno está mal, devuelve false.
static func _parse_progress(data: Dictionary, into: Dictionary) -> bool:
	if not data.has("current_level"):
		return false
	for key: String in data:
		var value: Variant = data[key]
		match key:
			"current_level":
				if not _is_int(value, 1, MAX_LEVEL):
					return false
				into[key] = int(value)
			"saved_at":
				if not _is_int(value, 0, MAX_UNIX_TIME):
					return false
				into[key] = int(value)
			"play_time":
				if not _is_number(value, 0.0, MAX_SECONDS):
					return false
				into[key] = float(value)
			"tutorial_done", "tutorial_won", "office_tutorial_done", "powers_tutorial_done":
				if value is not bool:
					return false
				into[key] = value
			"seen_enemies", "fused_turrets":
				if value is not Array or value.size() > MAX_NAMES:
					return false
				var files: Array[String] = []
				for item: Variant in value:
					if item is not String or not item.ends_with(".tres") or not _is_name(item.trim_suffix(".tres")):
						return false
					if item not in files:
						files.append(item)
				into[key] = files
			"stats":
				if value is not Dictionary or value.size() > MAX_NAMES:
					return false
				var stats: Dictionary = {}
				for stat: String in value:
					if not _is_name(stat) or not _is_int(value[stat], 0, MAX_COUNT):
						return false
					# Estadísticas carga la torreta favorita: una que este juego no tiene no cuenta.
					if stat.begins_with("built_") and not ResourceLoader.exists(Navedex.TURRET_DIR + stat.trim_prefix("built_") + ".tres"):
						continue
					stats[stat] = int(value[stat])
				into[key] = stats
			"achievements":
				if value is not Dictionary or value.size() > MAX_NAMES:
					return false
				var phases: Dictionary[String, int] = {}
				for id: String in value:
					# Un logro que este juego no tiene se salta, como en load_slot().
					if not GameState.ACHIEVEMENTS.has(id):
						continue
					var lowest: int = GameState.PHASE_GOLD - GameState.phase_count(id) + 1
					if not _is_int(value[id], lowest, GameState.PHASE_GOLD):
						return false
					phases[id] = int(value[id])
				into[key] = phases
			"level_stars":
				if value is not Dictionary or value.size() > MAX_LEVEL:
					return false
				var stars: Dictionary[int, int] = {}
				for level: String in value:
					if not level.is_valid_int() or not _is_int(level.to_float(), 1, MAX_LEVEL) \
							or not _is_int(value[level], 1, GameState.MAX_STARS):
						return false
					stars[level.to_int()] = int(value[level])
				into[key] = stars
	return true

static func _parse_runs(data: Dictionary, save: Save) -> Result:
	if not _is_int(data.get("format"), 1):
		return Result.BROKEN
	if data["format"] > RunLog.FORMAT:
		return Result.NEWER
	if data.get("runs") is not Array or not _is_int(data.get("sessions"), 0, MAX_SIGNED):
		return Result.BROKEN
	save.sessions = int(data["sessions"])
	for run: Variant in data["runs"]:
		if run is not Dictionary or not run.has_all(RUN_REQUIRED) or not _matches(run, RUN_FIELDS) \
				or run["result"] not in RUN_RESULTS or not _is_shallow(run, MAX_RUN_DEPTH):
			return Result.BROKEN
		_restore_ints(run, RUN_FIELDS)
		save.runs.append(run)
		save.sessions = maxi(save.sessions, int(run["session"]))
	return Result.OK

# Comprueba `value` con su descripción de RUN_FIELDS. Los campos que no salen en ella se dejan: son de una
# versión con más datos y el juego no los usa.
static func _matches(value: Variant, spec: Variant) -> bool:
	if spec is Dictionary:
		if value is not Dictionary:
			return false
		for key: String in spec:
			if not value.has(key):
				continue
			# Sin vender, `sold` es null.
			if key == "sold" and value[key] == null:
				continue
			if not _matches(value[key], spec[key]):
				return false
		return true
	if spec is Array:
		if value is not Array:
			return false
		for item: Variant in value:
			if not _matches(item, spec[0]):
				return false
		return true
	match spec:
		"int": return _is_int(value, -MAX_SIGNED, MAX_SIGNED)
		"number": return _is_number(value, -MAX_COUNT, MAX_COUNT)
	return value is String and value.length() <= MAX_NAME_LENGTH

# Sin más de `depth` niveles de objetos y listas, ni números infinitos (1e999), también en los campos desconocidos.
static func _is_shallow(value: Variant, depth: int) -> bool:
	if value is float:
		return is_finite(value)
	if value is not Dictionary and value is not Array:
		return true
	if depth <= 0:
		return false
	for item: Variant in (value.values() if value is Dictionary else value):
		if not _is_shallow(item, depth - 1):
			return false
	return true

# JSON lee todos los números como float: los campos "int" vuelven a serlo, para guardar la partida igual que
# la escribió el juego de origen (3, no 3.0). Solo con lo que ya ha pasado por _matches().
static func _restore_ints(value: Variant, spec: Variant) -> void:
	var keys: Array = range(value.size()) if value is Array else spec.keys()
	for key: Variant in keys:
		if value is Dictionary and value.get(key) == null:
			continue
		var item_spec: Variant = spec[0] if value is Array else spec[key]
		if item_spec is String:
			if item_spec == "int":
				value[key] = int(value[key])
		else:
			_restore_ints(value[key], item_spec)

static func _is_number(value: Variant, lowest: float, highest: float) -> bool:
	return value is float and is_finite(value) and value >= lowest and value <= highest

static func _is_int(value: Variant, lowest: float, highest: float = MAX_COUNT) -> bool:
	return _is_number(value, lowest, highest) and value == floorf(value)

# Nombre de archivo sin carpeta ni extensión: minúsculas, números y guiones bajos (nunca una ruta).
static func _is_name(text: String) -> bool:
	if text.is_empty() or text.length() > MAX_NAME_LENGTH:
		return false
	for i: int in text.length():
		var code: int = text.unicode_at(i)
		if not (code >= 97 and code <= 122 or code >= 48 and code <= 57 or code == 95):
			return false
	return true
