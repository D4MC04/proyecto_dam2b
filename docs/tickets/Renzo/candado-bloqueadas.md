# Un candado mejor para las torretas bloqueadas

Estado: propuesta
Espera a: navedex-bloqueadas
Prioridad: baja
Modelo recomendado: sonnet
Esfuerzo recomendado: medium
Bocetos: 3 · GIF

## Por qué
El candado actual se ve muy simple. Falta dar con un diseño que guste y que vaya con la temática (la Navedex es la tablet de la comandancia).

## Qué hay que hacer
- Antes de dibujar, preguntar a Renzo si tiene una imagen o un juego de referencia o una idea nueva.
- Diseñar el aspecto de una torreta bloqueada y ponerlo, cuando haya uno que le guste, en la Navedex (carrusel y vitrina, también en las mejoras nunca construidas) y en la tienda de los niveles.
- Ya rechazados: candado dorado con cadenas en aspa, doble cadena horizontal, cerrojo anclado, cadenas de plasma, cadena en órbita, cierre magnético, torreta atada, con garfios o enrollada en cadenas, silueta con "?", compuerta blindada, holograma sin descifrar, expediente clasificado y plano sin descargar.
- Lo que más se acercó (sin convencer): la torreta en gris con todos sus tonos y un candado dorado en el centro. Pidió más detalle; la "S3" para el sector no se entendía.
- Quejas: candado plano, sin gracia al moverse.

## Qué leer
- docs/design/menu.md › "Navedex"
- docs/design/ui.md › "TurretButton" (Bloqueado)
- scripts/level_ui/TurretButton.gd › `_get_locked_texture()`, `_build_locked_image()`
- scripts/screens/Navedex.gd › `_ready()`, `_select()`
- scripts/screens/NavedexShowcase.gd › `_build_turret()`

## Archivos que toca
- scripts/level_ui/TurretButton.gd
- scripts/screens/Navedex.gd
- scripts/screens/NavedexShowcase.gd
- scripts/tools/ (generador del candado, si es un sprite)
- docs/design/menu.md, docs/design/ui.md, docs/design/art.md

## Cómo se prueba a mano
1. Abrir la Navedex › TORRETAS con una partida poco avanzada: las bloqueadas llevan el candado nuevo.
2. Empezar un nivel: en la tienda, las bloqueadas llevan el mismo.
