# Dos frases nuevas bajo el título

Estado: aceptada
Prioridad: baja
Modelo recomendado: haiku
Esfuerzo recomendado: low

## Por qué
Bajo "ASTRO ARTILLERY" sale una frase al azar ("Lento pero orbital"...). Renzo quiere dos más.

## Qué hay que hacer
- Añadir en `translations/textos.csv` dos claves nuevas tras la última `TITLE_SUBTITLE_NNN`:
  - "Gimme gimme love, gimme gimme love" (igual en inglés).
  - "Añadir un lanzallamas no es buena idea" / "Adding a flamethrower is not a good idea".
- Subir `SUBTITLE_COUNT` en `StartScreen.gd` para que entren en el sorteo, y regenerar los `.translation` como se haga en el proyecto.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › pantalla de inicio (subtítulo al azar)
- scripts/screens/StartScreen.gd › `SUBTITLE_KEY`, `SUBTITLE_COUNT`, `_pick_subtitle()`

## Archivos que toca
- translations/textos.csv (y los .translation que genera Godot)
- scripts/screens/StartScreen.gd
- docs/design/menu.md (si cuenta cuántas frases hay)

## Cómo se prueba a mano
1. Abrir el juego varias veces (o forzar la clave nueva en una prueba).
2. Bajo el título salen también las dos frases nuevas, enteras y sin cortar.
