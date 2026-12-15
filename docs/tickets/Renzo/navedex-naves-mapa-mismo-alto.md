# Navedex: en NAVES el mapa de la vitrina tiene el mismo alto que en TORRETAS

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: low

## Por qué
En la pestaña NAVES, el mapa de arriba (la vitrina con la nave en vivo) se estira y sale mucho más alto que en TORRETAS. Las dos pestañas deberían verse iguales.

## Qué hay que hacer
- En `Navedex.gd`, que la vitrina de NAVES tenga el mismo alto fijo que la de TORRETAS (`TURRET_SHOWCASE_HEIGHT`) y no se estire (`SIZE_FILL`, no `SIZE_EXPAND_FILL`). Si `SHIP_SHOWCASE_MIN_HEIGHT` deja de usarse, borrarla.
- El hueco que sobre en NAVES (tiene menos barras que TORRETAS) va debajo, sin estirar las barras.
- Comprobar que la tablet de la oficina (`ArchiveTablet.gd`), que copia la Navedex en pequeño, también sale igual en las dos pestañas.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- scripts/screens/Navedex.gd › constantes `*_SHOWCASE_*` y donde se aplican (~línea 221)
- scripts/main_menu/ArchiveTablet.gd

## Archivos que toca
- scripts/screens/Navedex.gd
- scripts/main_menu/ArchiveTablet.gd (solo si hace falta)
- docs/design/menu.md (si describe el alto de la vitrina)

## Cómo se prueba a mano
1. En la oficina, abrir la Navedex.
2. Mirar una torreta y luego cambiar a NAVES y mirar una nave.
3. El mapa de arriba debería tener el mismo tamaño en las dos pestañas, y lo mismo en la tablet de la mesa.
