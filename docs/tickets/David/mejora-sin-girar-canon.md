# Al mejorar, el cañón se queda donde estaba

Estado: aceptada
Espera a: canon-pesado-rediseno
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Al mejorar una torreta de las que giran, el cañón salta de golpe a otra posición (hacia arriba): queda raro. La mejora y su animación tienen que hacerse con el cañón apuntando a donde apuntaba.

## Qué hay que hacer
- En `BuildManager.upgrade_selected()` la torreta nueva se instancia de cero, así que su cañón empieza en rotación 0. Pasarle la rotación del cañón de la vieja antes de `play_upgrade()` (solo si las dos giran).
- Torretas sin `upgrade_frames` (holograma de `play_build()`): el cañón sale ya con esa rotación.
- Torretas con `upgrade_frames` (Cañón de asedio, Cañón doble, Lanza dorada y Tesla III): hoy la animación es una sola hoja con base y cañón juntos y el cañón hacia arriba. Separarla en dos capas, base y cañón, y girar la del cañón con la rotación guardada, para que la transformación se vea entera con el cañón en su sitio y al acabar enlace sin salto con el cañón real. Rehacer las hojas con sus generadores (`scripts/tools/make_siege_transform.gd`, `scripts/tools/make_cannon_turrets.py` y `scripts/tools/make_tesla_lamp_transform.gd`), con las piezas que se mueven fuera del cañón en la capa de la base. Las piezas y los pasos de cada animación no cambian.
- Mientras dura (`_transforming`) no apunta ni dispara, como ahora.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Animaciones de construir, fusionar y vender" y "Apuntado"
- scripts/level/BuildManager.gd › `upgrade_selected()`
- scripts/entities/Turret.gd › `play_upgrade()`, `play_build()` y el giro del cañón
- scripts/tools/make_siege_transform.gd, scripts/tools/make_cannon_turrets.py, scripts/tools/make_tesla_lamp_transform.gd

## Archivos que toca
- scripts/level/BuildManager.gd, scripts/entities/Turret.gd
- scripts/tools/make_siege_transform.gd, make_cannon_turrets.py y make_tesla_lamp_transform.gd, y las hojas y `SpriteFrames` que generan (`rocket_launcher_fusion_transform.tres`, `turret_fusion_transform.tres`, `turret_level3_transform.tres`, `tesla_level3_transform.tres`)
- resources/turret_data/rocket_launcher_fusion.tres, turret_fusion.tres, turret_level3.tres y tesla_level3.tres (si cambia cómo se guardan las dos capas)
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar un nivel con dinero de sobra, colocar un Cañón de plasma y una Minigun y esperar a que apunten a una nave de lado.
2. Mejorarlas: el cañón no se mueve al empezar la mejora ni al acabar.
3. Lo mismo con un Cañón pesado → Cañón de asedio , un Cañón de plasma → Cañón doble → Lanza dorada y una Tormenta → Tesla III: la transformación entera se hace con el cañón girado hacia donde apuntaba y al acabar no salta.
