# Pestaña de textos del juego en el panel de balanceo

Estado: aceptada
Espera a: panel-autocarga
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Las descripciones de torretas y naves, los logros y textos parecidos solo se cambian tocando el CSV a mano. Hace falta una pestaña para ellos, aparte de Diálogos (que es de personajes). Los textos de interfaz (botones, cabeceras, «Estación»…) no entran.

## Qué hay que hacer
- Una pestaña nueva («Textos» o similar) con los textos descriptivos de `translations/textos.csv`, agrupados por tema y con español e inglés lado a lado, como Diálogos:
  - Torretas: nombre y descripción (`TURRET_*_NAME`, `TURRET_*_DESC`).
  - Naves: nombre y descripción (`ENEMY_*_NAME`, `ENEMY_*_DESC`).
  - Habilidades de las naves (`ABILITY_*_NAME`, `ABILITY_*_TEXT`).
  - Logros (`ACH_*_NAME`, `ACH_*_DESC`).
  - Cualquier otro grupo de textos descriptivos del mismo estilo que aparezca al repasar el CSV (por ejemplo, poderes o sectores). Enseñar al usuario la lista de grupos antes de cerrarla.
- Fuera: textos de interfaz (`BTN_*`, `STAT_*`, `HUD_*`, `OPT_*`, `HEADER_*`…) y los diálogos de NOVA, que siguen en Diálogos.
- Reutilizar la lectura, el buscador y el guardado del CSV de Diálogos (solo las filas editadas) y su aviso de reimportar.

## Qué leer
- docs/CLAUDE-CODE.md › "Panel de balanceo" (pestaña Diálogos)
- tools/balance/dialogs.js (grupos, «Resto de claves», guardado del CSV)
- translations/textos.csv (prefijos de las claves)

## Archivos que toca
- tools/balance/ (pestaña nueva, index.html, app.js, dialogs.js si se comparte código)
- docs/CLAUDE-CODE.md

## Cómo se prueba a mano
1. Abrir el panel en la carpeta del ticket, pestaña nueva.
2. Cambiar la descripción de una torreta y la de una nave; Guardar y reimportar el CSV.
3. `/test`: la ficha de la torreta y la de la nave deberían enseñar el texto nuevo.
