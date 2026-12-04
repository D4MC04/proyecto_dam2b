# La tablet de la oficina enseña lo mismo que la Navedex

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium
Bocetos: 3 · imagen

## Por qué
La tablet de la mesa (`ArchiveTablet`) y la Navedex que se abre al pulsarla no se parecen: fuera se ve una nave en holograma con unas líneas y 4 fichas; dentro, una vitrina con un mapa y naves volando, el nombre, las pestañas de nivel, los stats con barra y el carrusel. Al hacer zoom parece que se abre otra cosa.

## Qué hay que hacer
- Enseñar a Renzo 3 bocetos (capturas de la oficina) de la pantalla de la tablet pequeña imitando la Navedex por dentro, en miniatura y a su escala: vitrina arriba (un trozo de mapa con una nave cruzando), línea del nombre, unas filas de stats con su barra, la fila del carrusel con sus celdas, y el piloto encendido sobre NAVES. Esperar a que elija uno.
- Pintarlo en `ArchiveTablet` (en `_draw_object()` y lo que haga falta), con la misma paleta (`OfficePaint`) y que el zoom (`_set_tablet_zoom`) pase de una a otra sin salto: lo de fuera y lo de dentro deben coincidir en sitio y forma.
- Mantener lo que hace con el ratón encima (sube, luz de la bandeja, escaneo), adaptado a lo nuevo si hace falta.
- Seguir la skill `design`. No tocar la Navedex por dentro.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › tabla de objetos de la oficina, fila `ArchiveTablet`; "Navedex" (puntos "Terminal", "Vitrina", "Stats con barra" y torretas)
- docs/design/art.md (paleta y estilo de UI)
- scripts/main_menu/ArchiveTablet.gd
- scripts/screens/MainMenu.gd › `_set_tablet_zoom()`
- scripts/tools/office/gen_center.py (si la pantalla sale de `tablet.png`)

## Archivos que toca
- scripts/main_menu/ArchiveTablet.gd
- scripts/tools/office/gen_center.py y su `tablet.png` (si hace falta)
- docs/design/menu.md

## Cómo se prueba a mano
1. Abrir el juego e ir a la oficina.
2. Mirar la tablet de la mesa: se reconoce la Navedex (vitrina con nave, nombre, stats con barra, carrusel).
3. Pasar el ratón por encima y pulsarla: el zoom lleva a la Navedex sin que cambie de golpe lo que se ve.
