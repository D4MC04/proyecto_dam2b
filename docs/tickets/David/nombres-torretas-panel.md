# Nombres de las torretas editables en el panel de balanceo

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Ahora el nombre de cada torreta se ve en el panel pero no se puede cambiar: hay que tocar el CSV a mano.

## Qué hay que hacer
- En la pestaña Torretas, la columna del nombre pasa a ser editable, en español y en inglés.
- El nombre es una clave de traducción (`TURRET_<x>_NAME`): al guardar se escribe su fila de `translations/textos.csv` (solo esa fila), igual que guarda la pestaña Diálogos. No se cambia la clave del `.tres`.
- Recordar en el aviso de guardar que hay que reimportar el CSV, como en Diálogos.

## Qué leer
- docs/CLAUDE-CODE.md › "Panel de balanceo" (pestañas Torretas y Diálogos)
- tools/balance/turrets.js › `rowName()` y la columna `id: "name"`
- tools/balance/dialogs.js (cómo lee y guarda el CSV)

## Archivos que toca
- tools/balance/turrets.js
- tools/balance/dialogs.js o tools/balance/project.js (si se comparte el guardado del CSV)
- docs/CLAUDE-CODE.md

## Cómo se prueba a mano
1. Abrir el panel en la carpeta del ticket, pestaña Torretas.
2. Cambiar el nombre de una torreta y guardar; reimportar el CSV.
3. `/test`: la torreta debería salir con el nombre nuevo en la tienda y en su ficha.
