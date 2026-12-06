# La torreta se vuelve transparente entera, no por capas

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Cuando una torreta pierde opacidad, cada capa se vuelve transparente por separado: a través del cañón se ve la placa de debajo y queda raro. Tiene que perder opacidad el conjunto, como si fuera una sola imagen.

## Qué hay que hacer
- Localizar todos los sitios donde una torreta (base y cañón, en el mapa o en la interfaz) se ve semitransparente. El más claro es el holograma de construcción y mejora (`Turret.play_build()`, shader `hologram_build.gdshader`, que pone su propia transparencia en cada sprite). Revisar también el icono de la tienda sin dinero (`TurretButton`, `UNAFFORDABLE_ICON_COLOR`) y la ficha (`InfoPanel`), por si pintan las capas por separado.
- En todos, que la transparencia se aplique a la torreta entera, sin que una capa deje ver la de debajo. La vista previa de construir ya lo hace con un `CanvasGroup` (`BuildManager._ghost`): usar la misma idea u otra equivalente.
- Que el holograma se siga viendo igual (línea de escaneo, rampa cian, scanlines, parpadeo) y que el cañón siga girando con su rotación.

## Qué leer
- docs/design/torretas.md › el punto de `Turret.play_build()` (holograma) y el de la vista previa (`CanvasGroup`)
- scripts/entities/Turret.gd › `play_build()`
- resources/shaders/hologram_build.gdshader
- scripts/level/BuildManager.gd › `_ghost`

## Archivos que toca
- scripts/entities/Turret.gd
- resources/shaders/hologram_build.gdshader
- scripts/level_ui/TurretButton.gd (si hace falta)
- docs/design/torretas.md

## Cómo se prueba a mano
1. `/test` en el nivel 1.
2. Construir una torreta y mejorarla: durante el holograma no debería verse la placa a través del cañón.
3. Mirar la tienda sin dinero suficiente: el icono apagado debería verse como una sola imagen.
