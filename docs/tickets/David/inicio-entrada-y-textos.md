# Pantalla de inicio: entrada a la oficina y textos

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al elegir una partida, la animación que destapa la oficina parece llegar medio cortada, o más rápida que la que tapa la pantalla de ranuras. Además, el título dice "HAZ CLIC O PULSA INTRO", pero la tecla se llama Enter y Espacio también vale. Y la cabecera debería decir "SELECCIONA UNA PARTIDA".

## Qué hay que hacer
- **Entrada a la oficina:** comprobar si el destapado (`wipe.uncover`, `UNCOVER_TIME`) se ve cortado o más rápido que el tapado (`wipe.cover`, `COVER_TIME`). Por ejemplo, si al instanciar `MainMenu` se pierden fotogramas del principio, o si los tiempos y curvas no casan. Si es así, arreglarlo para que el destapado se vea entero y con el mismo ritmo que el tapado. Si no pasa, decirlo con lo que se ha medido.
- **Texto del título** (`START_CLICK_OR_ENTER`, ES y EN): cambiar "INTRO" por "ENTER". Buscar una forma de no mentir ni sobrecargar el texto, porque valen clic, Enter y Espacio (por ejemplo "PULSA CUALQUIER… " no vale, porque las demás teclas no hacen nada). Elegirla y explicarla al usuario. Idealmente, sin cambiar los controles (`ContinueInput`).
- **Cabecera de ranuras** (`START_SELECT_SAVE`): "SELECCIONA UNA PARTIDA" (EN: "SELECT A SAVE").
- Reimportar los `.translation`.

## Qué leer
- docs/design/menu.md › "Pantalla de inicio" (Entrar, teclas para seguir) y "ScreenWipe"
- scripts/screens/StartScreen.gd › `_enter_slot()`, `_open_main_menu()`, `_open_scene()`, constantes `COVER_TIME`, `UNCOVER_TIME`, `HOLD_TIME`
- scripts/ScreenWipe.gd (o donde esté `ScreenWipe`) › `cover()`, `uncover()`
- translations/textos.csv › `START_CLICK_OR_ENTER`, `START_SELECT_SAVE`

## Archivos que toca
- scripts/screens/StartScreen.gd
- el script de `ScreenWipe` (si hace falta)
- translations/textos.csv (y sus .translation)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` sin argumentos (pantalla de inicio).
2. El título dice el texto nuevo. Al pasar a las ranuras, la cabecera dice "// SELECCIONA UNA PARTIDA".
3. Elegir una partida que ya tenga el tutorial hecho: el tapado y el destapado de la oficina se ven enteros y al mismo ritmo.
