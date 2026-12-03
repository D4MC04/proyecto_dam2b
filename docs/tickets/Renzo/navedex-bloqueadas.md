# La Navedex oculta las torretas que aún no tienes

Estado: aceptada
Espera a: navedex-torretas-se-cierra
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Las naves que no has visto ya salen en silueta con "???", pero las torretas se ven todas, también las que aún no has desbloqueado y las mejoras que nunca has construido.

## Qué hay que hacer
- Torreta base: conocida si ya está desbloqueada por el progreso de la partida (la misma regla que la tienda de los niveles, ver `GameState.available_turrets`). Si no, como las naves: silueta y "???", sin descripción ni stats, también en el carrusel.
- Mejoras (nivel 2 y 3): conocidas solo si se han construido alguna vez en esta partida (contadores `stats.built_<torreta>`). Comprobar que mejorar una torreta también suma su `built_`; si no, sumarlo (sin cambiar lo que cuenta la torreta favorita) o guardar las mejoras construidas aparte. Las flechas de versión dejan pasar a una mejora no conocida, pero se ve en silueta y con "???".
- Naves: no cambian (silueta y "???" hasta verlas).
- Funciona igual con `--progress=N` y con una partida nueva.

## Qué leer
- docs/design/menu.md › Navedex (silueta y "???")
- scripts/screens/Navedex.gd › `_is_known()`, `_show_entry()`, `_change_version()`
- scripts/autoloads/GameState.gd › `available_turrets()`, `stats`, `add_stat()`, `favorite_turret()`
- scripts/level/BuildManager.gd › donde se suma `built_`

## Archivos que toca
- scripts/screens/Navedex.gd
- scripts/autoloads/GameState.gd
- scripts/level/BuildManager.gd (solo si mejorar no suma `built_`)
- docs/design/menu.md

## Cómo se prueba a mano
1. Con una partida nueva, abrir la Navedex › TORRETAS: solo se ve la primera torreta; el resto, en silueta y "???".
2. Con una partida avanzada, las desbloqueadas se ven; sus mejoras no construidas salen en silueta.
3. Construir una mejora en un nivel, volver a la oficina: ya se ve.
