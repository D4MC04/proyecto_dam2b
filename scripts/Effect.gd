extends AnimatedSprite2D
class_name Effect
# Efecto de un solo uso: reproduce su animación (sin loop) y se borra solo al acabar.

const GROUP: StringName = &"effects"
const MAX_EFFECTS: int = 60
# Si el juego va lento (menos de LOW_FPS), el tope baja a esta cantidad para no atascarlo más.
const MAX_EFFECTS_LOW: int = 20
const LOW_FPS: float = 45.0

var _real_time: bool = false

## Cuántos efectos (Effect y HealEffect) puede haber vivos a la vez; los sobrantes se omiten.
static func has_room(tree: SceneTree) -> bool:
	var limit: int = MAX_EFFECTS_LOW if Engine.get_frames_per_second() < LOW_FPS else MAX_EFFECTS
	return tree.get_node_count_in_group(GROUP) < limit

static func spawn(parent: Node, frames: SpriteFrames, pos: Vector2, size: float = 1.0) -> void:
	if not has_room(parent.get_tree()):
		return
	var effect: Effect = Effect.new()
	effect.add_to_group(GROUP)
	effect.sprite_frames = frames
	effect.scale = Vector2.ONE * (size if size > 0 else 1.0)
	parent.add_child(effect)
	effect.global_position = pos
	effect.animation_finished.connect(effect.queue_free)
	effect.play()

## Acaba su animación en tiempo real, sin seguir la velocidad del juego: para que no se quede a medias
## con el juego congelado (ver TutorialHints). Llamarlo otra vez no hace nada.
func finish_in_real_time() -> void:
	if _real_time:
		return
	_real_time = true
	pause()
	var frame_time: float = 1.0 / maxf(sprite_frames.get_animation_speed(animation), 1.0)
	var left: float = 1.0 - frame_progress
	var tween: Tween = create_tween().set_ignore_time_scale()
	for i: int in range(frame, sprite_frames.get_frame_count(animation)):
		tween.tween_callback(set_frame.bind(i))
		tween.tween_interval(sprite_frames.get_frame_duration(animation, i) * frame_time * left)
		left = 1.0
	tween.tween_callback(queue_free)
