# Revamp del tutorial de la oficina

Estado: aceptada
Espera a: tutorial-nivel-revamp
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El tutorial de la oficina (el que sale al volver del nivel de emergencia) también necesita un repaso a fondo. Va después del revamp del tutorial del nivel, para que encaje con lo que se decida allí.

## Qué hay que hacer
1. **Primero, hablarlo con el usuario.** Repasar con él cómo funciona hoy el tutorial de la oficina y decidir juntos cómo montarlo, teniendo en cuenta cómo ha quedado el tutorial del nivel. No implementar nada hasta que el usuario dé el plan por bueno.
2. Con el plan aprobado, implementarlo (pasos, textos de NOVA, foco). Lo visual sigue la skill `design`.

## Qué leer
- docs/design/menu.md › "Tutorial de la oficina" y "Comportamiento"
- docs/design/ui.md › "Tutorial del nivel de emergencia" (cómo quedó el del nivel)
- scripts/main_menu/OfficeTutorial.gd, scripts/screens/MainMenu.gd

## Archivos que toca
- scripts/main_menu/OfficeTutorial.gd
- scripts/screens/MainMenu.gd (si hace falta)
- translations/textos.csv (y sus .translation)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` con `--office-tutorial`.
2. Seguir el tutorial de la oficina: se cumple el plan acordado con el usuario.
