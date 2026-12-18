extends Area2D
class_name Bullet

# Distancia (px) entre bocanadas de humo (BulletData.smoke_frames) y lo que quedan por detrás de la bala.
const SMOKE_STEP: float = 6.0
const SMOKE_BACK: float = 14.0
# Segundos que vuela como mucho.
const LIFE_TIME: float = 5.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var data: BulletData
# Torreta que la disparó (para apuntarle el daño y las bajas).
var source: Turret
# El de su torreta, para apuntarle el daño aunque ya no exista (ver DamageRecord).
var damage_record: DamageRecord
var target: Enemy
var direction: Vector2
# Enemigos ya golpeados (con perforación no se daña dos veces al mismo).
var _hit: Array[Enemy] = []
# Enemigos que ha tocado en el último paso de física, sin golpear todavía (ver _resolve_hits).
var _touched: Array[Enemy] = []
var _life_left: float = LIFE_TIME
# Si aplica el frenado de BulletData (en una salva solo la primera bala).
var slows: bool = true
var _smoke_distance: float = 0.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func setup(bullet_data: BulletData, new_target: Enemy) -> void:
	data = bullet_data
	target = new_target
	sprite.sprite_frames = data.sprite_frames
	collision_shape.shape = data.collision_shape
	sprite.play()
	if data.sprite_scale > 0:
		# Solo el sprite: la colisión no crece con el efecto visual.
		sprite.scale = Vector2.ONE * data.sprite_scale
	else:
		var frame_width: int = sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_width()
		scale = Vector2.ONE * (8.0 / frame_width)
	sprite.rotation_degrees = data.rotation_offset
	if data.trail_frames:
		_add_trail()
	_aim()
	# Recién colocada en la boca del cañón.
	reset_physics_interpolation()

# Estela pegada a la cola de la bala; como hija del sprite hereda su giro y su escala.
func _add_trail() -> void:
	var trail: AnimatedSprite2D = AnimatedSprite2D.new()
	trail.sprite_frames = data.trail_frames
	trail.show_behind_parent = true
	var back: Vector2 = Vector2.LEFT.rotated(-sprite.rotation)
	var sizes: Vector2 = sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_size() \
			+ data.trail_frames.get_frame_texture(&"default", 0).get_size()
	trail.position = back * absf(back.dot(sizes)) / 2
	sprite.add_child(trail)
	trail.play()

func _aim() -> void:
	direction = (target.global_position - global_position).normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	_resolve_hits()
	_life_left -= delta
	if _life_left <= 0.0:
		queue_free()
	if is_queued_for_deletion():
		return
	if is_instance_valid(target):
		_aim()
	global_position += direction * data.speed * delta
	if data.smoke_frames:
		_smoke_distance += data.speed * delta
		if _smoke_distance >= SMOKE_STEP:
			_smoke_distance -= SMOKE_STEP
			Effect.spawn(get_parent(), data.smoke_frames, global_position - direction * SMOKE_BACK)

# Frena antes de dañar: si el golpe lo mata, ya no importa.
func _hit_enemy(enemy: Enemy) -> void:
	if slows and data.slow_duration > 0:
		enemy.slow(data.slow_factor, data.slow_duration)
	enemy.take_damage(data.damage, source, false, damage_record)

# El sonido va en un nodo aparte porque la bala se libera al impactar.
func _play_hit_sound() -> void:
	var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	player.stream = data.hit_sound
	player.bus = &"SFX"
	player.finished.connect(player.queue_free)
	get_parent().add_child(player)
	player.global_position = global_position
	player.play()

func _on_area_entered(area: Area2D) -> void:
	var enemy: Node = area.get_parent()
	if enemy is Enemy and not _hit.has(enemy) and not _touched.has(enemy):
		_touched.append(enemy)

# La física avisa de las naves que toca a la vez en cualquier orden: se golpean por orden de salida, y sin
# perforación solo la primera.
func _resolve_hits() -> void:
	if _touched.is_empty():
		return
	var touched: Array = _touched.filter(func(enemy: Variant) -> bool: return is_instance_valid(enemy))
	touched.sort_custom(Enemy.spawned_before)
	_touched.clear()
	for enemy: Enemy in touched:
		if is_queued_for_deletion():
			return
		_hit.append(enemy)
		# Con la torreta amplificada la explosión es más grande (y su impacto también).
		var splash_scale: float = 1.0
		if is_instance_valid(source):
			splash_scale += source.amp_value(AmpEffect.Kind.SPLASH)
		if data.splash_radius > 0:
			# Daño en área: todos los enemigos cerca del impacto, incluido el golpeado.
			for node: Node in get_tree().get_nodes_in_group(&"enemies"):
				var other: Enemy = node as Enemy
				if other != null and other.global_position.distance_to(global_position) <= data.splash_radius * splash_scale:
					_hit_enemy(other)
		else:
			_hit_enemy(enemy as Enemy)
		if data.hit_sound:
			_play_hit_sound()
		if data.explosion and data.splash_radius > 0:
			# Generada al radio real (con el Amplificador incluido): sin escalar el pixel art.
			Effect.spawn(get_parent(), ExplosionCache.get_frames(data.explosion, data.splash_radius * splash_scale), global_position)
		elif data.impact_frames:
			Effect.spawn(get_parent(), data.impact_frames, global_position, data.sprite_scale * splash_scale)
		if _hit.size() > data.pierce:
			queue_free()
		else:
			# Atraviesa: deja de perseguir al objetivo y sigue recta.
			target = null
