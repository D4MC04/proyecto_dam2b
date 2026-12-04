class_name GameSpeed
## Velocidad del juego (×1, ×2, ×4). El combate (naves, torretas, balas y oleadas) va en pasos de física y
## cada paso es siempre 1/60 s de juego: al acelerar no se alargan los pasos, se hacen más por segundo. Así el
## mismo setup da el mismo resultado a cualquier velocidad y con cualquier fps.

const STEPS_PER_SECOND: int = 60

## Única forma de cambiar Engine.time_scale. Por debajo de ×1 (cámara lenta) los pasos se acortan.
static func apply(scale: float) -> void:
	Engine.time_scale = scale
	Engine.physics_ticks_per_second = roundi(STEPS_PER_SECOND * maxf(scale, 1.0))
