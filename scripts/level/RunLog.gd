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
		var text: String = FileAccess.get_file_as_bytes(_path).get_string_from_utf8()
		var json: JSON = JSON.new()
		if json.parse(text) == OK and json.data is Dictionary:
			var data: Dictionary = json.data
			var format: Variant = data.get("format")
			if format is float and format > FORMAT:
				_writable = false
				return
			if data.get("runs") is Array:
				for run: Variant in data["runs"]:
					if run is Dictionary:
						runs.append(run)
			if data.get("sessions") is float:
				sessions = maxi(int(data["sessions"]), 0)
		else:
			for line: String in text.split("\n"):
				if json.parse(line.trim_suffix(",")) == OK and json.data is Dictionary:
					runs.append(json.data)
		for run: Dictionary in runs:
			if run.get("session") is float:
				sessions = maxi(sessions, int(run["session"]))
	_create(runs)

# Escribe el archivo entero con estas partidas.
func _create(runs: Array[Dictionary]) -> void:
	_end = HEADER.length()
	DirAccess.make_dir_recursive_absolute(_path.get_base_dir())
	var file: FileAccess = FileAccess.open(_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(HEADER + FOOTER_START + str(sessions) + FOOTER_END)
	file.close()
	for run: Dictionary in runs:
		save_run(run, true)
	flush()
