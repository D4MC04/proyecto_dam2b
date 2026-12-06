# Diálogos de NOVA con pausas y saltos de página

Estado: aceptada
Espera a: nombres-torretas-panel
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
NOVA suelta todo de golpe o cambia de página a mitad de frase con un «-». Queremos que pueda decir algo corto («¡Hola, Comandante!»), parar con la flecha y, al hacer clic, seguir escribiendo debajo sin borrar lo anterior, para que suene más natural. El texto decide dónde va cada pausa y cada salto de página.

## Qué hay que hacer
- Dos marcas en los textos del CSV:
  - Salto de página: `|` (como ya hay). Borra y empieza página nueva tras el clic.
  - Pausa: una marca nueva (elegir un carácter que no salga en ningún texto y proponérselo al usuario). NOVA para ahí con la flecha y, tras el clic, sigue escribiendo en la misma página, a continuación de lo que ya hay.
- Quitar la paginación automática y el guion de continuación (`PAGE_CONTINUES`, `_paginate`, `_split_sentences`, `_split_by_lines` en `TutorialHints.gd`): las frases siempre acaban y siempre hay clic. Solo cortan las marcas.
- Que los tres diálogos de NOVA se comporten igual: `IntroDialog`, `TutorialHints` y `OfficeTutorial`. La llamada de socorro (`INTRO_CALL_1..4`, una clave por página) puede pasar a una sola clave con `|` si así es más simple.
- Repasar los textos actuales (`INTRO_CALL_*`, `TUTORIAL_*`, `OFFICE_TUTORIAL_*`, en español e inglés) para que cada página quepa en su recuadro ahora que no se corta sola, poniendo `|` donde haga falta. Las pausas no se añaden por su cuenta: se dejan para el usuario.
- Panel de balanceo, pestaña Diálogos:
  - Que se vea claro dónde hay una pausa y dónde un salto de página.
  - Un máximo por página: que avise cuando el texto de una página ya no cabe en el recuadro. Mejor que mida con el ancho, el tamaño de letra y las líneas del recuadro de cada diálogo, como el juego, que con un número fijo de caracteres; si no se puede, un máximo de caracteres por recuadro.
  - Quitar el aviso ⚠ de «bastante más larga que las demás» si con el máximo ya no sirve.
- Actualizar en `docs/CLAUDE-CODE.md` la pestaña Diálogos (cómo se ponen pausas y saltos).

## Qué leer
- docs/design/ui.md › "Tutorial del nivel de emergencia" (recuadro y "Pasar mensajes")
- docs/design/menu.md › "Llamada de socorro" y "Tutorial de la oficina"
- docs/CLAUDE-CODE.md › "Panel de balanceo" (pestaña Diálogos)
- scripts/level_ui/TutorialHints.gd › `_paginate()`, `_show_page()` y cómo se pasa de página
- scripts/main_menu/IntroDialog.gd, scripts/main_menu/OfficeTutorial.gd
- tools/balance/dialogs.js

## Archivos que toca
- scripts/level_ui/TutorialHints.gd
- scripts/main_menu/IntroDialog.gd
- scripts/main_menu/OfficeTutorial.gd
- translations/textos.csv (y sus `.translation` reimportados)
- tools/balance/dialogs.js, tools/balance/style.css
- docs/design/ui.md, docs/design/menu.md, docs/CLAUDE-CODE.md

## Cómo se prueba a mano
1. Poner una pausa en la primera frase de la llamada de socorro desde el panel, guardar y reimportar.
2. `/test` con una partida nueva: NOVA dice la primera parte y para con la flecha; al hacer clic sigue debajo sin borrar lo anterior; con `|` cambia de página.
3. Jugar el nivel de emergencia y el tutorial de la oficina: ningún texto se sale del recuadro ni lleva «-» al final.
4. En el panel, alargar una página hasta que no quepa: debería avisar.
