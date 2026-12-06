# Diálogos: flecha más arriba y la última palabra sale ya abajo

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
La flecha de «sigue» está muy pegada al borde de abajo del recuadro. Y cuando la última palabra de una línea no cabe, empieza a escribirse arriba y, al no caber, salta a la línea de abajo: queda feísimo.

## Qué hay que hacer
- Subir un poco la flecha de «sigue» para que su margen con el borde de abajo sea parecido al del lado derecho. En los tres diálogos de NOVA (`IntroDialog`, `TutorialHints`, `OfficeTutorial`).
- Que el texto que se escribe letra a letra ya sepa dónde va a cortar cada línea: una palabra que no cabe en la línea empieza a escribirse directamente en la siguiente. Por ejemplo, calcular los saltos de línea del texto completo antes de escribirlo y meterlos en el texto, o lo equivalente. Que funcione también con las pausas (`*`) y los saltos de página (`|`).

## Qué leer
- docs/design/ui.md › "Tutorial del nivel de emergencia" (recuadro, flecha y "Pasar mensajes")
- scripts/level_ui/TutorialHints.gd › `_draw_continue_arrow()` y cómo escribe la página
- scripts/main_menu/IntroDialog.gd, scripts/main_menu/OfficeTutorial.gd
- las escenas de los tres (nodo `ContinueArrow`)

## Archivos que toca
- scripts/level_ui/TutorialHints.gd, scenes/level_ui/TutorialHints.tscn
- scripts/main_menu/IntroDialog.gd, scripts/main_menu/OfficeTutorial.gd, scenes/main_menu/ o MainMenu.tscn (sus recuadros)
- docs/design/ui.md, docs/design/menu.md

## Cómo se prueba a mano
1. `/test` con una partida nueva (llamada de NOVA) y en el nivel de emergencia.
2. La flecha debería quedar separada del borde de abajo como del lado.
3. Ninguna palabra debería empezar en una línea y saltar a la siguiente mientras se escribe.
