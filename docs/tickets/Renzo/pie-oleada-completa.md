# El pie de la barra se pisa en "OL. 10/10 COMPLETA"

Estado: aceptada
Prioridad: media
Modelo recomendado: haiku
Esfuerzo recomendado: low

## Por qué
En español, al limpiar la última oleada, "COMPLETA" no cabe junto a "OL. 10/10" y tapa el último 0: se lee "10/1(". En inglés ("CLEARED") cabe.

## Qué hay que hacer
- Cambiar el texto español de `WAVE_COMPLETE` de "COMPLETA" a "LIMPIA". No tocar el inglés ni la disposición del pie.
- Actualizar el texto en la tabla del pie de docs/design/ui.md.

## Qué leer
- docs/design/ui.md › "Pie de la barra"
- translations/textos.csv › `WAVE_COMPLETE`

## Archivos que toca
- translations/textos.csv (y las traducciones que se generan de él)
- docs/design/ui.md

## Cómo se prueba a mano
1. En español, ganar el nivel 1 (`--level=1 --wave=99`).
2. El pie de la barra derecha debe decir "OL. 10/10" y "LIMPIA" enteros y con hueco entre los dos.
