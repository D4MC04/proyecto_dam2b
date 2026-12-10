# Variantes de color de los fondos (inicio y niveles)

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 2 + 2 · imagen

## Por qué
Para dar variedad, el fondo de la pantalla de inicio y el de los niveles tendrán variantes de color, y los dos compartirán las mismas 3 paletas.

## Qué hay que hacer
Solo prototipos. El usuario decide después si se ponen y qué regla elige cuál sale (fija por sesión, al azar cada vez, por nivel…). No tocar el juego.
- **3 paletas compartidas:** las 3 variantes de color que tendrán tanto el fondo del menú y la pantalla de inicio (`MenuBackground` + `RingedPlanet`) como el de los niveles (`SpaceBackground`).
- **Pantalla de inicio / menú: 2 fondos alternativos.** Es el mismo fondo en otro color, con un planeta distinto en otra posición. Hay que diseñar los dos planetas nuevos, con el estilo de `menu_planet.png`.
- **Niveles: 2 variantes** del fondo, solo de color, con las mismas paletas. Sin rediseñar el planeta.
- Enseñar los prototipos: los 2 del inicio, los 2 de niveles y una comparativa con los actuales. Esperar la decisión del usuario.

## Qué leer
- .claude/skills/design/SKILL.md y su reglas.md
- docs/design/menu.md › "Fondo" y "Pantalla de inicio" (posición de `RingedPlanet`)
- docs/design/niveles.md › "SpaceBackground"
- docs/design/art.md (paleta y estilo de los fondos)
- scenes/MenuBackground.tscn, assets de `menu_nebula.png` y `menu_planet.png`, y la escena de `SpaceBackground`

## Archivos que toca
- Solo bocetos (no van al juego hasta que el usuario decida).
- docs/design/art.md › "Preferencias vistas", si el usuario elige algo que diga de su gusto.

## Cómo se prueba a mano
1. Ver en el chat los prototipos de los fondos de inicio y de niveles.
2. Decidir qué variantes se quedan y qué regla elige cuál sale.
