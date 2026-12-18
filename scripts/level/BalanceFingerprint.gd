extends RefCounted
class_name BalanceFingerprint
## Huella del balance: un código corto que cambia solo al cambiar los números de torretas, naves, niveles o
## poderes. Sale de los datos ya cargados y no de los archivos, que al exportar cambian de formato: así es la
## misma en el editor y en el .exe.

const LENGTH: int = 8
# Campos que no cambian el balance: la ficha del radar y el tamaño o el giro de los dibujos.
const IGNORED: Array[String] = [
	"radar_distance", "radar_bearing", "radar_ship", "distance_mkm", "threat",
	"sprite_scale", "impact_scale", "wave_scale", "rotation_offset", "rotate_sprite",
]

static var _cached: String = ""

static func get_code() -> String:
	if _cached == "":
		var fingerprint: BalanceFingerprint = BalanceFingerprint.new()
		fingerprint._add_game_data()
		_cached = "\n".join(fingerprint._parts).md5_text().left(LENGTH)
	return _cached

var _parts: PackedStringArray = []
var _seen: Dictionary[Resource, bool] = {}
# Campos que cuentan de cada script de datos.
var _fields: Dictionary[Script, PackedStringArray] = {}

func _add_game_data() -> void:
	for turret: TurretData in GameData.turret_order:
		_add(turret)
	_add(WaveData.SPAWN_SPACING)
	_add(GameData.emergency_level)
	for level: LevelData in GameData.levels:
		_add(level)
	_add([Powers.COOLDOWNS, Powers.METEOR_RADIUS, Powers.METEOR_DAMAGE, Powers.FREEZE_FACTOR, Powers.FREEZE_TIME,
			Powers.ORBITAL_TIME, Powers.ORBITAL_DAMAGE, Powers.ORBITAL_HALF_WIDTH, Powers.ORBITAL_HALF_HEIGHT])

# Solo números y lo que los contiene; textos, colores, dibujos y sonidos no cuentan.
func _add(value: Variant) -> void:
	match typeof(value):
		TYPE_BOOL, TYPE_INT:
			_parts.append(str(value))
		TYPE_FLOAT:
			_parts.append("%.5f" % value)
		TYPE_VECTOR2:
			_parts.append("%.5f,%.5f" % [value.x, value.y])
		TYPE_PACKED_VECTOR2_ARRAY:
			for point: Vector2 in value:
				_add(point)
		TYPE_ARRAY:
			_parts.append("[%d" % value.size())
			for item: Variant in value:
				_add(item)
		TYPE_DICTIONARY:
			for key: Variant in value:
				_add(key)
				_add(value[key])
		TYPE_OBJECT:
			if value is Resource:
				_add_resource(value)

func _add_resource(resource: Resource) -> void:
	# El nombre del archivo distingue dos naves o torretas con los mismos números.
	if not resource.resource_path.contains("::"):
		_parts.append(resource.resource_path.get_file().get_basename())
	if _seen.has(resource):
		return
	_seen[resource] = true
	if resource is CircleShape2D:
		_add((resource as CircleShape2D).radius)
	elif resource is RectangleShape2D:
		_add((resource as RectangleShape2D).size)
	elif resource is CapsuleShape2D:
		_add(Vector2((resource as CapsuleShape2D).radius, (resource as CapsuleShape2D).height))
	elif resource is Curve2D:
		for i: int in (resource as Curve2D).point_count:
			_add((resource as Curve2D).get_point_position(i))
			_add((resource as Curve2D).get_point_out(i))
	elif resource is PackedScene:
		_add_map(resource)
	elif resource.get_script() != null and not resource is ExplosionStyle:
		for field: String in _get_fields(resource):
			var value: Variant = resource.get(field)
			if value != null and typeof(value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_VECTOR2, TYPE_ARRAY, TYPE_DICTIONARY, TYPE_OBJECT]:
				_parts.append(field)
				_add(value)

func _get_fields(resource: Resource) -> PackedStringArray:
	var script: Script = resource.get_script()
	if not _fields.has(script):
		var names: PackedStringArray = []
		for property: Dictionary in resource.get_property_list():
			var usage: int = property["usage"]
			if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and usage & PROPERTY_USAGE_STORAGE and property["name"] not in IGNORED:
				names.append(property["name"])
		_fields[script] = names
	return _fields[script]

# Del mapa, los caminos y las casillas (LogicMap), leídos de la escena sin instanciarla.
func _add_map(scene: PackedScene) -> void:
	var state: SceneState = scene.get_state()
	for node: int in state.get_node_count():
		for i: int in state.get_node_property_count(node):
			var property: StringName = state.get_node_property_name(node, i)
			var value: Variant = state.get_node_property_value(node, i)
			if property == &"curve":
				_add(value)
			elif property == &"tile_map_data" and state.get_node_name(node) == &"LogicMap":
				_parts.append(Marshalls.raw_to_base64(value))
