extends RefCounted
class_name UnlockInfo
## Datos de un desbloqueo que enseña la pantalla de victoria: la pantalla solo conoce esto, no sabe qué se
## desbloquea. `GameState.complete_level` los crea con `from_turret`, `from_power` y `from_sector`; para otro
## tipo de desbloqueo basta con otro constructor o con crear el `UnlockInfo` a mano.

const SECTOR_COLOR: Color = Color("#ecb23c")
## Color de cada poder (el de su icono): meteorito en fuego, rayo orbital en cian y congelación en hielo.
const POWER_COLORS: Dictionary[Powers.Power, Color] = {
	Powers.Power.METEOR: Color("#ff8c32"),
	Powers.Power.ORBITAL: Color("#40e0f0"),
	Powers.Power.FREEZE: Color("#54a0e2"),
}
## Color de cada torreta, sacado de su paleta (docs/design/art.md), por su archivo de resources/turret_data/
## sin extensión. La que no esté sale en cian (`TurretData.ACCENT_COLOR`). Si una torreta cambia de paleta,
## se cambia también aquí. Solo es para este aviso: la ficha de la barra sigue en cian.
const TURRET_COLORS: Dictionary[String, Color] = {
	"turret": Color("#40e0f0"),
	"rocket_launcher": Color("#dc461e"),
	"rail": Color("#40e0f0"),
	"minigun": Color("#ff3c5a"),
	"orbiter": Color("#7a5ae6"),
	"miner": Color("#ce743c"),
	"tesla": Color("#c0aaff"),
	"cryo": Color("#54a0e2"),
	"amplifier": Color("#ecb23c"),
	"disintegrator": Color("#fff0b4"),
}
## Nombre de cada poder en las claves de texto (POWER_<nombre>_NAME y _DESC) y en su sprite grande.
const POWER_NAMES: Dictionary[Powers.Power, String] = {
	Powers.Power.METEOR: "meteor",
	Powers.Power.ORBITAL: "orbital",
	Powers.Power.FREEZE: "freeze",
}
## Sprite grande de los poderes, animado en reposo: resources/sprite_frames/power_<nombre>_unlock.tres.
const POWER_FRAMES_PATH: String = "res://resources/sprite_frames/power_%s_unlock.tres"

## Clave de traducción del tipo ("TORRETA DESBLOQUEADA", "SECTOR DESBLOQUEADO"...).
var kind_key: String = ""
## Nombre ya traducido.
var title: String = ""
## Frase ya traducida.
var text: String = ""
var icon: Texture2D
## Animación en reposo en vez del icono (una torreta: base y, si tiene, cañón encima). null si no hay.
var sprite_frames: SpriteFrames
var cannon_frames: SpriteFrames
## Tinte del icono (los sprites del radar son monocromos y se tiñen).
var icon_tint: Color = Color.WHITE
## Color del nombre, de la etiqueta de tipo, del marco del icono y de los rayos.
var accent: Color = TurretData.ACCENT_COLOR

## Datos de una torreta nueva: nombre, icono y frase de su ficha, en su color de `TURRET_COLORS`.
static func from_turret(data: TurretData) -> UnlockInfo:
	var info: UnlockInfo = UnlockInfo.new()
	info.kind_key = "UNLOCK_TURRET"
	info.title = data.get_inspect_name()
	info.text = data.get_inspect_description()
	info.icon = data.get_inspect_icon()
	info.sprite_frames = data.sprite_frames
	info.cannon_frames = data.cannon
	info.accent = TURRET_COLORS.get(data.resource_path.get_file().get_basename(), TurretData.ACCENT_COLOR)
	return info

## Datos de un poder nuevo: nombre, frase y su sprite grande en reposo (o, si no lo hay, el icono del botón).
static func from_power(power: Powers.Power) -> UnlockInfo:
	var info: UnlockInfo = UnlockInfo.new()
	var key: String = POWER_NAMES[power]
	info.kind_key = "UNLOCK_POWER"
	info.title = TranslationServer.translate("POWER_%s_NAME" % key.to_upper())
	info.text = TranslationServer.translate("POWER_%s_DESC" % key.to_upper())
	var frames_path: String = POWER_FRAMES_PATH % key
	if ResourceLoader.exists(frames_path):
		info.sprite_frames = load(frames_path)
	info.icon = load("res://assets/ui/power_%s.png" % key)
	info.accent = POWER_COLORS[power]
	return info

## Datos del sector número `number` (desde 1); null si no existe.
static func from_sector(number: int) -> UnlockInfo:
	if number < 1 or number > GameData.levels.size():
		return null
	var level: LevelData = GameData.levels[number - 1]
	var info: UnlockInfo = UnlockInfo.new()
	info.kind_key = "UNLOCK_SECTOR"
	info.title = TranslationServer.translate(level.sector_name)
	info.text = TranslationServer.translate("UNLOCK_SECTOR_TEXT")
	var path: String = SectorRadar.SHIP_DIR + "radar_%s.png" % SectorRadar.SHIP_FILES[level.radar_ship]
	if ResourceLoader.exists(path):
		info.icon = _crop_to_content(load(path) as Texture2D)
	info.accent = SECTOR_COLOR
	info.icon_tint = SECTOR_COLOR
	return info

# Recorta los bordes transparentes, para que el dibujo (y no la imagen) quede centrado.
static func _crop_to_content(texture: Texture2D) -> Texture2D:
	if texture == null:
		return null
	var used: Rect2i = texture.get_image().get_used_rect()
	if used.size == Vector2i.ZERO or used.size == Vector2i(texture.get_size()):
		return texture
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(used)
	return atlas
