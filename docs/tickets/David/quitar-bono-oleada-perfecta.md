# Quitar el dinero extra por oleada perfecta

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
El dinero extra por limpiar una oleada sin que llegue ninguna nave es una mecánica deficiente.

## Qué hay que hacer
- Quitar los 25 € por oleada perfecta y el aviso «PERFECTA» que los anuncia.
- El logro «Defensa perfecta» y el contador de oleadas perfectas se quedan: no dan dinero.
- Quitarlo también de las cuentas de dinero del panel de balanceo y de la skill `waves`.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/niveles.md › "Escena Level", "LevelState" y "Dificultad frente a dinero"
- scripts/level/Level.gd › `_on_wave_cleared()`
- scripts/level/LevelState.gd › `PERFECT_WAVE_BONUS`
- tools/balance/levels.js › `PERFECT_WAVE_BONUS`
- `.claude/skills/waves/` › Grep de "perfecta"

## Archivos que toca
- scripts/level/Level.gd y LevelState.gd
- translations/textos.csv (`AWARD_PERFECT`)
- tools/balance/levels.js
- .claude/skills/waves/SKILL.md
- docs/design/niveles.md

## Cómo se prueba a mano
1. Jugar el nivel 1 y limpiar una oleada sin que llegue ninguna nave.
2. No debería salir «PERFECTA» ni sumar 25 €.
