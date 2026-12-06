# Subtítulo aleatorio en la pantalla de título

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
El «TOWER DEFENSE» bajo el título es soso. Cada vez que se abre el juego sale uno distinto, elegido al azar de una lista de subtítulos graciosos, y uno de ellos es un easter egg.

## Qué hay que hacer
- Escribir unos 100 subtítulos graciosos, cortos y con el tono del juego, en español y en inglés (claves en `translations/textos.csv`, una por subtítulo o la forma que mejor encaje con el CSV).
- Uno de ellos es el easter egg: lleva el código del modo fiesta del panel de acceso de la oficina, `1337` (`AccessCloseUp.CODE_LIGHTS`, 4 cifras, el máximo del teclado), de forma que se lea como pista sin decir para qué es.
- Al abrir la pantalla de título se elige uno al azar y se pone en lugar de «TOWER DEFENSE» (nodo con ese texto en `scenes/StartScreen.tscn`), con el mismo estilo. Que quepa siempre en el ancho de la pantalla en los dos idiomas.
- Enseñar la lista al usuario antes de cerrar el ticket, por si quiere cambiar alguno.
- Quitar «TOWER DEFENSE» de la lista de textos sin traducir de docs/design/menu.md y documentar el subtítulo.

## Qué leer
- docs/design/menu.md › "Panel de acceso" (códigos) y la parte de la pantalla de título
- scripts/screens/StartScreen.gd › `_ready()`
- scenes/StartScreen.tscn (nodo con «TOWER DEFENSE»)

## Archivos que toca
- scenes/StartScreen.tscn, scripts/screens/StartScreen.gd
- translations/textos.csv (y sus `.translation` reimportados)
- docs/design/menu.md

## Cómo se prueba a mano
1. `/test` sin argumentos, varias veces.
2. Cada vez debería salir un subtítulo distinto bajo el título, en el idioma elegido, sin salirse de la pantalla.
