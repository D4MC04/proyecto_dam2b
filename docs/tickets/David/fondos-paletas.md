# Fondos en 3 paletas: inicio y oficina por sesión, niveles por sector

Estado: propuesta
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Para dar variedad, el fondo del inicio y la oficina y el de los niveles salen en 3 paletas compartidas: Turquesa, Violeta y Granate. Los bocetos ya están elegidos (ticket fondos-variantes) y guardados en `assets/pending/fondos/paletas/`.

## Qué hay que hacer
Lo elegido está en `assets/pending/fondos/paletas/`: `laminas/5_comparativa.png` y `laminas/6_margenes_y_ventana.png` (lo final), las imágenes en `imagenes/`, el generador de los bocetos (`make_bg_variants.gd`), el recoloreado de los niveles (`recolor_levels.py`) y las dos escenas de prueba con las teclas 1 2 3 (`fondos_preview.gd`, `fondos_niveles_preview.gd`). Sacar los colores y las formas de ahí, sin rediseñar nada.

- **Paletas** (orden fijo: 1 Turquesa, 2 Violeta, 3 Granate):
  - Turquesa: la nebulosa del menú de ahora, con el gigante ámbar (`menu_planet.png`).
  - Violeta: la nebulosa del menú en morado, con el gigante de hielo (turquesa pálido, anillo fino muy inclinado, sin luna).
  - Granate: la nebulosa del menú en granate, con el mundo rocoso (roca gris azulada, sin anillos, cráteres grandes y casquete, radio 88).
  - Cada paleta lleva su viñeta (`menu_vignette_<paleta>`).
- **Generar los assets con los generadores del proyecto**, no copiando los PNG: ampliar `scripts/tools/make_menu_background.gd` para que saque las nebulosas, las viñetas y los dos planetas nuevos con las constantes de `make_bg_variants.gd`. Pasar `recolor_levels.py` a `scripts/tools/` para las variantes Turquesa y Granate de `fondo_nebulosa_tall.png` y `planeta_gigante.png` del fondo de los niveles.
- **Inicio y oficina: una paleta al azar al abrir el juego, la misma en los dos**. Dura toda la sesión: no cambia al entrar en la oficina, al volver de un nivel, al volver al título ni al cambiar de ranura. Elegirla una sola vez en un sitio que dure toda la sesión (un autoload) y aplicarla en `MenuBackground`, `RingedPlanet` y `Vignette` de `StartScreen` y `MainMenu`.
- **Posición de los planetas, con margen de 24 px a los bordes (anillos incluidos):**
  - Inicio: ámbar abajo a la derecha (794, 424), hielo abajo a la izquierda (137, 450) y rocoso arriba a la derecha (848, 112). El ámbar también se mueve, porque ahora toca el borde.
  - Oficina: los tres en (829, 141), con la esfera centrada en la ventana derecha; los anillos se salen y los tapa el marco.
- **Niveles: la paleta depende del número de sector** (índice en `GameData.levels` + 1): 1, 4 y 7 Violeta (la de ahora); 2, 5 y 8 Turquesa; 3, 6 y 9 Granate, es decir, `(n - 1) % 3` → Violeta, Turquesa, Granate. Cambian la nebulosa (`Nebula/Image`) y el planeta gigante (`GiantPlanet`) de `SpaceBackground`; las estrellas y el cometa no. El nivel de emergencia y los mapas de la Navedex se quedan en Violeta.

## Qué leer
- .claude/skills/design/SKILL.md › "5. Implementar" y reglas.md › "Composición y márgenes"
- docs/design/menu.md › "Pantalla de inicio" (primer párrafo) y "Fondo"
- docs/design/niveles.md › "SpaceBackground" y "Escena Level" (párrafo de `Background`)
- docs/design/flujo.md › "Autoloads"
- docs/design/art.md › "Otros estilos presentes" (entradas de `backgrounds/espacio/` y `backgrounds/menu/`) y "Assets pendientes"
- scripts/tools/make_menu_background.gd, scripts/level/Level.gd › `setup()` y `_center_map()`, scripts/level/Map.gd › `place_background()`
- assets/pending/fondos/paletas/ (ver arriba)

## Archivos que toca
- scripts/tools/make_menu_background.gd y un script nuevo de recoloreado en scripts/tools/
- assets/sprites/backgrounds/menu/ y assets/sprites/backgrounds/espacio/ (PNG nuevos)
- un autoload o el script de un autoload que ya existe; scripts/screens/StartScreen.gd y MainMenu.gd (o un script en `MenuBackground`)
- scenes/maps/SpaceBackground.tscn y su script (nuevo) o scripts/level/Map.gd y Level.gd
- docs/design/menu.md, niveles.md, art.md (y borrar `assets/pending/fondos/paletas/` al usarlo)

## Cómo se prueba a mano
1. Abrir el juego varias veces: el título sale con una de las 3 paletas y su planeta, con margen a los bordes.
2. Entrar en una ranura: la oficina tiene la misma paleta, con la esfera del planeta centrada en la ventana derecha. Jugar un nivel y volver: no cambia.
3. Jugar los sectores 1, 2 y 3: fondo Violeta, Turquesa y Granate.
