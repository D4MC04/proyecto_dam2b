# Fundido de entrada suave al abrir el juego

Estado: aceptada
Espera a: subtitulos-titulo
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El fundido de entrada al abrir el juego no es progresivo: se ven los pasos de opacidad y queda cutre. Tiene que ser igual que ahora, pero suave.

## Qué hay que hacer
- Averiguar por qué el fundido va a saltos. Mirar primero el de la pantalla de título (`StartScreen._ready`: `title_block` y `press_key_label`); si el usuario se refiere a otro (por ejemplo, la llamada de NOVA), confirmarlo con él. Puede ser por la forma de dibujar (texto o sprites de píxel, fuentes, `CanvasGroup`), por los ajustes de render o por la propia animación.
- Arreglarlo para que el fundido se vea continuo, con la misma duración y el mismo recorrido de ahora.

## Qué leer
- scripts/screens/StartScreen.gd › `_ready()`, `_fade_title()`
- scenes/StartScreen.tscn (`title_block`)
- project.godot › `[rendering]` y `[display]`

## Archivos que toca
- scripts/screens/StartScreen.gd, scenes/StartScreen.tscn
- docs/design/menu.md (si cambia lo que describe)

## Cómo se prueba a mano
1. `/test` sin argumentos.
2. El título y «pulsa una tecla» deberían aparecer con un fundido continuo, sin saltos visibles.
