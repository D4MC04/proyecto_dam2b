# Reajustar las oleadas del nivel de emergencia

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Con los cambios de balance, las oleadas del tutorial arrasan y es injugable. Tienen que volver a cumplir su función.

## Qué hay que hacer
Rehacer `emergency_1..3.tres` (y lo que haga falta del nivel, sin tocar stats de torretas ni naves) para que se cumpla:
- **Oleada 1:** solo Darts y Wasps. Con los 3 Cañones de plasma del tutorial se gana sin recibir daño. Da justo 200 €, lo que cuesta mejorar uno.
- **Oleada 2:** con dos normales y uno mejorado, se mejore el que se mejore, se pasa siempre. Da el dinero justo para mejorar los otros dos. Los Corsairs aparecen a partir de esta.
- **Oleada 3:** con dos normales y uno mejorado (o, por lo que sea, uno normal y dos mejorados) se pasa recibiendo algo de daño. Con los tres mejorados, sin recibir daño.
- Comprobarlo con varias colocaciones, no solo la que señala NOVA.
- Seguir la skill `waves` (oleadas en sus `.tres` o con el panel, no con `make_waves.gd`).

## Qué leer
- .claude/skills/waves/SKILL.md y su reglas.md
- docs/design/niveles.md › "Nivel de emergencia"
- docs/design/ui.md › "Tutorial del nivel de emergencia" (cuándo pide colocar y mejorar, y `TUTORIAL_UPGRADE_GIFT`)

## Archivos que toca
- resources/wave_data/emergency_1.tres, emergency_2.tres, emergency_3.tres
- resources/level_data/emergency.tres (solo si hace falta)
- docs/design/niveles.md

## Cómo se prueba a mano
1. `/test` en `--level=emergency`.
2. Seguir el tutorial: la oleada 1 sin daño y con 200 € justos; la 2 se pasa y da para las otras dos mejoras; la 3 se pasa con algo de daño si no mejoras todo, y sin daño con todo mejorado.
