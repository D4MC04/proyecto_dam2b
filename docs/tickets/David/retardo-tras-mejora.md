# Retardo de las torretas al acabar la animación de mejora

Estado: aceptada
Espera a: precios-mejora-calculados
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: high

## Por qué
Parece que, al acabar la animación de mejora, algunas torretas se quedan quietas entre medio segundo y un segundo antes de reaccionar. El usuario lo nota en el Cañón de plasma y no en el Lanzacohetes, pero no está seguro.

## Qué hay que hacer
- Montar una escena de prueba para verlo y medir, en todas las torretas y en sus dos mejoras, cuánto pasa desde que acaba la animación hasta que la torreta reacciona.
- Decir al usuario si el retardo existe y si es igual en todas.
- Si no es uniforme o es demasiado largo, arreglarlo para que todas reaccionen igual de rápido.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender", "Apuntado" y "Disparo"
- scripts/entities/Turret.gd › `play_upgrade()`, `_process()`, `_on_attack_timeout()` y `_transforming`

## Archivos que toca
- scripts/entities/Turret.gd
- la escena de prueba
- docs/design/torretas.md

## Cómo se prueba a mano
1. Abrir la escena de prueba y mejorar cada torreta con naves a tiro.
2. Todas deberían reaccionar igual de rápido al acabar la animación.
