class_name Turret
extends Node2D

## Ha cambiado el nivel de amplificación (ver set_amplification).
signal amplification_changed
## Se ha apagado por un EMP o ha vuelto; si es un Amplificador, Grid recalcula las auras.
signal power_changed
## Han cambiado sus bajas o su daño hecho (ver register_damage).
signal combat_stats_changed

@export var data: TurretData
@export var bullet_scene: PackedScene

# Margen para disparar sin que el cañón esté perfectamente alineado.
const AIM_TOLERANCE: float = deg_to_rad(12.0)
# Cambia de sentido de giro solo si el otro tarda menos de esta fracción del tiempo del actual.
const TURN_SWITCH_RATIO: float = 0.7
# Color de la base y el cañón mientras un pulso EMP la tiene apagada: muy oscuro y azulado.
const DISABLED_TINT: Color = Color(0.22, 0.25, 0.38)
# Destello al volver a encenderse.
const ENABLE_FLASH: Color = Color(3, 3, 3)
const ENABLE_FLASH_TIME: float = 0.3
# Animación al construir o mejorar: la línea de escaneo tarda BUILD_TIME en subir por la torreta y
# BUILD_TRAIL filas de estela salen por arriba antes de acabar.
const BUILD_SHADER: Shader = preload("res://resources/shaders/hologram_build.gdshader")
const BUILD_TIME: float = 0.8
const BUILD_TRAIL: float = 5.0
# Al llegarle la onda de un Amplificador: escaneo ámbar ligero, más corto que el de construir.
const AMP_SCAN_SHADER: Shader = preload("res://resources/shaders/amp_scan.gdshader")
const AMP_SCAN_TIME: float = 0.45
const AMP_SCAN_TRAIL: float = 3.0
# Animación al vender: se encoge soltando chispas.
const SELL_TIME: float = 0.25
const SELL_SPARK_COLOR: Color = Color("#ffe082")
# Fundido al cortar el sonido de disparo cuando la torreta se queda sin objetivo.
const SHOOT_FADE_TIME: float = 0.12
const SHOOT_FADE_DB: float = -40.0
# Sobrecalentamiento: tinte con el calor al máximo y parpadeo (cada OVERHEAT_BLINK s) mientras está parada.
const HEAT_TINT: Color = Color(1.0, 0.3, 0.2)
const OVERHEAT_FLASH: Color = Color(2.5, 0.6, 0.3)
const OVERHEAT_BLINK: float = 0.12
# Con este calor ya dispara a la cadencia máxima; de ahí al sobrecalentamiento sigue a tope.
const FULL_SPEED_HEAT: float = 0.5
# Tubos rotativos (ver TurretData.spin_up_time): segundos en frenar del todo y tope de velocidad de
# la animación "spin" respecto a la de la cadencia base, para que a tope no pase de 60 frames/s.
const SPIN_DOWN_TIME: float = 0.6
const SPIN_MAX_SCALE: float = 5.0
# Minero: frame de "generate" en el que las pepitas caen en las tolvas y sale el dinero.
const MINE_PAYOUT_FRAME: int = 4

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cannon: AnimatedSprite2D = $Cannon
@onready var attack_range_area: Area2D = $RangeDetector
@onready var attack_range_shape: CollisionShape2D = $RangeDetector/CollisionShape2D
@onready var attack_timer: Timer = $Timer

# Bajas y daño hecho por esta torreta (la fusión los hereda).
var kills: int = 0
var damage_dealt: float = 0.0
var enemies_in_range: Array[Enemy] = []
var _shots: int = 0
var _target: Enemy = null
# Giro con turn_speed > 0: sentido elegido (+1, -1 o 0 sin elegir) para el objetivo _turn_target y
# velocidad angular (rad/s) de ese enemigo vista desde la torreta en el último cálculo.
var _turn_direction: int = 0
var _turn_target: Enemy = null
var _enemy_rate: float = 0.0
# Cooldown cumplido, a la espera de que el cañón termine de girar hacia el enemigo.
var _pending_shot: bool = false
# Salva (ver TurretData.salvo_count): balas que faltan por salir y segundos hasta la siguiente.
var _salvo_left: int = 0
var _salvo_wait: float = 0.0
# Sobrecalentamiento (ver TurretData.overheat_shots): calor de 0 a 1, segundos que le quedan parada
# y si base y cañón llevan tinte de calor (para devolverles el blanco una sola vez al enfriarse).
var _heat: float = 0.0
var _overheat_left: float = 0.0
var _heat_tinted: bool = false
var _heat_glow: HeatGlow
# Tubos rotativos: 0 parados, 1 girando lo bastante para disparar.
var _spin: float = 0.0
# Haz de carga (Rail): cooldown cumplido (puede cargar), carga de 0 a 1 y segundos que tarda en llenarse.
var _beam_ready: bool = false
var _beam_charge: float = 0.0
var _beam_charge_time: float = 0.0
# Haz que está saliendo: mientras dura, el cañón no gira.
var _beam: Beam
# Mira de las torretas de haz; solo se ve durante la carga.
var _sight: Line2D
# Sonido de disparo; con poca polifonía, 10 torretas juntas no saturan.
var _shoot_player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
var _shoot_fade: Tween
# Sonido de carga (opcional): suena desde que empieza fire_0 hasta el fire_frame.
var _charge_player: AudioStreamPlayer2D
# Apagada por un pulso EMP (ver disable): no apunta ni dispara.
var disabled: bool = false
# Mientras se ve la transformación de la mejora no apunta ni dispara.
var _transforming: bool = false
var _disable_tween: Tween
## Nivel del mejor Amplificador encendido cuya aura la alcanza (0 = ninguno); lo pone Grid.
var amp_level: int = 0
var _amp_scan: ShaderMaterial
var _amp_scan_tween: Tween
var _sparks: EmpSparks
# Minero: estado del nivel (oleada en curso y dinero) y si ya cumplió su intervalo y espera a acabar
# la vuelta de reposo del cañón para generar.
var _level_state: LevelState
var _mine_pending: bool = false
# Órbita de los proyectiles (solo torretas de órbita, ver TurretData.orbit).
var _orbit: Orbit
# Ratón sobre la torreta: dibuja el alcance.
var _hovered: bool = false
## Seleccionada en el mapa (ver LevelState.sellable_turret): dibuja un borde ámbar en su casilla.
var selected: bool = false:
	set(value):
		selected = value
		_selection_border.visible = value
		_selection_border.queue_redraw()
# Borde de selección, por encima de los sprites.
var _selection_border: Node2D = Node2D.new()

const HOVER_HALF_SIZE: float = 8.0
const SELECTION_COLOR: Color = Color("ecb23c")
# Mitad del lado (px) de la rejilla donde se calcula el contorno; los sprites son de 32x32.
const SELECTION_GRID_HALF: int = 20
static var _image_cache: Dictionary = {}

func _ready() -> void:
	add_to_group(&"turrets")
	_selection_border.z_index = 1
	_selection_border.visible = selected
	_selection_border.draw.connect(_draw_selection_border)
	add_child(_selection_border)
	# Si cambia una opción en plena partida, se vuelve a dibujar el rango.
	Settings.changed.connect(queue_redraw.unbind(1))
	sprite.sprite_frames = data.sprite_frames
	# La base en bucle si tiene reposo animado (la Armilla gira sus anillos en la base).
	IdlePreview.play_idle(sprite)
	cannon.sprite_frames = data.cannon
	set_process(data.cannon != null and not _is_static())
	if data.beam:
		_sight = Beam.make_sight(self)
		for frame: int in data.beam.fire_frame:
			_beam_charge_time += data.cannon.get_frame_duration(&"fire_0", frame) / data.cannon.get_animation_speed(&"fire_0")
		cannon.animation_changed.connect(_on_cannon_frame_changed)
	if _is_static() or data.beam:
		cannon.play()
		cannon.frame_changed.connect(_on_cannon_frame_changed)
		cannon.animation_finished.connect(cannon.play.bind(&"default"))
	_shoot_player.stream = data.shoot_sound
	_shoot_player.bus = &"SFX"
	_shoot_player.max_polyphony = 2
	add_child(_shoot_player)
	if data.charge_sound:
		_charge_player = AudioStreamPlayer2D.new()
		_charge_player.stream = data.charge_sound
		_charge_player.bus = &"SFX"
		add_child(_charge_player)
	if data.is_amplifier():
		# Sin ataque: no apunta ni dispara. El emisor brilla en bucle y se pinta el borde del aura.
		set_process(false)
		attack_timer.stop()
		cannon.play()
		add_child(AmpAura.new())
		return
	if data.is_miner():
		_setup_miner()
		return
	attack_range_shape.shape = data.attack_range
	# El Disintegrator no tiene cadencia (0): el Timer no admite 0 y se queda con la suya.
	if data.attack_cooldown > 0.0:
		attack_timer.wait_time = data.attack_cooldown
	attack_timer.timeout.connect(_on_attack_timeout)
	attack_range_area.area_entered.connect(_on_area_entered)
	attack_range_area.area_exited.connect(_on_area_exited)
	attack_timer.start()
	if data.beam:
		# Nada más construirse ya puede cargar.
		attack_timer.start(BUILD_TIME)
	if _has_spin():
		# Los tubos empiezan parados: la animación corre a la velocidad que marque _update_spin.
		cannon.speed_scale = 0.0
		cannon.play(&"spin")
	if data.focus_beam:
		# El haz continuo no dispara por cooldown: lo lleva su propio nodo.
		attack_timer.stop()
		add_child(FocusBeam.new())
	if data.orbit:
		_orbit = Orbit.new()
		add_child(_orbit)

# Con la opción "mostrar rango" activada, cada torreta dibuja su alcance bajo sus sprites.
# Con la opción apagada, solo la que tiene el ratón encima (esté seleccionada o no).
func _draw() -> void:
	if not (Settings.get_value(&"show_turret_range") or _hovered):
		return
	if data.is_amplifier():
		# El aura, en ámbar.
		AmpAura.draw_circle_aura(self, data.attack_range)
	elif data.orbit and _orbit:
		# Los anillos por los que giran las cargas, que se estiran con el alcance.
		data.orbit.draw_rings(self, _orbit.range_radius(), BuildManager.RANGE_FILL_COLOR, BuildManager.RANGE_BORDER_COLOR)
	elif attack_range_shape.shape:
		# La forma del detector, que crece con el efecto de alcance del Amplificador.
		BuildManager.draw_range_circle(self, attack_range_shape.shape, data.min_range)

# Contorno de 1 px alrededor de la silueta de la base y el cañón (en su frame y giro actuales), por
# fuera de los píxeles opacos y sin antialiasing.
func _draw_selection_border() -> void:
	var size: int = SELECTION_GRID_HALF * 2
	var opaque: PackedByteArray = PackedByteArray()
	opaque.resize(size * size)
	for node: AnimatedSprite2D in [sprite, cannon]:
		if node.sprite_frames == null or not node.sprite_frames.has_animation(node.animation):
			continue
		var texture: Texture2D = node.sprite_frames.get_frame_texture(node.animation, node.frame)
		if texture == null:
			continue
		var image: Image = _opaque_image(texture)
		var texture_size: Vector2 = texture.get_size()
		for y: int in size:
			for x: int in size:
				var local: Vector2 = ((Vector2(x - SELECTION_GRID_HALF, y - SELECTION_GRID_HALF) + Vector2(0.5, 0.5) - node.position).rotated(-node.rotation)) / node.scale
				var texel: Vector2i = Vector2i((local + texture_size * 0.5 - node.offset).floor()) if node.centered else Vector2i((local - node.offset).floor())
				if texel.x >= 0 and texel.y >= 0 and texel.x < image.get_width() and texel.y < image.get_height() and image.get_pixelv(texel).a > 0.5:
					opaque[y * size + x] = 1
	for y: int in size:
		for x: int in size:
			if opaque[y * size + x] == 1:
				continue
			var touches: bool = false
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx: int = x + step.x
				var ny: int = y + step.y
				if nx >= 0 and ny >= 0 and nx < size and ny < size and opaque[ny * size + nx] == 1:
					touches = true
					break
			if touches:
				_selection_border.draw_rect(Rect2(x - SELECTION_GRID_HALF, y - SELECTION_GRID_HALF, 1, 1), SELECTION_COLOR)

# Imagen de la textura, guardada para no pedirla a la GPU en cada redibujado.
static func _opaque_image(texture: Texture2D) -> Image:
	if not _image_cache.has(texture):
		_image_cache[texture] = texture.get_image()
	return _image_cache[texture]

# Con el ratón encima (casilla de 16 px) se ve el alcance aunque la opción esté apagada.
func _physics_process(_delta: float) -> void:
	if selected:
		# El cañón gira y cambia de frame: el contorno se recalcula.
		_selection_border.queue_redraw()
	var delta: Vector2 = (get_global_mouse_position() - global_position).abs()
	var hovered: bool = maxf(delta.x, delta.y) <= HOVER_HALF_SIZE
	if hovered != _hovered:
		_hovered = hovered
		queue_redraw()

func _process(delta: float) -> void:
	if disabled or _transforming:
		return
	if _salvo_left > 0:
		_update_salvo(delta)
	var target: Enemy = _get_target()
	var overheated: bool = data.overheat_shots > 0 and _update_overheat(delta, target != null)
	if _has_spin():
		_update_spin(delta, target != null and not overheated)
	if overheated:
		return
	if target == null:
		# El haz (continuo o de carga) lleva su propio corte y no debe apagar el disparo que acaba de salir.
		if not data.focus_beam and not data.beam:
			_stop_shoot_sound()
		if data.beam:
			_update_beam(delta, null)
		return
	if is_instance_valid(_beam):
		return
	# Gira poco a poco hacia el lado con el que alcanza antes al enemigo; sin enemigo se queda donde está.
	if data.turn_speed > 0:
		_turn_toward(target, delta)
	else:
		cannon.rotation = _target_angle(target)
	if data.beam:
		_update_beam(delta, target)
		return
	if _pending_shot and _is_aimed(target) and _is_spun_up():
		_pending_shot = false
		attack_timer.start()
		_shoot(target)

# Carga mientras haya un enemigo a tiro, aunque el cañón aún esté girando; llena, espera a estar alineada
# para disparar. Sin enemigos se descarga al mismo ritmo, y si aparece otro sigue desde donde iba.
func _update_beam(delta: float, target: Enemy) -> void:
	if not _beam_ready or (target == null and _beam_charge <= 0.0):
		return
	var charge_time: float = _beam_charge_time / amp_value(AmpEffect.Kind.CHARGE, 1.0)
	if target == null:
		_beam_charge = maxf(_beam_charge - delta / charge_time, 0.0)
		if _charge_player:
			_charge_player.stop()
		if _beam_charge <= 0.0:
			cannon.play(&"default")
			return
	else:
		if _charge_player and not _charge_player.playing and _beam_charge < 1.0:
			_charge_player.play(_beam_charge * charge_time)
		_beam_charge = minf(_beam_charge + delta / charge_time, 1.0)
		if _beam_charge >= 1.0 and _is_beam_aimed(target):
			_fire_beam(charge_time)
			return
	if _beam_charge >= 1.0:
		# Llena y girando: el plasma brilla en bucle.
		cannon.play(&"hold")
		return
	var frame: int = mini(int(_beam_charge * data.beam.fire_frame), data.beam.fire_frame - 1)
	if cannon.animation == &"hold" and posmod(frame - cannon.frame, data.cannon.get_frame_count(&"hold")) > 1:
		# Al descargarse sigue en el bucle hasta que el plasma va por el mismo paso, para que no salte.
		return
	if cannon.animation != &"fire_0" or cannon.is_playing():
		cannon.play(&"fire_0")
		cannon.pause()
	cannon.frame = frame

# AIM_TOLERANCE es demasiado abierta para un haz: de lejos pasaría al lado de la nave. Tiene que pillarla
# dentro de la mitad central de su ancho.
func _is_beam_aimed(target: Enemy) -> bool:
	var offset: Vector2 = target.global_position - global_position
	var direction: Vector2 = Vector2.UP.rotated(cannon.rotation)
	return offset.dot(direction) > 0.0 and absf(offset.cross(direction)) <= data.beam.half_width / 2.0

# El haz sale al llegar a fire_frame (ver _on_cannon_frame_changed). La cadencia cuenta la carga.
func _fire_beam(charge_time: float) -> void:
	_beam_charge = 0.0
	_beam_ready = false
	attack_timer.start(maxf(data.attack_cooldown - charge_time, 0.05))
	cannon.play(&"fire_0")
	cannon.set_frame_and_progress(data.beam.fire_frame, 0.0)

func _has_spin() -> bool:
	return data.spin_up_time > 0.0

# Sin ataque: no apunta. El Timer solo corre con una oleada en curso y la torreta encendida; al cumplirse
# espera a que el cañón acabe su vuelta de reposo, reproduce "generate" y da el dinero en MINE_PAYOUT_FRAME.
func _setup_miner() -> void:
	set_process(false)
	_level_state = (get_parent() as BuildManager).state
	_level_state.wave_in_progress_changed.connect(_update_mine_timer.unbind(1))
	cannon.play()
	cannon.animation_looped.connect(_on_mine_idle_looped)
	cannon.frame_changed.connect(_on_mine_frame_changed)
	cannon.animation_finished.connect(cannon.play.bind(&"default"))
	attack_timer.wait_time = data.attack_cooldown
	attack_timer.timeout.connect(func() -> void: _mine_pending = true)
	attack_timer.start()
	_update_mine_timer()

func _update_mine_timer() -> void:
	attack_timer.paused = disabled or not _level_state.wave_in_progress

func _on_mine_idle_looped() -> void:
	if _mine_pending and not disabled and cannon.animation == &"default":
		_mine_pending = false
		cannon.play(&"generate")

func _on_mine_frame_changed() -> void:
	if cannon.animation == &"generate" and cannon.frame == MINE_PAYOUT_FRAME and not disabled:
		_level_state.add_money(data.money_amount)
		FloatingText.spawn(get_parent(), global_position, "+" + UiFormat.money(data.money_amount))

# Sin tubos rotativos siempre está lista; con ellos, cuando han terminado de arrancar.
func _is_spun_up() -> bool:
	return not _has_spin() or _spin >= 1.0

## Arranca los tubos (en spin_up_time s) mientras quiere disparar y los frena (en SPIN_DOWN_TIME s)
## si no. La animación "spin" va más rápida cuanto menor es el cooldown actual, así que acelera y
## frena con la cadencia.
func _update_spin(delta: float, wanted: bool) -> void:
	if wanted:
		_spin = move_toward(_spin, 1.0, delta / data.spin_up_time)
	else:
		_spin = move_toward(_spin, 0.0, delta / SPIN_DOWN_TIME)
	var cooldown: float = _heat_cooldown() if data.overheat_shots > 0 else data.attack_cooldown
	cannon.speed_scale = _spin * minf(data.attack_cooldown / cooldown, SPIN_MAX_SCALE)

## Enfría o cuenta la parada y tiñe la torreta según el calor. Devuelve true mientras está sobrecalentada.
func _update_overheat(delta: float, has_target: bool) -> bool:
	if _overheat_left > 0.0:
		_overheat_left -= delta
		if _overheat_left > 0.0:
			var flash_on: bool = fmod(_overheat_left, OVERHEAT_BLINK * 2.0) < OVERHEAT_BLINK
			_set_heat_tint(OVERHEAT_FLASH if flash_on else HEAT_TINT)
			_heat_tinted = true
			_show_heat(true)
			return true
		# Ya se ha enfriado: vuelve a la cadencia base.
		_heat = 0.0
		attack_timer.start(data.attack_cooldown)
	elif not has_target and _heat > 0.0:
		_heat = move_toward(_heat, 0.0, delta / data.overheat_cool_time)
		attack_timer.wait_time = _heat_cooldown()
	if _heat > 0.0 or _heat_tinted:
		_set_heat_tint(Color.WHITE.lerp(HEAT_TINT, _heat))
		_heat_tinted = _heat > 0.0
	_show_heat(false)
	return false

# Cuanto más caliente, menos cooldown. Empieza lento, acelera (curva al cuadrado) y desde
# FULL_SPEED_HEAT dispara a la cadencia máxima hasta sobrecalentarse.
func _heat_cooldown() -> float:
	# Amplificada llega antes a la cadencia máxima.
	var full_speed_heat: float = FULL_SPEED_HEAT / amp_value(AmpEffect.Kind.HEAT, 1.0)
	var t: float = minf(_heat / full_speed_heat, 1.0)
	return lerpf(data.attack_cooldown, data.overheat_min_cooldown, t * t)

# Halo y chispas de calor (HeatGlow) en la boca del cañón; se crea la primera vez que hay calor.
func _show_heat(overheated: bool) -> void:
	if _heat_glow == null:
		if _heat <= 0.0 and not overheated:
			return
		_heat_glow = HeatGlow.new()
		_heat_glow.position = data.muzzle_offset
		cannon.add_child(_heat_glow)
	_heat_glow.heat = _heat
	_heat_glow.overheated = overheated

func _set_heat_tint(color: Color) -> void:
	sprite.modulate = color
	# self_modulate: el tinte no debe oscurecer el halo y las chispas (HeatGlow cuelga del cañón).
	cannon.self_modulate = color

# Cada disparo calienta; al llegar al máximo se para overheat_time segundos.
func _add_heat() -> void:
	_heat = minf(_heat + 1.0 / data.overheat_shots, 1.0)
	if _heat >= 0.999:
		_heat = 1.0
		_overheat_left = data.overheat_time
		attack_timer.stop()
	else:
		attack_timer.start(_heat_cooldown())

# El sprite del cañón mira hacia arriba: ángulo hacia el enemigo más 90°.
func _target_angle(target: Enemy) -> float:
	return (target.global_position - global_position).angle() + PI / 2

# Gira el cañón un paso hacia el objetivo. Alineado sigue al enemigo por el camino corto; si no, elige
# el sentido con el que lo alcanza antes (ver _best_turn_direction) y lo mantiene mientras el objetivo
# sea el mismo, salvo que el otro sea claramente mejor.
func _turn_toward(target: Enemy, delta: float) -> void:
	var step: float = deg_to_rad(data.turn_speed) * delta
	var goal: float = _target_angle(target)
	if target != _turn_target or absf(angle_difference(cannon.rotation, goal)) <= AIM_TOLERANCE:
		_turn_target = target
		_turn_direction = 0
		cannon.rotation = rotate_toward(cannon.rotation, goal, step)
		return
	var distances: Dictionary = _turn_distances(goal)
	var times: Dictionary = _turn_times(target, goal)
	var current_time: float = times[_turn_direction] if _turn_direction != 0 else INF
	var best: int = _best_turn_direction(times)
	if _turn_direction == 0 or (best != _turn_direction and times[best] < current_time * TURN_SWITCH_RATIO):
		_turn_direction = best
	var remaining: float = distances[_turn_direction]
	if step >= remaining:
		cannon.rotation = goal
	else:
		cannon.rotation = wrapf(cannon.rotation + _turn_direction * step, -PI, PI)

# Ángulo a recorrer hasta `goal` girando en sentido positivo (+1) y negativo (-1).
func _turn_distances(goal: float) -> Dictionary:
	var positive: float = fposmod(angle_difference(cannon.rotation, goal), TAU)
	return {1: positive, -1: TAU - positive}

# Tiempo hasta alcanzar al enemigo girando en cada sentido (INF si en ese sentido no lo alcanza nunca).
# Su velocidad angular alrededor de la torreta es la componente perpendicular de su velocidad entre la distancia.
func _turn_times(target: Enemy, goal: float) -> Dictionary:
	var offset: Vector2 = target.global_position - global_position
	var enemy_rate: float = 0.0
	if offset.length_squared() > 0.0:
		enemy_rate = offset.cross(target.get_move_velocity()) / offset.length_squared()
	var turn_rate: float = deg_to_rad(data.turn_speed)
	var distances: Dictionary = _turn_distances(goal)
	var times: Dictionary = {1: INF, -1: INF}
	# El enemigo se aleja o se acerca al cañón según su propia velocidad angular.
	if turn_rate - enemy_rate > 0.0:
		times[1] = distances[1] / (turn_rate - enemy_rate)
	if turn_rate + enemy_rate > 0.0:
		times[-1] = distances[-1] / (turn_rate + enemy_rate)
	_enemy_rate = enemy_rate
	return times

# Sentido con menor tiempo; si ninguno lo alcanza, hacia donde va el enemigo.
func _best_turn_direction(times: Dictionary) -> int:
	if is_inf(times[1]) and is_inf(times[-1]):
		return 1 if _enemy_rate >= 0.0 else -1
	return 1 if times[1] <= times[-1] else -1

func _is_aimed(target: Enemy) -> bool:
	return data.cannon == null or absf(angle_difference(cannon.rotation, _target_angle(target))) <= AIM_TOLERANCE

func _on_area_entered(area: Area2D) -> void:
	var enemy: Node = area.get_parent()
	if enemy is Enemy:
		enemies_in_range.append(enemy)

func _on_area_exited(area: Area2D) -> void:
	var enemy: Node = area.get_parent()
	if enemy is Enemy:
		enemies_in_range.erase(enemy)

func _on_attack_timeout() -> void:
	if _transforming:
		return
	if data.beam:
		# Lista: _update_beam carga en cuanto haya un enemigo.
		attack_timer.stop()
		_beam_ready = true
		return
	if data.orbit:
		# No apunta: genera un proyectil en cada cooldown mientras quepa en la órbita.
		if not _orbit.is_full():
			_start_charge()
			cannon.play(&"fire_0")
		return
	var target: Enemy = _get_target()
	# Sin naves visibles a tiro no dispara (la onda tampoco: las camufladas no la provocan).
	if target == null:
		_stop_shoot_sound()
		return
	if _is_static():
		_start_charge()
		cannon.play(&"fire_0")
		return
	if _is_aimed(target) and _is_spun_up():
		_shoot(target)
	else:
		# El cooldown no se gasta: dispara en cuanto el cañón quede alineado (y los tubos girando).
		_pending_shot = true
		attack_timer.stop()

# Torretas de onda, de rayo o de órbita: el cañón no gira ni dispara balas.
func _is_static() -> bool:
	return data.pulse != null or data.chain != null or data.orbit != null

# La onda, el rayo o el haz salen en su frame de la animación de disparo.
func _on_cannon_frame_changed() -> void:
	var firing: bool = cannon.animation == &"fire_0" and not disabled
	if _sight:
		_sight.visible = (firing and cannon.frame < data.beam.fire_frame) or cannon.animation == &"hold"
	if not firing:
		return
	if _charge_player and cannon.frame == _fire_frame():
		_charge_player.stop()
	if data.pulse and cannon.frame == data.pulse.fire_frame:
		_play_shoot()
		Pulse.spawn(self)
	elif data.chain and cannon.frame == data.chain.fire_frame:
		var target: Enemy = _get_target()
		if target:
			_play_shoot()
			Chain.spawn(self, target)
	elif data.beam and cannon.frame == data.beam.fire_frame:
		_play_shoot()
		_beam = Beam.spawn(self)
	elif data.orbit and cannon.frame == data.orbit.fire_frame:
		_play_shoot()
		_orbit.spawn_orb()

# Frame de fire_0 en el que sale el ataque de la torreta estática o de haz.
func _fire_frame() -> int:
	if data.beam:
		return data.beam.fire_frame
	if data.chain:
		return data.chain.fire_frame
	if data.pulse:
		return data.pulse.fire_frame
	if data.orbit:
		return data.orbit.fire_frame
	return -1

func _start_charge() -> void:
	if _charge_player:
		_charge_player.play()

# Un disparo nuevo cancela el fundido en curso y devuelve el volumen normal.
func _play_shoot() -> void:
	if _shoot_fade:
		_shoot_fade.kill()
	_shoot_player.volume_db = 0.0
	_shoot_player.play()

# Sin objetivo, el disparo que siga sonando se apaga con un fundido corto.
func _stop_shoot_sound() -> void:
	if not _shoot_player.playing or (_shoot_fade and _shoot_fade.is_valid()):
		return
	_shoot_fade = create_tween()
	_shoot_fade.tween_property(_shoot_player, "volume_db", SHOOT_FADE_DB, SHOOT_FADE_TIME)
	_shoot_fade.tween_callback(_shoot_player.stop)

func _shoot(target: Enemy) -> void:
	_fire_bullet(target, true)
	_salvo_left = data.salvo_count - 1
	_salvo_wait = data.salvo_delay
	# Las animaciones de disparo son las fire_N (los tubos rotativos no tienen: su "spin" no se corta).
	var fire_anims: int = 0
	if data.cannon:
		for animation: String in data.cannon.get_animation_names():
			if animation.begins_with("fire_"):
				fire_anims += 1
	if fire_anims > 0:
		cannon.play("fire_%d" % ((_shots - 1) % fire_anims))
	if data.overheat_shots > 0:
		_add_heat()

func _fire_bullet(target: Enemy, slows: bool) -> void:
	_play_shoot()
	var bullet: Bullet = bullet_scene.instantiate()
	get_parent().add_child(bullet)
	# La boca gira con el cañón (sin cañón, su rotación es 0 y no cambia nada).
	# Con varias bocas (muzzle_offsets) sale por cada una en orden; con dos cañones
	# (muzzle_offset.x != 0) los disparos alternan de lado.
	var muzzle: Vector2 = data.muzzle_offset * Vector2(-1 if _shots % 2 else 1, 1)
	if not data.muzzle_offsets.is_empty():
		muzzle = data.muzzle_offsets[_shots % data.muzzle_offsets.size()]
	bullet.global_position = global_position + muzzle.rotated(cannon.rotation)
	bullet.source = self
	bullet.slows = slows
	bullet.setup(data.bullet_data, target)
	if data.muzzle_flash:
		Effect.spawn(cannon, data.muzzle_flash, bullet.global_position, data.bullet_data.sprite_scale)
	_shots += 1

# Resto de la salva: cada salvo_delay s sale otra bala, por el otro cañón, y ya no frena.
func _update_salvo(delta: float) -> void:
	_salvo_wait -= delta
	if _salvo_wait > 0.0:
		return
	var target: Enemy = _get_target()
	if target == null:
		# Sin objetivo se pierde lo que quedaba, pero la siguiente salva empieza por el mismo cañón.
		_shots += _salvo_left
		_salvo_left = 0
		return
	_fire_bullet(target, false)
	_salvo_left -= 1
	_salvo_wait = data.salvo_delay

# Mantiene el objetivo mientras siga vivo y dentro del rango.
func _get_target() -> Enemy:
	if not is_instance_valid(_target) or not enemies_in_range.has(_target) or _target.cloaked or _is_too_close(_target):
		_target = _best_enemy()
	return _target

func _best_enemy() -> Enemy:
	enemies_in_range = enemies_in_range.filter(func(e: Enemy) -> bool: return is_instance_valid(e))
	var best: Enemy = null
	var best_remaining: float = INF
	for enemy: Enemy in enemies_in_range:
		# Las naves camufladas no se apuntan, ni las que están dentro del radio mínimo.
		if enemy.cloaked or _is_too_close(enemy):
			continue
		var remaining: float = enemy.get_remaining_distance()
		if remaining < best_remaining:
			best_remaining = remaining
			best = enemy
	return best

# Con rango en anillo (min_range > 0) no llega a lo que tiene más cerca que min_range.
func _is_too_close(enemy: Enemy) -> bool:
	return data.min_range > 0.0 and enemy.global_position.distance_to(global_position) < data.min_range

## La apaga `seconds` segundos: no apunta ni dispara, se oscurece y le saltan chispas.
## Si ya estaba apagada se renueva la duración, no se acumula.
func disable(seconds: float) -> void:
	disabled = true
	attack_timer.paused = true
	sprite.modulate = DISABLED_TINT
	cannon.modulate = DISABLED_TINT
	# Corta la carga o el disparo que estuviera a medias. Los tubos rotativos se paran en seco y al
	# volver tienen que arrancar otra vez.
	_spin = 0.0
	_beam_charge = 0.0
	# El Minero pierde lo que fuera a sacar.
	_mine_pending = false
	# La recarga a la vista de las salvas no se corta: se congela con el temporizador y sigue a la par.
	if cannon.sprite_frames and cannon.animation != &"default" and not _has_spin() and data.salvo_count <= 1:
		cannon.play(&"default")
	if _charge_player:
		_charge_player.stop()
	_stop_shoot_sound()
	# El cañón se queda quieto aunque algo vuelva a lanzar su animación.
	cannon.speed_scale = 0.0
	if _sparks == null:
		_sparks = EmpSparks.new()
		add_child(_sparks)
	if _disable_tween:
		_disable_tween.kill()
	_disable_tween = create_tween()
	_disable_tween.tween_interval(seconds)
	_disable_tween.tween_callback(_enable)
	power_changed.emit()

func _enable() -> void:
	disabled = false
	attack_timer.paused = false
	if data.is_miner():
		# Entre oleadas sigue parado.
		_update_mine_timer()
	cannon.speed_scale = 1.0
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(sprite, "modulate", Color.WHITE, ENABLE_FLASH_TIME).from(ENABLE_FLASH)
	tween.tween_property(cannon, "modulate", Color.WHITE, ENABLE_FLASH_TIME).from(ENABLE_FLASH)
	_sparks.queue_free()
	_sparks = null
	power_changed.emit()

## Valor del efecto `kind` de amplificación de esta torreta (ver AmpEffect), o `fallback` si no está
## amplificada o su efecto es otro.
func amp_value(kind: AmpEffect.Kind, fallback: float = 0.0) -> float:
	if amp_level == 0 or data.amp_effect == null or data.amp_effect.kind != kind:
		return fallback
	return data.amp_effect.get_value(amp_level)

## Lo llama Grid con el nivel del mejor Amplificador encendido de alrededor (0 = ninguno).
## Las torretas sin efecto (los propios Amplificadores) se quedan sin amplificar.
func set_amplification(level: int) -> void:
	if data.amp_effect == null:
		level = 0
	if level == amp_level:
		return
	amp_level = level
	_update_range()
	queue_redraw()
	amplification_changed.emit()

## Cuando le llega la onda de un Amplificador (ver AmpAura): una línea ámbar sube por la torreta con
## una estela corta y el contorno brilla y se apaga (resources/shaders/amp_scan.gdshader). No pisa la
## animación de construir.
func flash_amp() -> void:
	if sprite.material != null and sprite.material != _amp_scan:
		return
	if _amp_scan == null:
		_amp_scan = ShaderMaterial.new()
		_amp_scan.shader = AMP_SCAN_SHADER
		_amp_scan.set_shader_parameter("trail_length", AMP_SCAN_TRAIL)
	var half_height: float = _half_height()
	_amp_scan.set_shader_parameter("line_start", global_position.y + half_height)
	_amp_scan.set_shader_parameter("line_end", global_position.y - half_height - AMP_SCAN_TRAIL)
	_amp_scan.set_shader_parameter("progress", 0.0)
	sprite.material = _amp_scan
	cannon.material = _amp_scan
	if _amp_scan_tween:
		_amp_scan_tween.kill()
	_amp_scan_tween = create_tween()
	_amp_scan_tween.tween_method(func(value: float) -> void: _amp_scan.set_shader_parameter("progress", value), 0.0, 1.0, AMP_SCAN_TIME)
	_amp_scan_tween.tween_callback(func() -> void:
		sprite.material = null
		cannon.material = null)

# Con el efecto de alcance el detector usa un círculo propio más grande (el de data es compartido).
func _update_range() -> void:
	var circle: CircleShape2D = data.attack_range as CircleShape2D
	var bonus: float = amp_value(AmpEffect.Kind.RANGE)
	if circle == null or bonus <= 0.0:
		attack_range_shape.shape = data.attack_range
		return
	var amplified: CircleShape2D = CircleShape2D.new()
	amplified.radius = circle.radius * (1.0 + bonus)
	attack_range_shape.shape = amplified

## Apunta el daño que ha hecho un disparo suyo y si ha matado.
func register_damage(amount: float, killed: bool) -> void:
	damage_dealt += amount
	if killed:
		kills += 1
	combat_stats_changed.emit()

## Dinero que devuelve vender la torreta: la mitad del precio de su nivel, redondeada hacia abajo.
func get_sell_value() -> int:
	return floori(data.cost / 2.0)

## Se materializa: una línea de escaneo cian sube por la base y el cañón; lo de encima es holograma.
## Al acabar se quita el material y la torreta queda normal.
func play_build() -> void:
	# El escaneo de construir manda sobre el de la onda del Amplificador.
	if _amp_scan_tween:
		_amp_scan_tween.kill()
	var half_height: float = _half_height()
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = BUILD_SHADER
	material.set_shader_parameter("line_start", global_position.y + half_height)
	material.set_shader_parameter("line_end", global_position.y - half_height - BUILD_TRAIL)
	material.set_shader_parameter("trail_length", BUILD_TRAIL)
	material.set_shader_parameter("progress", 0.0)
	sprite.material = material
	cannon.material = material
	var tween: Tween = create_tween()
	tween.tween_method(func(value: float) -> void: material.set_shader_parameter("progress", value), 0.0, 1.0, BUILD_TIME)
	tween.tween_callback(func() -> void:
		sprite.material = null
		cannon.material = null)

## Al mejorar: si la fusionada tiene `upgrade_frames`, en vez del holograma se ve la transformación de
## las piezas (la base y el cañón se ocultan y no dispara hasta que acaba). Si la animación viene en dos
## capas ("base" y "cannon"), la del cañón gira como el cañón (con su shader de giro limpio), así que
## llamar después de darle a `cannon.rotation` la de la torreta de antes.
func play_upgrade() -> void:
	if data.upgrade_frames == null:
		play_build()
		get_tree().create_timer(BUILD_TIME).timeout.connect(_resume_attack)
		return
	_transforming = true
	sprite.visible = false
	cannon.visible = false
	var layers: Array[AnimatedSprite2D] = []
	for animation: StringName in [&"base", &"cannon"]:
		if data.upgrade_frames.has_animation(animation):
			var layer: AnimatedSprite2D = _upgrade_layer(animation)
			layer.rotation = cannon.rotation if animation == &"cannon" else 0.0
			layer.material = cannon.material if animation == &"cannon" else null
			layers.append(layer)
	# Animación de una sola capa (torretas cuyo cañón no gira).
	if layers.is_empty():
		layers.append(_upgrade_layer(&"default"))
	layers[-1].animation_finished.connect(func() -> void:
		for layer: AnimatedSprite2D in layers:
			layer.queue_free()
		# La mejora acaba en el primer frame del reposo: la base sigue desde ahí.
		sprite.set_frame_and_progress(0, 0.0)
		sprite.visible = true
		cannon.visible = true
		_transforming = false
		_resume_attack())
	for layer: AnimatedSprite2D in layers:
		layer.play()

# Al acabar la animación de mejora la torreta queda lista. El temporizador de ataque llevaba corriendo
# (y tragándose los disparos) desde que se puso, así que se reinicia y se atiende el disparo ya, en vez
# de esperar a un tick suelto que podía caer hasta un cooldown entero más tarde.
func _resume_attack() -> void:
	if data.is_amplifier() or data.is_miner() or data.focus_beam or _shots > 0:
		return
	attack_timer.start()
	if not disabled:
		_on_attack_timeout()


func _upgrade_layer(animation: StringName) -> AnimatedSprite2D:
	var layer: AnimatedSprite2D = AnimatedSprite2D.new()
	layer.sprite_frames = data.upgrade_frames
	layer.animation = animation
	add_child(layer)
	return layer


## True si el cañón gira para apuntar (no en las de onda, rayo u órbita, el Amplificador ni el Minero).
func aims_cannon() -> bool:
	return data.cannon != null and not _is_static() and not data.is_amplifier() and not data.is_miner()

# Mitad de la altura del sprite (los frames son de 32x32, con la torreta centrada).
func _half_height() -> float:
	var half_height: float = 0.0
	for node: AnimatedSprite2D in [sprite, cannon]:
		if node.sprite_frames:
			var frame_texture: Texture2D = node.sprite_frames.get_frame_texture(node.animation, 0)
			half_height = maxf(half_height, frame_texture.get_height() * node.scale.y * 0.5)
	return half_height

## Al vender: deja una copia visual que se encoge soltando chispas; la torreta real se libera ya.
func play_sell() -> void:
	var ghost: Node2D = Node2D.new()
	ghost.global_position = global_position
	ghost.z_index = z_index
	for node: AnimatedSprite2D in [sprite, cannon]:
		var copy: AnimatedSprite2D = node.duplicate()
		copy.pause()
		ghost.add_child(copy)
	var sparks: CPUParticles2D = CPUParticles2D.new()
	sparks.emitting = true
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = 10
	sparks.lifetime = SELL_TIME * 2.0
	sparks.spread = 180.0
	# Sin gravedad: las chispas salen en todas direcciones y frenan, como un estallido.
	sparks.gravity = Vector2.ZERO
	sparks.damping_min = 40.0
	sparks.damping_max = 40.0
	sparks.initial_velocity_min = 30.0
	sparks.initial_velocity_max = 70.0
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 2.0
	sparks.color = SELL_SPARK_COLOR
	ghost.add_child(sparks)
	get_parent().add_child(ghost)
	var tween: Tween = ghost.create_tween()
	tween.tween_property(ghost, "scale", Vector2.ZERO, SELL_TIME).set_ease(Tween.EASE_IN)
	tween.tween_interval(SELL_TIME)
	tween.tween_callback(ghost.queue_free)
