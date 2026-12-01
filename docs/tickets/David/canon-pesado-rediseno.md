# Rediseño del Cañón pesado

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: los que diga el usuario al empezar (por defecto 3 · GIF)

## Por qué
El usuario quiere rediseñar el Cañón pesado (nivel 1). Los detalles los da él al empezar.

## Qué hay que hacer
- **Antes de leer o proponer nada, pedir al usuario los detalles del rediseño** (qué quiere cambiar y cómo, si es solo estético o también cambia el ataque, cuántos bocetos y cómo verlos) y esperar su respuesta. No adivinar.
- Seguir la skill `design` (es un diseño: bocetos primero) con lo que diga el usuario.
- Implementar el diseño elegido en los sprites del nivel 1 (`assets/sprites/turrets/turret2/`: base, hoja del cañón, bala, impacto e icono `t2_full_up.png`) y, si cambia el ataque, en sus datos.
- El nivel 2 (Cañón de asedio) no cambia salvo que el usuario lo pida, pero su animación de transformación parte de las piezas del nivel 1: rehacer `scripts/tools/make_siege_transform.gd` para que cada pieza nueva del Cañón pesado se convierta en una del de asedio (reglas de `.claude/skills/mejora/SKILL.md` › "Animación de transformación") y volver a generar `t2_transform_sheet.png`.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Datos" (fila `rocket_launcher`), "Mejorar (fusión)" (fila del Cañón de asedio), "Tipos de ataque › Bala" y "Animaciones de construir, fusionar y vender" (la del asedio)
- docs/design/art.md
- resources/turret_data/rocket_launcher.tres, resources/sprite_frames/rocket_launcher.tres y rocket_launcher_cannon.tres, resources/bullet_data/rocket_launcher_bullet.tres
- scripts/tools/make_siege_transform.gd

## Archivos que toca
- assets/sprites/turrets/turret2/
- resources/sprite_frames/rocket_launcher.tres, resources/sprite_frames/rocket_launcher_cannon.tres (si cambian los frames)
- resources/turret_data/rocket_launcher.tres, resources/bullet_data/rocket_launcher_bullet.tres (solo si cambia el ataque)
- scripts/tools/make_siege_transform.gd y la hoja `t2_transform_sheet.png` que genera
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel donde esté desbloqueado el Cañón pesado y colocarlo junto al camino.
2. Ver que se ve el diseño nuevo en reposo, al girar y al disparar (bala, explosión de área e impacto).
3. Mejorarlo a Cañón de asedio: la transformación parte del diseño nuevo, sin piezas que aparezcan de la nada, y acaba igual que el asedio en reposo.
