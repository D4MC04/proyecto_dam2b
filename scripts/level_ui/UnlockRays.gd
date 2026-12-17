extends ColorRect
class_name UnlockRays

# Rayos de luz por fuera de la caja de un aviso de desbloqueo (VictoryScreen): salen de detrás con un
# fogonazo y siguen girando despacio mientras se ve. Los pinta unlock_rays.gdshader; aquí se lleva el tiempo
# y se le dice dónde está la caja. Tapa el área de juego, debajo del marco, y no recibe el ratón.

# Segundos que tardan los rayos en salir del todo y en apagarse el fogonazo.
const GROW_TIME: float = 0.45
const FLASH_TIME: float = 0.7
# Segundos en que cada rayo llega al sitio del siguiente: ahí el giro vuelve a empezar sin salto.
const TURN_TIME: float = 4.0
# Cuánto blanco lleva el tono claro de los rayos finos.
const LIGHT_MIX: float = 0.65

var _box: OverlayFrame
var _time: float = 0.0

func _ready() -> void:
	stop()

## Saca los rayos desde cero alrededor de `box`, en el color `accent`.
func play(box: OverlayFrame, accent: Color) -> void:
	_box = box
	_time = 0.0
	_set_parameter(&"accent_color", accent)
	_set_parameter(&"light_color", accent.lerp(Color.WHITE, LIGHT_MIX))
	# El borde exterior del marco (su brillo) recorta 1 px más que `corner_clip`.
	_set_parameter(&"clip", float(box.corner_clip + 1))
	_update()
	visible = true
	set_process(true)

func stop() -> void:
	visible = false
	set_process(false)

func _process(delta: float) -> void:
	_time += delta
	_update()

func _update() -> void:
	# La caja se mide en cada fotograma: cambia de tamaño al pasar de página.
	var box_position: Vector2 = (_box.global_position - global_position).round()
	_set_parameter(&"rect_size", size)
	_set_parameter(&"box", Vector4(box_position.x, box_position.y, _box.size.x, _box.size.y))
	_set_parameter(&"turn", fmod(_time, TURN_TIME) / TURN_TIME)
	_set_parameter(&"grow", 1.0 - pow(1.0 - minf(_time / GROW_TIME, 1.0), 3.0))
	_set_parameter(&"flash", 1.0 - minf(_time / FLASH_TIME, 1.0))

func _set_parameter(parameter: StringName, value: Variant) -> void:
	(material as ShaderMaterial).set_shader_parameter(parameter, value)
