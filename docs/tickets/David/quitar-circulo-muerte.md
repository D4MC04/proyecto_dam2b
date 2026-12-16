# Quitar el círculo blanco al morir una nave

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al morir una nave sale un círculo claro que crece y se solapa con el texto del dinero ("+10"), que no se lee bien.

## Qué hay que hacer
- Primero, solo borrarlo: quitar el anillo de humo de `Debris` (el `draw_arc` de `_draw()` y las constantes que queden sin uso). El destello del primer frame, los trozos, el texto del dinero y la onda EMP de la Payload no cambian. Es un ajuste: directo, sin bocetos.
- Abrir el juego con `/test` y parar: el usuario lo prueba y decide.
- Solo si dice que se echa en falta, proponerle algo en su lugar que no tape el dinero, con la skill `design` (ahí sí hay bocetos). No proponerlo antes.

## Qué leer
- docs/design/enemigos.md › el punto de `Debris.spawn()`
- scripts/entities/Debris.gd › `_draw()`

## Archivos que toca
- scripts/entities/Debris.gd
- docs/design/enemigos.md

## Cómo se prueba a mano
1. Jugar un nivel y matar naves pequeñas y grandes, también varias seguidas.
2. No sale el círculo: solo el destello, los trozos y el dinero, que se lee bien.
3. Decidir si la muerte se queda sosa sin él.
