extends RefCounted
class_name RunLog
## Archivo con el registro de partidas de una ranura (formato en docs/design/flujo.md › "Registro de partidas").
## Es un JSON con una partida por línea y lo que cambia al final, así que guardar solo reescribe la partida
## en curso y el cierre: cuesta lo mismo con 1 partida que con 1000.

const FORMAT: int = 1
const HEADER: String = "{\"format\":%d,\"runs\":[" % FORMAT
const FOOTER_START: String = "\n],\"sessions\":"
const FOOTER_END: String = "}\n"
# De sobra para el cierre del archivo con cualquier número de sesiones.
const FOOTER_MAX_LENGTH: int = 64

var sessions: int = 0

var _path: String
# Bytes hasta el final de la última partida acabada: ahí se escribe la partida en curso.
var _end: int = 0
var _session_start: int = 0
# False si el archivo es de un formato más nuevo: no se toca.
var _writable: bool = true
# Escritura en marcha en otro hilo (-1 = ninguna), si ha ido bien y los bytes que deja fijos.
var _task: int = -1
var _task_ok: bool = false
var _task_length: int = 0

## Abre el registro (lo crea si no existe y lo arregla si está roto) y empieza una sesión.
func _init(path: String) -> void:
	_path = path
	_session_start = Time.get_ticks_msec()
	if not _read_footer():
		_repair()
	sessions += 1
	_write("")

## El registro de `path` como texto JSON, para copiarlo a otro archivo: tal cual, o las partidas que se puedan
## leer si está roto. Antes, flush() del que lo tenga abierto.
static func read_json(path: String) -> String:
	var text: String = ""
	if FileAccess.file_exists(path):
		text = FileAccess.get_file_as_bytes(path).get_string_from_utf8()
		var json: JSON = JSON.new()
		if json.parse(text) == OK and json.data is Dictionary and json.data.get("format") is float \
				and json.data.get("runs") is Array and json.data.get("sessions") is float:
			return text
	var content: Dictionary = _recover(text)
	return _compose(content["runs"]) + FOOTER_START + str(content["sessions"]) + FOOTER_END

## Escribe en `path` un registro nuevo con estas partidas. Devuelve si ha podido.
static func create_file(path: String, runs: Array[Dictionary], session_count: int) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(_compose(runs) + FOOTER_START + str(session_count) + FOOTER_END)

## Segundos que lleva abierta la sesión.
func session_time() -> float:
	return (Time.get_ticks_msec() - _session_start) / 1000.0

## Guarda la partida en curso encima de lo que hubiera guardado de ella. Con `finished` se queda fija y la
## siguiente va detrás. Escribe en otro hilo, porque el disco puede tardar casi un fotograma: antes de leer o
## borrar el archivo, o de cerrar el juego, llamar a flush().
func save_run(run: Dictionary, finished: bool) -> void:
	flush()
	if not _writable:
		return
	# Borrado a mano con el juego abierto: se empieza otro.
	if not FileAccess.file_exists(_path):
		_create([])
	var line: String = ("\n" if _end == HEADER.length() else ",\n") + JSON.stringify(run, "", false)
	_task_length = line.to_utf8_buffer().size() if finished else 0
	_task = WorkerThreadPool.add_task(func() -> void: _task_ok = _write(line), true, "RunLog")

## Espera a que acabe lo que se esté escribiendo.
func flush() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _task_ok:
		_end += _task_length

# Escribe `text` tras la última partida acabada y cierra el JSON. Devuelve si ha podido.
func _write(text: String) -> bool:
	if not _writable:
		return false
	var file: FileAccess = FileAccess.open(_path, FileAccess.READ_WRITE)
	if file == null:
		push_warning("RunLog: no se pudo guardar " + _path)
		return false
	file.seek(_end)
	file.store_string(text + FOOTER_START + str(sessions) + FOOTER_END)
	file.resize(file.get_position())
	return true

# Lee solo el principio y el cierre, sin cargar las partidas. Devuelve false si no son los esperados.
func _read_footer() -> bool:
	var file: FileAccess = FileAccess.open(_path, FileAccess.READ)
	if file == null or file.get_buffer(HEADER.length()).get_string_from_ascii() != HEADER:
		return false
	var start: int = maxi(file.get_length() - FOOTER_MAX_LENGTH, HEADER.length())
	file.seek(start)
	# En bytes: el trozo puede empezar en mitad de un carácter.
	var tail: String = file.get_buffer(FOOTER_MAX_LENGTH).get_string_from_ascii()
	var index: int = tail.rfind(FOOTER_START)
	if index < 0 or not tail.ends_with(FOOTER_END):
		return false
	var count: String = tail.substr(index + FOOTER_START.length()).trim_suffix(FOOTER_END)
	if not count.is_valid_int():
		return false
	sessions = count.to_int()
	_end = start + index
	return true

# El archivo falta, está roto o lo ha escrito otro programa: se rehace con las partidas que se puedan leer.
func _repair() -> void:
	var runs: Array[Dictionary] = []
	if FileAccess.file_exists(_path):
		var content: Dictionary = _recover(FileAccess.get_file_as_bytes(_path).get_string_from_utf8())
		if content["format"] > FORMAT:
			_writable = false
			return
		runs = content["runs"]
		sessions = content["sessions"]
	_create(runs)

# Lo que se pueda leer de un registro con otra forma o roto: `format`, `runs` y `sessions`.
static func _recover(text: String) -> Dictionary:
	var runs: Array[Dictionary] = []
	var count: int = 0
	var format: float = FORMAT
	var json: JSON = JSON.new()
	if json.parse(text) == OK and json.data is Dictionary:
		var data: Dictionary = json.data
		if data.get("format") is float:
			format = data["format"]
		if data.get("runs") is Array:
			for run: Variant in data["runs"]:
				if run is Dictionary:
					runs.append(run)
		if data.get("sessions") is float:
			count = maxi(int(data["sessions"]), 0)
	else:
		for line: String in text.split("\n"):
			if json.parse(line.trim_suffix(",")) == OK and json.data is Dictionary:
				runs.append(json.data)
	for run: Dictionary in runs:
		if run.get("session") is float:
			count = maxi(count, int(run["session"]))
	return {"format": format, "runs": runs, "sessions": count}

# El archivo hasta el final de la última partida, sin el cierre.
static func _compose(runs: Array[Dictionary]) -> String:
	var lines: PackedStringArray = []
	for run: Dictionary in runs:
		lines.append("\n" + JSON.stringify(run, "", false))
	return HEADER + ",".join(lines)

# Escribe el archivo entero con estas partidas.
func _create(runs: Array[Dictionary]) -> void:
	if create_file(_path, runs, sessions):
		_end = _compose(runs).to_utf8_buffer().size()
	else:
		_end = HEADER.length()
