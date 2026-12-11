# Al acercarse a opciones y a stats no se ve el borde de la vista de al lado

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al hacer zoom a la consola de opciones (vista central) y al monitor de stats (vista izquierda) asoma, en el lado derecho, el borde de la vista que va a la derecha en la oficina (las vistas van una al lado de otra en `Views`). Se ve muy mal.

## Qué hay que hacer
- Que durante esos dos zooms y ya acercados no se vea nada de la vista vecina: en su lugar, una continuación "falsa" de la vista en la que estás (la pared, el techo, el suelo y la consola o lo que toque siguen como si la habitación continuara), sin cortes ni saltos durante el zoom ni al volver.
- Es un arreglo de algo que ya existe: implementarlo directo (sin bocetos), siguiendo la skill `design` y sus reglas. Si la continuación sale de los generadores de la oficina, se cambian los generadores y se vuelven a lanzar (los PNG y `OfficeLayout.gd` no se editan a mano).
- Comprobar que el resto de zooms (tablet, radar, panel de acceso) y el giro de la silla siguen igual.

## Qué leer
- docs/design/menu.md › "Oficina" (párrafos **Dibujos** y **Nodos**) y "Comportamiento" › **Zoom a un objeto** y **Consola de opciones**
- scripts/screens/MainMenu.gd › `_zoom_office()`, `_set_options_zoom()`, `_set_stats_zoom()`
- scripts/tools/office/make_office.py, gen_left.py, gen_center.py, pixkit.py (solo si la continuación se genera ahí)

## Archivos que toca
- scripts/screens/MainMenu.gd
- scenes/MainMenu.tscn (si hace falta un nodo nuevo)
- scripts/tools/office/*.py y sus PNG (si hace falta)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` en la oficina.
2. Pulsar la consola de opciones: durante el zoom y acercado, el lado derecho sigue la vista central; no asoma la vitrina ni el borde de la vista derecha.
3. Girar a la izquierda y pulsar el monitor de stats: igual, no asoma la vista central.
4. Cerrar los dos (Escape o clic fuera): vuelve bien, sin saltos.
