# Retoques visuales a la Minigun de nivel 1 y 2

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El usuario quiere retocar el aspecto de las Minigun nuevas (nivel 1, media luna; nivel 2, Cargadores).

## Qué hay que hacer
- **Antes de empezar, pedir al usuario los cambios** (los dice él en el chat) y esperar. No proponer retoques ni tocar nada hasta tenerlos.
- Hacer solo lo que pida, en los generadores y volviendo a lanzarlos (los PNG no se editan a mano), con las reglas de la skill `design`. Son ajustes sobre diseños ya aprobados: directos, sin bocetos, salvo que el usuario los pida.
- Si un cambio toca piezas que salen en la animación de mejora del nivel 1 al 2, regenerarla para que empiece y acabe igual que las torretas en reposo.
- El nivel 3 usa los sprites del nivel 2: cambia con él.
- No cambiar números de balance.

## Qué leer
- docs/design/art.md › la entrada "Minigun y Minigun pesada" y las filas de las dos en la tabla de acentos
- docs/design/torretas.md › "Tubos rotativos"
- scripts/tools/make_minigun.py (nivel 1) y make_minigun_heavy.py (nivel 2 y animación)

## Archivos que toca
- scripts/tools/make_minigun.py y make_minigun_heavy.py
- assets/sprites/turrets/minigun/ y minigun_fusion/
- resources/sprite_frames/minigun*.tres (si hace falta)
- docs/design/art.md

## Cómo se prueba a mano
1. Nivel 3 con dinero de sobra: colocar una Minigun y mirarla en reposo y disparando en varias direcciones.
2. Mejorarla a nivel 2: la animación no da saltos al empezar ni al acabar.
3. Los cambios pedidos se ven en las dos, también en la tienda y en la ficha.
