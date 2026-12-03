extends Node2D
class_name ArmorSpark
# Chispa gris de un golpe que el blindaje ha parado casi entero: un destello pequeño y unos trazos que
# saltan hacia la torreta que ha disparado. Cuelga de la nave y se libera sola.

const COLORS: Array[Color] = [Color("#d2dceb"), Color("#8c96aa"), Color("#545c6e")]
const CORE_COLOR: Color = Color("#f0f4fa")
const STEP_TIME: float = 0.05
const STEPS: int = 6
const CORE_STEPS: int = 2
# Distancia del centro de la nave a la que salta, y trazos en abanico a cada lado.
const HIT_DISTANCE: float = 9.0
const ANGLES: Array[float] = [-80.0, -50.0, -18.0, 15.0, 47.0, 82.0]

var _direction: Vector2 = Vector2.UP
var _time: float = 0.0

static func spawn(enemy: Enemy, direction: Vector2) -> ArmorSpark:
	var spark: ArmorSpark = ArmorSpark.new()
	spark._direction = direction
	spark.position = (direction * HIT_DISTANCE).round()
	spark.z_index = 1
	enemy.add_child(spark)
	return spark

func _process(delta: float) -> void:
	_time += delta
	if _time >= STEP_TIME * STEPS:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var step: int = int(_time / STEP_TIME)
	if step < CORE_STEPS:
		draw_rect(Rect2(-1, 0, 3, 1), CORE_COLOR)
		draw_rect(Rect2(0, -1, 1, 3), CORE_COLOR)
	var color: Color = COLORS[mini(step / 2, COLORS.size() - 1)]
	var length: int = 3 if step < STEPS / 2 else 2
	for angle: float in ANGLES:
		var ray: Vector2 = _direction.rotated(deg_to_rad(angle))
		for i: int in length:
			draw_rect(Rect2((ray * (2 + step * 2 + i)).round(), Vector2.ONE), color)
