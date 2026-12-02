# Pixelado limpio en sprites que giran

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
Los cañones que giran (Cañón doble, Lanzacohetes...) y las naves que giran el sprite se ven rotos al quedar en diagonal: el pixel art girado con filtro `nearest` deja píxeles sueltos y bordes en escalera. Hay que buscar cómo se resuelve esto en juegos de pixel art y aplicarlo.

## Qué hay que hacer
- Investigar las soluciones habituales para girar pixel art y elegir 3 que encajen con el juego. Por ejemplo: shader de muestreo suavizado para pixel art (filtro lineal solo en el borde entre texels con `fwidth`, sin emborronar), shader tipo RotSprite/cleanEdge, o direcciones fijas (8 o 16 ángulos, con el giro ajustado al más cercano o con frames pre-girados).
- Enseñar las 3 al usuario en GIF (skill `design`): el Cañón doble, el Lanzacohetes y una nave girando despacio una vuelta entera, con la versión actual al lado para comparar y a la escala real del juego (960x540, `canvas_items`). El usuario elige una.
- Aplicar la elegida a todos los sprites que giran: el nodo `Cannon` de `Turret.tscn` y el `AnimatedSprite2D` de `Enemy.tscn` (naves con `rotate_sprite`). Lo que no gira no cambia.
- Hacerlo con un shader nuevo en `resources/shaders/` puesto como material en esas escenas. **No tocar `scripts/entities/Turret.gd` ni `project.godot`** (los tocan otros tickets abiertos, como mejora-sin-girar-canon). Si la solución elegida no se puede hacer sin tocarlos, decírselo al usuario antes de implementarla.
- Comprobar que el shader convive con los materiales que ya se ponen por código a esos sprites (por ejemplo `hologram_build`, `cloak_dissolve`, el destello de daño), sin pisarlos.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/art.md › "Animaciones" y la nota de los tamaños de sprite
- docs/design/torretas.md › "Apuntado"
- scripts/entities/Turret.gd › giro del cañón (`cannon.rotation`); scripts/entities/Enemy.gd › `rotate_sprite` (solo leer)
- scenes/entities/Turret.tscn › `Cannon`; scenes/entities/Enemy.tscn › `AnimatedSprite2D`
- Dónde se asigna `material` a esos sprites (Grep de `material` en scripts/entities/)

## Archivos que toca
- resources/shaders/ (shader nuevo)
- scenes/entities/Turret.tscn, scenes/entities/Enemy.tscn
- docs/design/art.md

## Cómo se prueba a mano
1. Jugar el nivel 1 con un Cañón doble y un Lanzacohetes junto a una curva del camino.
2. Mirar los cañones cuando apuntan en diagonal: el pixel art se ve limpio, sin píxeles sueltos ni dientes raros.
3. Mirar las naves que giran al tomar las curvas: igual de limpias.
4. Colocar y vender una torreta y ver una nave con camuflaje: los efectos de siempre siguen viéndose bien.
