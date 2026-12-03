extends Node2D
## Escena de prueba: mide cuánto tarda cada torreta en reaccionar cuando acaba la animación de mejora.
##
## Pone cada torreta (las dos mejoras de cada familia) en su propia isla, apuntando ya a una nave quieta a
## tiro (como si la torreta anterior la estuviera apuntando), la mejora igual que `BuildManager.upgrade_selected()`
## y apunta cuándo reacciona: empieza a cargar, a girar los tubos o a disparar. El retardo es desde que
## acaba la animación de mejora (la transformación si tiene `upgrade_frames`, el holograma si no).
## Imprime una tabla en consola y la enseña en pantalla. Sin interfaz: `godot --headless res://scenes/tests/UpgradeDelayTest.tscn`.

const TURRET_SCENE: PackedScene = preload("res://scenes/entities/Turret.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/entities/Enemy.tscn")
const ENEMY_DATA: EnemyData = preload("res://resources/enemy_data/nave_normal.tres")
const BASES: Array[String] = ["turret", "rocket_launcher", "minigun", "cryo", "tesla", "orbiter", "rail", "disintegrator"]
const ISLAND_SPACING: float = 3000.0
const ENEMY_DISTANCE: float = 60.0
# Segundos máximos de espera tras acabar la animación antes de dar la torreta por muda.
const TIMEOUT: float = 12.0
# Tiempo del holograma de las mejoras sin `upgrade_frames` (Turret.BUILD_TIME).
const BUILD_TIME: float = 0.8

class Run:
	var turret: Turret
	var label: String
	var cooldown: float
	var has_transform: bool
	var anim_end: float = -1.0
	var reaction: float = -1.0
	var done: bool = false

var _runs: Array[Run] = []
var _time: float = 0.0
var _output: Label = Label.new()

func _ready() -> void:
	var index: int = 0
	for base_name: String in BASES:
		var base: TurretData = load("res://resources/turret_data/%s.tres" % base_name)
		var level: TurretData = base.fusion
		for step: int in 2:
			if level == null:
				break
			_start_run(level, "%s -> %s" % [base_name, level.resource_path.get_file().get_basename()], index)
			index += 1
			level = level.fusion
	add_child(_output)

func _start_run(data: TurretData, label: String, index: int) -> void:
	var island: Node2D = Node2D.new()
	island.position = Vector2(index % 5, index / 5) * ISLAND_SPACING
	add_child(island)
	# La nave, quieta y con mucha vida, a la derecha de la torreta.
	var path: Path2D = Path2D.new()
	path.curve = Curve2D.new()
	path.curve.add_point(Vector2(ENEMY_DISTANCE, 0.0))
	path.curve.add_point(Vector2(ENEMY_DISTANCE + 1000.0, 0.0))
	island.add_child(path)
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	path.add_child(enemy)
	enemy.setup(ENEMY_DATA, 100000.0)
	enemy.speed = 0.0
	var turret: Turret = TURRET_SCENE.instantiate()
	turret.data = data
	island.add_child(turret)
	# Como en la partida: el cañón ya apunta a la nave y la mejora empieza ahora.
	turret.cannon.rotation = (enemy.global_position - turret.global_position).angle() + PI / 2.0
	turret.play_upgrade()
	var run: Run = Run.new()
	run.turret = turret
	run.label = label
	run.cooldown = data.attack_cooldown
	run.has_transform = data.upgrade_frames != null
	_runs.append(run)

func _process(delta: float) -> void:
	_time += delta
	var pending: int = 0
	for run: Run in _runs:
		if run.done:
			continue
		_update_run(run)
		if not run.done:
			pending += 1
	if pending == 0:
		_finish()

func _update_run(run: Run) -> void:
	if run.anim_end < 0.0:
		var transforming: bool = run.turret.get("_transforming")
		if (run.has_transform and not transforming and _time > 0.1) or (not run.has_transform and _time >= BUILD_TIME):
			run.anim_end = _time
		if not run.has_transform or run.anim_end < 0.0:
			# Sin transformación puede reaccionar ya durante el holograma (el retardo sale negativo).
			if run.anim_end < 0.0 and not run.has_transform and _is_reacting(run.turret):
				run.reaction = _time
		if run.anim_end < 0.0:
			return
	if run.reaction < 0.0 and _is_reacting(run.turret):
		run.reaction = _time
	if run.reaction >= 0.0 or _time - run.anim_end > TIMEOUT:
		run.done = true

# Reacciona al empezar a disparar o a cargar (anima fire_N), sonar el disparo o girar los tubos.
func _is_reacting(turret: Turret) -> bool:
	var shoot_player: AudioStreamPlayer2D = turret.get("_shoot_player")
	var spin: float = turret.get("_spin")
	return str(turret.cannon.animation).begins_with("fire") or shoot_player.playing or spin > 0.0

func _finish() -> void:
	var lines: Array[String] = ["%-34s %9s %12s %14s" % ["torreta", "cooldown", "anim. mejora", "retardo (s)"]]
	for run: Run in _runs:
		var anim_time: String = "%.2f" % run.anim_end
		var delay: String = "no reacciona" if run.reaction < 0.0 else "%.2f" % (run.reaction - run.anim_end)
		lines.append("%-34s %9.2f %12s %14s" % [run.label, run.cooldown, anim_time + (" T" if run.has_transform else " H"), delay])
	lines.append("T = animación de transformación, H = holograma (sin transformación)")
	var text: String = "\n".join(lines)
	print(text)
	_output.text = text
	set_process(false)
	if DisplayServer.get_name() == "headless":
		get_tree().quit()
