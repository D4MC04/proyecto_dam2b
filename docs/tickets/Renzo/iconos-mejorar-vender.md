# Iconos más claros para Mejorar y Vender

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium
Bocetos: 3, en mini-escena en el juego (teclas 1 a 3), fieles al estilo del juego

## Por qué
Al seleccionar una torreta colocada salen dos botones pequeños iguales, con un icono y un precio. No se entiende bien qué hacen, sobre todo Vender: es gris, y al primer clic solo se abre la tapa de la papelera, sin que se note que hay que pulsar otra vez.

## Qué hay que hacer
- Solo con iconos y color, sin palabras en los botones (lo eligió el usuario).
- Iconos más grandes, con el precio debajo o al lado, y los dos botones del mismo tamaño.
- Mejorar en verde y Vender en rojo, también en el borde, para distinguirlos de un vistazo. Con el ratón encima, más vivos.
- Vender con un icono que se entienda mejor (por ejemplo, la papelera más grande y clara, o una moneda con una flecha de vuelta). Cada boceto propone una idea distinta.
- Al primer clic en Vender, un cambio fuerte (color, icono) que deje claro que espera un segundo clic. Se quita al cambiar de torreta o soltarla, como ahora.
- Mejorar apagado por falta de dinero se tiene que distinguir claramente de encendido.
- Sin cambiar el comportamiento: dos clics para vender, precios, sitio sobre la torreta (o debajo si no cabe), sin salirse del área y sin cambiar de tamaño al confirmar.
- Los iconos nuevos salen de un generador en `scripts/tools/`.
- Comprobar que el foco del tutorial del nivel de emergencia sigue señalando el botón de Mejorar.

## Qué leer
- docs/design/ui.md › "TurretActions (mejorar y vender)"
- docs/design/art.md › "Iconos de interfaz" y "Paleta"
- scripts/level_ui/TurretActions.gd
- scripts/level_ui/TutorialHints.gd › `_control_hole(turret_actions.upgrade_button, true)`

## Archivos que toca
- scripts/level_ui/TurretActions.gd
- scenes/level_ui/TurretActions.tscn
- assets/ui/ (iconos de mejorar y vender) y su generador en scripts/tools/
- docs/design/ui.md, docs/design/art.md

## Cómo se prueba a mano
1. En el nivel 2 con dinero de sobra, colocar una torreta y seleccionarla: se ve de un vistazo cuál mejora (verde) y cuál vende (rojo).
2. Pulsar Vender una vez: cambia mucho y no vende. Pulsar otra vez: vende.
3. Pulsar Vender una vez y seleccionar otra torreta: vuelve a su estado normal.
4. Sin dinero suficiente, Mejorar se ve apagado.
5. Con una torreta pegada al borde de arriba y otra al lateral, los botones no se salen.
6. El nivel de emergencia señala bien el botón de Mejorar.
