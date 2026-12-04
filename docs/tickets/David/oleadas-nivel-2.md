# Oleadas del nivel 2: los tanques y el Rail

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Las oleadas del nivel 2 son anteriores a las reglas de diseño actuales. El nivel pasa a ser el de los tanques, con el Rail como torreta pensada para lidiar con ellos, y el primero con un camino que se bifurca.

## Qué hay que hacer
- **Desbloqueos**: ganar el nivel 1 desbloquea el Rail (no la Minigun) y ganar el nivel 2 desbloquea la Minigun. Las demás torretas siguen en su orden. Cambia `GameData.turret_order` y las `turrets` de los niveles.
- **Balance de naves**: aplicar los valores que el usuario ha puesto con el panel (están sin commitear en la carpeta principal) antes de diseñar:
  - `cruiser`: `hp` 150, `speed` 150, `reward` 30, `base_damage` 25
  - `ariete` (Ram): `speed` 75, `reward` 40
  - `acorazado` (Juggernaut): `speed` 75, `reward` 50, `base_damage` 40
  - `nave_agresiva`: `base_damage` 20
  - `streak`: `reward` 15
  - `spawn_spacing.tres`: 75 → 0,45 (nueva) y 100 → 0,4
- **Oleadas**: diseñar enteras las del nivel 2 con la skill `waves`. El nivel presenta el Cruiser, la Ram y el Juggernaut, y enseña a jugar con un camino que se bifurca.
- Poner al día `reglas.md` de la skill `waves` donde diga otra cosa: el nivel 2 gira en torno al Rail, no a la Minigun, y presenta tres naves.

## Qué leer
- `SKILL.md` y `reglas.md` de `.claude/skills/waves/`, y lo que pide leer su apartado 1
- docs/design/niveles.md › "Datos de nivel" (el orden de desbloqueo) y el punto "Nivel 2 a mano"
- scenes/GameData.tscn › `turret_order`

## Archivos que toca
- scenes/GameData.tscn
- resources/level_data/level_2.tres a level_9.tres (`turrets`)
- resources/wave_data/level_2*.tres
- resources/enemy_data/ y resources/spawn_spacing.tres (solo los valores de arriba)
- .claude/skills/waves/reglas.md
- docs/design/niveles.md, docs/design/enemigos.md y docs/design/torretas.md

## Cómo se prueba a mano
1. Ganar el nivel 1: debería anunciar el Rail.
2. Jugar el nivel 2 entero: hay Cañón de plasma, Lanzacohetes y Rail, y van saliendo el Cruiser, la Ram y el Juggernaut por los dos caminos.
3. Ganar el nivel 2: debería anunciar la Minigun.
