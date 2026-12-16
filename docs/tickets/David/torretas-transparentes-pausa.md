# Las torretas no se transparentan al pausar

Estado: aceptada
Espera a: tutorial-nivel-revamp
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al pausar el juego las torretas se ven transparentes y se ve la placa por debajo del cañón. Ya se arregló algo parecido en el holograma de construir, pero sigue pasando.

## Qué hay que hacer
- Reproducirlo primero con capturas del juego, antes y durante la pausa (desplegada y plegada). La causa no está clara leyendo el código. Probar torretas en reposo, girando, disparando, recién colocadas (holograma a medias), recién mejoradas, con el escaneo del Amplificador, apagadas por EMP y la Minigun con los tubos arrancando o parando (`UnlitCannon`).
- Arreglar la causa: la transparencia, cuando la haya, es de la torreta entera y nunca deja ver la placa a través del cañón.
- Revisar y arreglar los demás sitios donde pase lo mismo. Como mínimo:
  - El foco del tutorial: `TutorialHints` copia base y cañón sobre el oscurecido con el material del holograma, pero en una capa que no es un grupo de canvas, así que la placa puede verse a través del cañón.
  - La derrota y la victoria (cámara lenta y juego parado) y la copia que se encoge al vender.
  - La vista previa al colocar, la tienda, la ficha y la Navedex.
- No cambiar cómo se ven las animaciones cuando van bien.

## Qué leer
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender" y "Tubos rotativos"
- docs/design/ui.md › "PauseMenu" y "Tutorial del nivel de emergencia"
- scripts/entities/Turret.gd › `play_build()`, `_set_canvas_group()`, `flash_amp()`, `play_upgrade()`, `play_sell()`
- scripts/entities/RotatingSprite.gd y UnlitCannon.gd
- scripts/level_ui/TutorialHints.gd › `_sync_material_layers()`, `_draw_material_layer()`
- resources/shaders/hologram_build.gdshader

## Archivos que toca
- scripts/entities/Turret.gd, RotatingSprite.gd o UnlitCannon.gd (donde esté la causa)
- scripts/level_ui/TutorialHints.gd
- resources/shaders/ (si hace falta)
- docs/design/torretas.md y ui.md

## Cómo se prueba a mano
1. Colocar varias torretas distintas y pausar con Escape mientras disparan: se ven igual de sólidas que antes de pausar, también con la pausa plegada.
2. Pausar justo al colocar una y justo al mejorarla: el holograma se queda parado y la placa no se ve a través del cañón.
3. En el nivel de emergencia, colocar un cañón con NOVA señalándolo: tampoco se ve la placa.
