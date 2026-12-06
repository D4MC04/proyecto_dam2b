# Mapa de teclas y gestión de las teclas

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Ahora Tabulador, Escape y otras teclas cuentan como «cualquier tecla» en la pantalla de título y en los diálogos y los saltan. Antes de cambiar nada, el usuario quiere ver qué hace cada tecla en todo el juego.

## Qué hay que hacer
Fase 1 (sin tocar código):
- Repasar todo el juego (pantalla de título, ranuras, oficina y sus paneles, Navedex, opciones, niveles, pausa, victoria y derrota, diálogos de NOVA, panel de acceso, poderes, velocidad, AUTO…) y darle al usuario una tabla: tecla o acción del `InputMap` → qué hace y dónde (script y función).
- Aparte, la lista de sitios que reaccionan a cualquier tecla o clic (`_input`/`_unhandled_input` que no miran qué tecla es), con qué teclas no deberían contar ahí.
- Parar y esperar a que el usuario diga qué cambiar.

Fase 2: hacer los cambios que pida el usuario y documentarlos donde toque.

## Qué leer
- project.godot › `[input]`
- Grep de `_input`, `_unhandled_input`, `_gui_input`, `is_action`, `InputEventKey` en scripts/

## Archivos que toca
- Fase 1: ninguno.
- Fase 2: los scripts que salgan (StartScreen, IntroDialog, TutorialHints, OfficeTutorial…), project.godot y docs/design/ afectados.

## Cómo se prueba a mano
1. Fase 1: leer la tabla.
2. Fase 2: `/test` y comprobar que Tabulador y Escape ya no saltan la pantalla de título ni los diálogos (y lo demás que se haya cambiado).
