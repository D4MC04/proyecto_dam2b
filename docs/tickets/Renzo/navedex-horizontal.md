# Navedex más grande y en horizontal

Estado: aceptada
Espera a: consola-opciones-izquierda
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen

## Por qué
La Navedex es estrecha y en vertical: el vídeo (la vitrina en vivo) y la ficha se apilan y todo sale pequeño. Más grande y apaisada se ve mejor.

## Qué hay que hacer
- Hacer la Navedex más grande y en horizontal: la vitrina en vivo (`Showcase`, `NavedexShowcase`) a la izquierda y lo demás (nombre, pestañas de versión o ficha de habilidad, descripción, stats y carrusel) a la derecha.
- Rehacer la carcasa (terminal de mano: asas, pantalla, tira de luz, botones NAVES, TORRETAS y Volver) para la nueva forma.
- La tablet de la oficina enseña la misma Navedex (`ArchiveTablet.get_face()`, `TiltedScreen`): que siga viéndose bien en la bandeja con la nueva forma, y el zoom de la tablet a la Navedex sin saltos.
- Que todo quepa con la entrada que más ocupa (hoy la Minigun) y en las dos pestañas.

## Qué leer
- docs/design/menu.md › "Navedex" y la fila `ArchiveTablet` de la tabla de "Oficina"
- scenes/Navedex.tscn › `Content`, `Box`, `Showcase`, `StatRows`, `VersionTabs`
- scripts/screens/Navedex.gd, scripts/screens/NavedexShowcase.gd
- scripts/main_menu/ArchiveTablet.gd › `get_face()`, `GROW`

## Archivos que toca
- scenes/Navedex.tscn
- scripts/screens/Navedex.gd, NavedexShowcase.gd
- assets/sprites/ (carcasa de la Navedex)
- scripts/main_menu/ArchiveTablet.gd
- docs/design/menu.md, docs/design/art.md

## Cómo se prueba a mano
1. Abrir el juego (`--office`) y pulsar la tablet de la vista central.
2. La Navedex se abre más grande y apaisada: la vitrina a la izquierda y la ficha a la derecha.
3. Pasar por naves y torretas (y sus pestañas de versión): nada se sale ni se corta.
4. Cerrar: la tablet de la oficina enseña la Navedex nueva sin deformarse.
