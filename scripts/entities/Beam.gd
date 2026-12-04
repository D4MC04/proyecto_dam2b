extends Line2D
class_name Beam
# Haz de un solo uso: sale de la boca del cañón en la dirección a la que apunta,
# daña a todos los enemigos de la línea y se desvanece.

# Píxeles que el arranque del haz entra en el canal del cañón (make_rail.py).
const MOUTH_INSIDE: float = 4.0
# Sus texturas llevan más resolución, para que la curva se vea lisa al girar.
const MOUTH_SCALE: float = 4.0

var _data: BeamData
var _mouth: Line2D = Line2D.new()
var _age: float = 0.0

static func spawn(turret: Turret) -> Beam:
	var data: BeamData = turret.data.beam
	# El sprite del cañón mira hacia arriba.
	var direction: Vector2 = Vector2.UP.rotated(turret.cannon.rotation)
	var from: Vector2 = turret.global_position + turret.data.muzzle_offset.rotated(turret.cannon.rotation)
	var beam: Beam = Beam.new()
	beam._data = data
	var mouth_start: Vector2 = from - direction * MOUTH_INSIDE
	var mouth_end: Vector2 = mouth_start + direction * data.mouth_textures[0].get_width() / MOUTH_SCALE
	beam.points = [mouth_end, from + direction * data.length]
	_set_texture(beam, data.beam_textures[0])
	beam._mouth.points = [mouth_start, mouth_end]
	beam._mouth.texture = data.mouth_textures[0]
	beam._mouth.width = data.mouth_textures[0].get_height() / MOUTH_SCALE
	beam._mouth.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	beam.add_child(beam._mouth)
	# Por encima de torretas y enemigos.
	beam.z_index = 1
	var world: Node = turret.get_parent()
	world.add_child(beam)
	for enemy: Enemy in turret.get_tree().get_nodes_in_group(&"enemies"):
		if enemy.is_queued_for_deletion():
			continue
		var offset: Vector2 = enemy.global_position - from
		var along: float = offset.dot(direction)
		if along < 0 or along > data.length or absf(offset.cross(direction)) > data.half_width:
			continue
		enemy.take_damage(data.damage, turret)
		if enemy.hp > 0:
			enemy.flash()
		if data.impact_frames:
			Effect.spawn(world, data.impact_frames, enemy.global_position, enemy.effect_scale())
	return beam

# Mira pegada al cañón (gira con él); la torreta la enseña durante la carga.
static func make_sight(turret: Turret) -> Line2D:
	var sight: Line2D = Line2D.new()
	var from: Vector2 = turret.data.muzzle_offset
	sight.points = [from, from + Vector2.UP * turret.data.beam.length]
	_set_texture(sight, turret.data.beam.sight_texture)
	sight.visible = false
	turret.cannon.add_child(sight)
	return sight

static func _set_texture(line: Line2D, tile: Texture2D) -> void:
	line.texture = tile
	line.width = tile.get_height()
	line.texture_mode = Line2D.LINE_TEXTURE_TILE
	line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

# En pasos de física: mientras dura, el cañón no gira.
func _physics_process(delta: float) -> void:
	_age += delta
	var index: int = int(_age / _data.frame_time)
	if index >= _data.beam_textures.size():
		queue_free()
		return
	texture = _data.beam_textures[index]
	_mouth.texture = _data.mouth_textures[index]
