# Al mejorar, el cañón se queda donde estaba

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al mejorar una torreta de las que giran, el cañón salta de golpe a otra posición (hacia arriba): queda raro. La mejora y su animación tienen que hacerse con el cañón apuntando a donde apuntaba.

## Qué hay que hacer
- En `BuildManager.upgrade_selected()` la torreta nueva se instancia de cero, así que su cañón empieza en rotación 0. Pasarle la rotación del cañón de la vieja antes de `play_upgrade()` (solo si las dos giran).
- Torretas sin `upgrade_frames` (holograma de `play_build()`): el cañón sale ya con esa rotación.
- Torretas con `upgrade_frames` (todas las que lo tienen ahora: `turret_fusion` Cañón doble, `turret_level3` Lanza dorada, `rocket_launcher_fusion` Lanzamisiles, `rocket_launcher_level3` Lanzamisiles II, `tesla_fusion` Tormenta y `tesla_level3` Lámpara de plasma; comprobarlo con Grep de `upgrade_frames` en `resources/turret_data/`): hoy cada animación es una sola hoja con base y cañón juntos y el cañón hacia arriba. Separarla en dos capas, base y cañón, y girar la del cañón con la rotación guardada, para que la transformación se vea entera con el cañón en su sitio y al acabar enlace sin salto con el cañón real. Rehacer las hojas con sus generadores de `scripts/tools/` (buscarlos con Grep del nombre de su `*_transform.tres`), con las piezas que se mueven fuera del cañón en la capa de la base. Las piezas y los pasos de cada animación no cambian.
- Las que no giran el cañón (si alguna de esas no gira) se quedan como están.
- Mientras dura (`_transforming`) no apunta ni dispara, como ahora. El shader de giro suave del cañón (`pixelado-al-girar`) se aplica también a la capa del cañón de la animación.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender" y "Apuntado"
- docs/design/art.md › lo del shader de giro suave
- scripts/level/BuildManager.gd › `upgrade_selected()`
- scripts/entities/Turret.gd › `play_upgrade()`, `play_build()` y el giro del cañón
- Los generadores de las seis animaciones de mejora en scripts/tools/

## Archivos que toca
- scripts/level/BuildManager.gd, scripts/entities/Turret.gd
- Los generadores de scripts/tools/ de las seis animaciones, y las hojas y `SpriteFrames` que generan (`*_transform.tres` en resources/sprite_frames/)
- resources/turret_data/ de esas seis torretas (si cambia cómo se guardan las dos capas)
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con dinero de sobra, colocar un Cañón de plasma, un Lanzacohetes, una Tesla y una Minigun, y esperar a que apunten a una nave de lado.
2. Mejorarlas: el cañón no se mueve al empezar la mejora ni al acabar, y en las que tienen animación la transformación entera se hace con el cañón girado hacia donde apuntaba.
3. Mejorarlas otra vez a nivel 3 (Lanza dorada, Lanzamisiles II, Lámpara de plasma): lo mismo.
