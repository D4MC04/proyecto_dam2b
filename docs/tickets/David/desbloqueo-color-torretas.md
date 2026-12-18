# Cada torreta se desbloquea con su color

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 1 · imagen (el aviso de las 10 torretas, cada una con su color)

## Por qué
En los avisos de desbloqueo, cada poder sale con su color pero todas las torretas salen en cian. Con el suyo se distinguen y se recuerdan mejor.

## Qué hay que hacer
- El color característico de cada torreta que se desbloquea, sacado de su paleta, en el aviso "TORRETA NUEVA": etiqueta, marco del icono y rayos de luz. Igual que `POWER_COLORS` con los poderes.
- Enseñar el boceto con todas juntas y esperar el visto bueno de David antes de tocar el juego.
- Solo en el aviso de desbloqueo: la ficha de la barra izquierda sigue en cian (`get_inspect_accent()` no cambia).
- Una torreta sin color puesto sale en cian, sin fallar.
- Dejar escrito en la skill `mejora` (y en `design/reglas.md` si encaja) que, al rediseñar una torreta, hay que revisar su color de desbloqueo y cambiarlo si cambia su paleta, diciendo dónde está.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › "VictoryScreen" ("Desbloqueos" y "Rayos de los desbloqueos")
- docs/design/art.md › "Paleta"
- scripts/resources/UnlockInfo.gd
- scripts/autoloads/GameData.gd › `turret_order`
- .claude/skills/mejora/SKILL.md › "Cómo se trabaja"

## Archivos que toca
- scripts/resources/UnlockInfo.gd
- .claude/skills/mejora/SKILL.md, .claude/skills/design/reglas.md
- docs/design/ui.md, docs/design/art.md

## Cómo se prueba a mano
1. Con una partida nueva, ganar el primer sector: el aviso de la torreta nueva sale en su color (etiqueta, marco y rayos).
2. Ganar otro sector que dé otra torreta: sale en un color distinto.
3. Pulsar una torreta en la tienda: su ficha sigue en cian.
