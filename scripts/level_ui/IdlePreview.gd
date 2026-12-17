extends Control
class_name IdlePreview
## Torreta o nave en su animación de reposo, en bucle, centrada en el Control: las capas de
## `InspectableData.get_inspect_frames()` (base y cañón encima en las torretas; la nave con su motor).
## Es la forma de enseñar una torreta o una nave fuera del mapa: nunca un frame suelto.
## Las funciones estáticas sirven también para AnimatedSprite2D sueltos (TurretButton, VictoryScreen...).

## Animaciones de reposo, por orden de preferencia: torretas (`default` o, si no lo tienen, `spin`) y naves (`up`).
const IDLE_ANIMATIONS: Array[StringName] = [&"default", &"spin", &"up"]

## Escala entera de los sprites (×1, ×2...).
@export var scale_factor: int = 1:
	set(value):
		scale_factor = maxi(1, value)
		_layout()

var _sprites: Array[AnimatedSprite2D] = []
# Las capas van en un grupo para que, al apagarse o fundirse, se transparenten como una sola imagen.
var _group: OpacityGroup
# Imagen fija si no hay animación (algo inspeccionable que solo tiene icono).
var _fallback: Texture2D
# Lo que pintan las capas, medido desde su centro común (los frames pueden traer filas vacías).
var _drawn: Rect2

## Animación de reposo de unos frames; vacía si no hay.
static func idle_animation(frames: SpriteFrames) -> StringName:
	if frames == null:
		return &""
	for animation: StringName in IDLE_ANIMATIONS:
		if frames.has_animation(animation) and frames.get_frame_count(animation) > 0:
			return animation
	return &""

## Pone `sprite` en su reposo en bucle; sin reposo se queda en el primer frame.
static func play_idle(sprite: AnimatedSprite2D) -> void:
	var animation: StringName = idle_animation(sprite.sprite_frames)
	if animation == &"":
		sprite.stop()
		sprite.frame = 0
		return
	sprite.play(animation)

## Tamaño del primer frame del reposo de `frames` (cero si no hay).
static func idle_size(frames: SpriteFrames) -> Vector2:
	var animation: StringName = idle_animation(frames)
	if animation == &"":
		return Vector2.ZERO
	return frames.get_frame_texture(animation, 0).get_size()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)

## Enseña las capas `layers` (de abajo arriba) en reposo; sin capas, `fallback` quieto.
func show_frames(layers: Array[SpriteFrames], fallback: Texture2D = null) -> void:
	for sprite: AnimatedSprite2D in _sprites:
		sprite.queue_free()
	_sprites.clear()
	_fallback = fallback if layers.is_empty() else null
	if _group == null:
		_group = OpacityGroup.new()
		add_child(_group)
	for frames: SpriteFrames in layers:
		var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
		sprite.sprite_frames = frames
		_group.add_child(sprite)
		_sprites.append(sprite)
		play_idle(sprite)
	_drawn = _measure_drawn()
	_layout()
	queue_redraw()

## Tamaño más grande de las capas, ya escalado.
func get_content_size() -> Vector2:
	var content: Vector2 = Vector2.ZERO
	for sprite: AnimatedSprite2D in _sprites:
		content = content.max(idle_size(sprite.sprite_frames))
	return content * scale_factor

# Todas las capas centradas en el mismo punto, como en el mapa (Turret), y en píxeles enteros:
# se colocan por la esquina para que un sprite de lado impar no quede a medio píxel. Si lo que pintan es más
# alto que el Control (la Minigun pesada asoma por arriba), se centran por el dibujo y no por el frame.
func _layout() -> void:
	var shift: Vector2 = Vector2.ZERO
	if _drawn.size.y * scale_factor > size.y:
		shift.y = -roundf(_drawn.get_center().y * scale_factor)
	for sprite: AnimatedSprite2D in _sprites:
		sprite.centered = false
		sprite.scale = Vector2.ONE * scale_factor
		sprite.position = ((size - idle_size(sprite.sprite_frames) * scale_factor) / 2.0).floor() + shift

func _draw() -> void:
	if _fallback != null:
		draw_texture(_fallback, ((size - _fallback.get_size()) / 2.0).floor())

func _measure_drawn() -> Rect2:
	var drawn: Rect2 = Rect2()
	for sprite: AnimatedSprite2D in _sprites:
		var animation: StringName = idle_animation(sprite.sprite_frames)
		if animation == &"":
			continue
		var image: Image = sprite.sprite_frames.get_frame_texture(animation, 0).get_image()
		if image.is_compressed():
			image.decompress()
		var used: Rect2 = Rect2(image.get_used_rect())
		used.position -= Vector2(image.get_size()) / 2.0
		drawn = used if drawn.size == Vector2.ZERO else drawn.merge(used)
	return drawn
