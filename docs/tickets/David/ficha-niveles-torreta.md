# Ver los niveles de una torreta en la ficha

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen (la ficha con las flechas y cómo se ve un nivel que aún no se ha visto)

## Por qué
Dentro de un nivel no se puede saber qué da mejorar una torreta hasta pagarla. Viendo sus niveles en la ficha se puede decidir qué mejora conviene más.

## Qué hay que hacer
- En la ficha de la barra izquierda, dos flechas a los lados de la imagen de la torreta (`IconPad`) para pasar por sus niveles: el 1, el 2 y el 3 (`TurretData.fusion`). Cambia la ficha entera: imagen, nombre, tipo, stats y descripción.
- Se tiene que ver en qué nivel se está. En el primero y en el último, la flecha que no lleva a ningún sitio sale apagada.
- **Vistos:** los niveles que ya se han construido alguna vez en esa partida guardada, el mismo criterio que la Navedex (`GameState.knows_turret()`). Los que no, se pueden abrir pero salen ocultos (silueta y "???", sin stats ni descripción); el aspecto se elige en los bocetos.
- Las torretas sin mejoras y las naves no llevan flechas.
- Funciona con la ficha de una torreta de la tienda y con la de una colocada. Una colocada se abre en su nivel actual; BAJAS, HECHO y lo del Amplificador solo salen en ese nivel.
- Mirar otro nivel no compra, no mejora ni cambia la selección: pulsar las flechas no suelta la torreta colocada (hoy, un clic en las barras la suelta en `LevelUI._input`) ni la elegida en la tienda. También funciona entre oleadas y en combate; con el juego en pausa, la barra sigue desactivada como hoy.
- Si se mejora la torreta mientras se mira, la ficha pasa a la nueva, como hoy. Si se consigue un nivel nuevo, deja de salir oculto.
- Textos nuevos, con claves en `translations/textos.csv` (solo en español; el inglés se hace antes del release).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/ui.md › "InfoPanel (ficha)", "Botones" y las funciones de `LevelUI` (`_input`)
- docs/design/art.md › "Paleta" y lo de "Barras laterales (tablet)"
- docs/design/menu.md › "Navedex" (cómo enseña las versiones y lo no visto)
- scripts/level_ui/InfoPanel.gd › `show_inspected()`, `show_sellable()`, `_show_detail()`, `_draw_icon_pad()`
- scenes/level_ui/InfoPanel.tscn › `DetailView`, `IconPad`
- scripts/level_ui/LevelUI.gd › `_input()`, `_on_inspect_requested()`
- scripts/level/LevelState.gd › `inspected`, `inspect_placed()`
- scripts/resources/TurretData.gd › `fusion`
- scripts/autoloads/GameState.gd › `knows_turret()`

## Archivos que toca
- scripts/level_ui/InfoPanel.gd
- scenes/level_ui/InfoPanel.tscn
- scripts/level_ui/LevelUI.gd
- translations/textos.csv
- docs/design/ui.md, docs/design/art.md

## Cómo se prueba a mano
1. Con una partida en la que ya se haya mejorado alguna torreta, entrar en un sector y hacer clic derecho en ella en la tienda: salen las flechas.
2. Pasar de nivel: cambian imagen, nombre y stats; los niveles no vistos salen ocultos.
3. Colocar una torreta, seleccionarla y usar las flechas: sigue seleccionada, con sus botones de mejorar y vender.
4. Mejorarla a un nivel que no se había visto: la ficha enseña el nuevo y ya no sale oculto.
5. Inspeccionar una nave: no hay flechas.
