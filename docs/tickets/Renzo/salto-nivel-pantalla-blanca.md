# La pantalla se queda en blanco unos segundos al entrar a un nivel

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Al pulsar jugar en un nivel desde la oficina, tras el salto al hiperespacio la pantalla se queda quieta en blanco unos segundos antes de salir el mapa. Parece que el juego se ha colgado.

## Qué hay que hacer
- Medir dónde se va el tiempo tras el destello blanco de `MainMenu._hyperspace_jump()`: el `preload`/`instantiate()` de `Game.tscn` y el `_ready()` de `Game` (mapa, oleadas, torretas, compilación de shaders la primera vez). Usar tiempos con `Time.get_ticks_msec()` en un build de prueba, sin dejarlos en el código.
- Quitar el parón según lo que salga: por ejemplo, cargar `Game.tscn` en segundo plano con `ResourceLoader.load_threaded_request()` mientras dura el warp de estrellas, y/o mover el trabajo pesado de `Game._ready()` para que no bloquee el primer fotograma.
- Si aun así queda algo de espera, que no sea un blanco quieto: que el destello siga animado o se funda ya con el nivel.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/flujo.md › "Cambio de escena" y "Arranque"
- scripts/screens/MainMenu.gd › `_open_level()`, `_hyperspace_jump()`
- scripts/Game.gd (o donde esté la clase `Game`) › `_ready()` y lo que hace con `from_hyperspace`

## Archivos que toca
- scripts/screens/MainMenu.gd
- el script de `Game` (según lo que se mida)
- docs/design/flujo.md

## Cómo se prueba a mano
1. Abrir el juego, ir a la oficina y entrar a un nivel (probar el 1 y el 6).
2. Tras el salto al hiperespacio, el nivel aparece sin quedarse varios segundos en blanco quieto.
