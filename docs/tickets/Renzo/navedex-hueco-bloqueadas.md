# Rellenar el hueco de la Navedex en lo bloqueado

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium
Bocetos: 3 · imagen

## Por qué
En la Navedex, una torreta o mejora no conocida (y una nave no vista) sale con "???" y sin descripción ni stats, así que entre las pestañas de nivel y el carrusel queda un hueco grande vacío que se ve raro.

## Qué hay que hacer
- Enseñar a Renzo 3 bocetos (capturas del juego) de qué poner en ese hueco y esperar a que elija. Ideas: las filas de stats con su nombre e icono pero el valor en "???" y sin barra; un texto tipo "BLOQUEADA · se desbloquea en el sector N" (`UnlockInfo`) o "Se conoce al construirla" en las mejoras; un recuadro "SIN DATOS" con el estilo de la tablet.
- Aplicar el elegido en torretas, mejoras y naves no vistas (en naves, "aún no vista" en vez de cómo desbloquear), sin cambiar la vitrina, las pestañas de nivel ni el carrusel.
- No cambia el candado en sí: eso es el ticket `candado-bloqueadas`.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Navedex" (puntos "Stats con barra", torreta "conocida" y enemigo "visto")
- docs/design/art.md (paleta y estilo de UI)
- scripts/screens/Navedex.gd › `_show_entry()`, `_make_stat_row()`, `_is_known()`
- scripts/resources/UnlockInfo.gd (en qué sector se desbloquea cada torreta)

## Archivos que toca
- scripts/screens/Navedex.gd
- scenes/Navedex.tscn (si hace falta un nodo nuevo)
- translations/textos.csv (textos nuevos)
- docs/design/menu.md

## Cómo se prueba a mano
1. Con una partida poco avanzada, abrir la Navedex desde la tablet de la oficina.
2. TORRETAS: ir a una torreta con candado y a la mejora no construida de una conocida. NAVES: ir a una no vista.
3. El hueco entre las pestañas y el carrusel ya no está vacío: se ve lo del boceto elegido.
