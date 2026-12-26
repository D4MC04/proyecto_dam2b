extends RefCounted
class_name DevLaunch

# Argumentos de arranque de prueba, solo en depuración (los usa el comando /test). Van tras `--`:
#   Godot.exe --path <carpeta> -- --level=3 --wave=5 --money=9999
# Argumentos:
#   --office-tutorial  oficina con su tutorial (como tras ganar el nivel de emergencia).
#   --office           oficina sin tutoriales.
#   --level=N          nivel N (1 = primer sector) ya empezado; --level=emergency, el nivel de emergencia.
#   --wave=N           con --level: las oleadas anteriores a la N se dan por jugadas (la siguiente es la N),
#                      y con N mayor que 1 también el mini tutorial de los poderes.
#   --money=N          con --level: dinero inicial N.
#   --progress=N       nivel más alto desbloqueado (current_level de GameState).
#   --wave-data=RUTA   con --level: la siguiente oleada es este WaveData (res://...), para probar una
#                      oleada hecha a mano (p. ej. en scenes/dev_preview/, que no se sube).
#   --turrets=LISTA    con --level: torretas ya puestas, gratis, «archivo@x,y» separadas por «;» (archivo de
#                      resources/turret_data/ sin .tres; x,y = casilla del mapa). P. ej. turret@9,8;rail@1,28
#                      Con «@ángulo» detrás, el cañón empieza girado esos grados (0 = arriba, en el sentido
#                      del reloj), como se quedó en una partida: turret@9,8@234.5
#                      Una ya mejorada (p. ej. tesla_fusion) cuenta como vista en la ficha y la Navedex.
#   --speed=N          con --level: velocidad del juego de partida (1, 2 o 4), también al repetir con --retry.
#   --retry            con --level: «Rendirse» vuelve a empezar en la misma oleada, con el mismo dinero y torretas.
#   --victory          con --level: el nivel se gana nada más empezar, con sus avisos de desbloqueo.
#   --subtitle=N       la pantalla de título enseña el subtítulo N (TITLE_SUBTITLE_00N) en vez de uno al azar.
#   --medals           todos los logros conseguidos, en bronce, plata y oro por turnos (los de una sola
#                      fase, en oro), para ver la vitrina de la oficina con todos los metales.
#   --ships=N          las N primeras naves de la Navedex (en su orden) ya vistas, para probar la ficha
#                      de naves con unas descubiertas y otras no.
# No se carga ninguna ranura, así que no se guarda nada.

const EMERGENCY: String = "emergency"

## Hay algún argumento de prueba y es una build de depuración.
static func is_active() -> bool:
	if not OS.is_debug_build():
		return false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--office") or arg.begins_with("--level=") or arg.begins_with("--progress="):
			return true
	return false

## Valor de `--key=valor`, o "" si no está. `--key` sin valor devuelve "true".
static func get_arg(key: String) -> String:
	if not OS.is_debug_build():
		return ""
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--" + key:
			return "true"
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return ""

## Ajusta GameState según los argumentos y devuelve la escena a la que ir (Game o MainMenu), sin añadir.
static func make_start_scene(main_menu: PackedScene, game_scene: PackedScene) -> Node:
	var progress: String = get_arg("progress")
	if progress.is_valid_int():
		GameState.current_level = clampi(progress.to_int(), 1, GameData.levels.size())
	var level: LevelData = get_level()
	var emergency: bool = level != null and level == GameData.emergency_level
	var office_tutorial: bool = get_arg("office-tutorial") != ""
	# El nivel de emergencia vuelve a la oficina con su tutorial, como en una partida nueva.
	GameState.tutorial_done = not emergency
	GameState.tutorial_won = true
	GameState.office_tutorial_done = not (office_tutorial or emergency)
	# Con oleadas ya jugadas, NOVA ya ha explicado los poderes: se empieza directamente en la oleada.
	if get_arg("wave").to_int() > 1:
		GameState.powers_tutorial_done = true
	var ships: String = get_arg("ships")
	if ships.is_valid_int():
		for file: String in Navedex.ENEMY_FILES.slice(0, ships.to_int()):
			GameState.seen_enemies.append(file + ".tres")
	if get_arg("medals") != "":
		_give_all_medals()
	if level == null:
		return main_menu.instantiate()
	var game: Game = game_scene.instantiate()
	game.level_data = level
	return game

# --medals: cada logro en una fase, por turnos bronce, plata y oro; los que solo tienen oro, en oro.
static func _give_all_medals() -> void:
	var cycle: Array[int] = [GameState.PHASE_BRONZE, GameState.PHASE_SILVER, GameState.PHASE_GOLD]
	var ids: Array = GameState.ACHIEVEMENTS.keys()
	for i: int in ids.size():
		var id: String = ids[i]
		var multi: bool = GameState.phase_count(id) > 1
		GameState.achievement_phases[id] = cycle[i % cycle.size()] if multi else GameState.PHASE_GOLD

## Nivel pedido con --level, o null si no hay o no existe.
static func get_level() -> LevelData:
	var value: String = get_arg("level")
	if value == EMERGENCY:
		return GameData.emergency_level
	if value.is_valid_int():
		var index: int = value.to_int() - 1
		if index >= 0 and index < GameData.levels.size():
			return GameData.levels[index]
	return null

## Con --retry, «Rendirse» en el nivel pedido con --level lo reinicia en vez de salir a la oficina.
static func surrender_restarts(data: LevelData) -> bool:
	return data != null and data == get_level() and get_arg("retry") != ""

## Aplica --turrets, --wave y --money al nivel recién preparado, solo si es el pedido con --level.
static func apply_to_level(level: Level, data: LevelData) -> void:
	if data == null or data != get_level():
		return
	_place_turrets(level)
	var money: String = get_arg("money")
	if money.is_valid_int():
		level.game_state.money = money.to_int()
	var wave: String = get_arg("wave")
	if wave.is_valid_int():
		level.spawner.skip_waves(wave.to_int() - 1)
	var wave_data: String = get_arg("wave-data")
	if wave_data != "" and ResourceLoader.exists(wave_data):
		# Copia del array: el de LevelData es el del recurso cargado.
		level.spawner.waves = level.spawner.waves.duplicate()
		level.spawner.waves[level.spawner.get_wave_index() + 1] = load(wave_data)
	if get_arg("victory") != "":
		# Al acabar de montarse el nivel: Game conecta `won` después de esto.
		level.won.emit.call_deferred()

## Aplica --speed a la interfaz del nivel recién preparado, solo si es el pedido con --level.
static func apply_to_ui(ui: LevelUI, data: LevelData) -> void:
	var speed: float = get_arg("speed").to_float()
	if data != null and data == get_level() and LevelUI.SPEEDS.has(speed):
		ui.sidebar.speed_change_requested.emit(speed)

# Coloca las torretas de --turrets como si se compraran, pero sin gastar dinero.
static func _place_turrets(level: Level) -> void:
	var saved_money: int = level.game_state.money
	for entry: String in get_arg("turrets").split(";", false):
		var path: String = "res://resources/turret_data/%s.tres" % entry.get_slice("@", 0)
		var xy: PackedStringArray = entry.get_slice("@", 1).split(",")
		if not ResourceLoader.exists(path) or xy.size() != 2:
			push_warning("DevLaunch: torreta no válida: " + entry)
			continue
		var data: TurretData = load(path)
		var cell: Vector2i = Vector2i(xy[0].to_int(), xy[1].to_int())
		if not level.grid.can_build(cell):
			push_warning("DevLaunch: casilla no válida: " + entry)
			continue
		level.game_state.money = data.cost
		level.game_state.selected_turret = data
		level.build_manager._try_place(level.grid.center(cell))
		if data not in GameData.turret_order:
			# Puesta ya mejorada: cuenta como vista, igual que si se hubiera mejorado jugando.
			GameState.stats["upgraded_" + data.resource_path.get_file().get_basename()] = 1
		var angle: String = entry.get_slice("@", 2) if entry.get_slice_count("@") > 2 else ""
		if angle.is_valid_float():
			var cannon: AnimatedSprite2D = (level.grid.turrets[cell] as Turret).cannon
			# Entre -PI y PI, como lo deja el propio giro de la torreta.
			cannon.rotation = wrapf(deg_to_rad(angle.to_float()), -PI, PI)
			cannon.reset_physics_interpolation()
	level.game_state.selected_turret = null
	level.game_state.money = saved_money
