# Rediseño de la Tesla (nivel 1)

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
La Tormenta (nivel 2) y la Lámpara de plasma (nivel 3) son nuevas y están muy trabajadas, y al lado la Tesla de nivel 1 se ve anticuada y no pega con ellas. Hace falta un nivel 1 que encaje con los otros dos.

## Qué hay que hacer
- Seguir la skill `design` (es un diseño: bocetos primero) y proponer **3 bocetos** del nivel 1.
- Paleta acorde con la Tormenta y la Lámpara de plasma (violeta, lilas y cian de sus rayos y su esfera; ver `docs/design/art.md`), sin copiar sus siluetas.
- Más simple que el nivel 2, para que se note a simple vista que es el nivel 1, pero bonito y con su gracia: alguna pieza o detalle propio que lo haga atractivo.
- Con el diseño que elija el usuario, rehacer los sprites del nivel 1 (`assets/sprites/turrets/tesla/`: base, hojas del cañón `idle`/`charge`/`fire`/`cool`, rayo, impacto e icono `tesla_full_up.png`), manteniendo las mismas animaciones y la misma duración de carga y disparo.
- El ataque y los números no cambian. El nivel 2 y el 3 no cambian (la Tormenta no tiene animación de transformación, así que no hay que rehacer ninguna).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/art.md › filas de Tesla y Tormenta, "Lámpara de plasma" y "Animaciones"
- docs/design/torretas.md › "Datos" (fila `tesla`) y "Tipos de ataque › Cadena"
- resources/turret_data/tesla.tres, resources/sprite_frames/tesla.tres y tesla_cannon.tres
- Los sprites de `assets/sprites/turrets/tesla_fusion/` y `tesla_level3/` como referencia

## Archivos que toca
- assets/sprites/turrets/tesla/
- resources/sprite_frames/tesla.tres, resources/sprite_frames/tesla_cannon.tres (si cambian los frames)
- docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel donde esté desbloqueada la Tesla y colocarla junto al camino.
2. Ver el diseño nuevo en reposo, al cargar y al disparar la cadena.
3. Colocar al lado una Tormenta y una Lámpara de plasma: las tres se ven de la misma familia y la de nivel 1 es claramente la más sencilla.
