# Las barras de stats de la Navedex se mueven al cambiar

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Al cambiar de torreta, de nivel (NV 1/2/3) o de nave, las barras de los stats saltan de golpe a su nuevo largo. Que se vea cómo avanzan o retroceden deja comparar a simple vista qué sube y qué baja.

## Qué hay que hacer
- Animar el relleno y la línea cian de cada barra (`_make_stat_row()`): al cambiar de entrada, cada barra va desde el largo que tenía ese mismo stat (mismo `entry.label`) hasta el nuevo, con un tween corto (unos 0,25 s, ease out). Ahora `_show_entry()` borra y recrea las filas, así que hay que recordar el último ratio por stat (o reutilizar las filas) para saber desde dónde empezar.
- Un stat que antes no estaba (o la primera vez que se abre la pestaña, o al venir de una entrada "???") crece desde 0.
- Si se cambia rápido de entrada, la animación en curso se corta y sale desde donde iba.
- Que los píxeles sigan nítidos (largo redondeado a píxel entero en cada paso), siguiendo la skill `design` para el ritmo y el easing.
- Solo la Navedex: los `StatRow` de `InfoPanel` y `RunSummary` no cambian.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Navedex" (punto "Stats con barra")
- scripts/screens/Navedex.gd › `_show_entry()`, `_make_stat_row()`, `_stat_max`

## Archivos que toca
- scripts/screens/Navedex.gd
- docs/design/menu.md

## Cómo se prueba a mano
1. Abrir la Navedex desde la tablet de la oficina, pestaña TORRETAS.
2. Pulsar NV 1, NV 2 y NV 3 de una torreta: las barras crecen o encogen poco a poco hasta su nuevo largo.
3. Cambiar de torreta con el carrusel, y pasar a NAVES: igual, y las que aparecen nuevas crecen desde 0.
4. Pulsar varias pestañas muy rápido: las barras no dan saltos raros.
