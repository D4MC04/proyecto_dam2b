class_name NavedexShowcase
extends Control
## Vitrina de la Navedex: un mini nivel en vivo (SubViewport) con las piezas reales del juego, para que
## se vea igual que en partida.
## - Torreta: un trozo del mapa del juego (NavedexMap, generado de resources/map_data/navedex.txt) con la
##   Turret de verdad sobre su asteroide con plataforma a la izquierda (con su BuildManager y LevelState,
##   como en partida), y por el pasillo libre de la derecha, a 48 px de ella, bajan las naves de su escena
##   (SCENES), elegidas para que se vea su mecánica; la torreta les dispara con sus propias balas, ondas,
##   rayos, haces, orbes y escarcha.
## - Nave: el Enemy de verdad cruza de lado a lado un trozo de mapa (navedex_ships.txt) con su animación y
##   su habilidad (camuflaje, pulso EMP...), y vuelve a entrar por la izquierda. La Mender cura con su rayo a una nave secundaria, tenue y dañada, y se rellena al quedarse casi vacía; la Divisora se parte cada
##   pocos segundos como en Spawner. Las no vistas van en silueta negra y sin habilidad.

# Aumento del mini nivel: las naves, a la distancia de un nivel; las torretas a ×1, con la cámara lejos
# para ver más mapa (o el "zoom" de su escena).
const SHIP_ZOOM: float = 1.0
const TURRET_ZOOM: float = 1.0
const TURRET_SCENE: PackedScene = preload("res://scenes/entities/Turret.tscn")
# Caja del candado de una torreta no conocida: la silueta de 30x30 y su contorno.
const LOCK_SIZE: Vector2i = Vector2i(34, 34)
const ENEMY_SCENE: PackedScene = preload("res://scenes/entities/Enemy.tscn")
# Escena de cada torreta base; las mejoras usan la de su base (ver _turret_base). Claves:
# - "map": trozo de mapa (scenes/maps/<Nombre>Map.tscn, generado de resources/map_data/<nombre>.txt con
#   map_generator.gd; "navedex_<torreta>" si falta), "slot": su casilla de torreta (MAP_SLOT si falta),
#   "view": dónde queda esa casilla en la vitrina, en fracción del ancho y del alto (centrada si falta), y
#   "zoom": el aumento (TURRET_ZOOM si falta).
# - Las naves van por los caminos del mapa como en una oleada: entran donde cada camino entra en la
#   vitrina y salen por otro borde o mueren. "enemy" (archivo de resources/enemy_data/; sin él no sale
#   ninguna), "speed" (px/s; despacio para que el Rail, que gira a 45°/s, llegue a apuntar), "health"
#   (multiplicador de vida), "interval" (segundos entre salidas; sale una por camino), "group" (naves por
#   salida, en fila a SHIP_GAP px) y "max" (naves en la vitrina como mucho).
# - "helpers": torretas de alrededor (archivo de resources/turret_data/ y su casilla del mapa).
# Solo para la vitrina: no cambia el balance.
const SCENES: Dictionary[String, Dictionary] = {
	# Pasillo vertical a su derecha (navedex.txt): lo básico, un disparo tras otro, a grupos de tres naves
	# con pausa entre grupo y grupo.
	"turret": {"map": "navedex", "slot": Vector2i(6, 8), "view": Vector2(0.3, 0.5),
		"enemy": "dart_rojo", "speed": 25.0, "health": 4.0, "interval": 6.0, "group": 3},
	# Pasillo vertical a su derecha: Acorazados lentos y duros seguidos, así que no le falta objetivo,
	# acelera hasta el tope, se calienta y para.
	"minigun": {"map": "navedex", "slot": Vector2i(6, 8), "view": Vector2(0.3, 0.5),
		"enemy": "acorazado", "speed": 20.0, "health": 3.0, "interval": 2.5},
	# Entre dos caminos, uno a cada lado a 3 casillas, dentro de su onda: Darts rápidos que no mueren
	# entran corriendo por arriba y por abajo y frenan al pasar junto a ella.
	"cryo": {"enemy": "dart_rojo", "speed": 60.0, "health": 100.0, "interval": 1.6},
	# Pasillo vertical a su derecha: grupos de dos con pausa entre grupo y grupo, y la explosión alcanza a
	# la de al lado.
	"rocket_launcher": {"map": "navedex", "slot": Vector2i(6, 8), "view": Vector2(0.3, 0.5),
		"enemy": "nave_normal", "speed": 20.0, "health": 1.0, "interval": 7.0, "group": 2},
	# Un camino en zigzag a su alrededor: oleadas de cuatro naves, y la cadena salta de una a otra.
	"tesla": {"enemy": "nave_normal", "speed": 25.0, "health": 1.0, "interval": 6.0, "group": 4},
	# Al final de un tramo recto que viene hacia ella: el haz atraviesa la fila entera.
	"rail": {"slot": Vector2i(6, 8), "view": Vector2(0.3, 0.5),
		"enemy": "nave_normal", "speed": 25.0, "health": 1.0, "interval": 5.0, "group": 4},
	# El camino le pasa por encima en arco, siempre a su alcance: un Acorazado lento cada vez, al que el haz
	# no suelta y sube de nivel hasta romperlo.
	"disintegrator": {"enemy": "acorazado", "speed": 15.0, "health": 1.0, "interval": 1.5, "max": 1},
	# Entre dos caminos que cruzan su anillo, uno 2 casillas por encima (pasa también por el hueco de
	# dentro) y otro 3 por debajo; algo por encima del centro para que se vean los dos. Naves agresivas
	# lentas y espaciadas, para que dé tiempo a cargar y se vean las cargas girar y chocar.
	"orbiter": {"view": Vector2(0.5, 0.43), "enemy": "nave_agresiva", "speed": 20.0, "health": 1.0, "interval": 7.0},
	# Un Lanzacohetes a un lado y una Tesla al otro, separados, dentro de su aura, y un camino por debajo:
	# la onda los hace brillar, la explosión del cañón es más grande y la cadena salta a más naves (el aura
	# se recorta por arriba y por abajo).
	"amplifier": {"slot": Vector2i(22, 9),
		"enemy": "nave_normal", "speed": 25.0, "health": 2.0, "interval": 3.0,
		"helpers": {"rocket_launcher": Vector2i(16, 9), "tesla": Vector2i(28, 9)}},
	# Junto a la estación espacial y sin naves: no ataca, con la oleada en curso genera dinero.
	"miner": {},
}
# Separación de las naves de un grupo, como en una oleada (px).
const SHIP_GAP: float = 26.0
# Nave secundaria de la Mender (a quien cura).
const COMPANION_DATA: EnemyData = preload("res://resources/enemy_data/dart_rojo.tres")
# Margen del camino al borde de la vitrina (píxeles del juego; deja sitio a la barra de vida).
const PATH_MARGIN: float = 14.0
# Torreta: dónde va en la vitrina (fracción del ancho y del alto) y su casilla en los mapas navedex_*.txt.
const TURRET_VIEW: Vector2 = Vector2(0.5, 0.5)
const MAP_SLOT: Vector2i = Vector2i(14, 8)
const TILE_SIZE: int = 16
# Naves: su trozo de mapa, la altura del centro de su pasillo en él (px), lo que el camino se sale de la
# vitrina por cada lado (para que la nave no aparezca de golpe) y dónde empieza, en fracción del camino.
const SHIP_MAP: String = "navedex_ships"
const SHIP_LANE: Vector2 = Vector2(224.0, 136.0)
const SHIP_OFFSCREEN: float = 28.0
const SHIP_START: float = 0.35
# Las naves sin habilidad (ni jefes) pasan en grupo, una detrás de otra a SHIP_GROUP_GAP px.
const SHIP_GROUP: int = 3
const SHIP_GROUP_GAP: float = 44.0
# Shell y Damper: golpe de prueba (más fuerte que el tope de la Damper), cada cuánto lo reciben, la altura
# sobre la nave de la cuenta de lo que queda y la vida bajo la que se rellenan.
const ARMOR_TEST_HIT: float = 12.0
const CAP_TEST_HIT: float = 60.0
const HIT_INTERVAL: float = 0.8
const HIT_TEXT_OFFSET: Vector2 = Vector2(0.0, -16.0)
const HIT_TEXT_COLOR: Color = Color("#ecb23c")
const HIT_REFILL_BELOW: float = 0.4
# Payload: las torretas que apaga al explotar, respecto al centro de la vitrina (sin oleada: no disparan).
const EMP_TURRET: TurretData = preload("res://resources/turret_data/turret.tres")
const EMP_TURRET_OFFSETS: Array[Vector2] = [Vector2(-40.0, 40.0), Vector2(40.0, -40.0)]
# Nave secundaria de la Mender: distancia por delante en el camino, opacidad y vida que le falta.
const COMPANION_GAP: float = 34.0
const COMPANION_ALPHA: float = 0.45
const COMPANION_DAMAGE: float = 0.6
# La Mender se rellena con menos de esta fracción de su vida.
const MENDER_REFILL_BELOW: float = 0.3
# Specter: segundos que se queda destapada, menos que en partida para que se la vea volver a camuflarse.
const SHOWCASE_REVEAL_TIME: float = 1.2
# Divisora: separación a lo largo del camino entre sus trozos, para que no se tapen unos a otros.
const SPLIT_STAGGER: float = 20.0
# Divisora y Payload: segundos partida o desaparecida antes de volver a entrar.
const SPLIT_PARTS_TIME: float = 2.5
const PAYLOAD_GONE_TIME: float = 3.5

var _data: InspectableData
var _known: bool = true
var _viewport: SubViewport
# Aumento del mini nivel en uso (SHIP_ZOOM o TURRET_ZOOM).
var _zoom: float = SHIP_ZOOM
var _border: Control
# Todo lo del mini nivel cuelga de aquí; se rehace al cambiar de dato o de tamaño.
var _level: Node2D
var _path: Path2D
# Naves: avance en el camino donde aparecen.
var _start: float = 0.0
# Torretas: naves en la vitrina, caminos del mapa con el avance donde entran en la vitrina, y rectángulo
# de la vitrina con margen (las que salen de él se quitan).
var _ships: Array = []
var _path_starts: Dictionary[Path2D, float] = {}
var _view: Rect2
var _turret_parent: BuildManager
var _ship: Enemy
var _companion: Enemy
var _parts: Array[Enemy] = []
# Divisora y Payload: lo que falta para que vuelvan a entrar.
var _return_timer: float = 0.0
# Avance en el camino que cae en el centro de la vitrina, y el de la nave en el frame anterior.
var _middle: float = 0.0
var _last_progress: float = 0.0
var _hit_timer: float = 0.0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# El SubViewport dibuja a la resolución final de pantalla (tamaño en pantalla, no en píxeles del juego)
	# y el aumento se hace con la transformación del canvas, no ampliando la imagen: así lo que gira
	# (las torretas) se dibuja nítido, como en partida.
	_viewport = SubViewport.new()
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_viewport)
	var view: TextureRect = TextureRect.new()
	view.texture = _viewport.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(view)
	resized.connect(_rebuild)
	get_viewport().size_changed.connect(_rebuild)
	_border = Control.new()
	_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	_border.draw.connect(_draw_border)
	add_child(_border)

# Con la Navedex cerrada el mini nivel se para (y no suena).
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and _viewport != null:
		_viewport.process_mode = Node.PROCESS_MODE_INHERIT if is_visible_in_tree() else Node.PROCESS_MODE_DISABLED
		if is_visible_in_tree():
			_rebuild()

## Enseña la escena de `data`; `known` en falso deja la nave en silueta y sin habilidad, o la torreta con candado.
func show_data(data: InspectableData, known: bool) -> void:
	_data = data
	_known = known
	_zoom = SHIP_ZOOM if data is EnemyData else SCENES.get(_turret_base(data as TurretData), {}).get("zoom", TURRET_ZOOM)
	_rebuild()

func _rebuild() -> void:
	if _level != null:
		_level.queue_free()
	_level = null
	_ship = null
	_companion = null
	_parts.clear()
	_return_timer = 0.0
	_ships.clear()
	_path_starts.clear()
	# Píxeles de pantalla por píxel de la vitrina: el escalado de la ventana (stretch canvas_items, que
	# get_screen_transform no cuenta) por lo que amplíen los padres.
	var pixel_scale: float = maxf(roundf((get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale().x), 1.0)
	_viewport.size = Vector2i((size * pixel_scale).round())
	_viewport.canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE * pixel_scale * _zoom)
	var world: Vector2 = (size / _zoom).floor()
	if _data == null or world.x < 2.0 * PATH_MARGIN or world.y < 2.0 * PATH_MARGIN:
		return
	_level = Node2D.new()
	_viewport.add_child(_level)
	var turret: TurretData = _data as TurretData
	if turret != null:
		_build_turret(turret, world)
		return
	_build_lane(world)
	_build_ship(_data as EnemyData)

# --- Torreta ------------------------------------------------------------------------------

# El trozo de mapa, colocado para que la casilla de la torreta caiga donde dice la escena (el resto se
# recorta por los bordes). Las naves van por sus caminos (Paths) y entran donde cada camino entra en la
# vitrina, para no esperar a que lleguen desde el borde del mapa.
func _build_map(base: String, scene: Dictionary, world: Vector2) -> Vector2:
	var turret_position: Vector2 = (world * (scene.get("view", TURRET_VIEW) as Vector2)).round()
	var slot: Vector2i = scene.get("slot", MAP_SLOT)
	var map: Node2D = _add_map(scene.get("map", "navedex_" + base), turret_position - (Vector2(slot) + Vector2(0.5, 0.5)) * TILE_SIZE)
	_view = Rect2(Vector2.ZERO, world).grow(PATH_MARGIN)
	for path: Path2D in map.get_node("Paths").get_children():
		_path_starts[path] = 0.0
		for point: Vector2 in path.curve.get_baked_points():
			if _view.has_point(point + map.position):
				_path_starts[path] = path.curve.get_closest_offset(point)
				break
	return turret_position

func _build_turret(data: TurretData, world: Vector2) -> void:
	var base: String = _turret_base(data)
	var scene: Dictionary = SCENES.get(base, {})
	var turret_position: Vector2 = _build_map(base, scene, world)
	if not _known:
		# En su casilla, el candado de la tienda; sin torreta, ayudantes ni naves.
		var lock: Sprite2D = Sprite2D.new()
		lock.texture = TurretButton.get_locked_texture(LOCK_SIZE)
		lock.position = turret_position
		_level.add_child(lock)
		return
	_add_turret_parent(true)
	_add_turret(data, turret_position)
	var helpers: Dictionary = scene.get("helpers", {})
	var slot: Vector2i = scene.get("slot", MAP_SLOT)
	for file: String in helpers:
		var helper: Turret = _add_turret(load(Navedex.TURRET_DIR + file + ".tres") as TurretData, turret_position + Vector2((helpers[file] as Vector2i) - slot) * TILE_SIZE)
		# Sin Grid que calcule el aura: dentro de la del Amplificador desde el principio.
		if data.is_amplifier():
			helper.set_amplification(data.amplifier_level)
	if scene.has("enemy"):
		var timer: Timer = Timer.new()
		timer.wait_time = scene["interval"]
		timer.autostart = true
		timer.timeout.connect(_spawn_group.bind(scene))
		_level.add_child(timer)
		_spawn_group(scene)

# Como en partida, las torretas cuelgan de un BuildManager (la excavadora lee de él el estado del nivel).
# Sin oleada en curso no disparan.
func _add_turret_parent(wave_in_progress: bool) -> void:
	var state: LevelState = LevelState.new()
	state.wave_in_progress = wave_in_progress
	_level.add_child(state)
	_turret_parent = BuildManager.new()
	_turret_parent.state = state
	_level.add_child(_turret_parent)
	_turret_parent.stop_building()

func _add_turret(data: TurretData, at: Vector2) -> Turret:
	var node: Turret = TURRET_SCENE.instantiate()
	node.data = data
	node.position = at
	_turret_parent.add_child(node)
	return node

# Archivo de la torreta base (el de una mejora es el de su base + "_fusion" o "_level3").
func _turret_base(data: TurretData) -> String:
	return data.resource_path.get_file().get_basename().trim_suffix("_fusion").trim_suffix("_level3")

# Saca por cada camino un grupo de naves en fila, por donde entra en la vitrina, si caben.
func _spawn_group(scene: Dictionary) -> void:
	_ships = _ships.filter(func(ship: Variant) -> bool: return is_instance_valid(ship))
	var group: int = scene.get("group", 1)
	var enemy_data: EnemyData = load(Navedex.ENEMY_DIR + scene["enemy"] + ".tres") as EnemyData
	for path: Path2D in _path_starts:
		if _ships.size() + group > scene.get("max", 99):
			return
		for i: int in group:
			var ship: Enemy = _spawn(enemy_data, maxf(_path_starts[path] - i * SHIP_GAP, 0.0), scene["health"], path)
			ship.loop = false
			ship.speed = scene["speed"]
			_ships.append(ship)

# El mapa `map_name` colocado en `at`.
func _add_map(map_name: String, at: Vector2) -> Node2D:
	var map: Node2D = (load("res://scenes/maps/%sMap.tscn" % map_name.to_pascal_case()) as PackedScene).instantiate()
	map.position = at
	_level.add_child(map)
	# El fondo cubre todo el área, así que se coloca en el origen de la vitrina y no del mapa.
	(map.get_node("Background") as Node2D).position = -at
	return map

# --- Nave ---------------------------------------------------------------------------------

# El mapa de las naves, con su pasillo a media altura de la vitrina, y el camino recto que lo cruza.
func _build_lane(world: Vector2) -> void:
	var middle: Vector2 = (world / 2.0).round()
	_add_map(SHIP_MAP, middle - SHIP_LANE)
	_path = Path2D.new()
	_path.curve = Curve2D.new()
	_path.curve.add_point(Vector2(-SHIP_OFFSCREEN, middle.y))
	_path.curve.add_point(Vector2(world.x + SHIP_OFFSCREEN, middle.y))
	_level.add_child(_path)
	_start = roundf((world.x + 2.0 * SHIP_OFFSCREEN) * SHIP_START)
	_middle = SHIP_OFFSCREEN + middle.x
	if _known and (_data as EnemyData).emp_radius > 0.0:
		_add_turret_parent(false)
		for offset: Vector2 in EMP_TURRET_OFFSETS:
			_add_turret(EMP_TURRET, middle + offset)

func _build_ship(data: EnemyData) -> void:
	if not _known:
		# Silueta: la misma nave sin habilidades, en negro.
		data = data.duplicate() as EnemyData
		data.heal_rate = 0.0
		data.reveal_time = 0.0
		data.emp_radius = 0.0
		# El duplicado comparte el array con el original: se cambia por una copia vacía.
		data.split_into = data.split_into.duplicate()
		data.split_into.clear()
	elif data.reveal_time > 0.0:
		data = data.duplicate() as EnemyData
		data.reveal_time = SHOWCASE_REVEAL_TIME
	_ship = _spawn(data, _start, 1.0)
	var group: Array[Enemy] = [_ship]
	var original: EnemyData = _data as EnemyData
	if original.get_ability().is_empty() and not original.is_boss:
		for i: int in range(1, SHIP_GROUP):
			group.append(_spawn(data, _start - i * SHIP_GROUP_GAP, 1.0))
	if not _known:
		for ship: Enemy in group:
			ship.sprite.modulate = Color.BLACK
		return
	if data.heal_rate > 0.0:
		_companion = _spawn(COMPANION_DATA, _start + COMPANION_GAP, 1.0)
		_companion.speed = _ship.speed
		_companion.modulate.a = COMPANION_ALPHA
		_hurt_companion()
	_last_progress = _start
	_hit_timer = HIT_INTERVAL
	# La Divisora y la Payload entran por la izquierda y hacen lo suyo al llegar al centro.
	if data.emp_radius > 0.0 or not data.split_into.is_empty():
		_ship.progress = 0.0
		_last_progress = 0.0

func _process(delta: float) -> void:
	if _level == null or not is_visible_in_tree():
		return
	# Torretas: la nave que sale de la vitrina se quita (el resto del camino no se ve).
	for ship: Variant in _ships:
		if is_instance_valid(ship) and (ship as Enemy).progress > _path_starts.get((ship as Enemy).get_parent(), 0.0) + 2.0 * PATH_MARGIN and not _view.has_point((ship as Enemy).global_position):
			(ship as Enemy).queue_free()
	# La secundaria de la Mender vuelve a dañarse cuando la ha curado del todo, y la Mender se rellena
	# antes de vaciarse del todo (en la vitrina no muere).
	if is_instance_valid(_companion) and _companion.hp >= _companion.max_hp:
		_hurt_companion()
		if is_instance_valid(_ship) and _ship.hp < _ship.max_hp * MENDER_REFILL_BELOW:
			_ship.set_health(_ship.max_hp)
			_ship.spawn_in()
	if not _known or not _data is EnemyData:
		return
	var data: EnemyData = _data as EnemyData
	if data.emp_radius > 0.0 or not data.split_into.is_empty():
		_cycle_burst(data, delta)
	elif is_instance_valid(_ship):
		if data.reveal_time > 0.0:
			# Camuflada al entrar; el golpe del centro la destapa.
			if _reached_middle():
				_ship.take_damage(1.0)
				_ship.flash()
		elif data.armor > 0.0 or data.max_hit > 0.0:
			_test_hits(data, delta)

# true en el frame en que la nave cruza el centro de la vitrina.
func _reached_middle() -> bool:
	var reached: bool = _last_progress < _middle and _ship.progress >= _middle
	_last_progress = _ship.progress
	return reached

# Shell y Damper: un golpe cada poco mientras está a la vista, con la cuenta de lo que de verdad le quita.
func _test_hits(data: EnemyData, delta: float) -> void:
	_hit_timer -= delta
	if _hit_timer > 0.0 or absf(_ship.progress - _middle) > _middle - SHIP_OFFSCREEN:
		return
	_hit_timer = HIT_INTERVAL
	var hit: float = CAP_TEST_HIT if data.max_hit > 0.0 else ARMOR_TEST_HIT
	if _ship.hp < _ship.max_hp * HIT_REFILL_BELOW:
		_ship.set_health(_ship.max_hp)
	var before: float = _ship.hp
	_ship.take_damage(hit)
	_ship.flash()
	var text: String = "%s > %s" % [UiFormat.number(hit), UiFormat.number(before - _ship.hp)]
	FloatingText.spawn(_path, _ship.global_position + HIT_TEXT_OFFSET, text, FloatingText.DURATION, HIT_TEXT_COLOR)

# Divisora y Payload: al llegar al centro se parte o explota como al morir (sin botín ni texto), y pasado
# un rato vuelve a entrar por la izquierda.
func _cycle_burst(data: EnemyData, delta: float) -> void:
	if _return_timer <= 0.0:
		if is_instance_valid(_ship) and _reached_middle():
			if data.emp_radius > 0.0:
				_ship.destroy()
				_return_timer = PAYLOAD_GONE_TIME
			else:
				_split(_ship)
				_return_timer = SPLIT_PARTS_TIME
		return
	_return_timer -= delta
	if _return_timer > 0.0:
		return
	for part: Enemy in _parts:
		part.queue_free()
	_parts.clear()
	_ship = _spawn(data, 0.0, 1.0)
	_ship.spawn_in()
	_last_progress = 0.0

# Le quita vida sin golpe (sin destello ni número de daño), para que la Mender tenga a quién curar.
func _hurt_companion() -> void:
	_companion.set_health(_companion.max_hp * (1.0 - COMPANION_DAMAGE))

# Se parte como en Spawner._crack y Spawner._split: frame agrietado con destello y los trozos
# despedidos de lado que vuelven al camino.
func _split(whole: Enemy) -> void:
	var data: EnemyData = whole.data
	var progress: float = whole.progress
	var crack: AnimatedSprite2D = AnimatedSprite2D.new()
	crack.sprite_frames = whole.sprite.sprite_frames
	crack.animation = &"crack" if crack.sprite_frames.has_animation(&"crack") else whole.sprite.animation
	crack.position = whole.position
	crack.rotation = whole.sprite.rotation
	_path.add_child(crack)
	var sprite_rotation: float = whole.sprite.rotation
	whole.queue_free()
	var tween: Tween = crack.create_tween()
	tween.tween_property(crack, "modulate", Color.WHITE, Spawner.CRACK_TIME).from(Enemy.SLOW_FLASH)
	tween.tween_callback(func() -> void:
		var side: Vector2 = Vector2.RIGHT.rotated(sprite_rotation)
		var count: int = data.split_into.size()
		for i: int in count:
			var piece: Enemy = _spawn(data.split_into[i], progress + (i - (count - 1) / 2.0) * SPLIT_STAGGER, 1.0)
			var offset: Vector2 = side * (i - (count - 1) / 2.0)
			piece.sprite.rotation = sprite_rotation
			piece.flash()
			var push: Tween = piece.create_tween()
			push.tween_property(piece.sprite, "position", offset * (Spawner.SPLIT_GAP + Spawner.SPLIT_PUSH), Spawner.SPLIT_PUSH_TIME).from(offset * Spawner.SPLIT_GAP)
			push.tween_property(piece.sprite, "position", Vector2.ZERO, Spawner.SPLIT_RETURN_TIME).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
			_parts.append(piece))
	tween.tween_callback(crack.queue_free)

# Un Enemy en `path` (por defecto el pasillo de las naves), que al acabarlo vuelve a empezar.
func _spawn(data: EnemyData, progress: float, health: float, path: Path2D = null) -> Enemy:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	(path if path != null else _path).add_child(enemy)
	enemy.loop = true
	# El avance antes de setup(), para que su primer giro salga del camino y no de un salto (como en Spawner).
	enemy.progress = progress
	enemy.setup(data, health)
	return enemy

# --- Dibujo -------------------------------------------------------------------------------

# Borde cian y escuadras por encima del mini nivel.
func _draw_border() -> void:
	OfficePaint.brackets(_border, Rect2i(Vector2i(4, 4), Vector2i(size) - Vector2i(8, 8)), OfficePaint.CYAN_DARK)
	_border.draw_rect(Rect2(Vector2.ZERO, size), OfficePaint.CYAN_DARK, false, 1.0)
