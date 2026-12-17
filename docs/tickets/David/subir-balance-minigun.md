# Subir el balance de la Minigun, la Damper y la Shell

Estado: aceptada
Prioridad: alta
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
David ha ajustado estos números y nombres en su PC y nunca se han subido: el resto del equipo juega con los viejos, y las oleadas del nivel 3 están hechas para los nuevos.

## Qué hay que hacer
- Poner exactamente estos valores. Están ya, sin commitear, en la carpeta principal (`C:\Users\David\Documents\Astro Artillery`): leerlos de allí sin modificar nada en ella. Si alguno no coincide con esta tabla, David lo ha cambiado después: preguntarle cuál vale.

| | Nivel 1 | Nivel 2 | Nivel 3 |
|---|---|---|---|
| `damage` (bala) | 8 → 5 | 14 → 5 | 17 → 5 |
| `radius` (alcance) | 80 → 85 | 96 → 85 | 104 → 85 |
| `attack_cooldown` | 0,4 → 0,35 | 0,3 (igual) | 0,25 (igual) |
| `overheat_shots` | 60 → 100 | 90 → 125 | 105 → 150 |
| `warmup_shots` | 30 → 25 | 45 → 25 | 52 → 25 |
| `overheat_min_cooldown` | 0,05 (igual) | 0,04 (igual) | 0,035 → 0,03 |
| `overheat_time` | 3 → 2,5 | 2 (igual) | 1,5 (igual) |
| `overheat_cool_time` | 3 → 5 | 3 → 5 | 3 → 5 |
| `spin_up_time` | 0,35 (igual) | 0,3 (igual) | 0,275 → 0,25 |

| | `hp` | `speed` | `reward` |
|---|---|---|---|
| Damper | 300 → 250 | 45 → 75 | 70 → 40 |
| Shell | 150 (igual) | 30 → 100 | 30 → 35 |

- Nombres en `translations/textos.csv`: `TURRET_MINIGUN_NAME` "Ametralladora" / "Minigun", `TURRET_MINIGUN_FUSION_NAME` "Ametralladora II" / "Minigun II", `TURRET_MINIGUN_LEVEL3_NAME` "Ametralladora III" / "Minigun III". Ninguna otra línea de ese archivo. Reimportar para regenerar los `.translation`.
- No subir el cambio de `project.godot`: es solo una línea movida de sitio.
- No cambiar ningún otro número, texto ni oleada. Avisar a David de dos cosas al acabar, sin tocarlas:
  - Las descripciones de los niveles 2 y 3 dicen "Más daño y alcance", y con estos números los tres niveles tienen el mismo daño por bala y el mismo alcance.
  - En qué otros niveles salen la Damper y la Shell, porque allí también cambian.

## Qué leer
- docs/design/torretas.md › "Mejorar (fusión)", "Sobrecalentamiento", "Tubos rotativos", la tabla de torretas, el balance (filas de la Minigun) y la fila `HEAT` del Amplificador
- docs/design/enemigos.md › filas `shell` y `damper`
- docs/design/niveles.md › "Nivel 3 a mano"

## Archivos que toca
- resources/turret_data/minigun.tres, minigun_fusion.tres y minigun_level3.tres
- resources/bullet_data/minigun_bullet.tres, minigun_fusion_bullet.tres y minigun_level3_bullet.tres
- resources/collision_shapes/minigun.tres, minigun_fusion.tres y minigun_level3.tres
- resources/enemy_data/damper.tres y shell.tres
- translations/textos.csv y los `.translation`
- docs/design/torretas.md, enemigos.md y niveles.md

## Cómo se prueba a mano
1. Jugar el nivel 3 con dinero de sobra: en la tienda, la torreta se llama Ametralladora.
2. Colocarla y mejorarla: se llama Ametralladora II y III, con 5 de daño y el mismo alcance en los tres niveles.
3. En la oleada 4 la Shell va a la misma velocidad que los Corsairs; en la 6 sale una Damper, más rápida que antes.
