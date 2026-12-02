extends Resource
class_name OrbitData
# Ataque en órbita: la torreta genera cargas que giran a su alrededor por uno o varios anillos
# (elipses) y pegan a un solo enemigo al chocar con él. No apunta: genera una en cada cooldown mientras
# quede sitio en algún anillo. El alcance (radio de attack_range) es el del círculo que rodea todos los
# anillos: el eje largo de cada elipse mide eso, así que al subirlo se estiran todos.

@export var damage: float
# Anillos por los que giran las cargas (el nivel 1 tiene uno, el 2 dos y el 3 tres).
@export var ring_count: int = 1
# Forma de los anillos: eje corto ÷ eje largo (1 = círculo).
@export var ring_ratio: float = 1.0
# Inclinación del primer anillo (grados); los demás se reparten a 180° ÷ ring_count de él.
@export var ring_tilt: float = 0.0
# Cargas que caben en cada anillo; con todos llenos no genera más.
@export var orbs_per_ring: int = 4
# Velocidad de giro de las cargas, en grados por segundo (de su ángulo en la elipse).
@export var orbit_speed: float = 90.0
# Distancia (px) entre el centro de una carga y el de una nave a la que choca.
@export var hit_radius: float = 10.0
# Segundos que tarda una carga en salir del emisor hasta su anillo (no choca mientras).
@export var deploy_time: float = 0.6
# Animación en bucle de la carga.
@export var orb_frames: SpriteFrames
# Animación (sin loop) del impacto sobre la nave y su escala (entera, para no emborronar el pixel art).
@export var impact_frames: SpriteFrames
@export var impact_scale: float = 1.0
# Frame de la animación "fire_0" del emisor en el que sale la carga.
@export var fire_frame: int = 3

## Cargas que caben en todos los anillos juntos.
func max_orbs() -> int:
	return ring_count * orbs_per_ring

## Inclinación (radianes) del anillo ring.
func ring_angle(ring: int) -> float:
	return deg_to_rad(ring_tilt) + ring * PI / ring_count

## Punto del anillo ring en el ángulo angle de su elipse, para un alcance radius (relativo a la torreta).
func ring_point(ring: int, angle: float, radius: float) -> Vector2:
	return Vector2(cos(angle) * radius, sin(angle) * radius * ring_ratio).rotated(ring_angle(ring))

## Filas de la ficha propias de la órbita.
func get_stats() -> Array[StatEntry]:
	var charges: String = UiFormat.abbreviate(orbs_per_ring)
	if ring_count > 1:
		charges = "%d × %s" % [ring_count, charges]
	return [
		StatEntry.new("damage", "STAT_DAMAGE", UiFormat.number(damage)),
		StatEntry.new("targets", "STAT_CHARGES", charges),
		StatEntry.new("speed", "STAT_SPIN", UiFormat.number(orbit_speed)),
	]

## Pinta en canvas (dentro de su _draw) los anillos para un alcance radius: cada uno es la franja en la
## que una carga choca (hit_radius a cada lado de su camino), con relleno tenue y borde de 1 px.
func draw_rings(canvas: CanvasItem, radius: float, fill: Color, border: Color) -> void:
	const POINTS: int = 96
	for ring: int in ring_count:
		var middle: PackedVector2Array = []
		var inner: PackedVector2Array = []
		var outer: PackedVector2Array = []
		for i: int in POINTS + 1:
			var angle: float = TAU * i / POINTS
			var point: Vector2 = ring_point(ring, angle, radius)
			# Normal de la elipse en ese punto, para separar los bordes hit_radius a cada lado.
			var tangent: Vector2 = Vector2(-sin(angle) * radius, cos(angle) * radius * ring_ratio).rotated(ring_angle(ring))
			var normal: Vector2 = tangent.orthogonal().normalized()
			middle.append(point)
			inner.append(point - normal * hit_radius)
			outer.append(point + normal * hit_radius)
		canvas.draw_polyline(middle, fill, hit_radius * 2.0, false)
		canvas.draw_polyline(inner, border, 1.0, false)
		canvas.draw_polyline(outer, border, 1.0, false)
