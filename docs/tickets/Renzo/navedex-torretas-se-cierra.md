# El juego se cierra al abrir TORRETAS en la Navedex

Estado: aceptada
Prioridad: alta
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
Al pulsar TORRETAS en la Navedex el juego se cierra. Registro del usuario (`godot.log`):
`SCRIPT ERROR: Invalid call. Nonexistent function 'set_preview_cell' in base 'Nil'.` en `_hide_preview (BuildManager.gd:179)` ← `stop_building (BuildManager.gd:30)` ← `NavedexShowcase._build_turret (229)` ← `_rebuild` ← `show_data` ← `Navedex._show_entry` ← `_select` ← `_open_tab`.
La vitrina crea un `BuildManager` sin `grid` y llama a `stop_building()`; desde el PR #184 `_hide_preview()` usa `grid.set_preview_cell(...)`, que con `grid` a null falla.

## Qué hay que hacer
- Arreglarlo en `BuildManager._hide_preview()` (por ahí pasan todos los que lo llaman): no tocar `grid` si es null. No parchear solo la Navedex.
- Repasar el resto de `BuildManager` que pueda llamarse sin `grid` desde la vitrina.
- Abrir TORRETAS y recorrer todas las torretas y sus mejoras sin errores en la consola.

## Qué leer
- scripts/level/BuildManager.gd › `stop_building()`, `_hide_preview()`
- scripts/screens/NavedexShowcase.gd › `_build_turret()`

## Archivos que toca
- scripts/level/BuildManager.gd

## Cómo se prueba a mano
1. En la oficina, abrir la tablet (Navedex) y pulsar TORRETAS: no se cierra y se ve la torreta en la vitrina.
2. Recorrer todas las torretas y sus mejoras con el carrusel y las flechas.
3. En un nivel, colocar, seleccionar y soltar torretas sigue igual.
