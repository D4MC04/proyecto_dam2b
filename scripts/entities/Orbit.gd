extends Node2D
class_name Orbit
# Órbita de una torreta (va como hijo suyo): mueve las cargas que genera el emisor por sus anillos
# (OrbitData). Cada carga sale desde el borde del emisor hasta su sitio en su anillo y gira con las
# demás; al tocar a un enemigo le pega solo a él y desaparece. Cada carga nueva va al anillo con menos
# cargas (con empate, al primero, así que se reparten por turnos) y, dentro de él, al hueco más grande.

# Radio desde el que sale la carga (borde del emisor).
const START_RADIUS: float = 6.0

var _turret: Turret
var _data: OrbitData
# Ángulo común de todas las cargas en su elipse; cada una va a su desfase (meta "offset") respecto a él.
var _phase: float = 0.0

func _ready() -> void:
	_turret = get_parent()
	_data = _turret.data.orbit
	# Por encima de torretas y enemigos.
	z_index = 1

## Con todos los anillos llenos el emisor no genera más.
func is_full() -> bool:
	return _live_orbs().size() >= _data.max_orbs()

## Alcance actual: el radio del detector, que crece con el efecto de alcance del Amplificador.
func range_radius() -> float:
	var circle: CircleShape2D = _turret.attack_range_shape.shape as CircleShape2D
	return circle.radius if circle else 0.0

## Lanza una carga hacia el anillo con menos cargas, en el hueco más grande de ese anillo.
func spawn_orb() -> void:
	if is_full():
		return
	var ring: int = _emptiest_ring()
	var orb: AnimatedSprite2D = AnimatedSprite2D.new()
	orb.sprite_frames = _data.orb_frames
	orb.set_meta(&"ring", ring)
	orb.set_meta(&"offset", _free_offset(ring))
	orb.set_meta(&"deploy", 0.0)
	add_child(orb)
	orb.play()
	_place(orb)

func _live_orbs() -> Array[AnimatedSprite2D]:
	var orbs: Array[AnimatedSprite2D] = []
	for orb: Node in get_children():
		if not orb.is_queued_for_deletion():
			orbs.append(orb as AnimatedSprite2D)
	return orbs

# El anillo con menos cargas; con empate, el primero.
func _emptiest_ring() -> int:
	var counts: Array[int] = []
	counts.resize(_data.ring_count)
	counts.fill(0)
	for orb: AnimatedSprite2D in _live_orbs():
		counts[orb.get_meta(&"ring")] += 1
	var best: int = 0
	for ring: int in range(1, _data.ring_count):
		if counts[ring] < counts[best]:
			best = ring
	return best

# Desfase en medio del hueco más grande entre las cargas que ya giran en ese anillo.
func _free_offset(ring: int) -> float:
	var offsets: Array[float] = []
	for orb: AnimatedSprite2D in _live_orbs():
		if orb.get_meta(&"ring") == ring:
			offsets.append(fposmod(orb.get_meta(&"offset"), TAU))
	if offsets.is_empty():
		# La primera de cada anillo sale por su punta de arriba.
		return -PI / 2.0 - _phase if _data.ring_count == 1 else -_phase
	offsets.sort()
	var best_start: float = offsets[-1]
	var best_gap: float = offsets[0] + TAU - offsets[-1]
	for i: int in range(1, offsets.size()):
		var gap: float = offsets[i] - offsets[i - 1]
		if gap > best_gap:
			best_gap = gap
			best_start = offsets[i - 1]
	return best_start + best_gap / 2.0

func _process(delta: float) -> void:
	# Apagada por un EMP, las cargas se quedan quietas.
	if _turret.disabled:
		return
	# Amplificada gira más rápido.
	var speed: float = _data.orbit_speed * _turret.amp_value(AmpEffect.Kind.ORBIT_SPEED, 1.0)
	_phase = fmod(_phase + deg_to_rad(speed) * delta, TAU)
	for orb: AnimatedSprite2D in _live_orbs():
		var deploy: float = minf(orb.get_meta(&"deploy") + delta / _data.deploy_time, 1.0)
		orb.set_meta(&"deploy", deploy)
		_place(orb)

# Los choques van en la física, como los de las balas: si una nave muere en _process, sus restos
# (Debris) se pintan antes de avanzar y se ve su destello blanco del primer frame, que las balas nunca
# enseñan.
func _physics_process(_delta: float) -> void:
	if _turret.disabled:
		return
	for orb: AnimatedSprite2D in _live_orbs():
		if orb.get_meta(&"deploy") >= 1.0:
			_check_hit(orb)

# Sale frenando: del borde del emisor a su punto del anillo mientras gira con las demás.
func _place(orb: AnimatedSprite2D) -> void:
	var target: Vector2 = _data.ring_point(orb.get_meta(&"ring"), _phase + orb.get_meta(&"offset"), range_radius())
	var start: Vector2 = target.normalized() * START_RADIUS
	orb.position = start.lerp(target, ease(orb.get_meta(&"deploy"), 0.4))

# Choca con el primer enemigo que toca (aunque esté camuflado: no apunta, choca) y le pega solo a él.
func _check_hit(orb: AnimatedSprite2D) -> void:
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy: Enemy = node as Enemy
		if enemy != null and enemy.hp > 0 and enemy.global_position.distance_to(orb.global_position) <= _data.hit_radius:
			enemy.take_damage(_data.damage, _turret)
			if _data.impact_frames:
				Effect.spawn(_turret.get_parent(), _data.impact_frames, enemy.global_position, _data.impact_scale)
			orb.queue_free()
			return
