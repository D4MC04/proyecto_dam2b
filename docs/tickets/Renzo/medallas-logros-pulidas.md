# Medallas de logros más pulidas y que se entiendan

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium
Bocetos: 3 · imagen (los símbolos de las 11 medallas juntos, en la vitrina, en bronce, plata y oro)

## Por qué
En la vitrina de la oficina, varios símbolos de las medallas se ven torcidos o mal dibujados (la estrella de Primera victoria se ve rara) y otros no se parecen a lo que significan (el de Torretas, la "rampa" del de Fusiones…). Con solo mirar el símbolo se tiene que entender de qué es el logro, que se vea limpio y que tenga la identidad del juego (espacio, naves, torretas, estación), no iconos genéricos.

## Qué hay que hacer
- Rediseñar el símbolo de cada medalla de `GameState.ACHIEVEMENTS`: first_win, flawless, all_levels, wins, kills, seen, turrets, fusions, powers, perfect_waves y hacker. Que cada uno cuente su logro con algo del juego (p. ej. una torreta para Torretas, la estación con escudo para Sin daño, una nave para Bajas, un sector o el radar para Todos los niveles), simétrico donde toque y sin píxeles sueltos o escalones raros.
- Mantener disco, anilla, cinta y pasador y el teñido por fase (`AchievementTint`): solo cambian los símbolos.
- Los PNG de la vitrina salen de `scripts/tools/office/gen_right.py`: cambiar ahí los símbolos y volver a lanzar `make_office.py`; no editar los PNG a mano.
- Rehacer también los iconos de los avisos de logro (`assets/ui/achievements/*.png`, los usa `AchievementToast`) con los mismos símbolos, para que coincidan.
- Seguir la skill `design`: primero los bocetos y que Renzo elija.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Oficina" (fila `MedalCase`) y el párrafo "Dibujos"
- docs/design/art.md
- scripts/tools/office/gen_right.py › las medallas
- scripts/main_menu/AchievementTint.gd

## Archivos que toca
- scripts/tools/office/gen_right.py (y lo que reescriba `make_office.py`: `assets/sprites/office/medal_*.png`)
- assets/ui/achievements/*.png
- docs/design/menu.md

## Cómo se prueba a mano
1. Abrir la oficina con `--office --medals` (todos los logros, en bronce, plata y oro).
2. Girar a la vista derecha (vitrina).
3. Cada medalla debería verse limpia y entenderse qué logro es solo por su símbolo; pasar el ratón por encima para comprobarlo con su nombre.
4. Conseguir un logro en partida y ver que el aviso usa el mismo símbolo.
