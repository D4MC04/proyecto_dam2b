extends CanvasLayer
class_name ScreenWipe

# Transición de entrada al juego desde la pantalla de inicio: un tramado de celdas que tapa la
# pantalla desde un punto con un frente cian (screen_wipe.gdshader) y, tras cambiar de escena, la
# destapa desde el centro. Vive en la raíz del árbol, no en la escena, así que sobrevive al cambio;
# al destapar se libera sola. Bloquea el ratón mientras está.

const SHADER: Shader = preload("res://resources/shaders/screen_wipe.gdshader")
const LAYER: int = 100
# Paso máximo de la animación por fotograma. Los primeros fotogramas de la escena nueva tardan mucho
# (instanciar y dibujar la oficina por primera vez: uno de ~0,27 s y otro de ~0,05 s) y, con el delta
# real, el destapado se comía casi la mitad en esos dos pasos y se veía cortado.
const MAX_STEP: float = 1.0 / 30.0

var _rect: ColorRect
var _material: ShaderMaterial
# Animación en curso: va en pausa y la avanza _process con el paso limitado.
var _tween: Tween = null

func _init() -> void:
	layer = LAYER
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_rect = ColorRect.new()
	_rect.material = _material
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_rect)

func _ready() -> void:
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	if _tween != null and not _tween.custom_step(minf(delta, MAX_STEP)):
		_tween = null

## Tapa la pantalla desde `origin` (píxeles lógicos) hacia fuera.
func cover(origin: Vector2, duration: float) -> void:
	_setup(origin, false)
	await _run(0.0, 1.0, duration)

## Destapa la pantalla desde `origin` hacia fuera y se libera.
func uncover(origin: Vector2, duration: float) -> void:
	_setup(origin, true)
	await _run(1.0, 0.0, duration)
	queue_free()

## Destapa la pantalla (tapada del todo) con un fundido, sin el tramado, y se libera.
func fade_out(duration: float) -> void:
	_material.set_shader_parameter(&"progress", 1.0)
	_material.set_shader_parameter(&"opacity", 1.0)
	var tween: Tween = _start_tween()
	tween.tween_method(func(value: float) -> void: _material.set_shader_parameter(&"opacity", value),
			1.0, 0.0, duration)
	await tween.finished
	queue_free()

func _setup(origin: Vector2, reverse_order: bool) -> void:
	_material.set_shader_parameter(&"rect_size", get_viewport().get_visible_rect().size)
	_material.set_shader_parameter(&"origin", origin)
	_material.set_shader_parameter(&"reverse_order", reverse_order)

func _run(from: float, to: float, duration: float) -> void:
	_material.set_shader_parameter(&"progress", from)
	var tween: Tween = _start_tween()
	tween.tween_method(func(value: float) -> void: _material.set_shader_parameter(&"progress", value),
			from, to, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

# Crea la animación en pausa para que solo la avance _process.
func _start_tween() -> Tween:
	_tween = create_tween()
	_tween.pause()
	return _tween
