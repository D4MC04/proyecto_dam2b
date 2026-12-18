# Iconos de los logros

Estado: aceptada
Espera a: logros-rediseno
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen (los símbolos de todas las medallas juntos, en la vitrina)

## Por qué
Los logros nuevos necesitan icono, y varios de los que ya hay se ven torcidos o no se entienden. Con solo mirar el símbolo se tiene que saber de qué es el logro. Sustituye al ticket `medallas-logros-pulidas`.

## Qué hay que hacer
- Primero, preguntar a David cuáles de los iconos actuales quiere arreglar y cuáles se quedan. Los logros nuevos de `logros-rediseno` llevan todos icono nuevo.
- Que cada símbolo cuente su logro con algo del juego (naves, torretas, estación, sectores), no con iconos genéricos; simétrico donde toque y sin píxeles sueltos ni escalones raros.
- Mantener disco, anilla, cinta, pasador y el teñido por fase (`AchievementTint`): solo cambian los símbolos.
- Colocar las medallas en la vitrina según cuántos logros haya.
- Los PNG de la vitrina y los sitios de las medallas salen de `scripts/tools/office/gen_right.py`: cambiarlos ahí y lanzar `make_office.py`; no editar los PNG a mano.
- Rehacer con los mismos símbolos los iconos del aviso de logro (`assets/ui/achievements/*.png`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Logros", y en "Oficina" la fila `MedalCase` y el párrafo "Dibujos"
- docs/design/art.md
- scripts/tools/office/gen_right.py › las medallas
- scripts/main_menu/MedalCase.gd y scripts/main_menu/AchievementTint.gd

## Archivos que toca
- scripts/tools/office/gen_right.py (y lo que reescriba `make_office.py`: `assets/sprites/office/medal_*.png`, `scripts/main_menu/OfficeLayout.gd`)
- scripts/main_menu/MedalCase.gd
- assets/ui/achievements/*.png
- docs/design/menu.md, docs/design/art.md

## Cómo se prueba a mano
1. Abrir la oficina con `--office --medals` y girar a la vitrina.
2. Cada medalla se ve limpia y se entiende su logro solo por el símbolo; comprobarlo con su nombre al pasar el ratón.
3. Conseguir un logro en una partida: el aviso usa el mismo símbolo.
