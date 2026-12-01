# Rediseño del Cañón doble

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: los que diga el usuario al empezar (por defecto 3 · GIF)

## Por qué
El usuario quiere rediseñar el Cañón doble (nivel 1, la torreta base). Los detalles los da él al empezar.

## Qué hay que hacer
- **Antes de leer o proponer nada, pedir al usuario los detalles del rediseño** (qué quiere cambiar y cómo, si es solo estético o también cambia el ataque, cuántos bocetos y cómo verlos) y esperar su respuesta. No adivinar.
- Seguir la skill `design` (es un diseño: bocetos primero) con lo que diga el usuario.
- Implementar el diseño elegido en los sprites del nivel 1 (`assets/sprites/turrets/turret/`: base, hoja del cañón, bala, impacto e icono `t1_full_up.png`) y, si cambia el ataque, en sus datos.
- El nivel 2 (Cañón cuádruple) y el 3 (Lanza dorada) no cambian salvo que el usuario lo pida.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Datos" (fila `turret`), "Mejorar (fusión)" (fila del Cañón cuádruple) y "Tipos de ataque › Bala"
- docs/design/art.md
- resources/turret_data/turret.tres, resources/sprite_frames/turret.tres y turret_cannon.tres, resources/bullet_data/turret_bullet.tres

## Archivos que toca
- assets/sprites/turrets/turret/
- resources/sprite_frames/turret.tres, resources/sprite_frames/turret_cannon.tres (si cambian los frames)
- resources/turret_data/turret.tres, resources/bullet_data/turret_bullet.tres (solo si cambia el ataque)
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar el nivel 1 y colocar un Cañón doble junto al camino.
2. Ver que se ve el diseño nuevo en reposo, al girar y al disparar (bala e impacto).
3. Mejorarlo a Cañón cuádruple: la mejora sigue funcionando igual.
