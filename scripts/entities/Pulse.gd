extends AnimatedSprite2D
class_name Pulse
# Onda de un solo uso centrada en la torreta: cuando su borde pasa por un enemigo, lo daña y lo ralentiza.

var _turret: Turret
var _data: PulseData
var _last_radius: float = 0.0
# Frame de la onda por el que va el daño. La animación solo se ve: los tiempos salen de la física.
var _frame: int = 0
var _frame_left: float = 0.0

static func spawn(turret: Turret) -> void:
	var pulse: Pulse = Pulse.new()
	pulse._turret = turret
	pulse._data = turret.data.pulse
	pulse.sprite_frames = pulse._data.wave_frames
	pulse.scale = Vector2.ONE * pulse._data.wave_scale
	turret.add_child(pulse)
	# Por debajo de la base y del cañón.
	turret.move_child(pulse, 0)
	pulse.play()
	pulse._hit_ring()
	pulse._frame_left = pulse._frame_time()

func _physics_process(delta: float) -> void:
	_frame_left -= delta
	if _frame_left > 0.0:
		return
	if _frame + 1 >= sprite_frames.get_frame_count(animation):
		queue_free()
		return
	_frame += 1
	_frame_left += _frame_time()
	_hit_ring()

func _frame_time() -> float:
	return sprite_frames.get_frame_duration(animation, _frame) / sprite_frames.get_animation_speed(animation)

# Alcanza a los enemigos que quedan entre el borde anterior y el actual.
func _hit_ring() -> void:
	var radius: float = _data.start_radius + _data.growth * _frame
	var enemies: Array = _turret.enemies_in_range.filter(func(enemy: Variant) -> bool: return is_instance_valid(enemy))
	enemies.sort_custom(Enemy.spawned_before)
	for enemy: Enemy in enemies:
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance <= _last_radius or distance > radius:
			continue
		enemy.take_damage(_data.damage, _turret)
		if enemy.hp > 0:
			if _data.impact_frames:
				Effect.spawn(enemy, _data.impact_frames, enemy.global_position, enemy.effect_scale())
			enemy.slow(_slow_factor(), _data.slow_time, _data.frost_frames)
	_last_radius = radius

# Amplificada frena más, pero sin bajar de AmpEffect.MIN_SLOW_FACTOR (ni subir si ya estaba por debajo).
func _slow_factor() -> float:
	var extra: float = _turret.amp_value(AmpEffect.Kind.SLOW)
	if extra <= 0.0:
		return _data.slow_factor
	return minf(_data.slow_factor, maxf(_data.slow_factor * (1.0 - extra), AmpEffect.MIN_SLOW_FACTOR))
