# Rail: mejorar los niveles 1 y 2, nivel 3 y animaciones de mejora

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · GIF

## Por qué
El diseño del Rail (nivel 1) y del Rail Gauss (nivel 2) se puede mejorar, no tienen animación de mejora y el nivel 3 es provisional: usa los sprites del nivel 2.

## Qué hay que hacer
- **Primero, preguntar al usuario qué cambios quiere** en los niveles 1 y 2: los especifica él en este chat. No hacer bocetos ni tocar nada hasta tenerlos.
- Mejorar el diseño del nivel 1 y del nivel 2 con esos cambios.
- Diseñar el nivel 3.
- Hacer las animaciones de mejora: del nivel 1 al 2 y del 2 al 3.
- Va todo en este ticket. Seguir las skills `design` y `mejora`, salvo en dos cosas que ha pedido el usuario: aquí los niveles 1 y 2 sí cambian, y no se parte en varios tickets.

## Qué leer
- `.claude/skills/design/SKILL.md` y `reglas.md`, y `.claude/skills/mejora/SKILL.md`
- docs/design/art.md › las filas y la entrada del Rail y del Rail Gauss
- docs/design/torretas.md › "Mejorar (fusión)", "Haz" y "Animaciones de construir, fusionar y vender"
- scripts/entities/Turret.gd › `play_upgrade()`
- scripts/tools/make_rail_gauss.gd

## Archivos que toca
- assets/sprites/turrets/rail/, rail_fusion/ y rail_level3/ (nueva)
- scripts/tools/make_rail_gauss.gd (o un generador nuevo para los tres niveles)
- resources/sprite_frames/rail*.tres
- resources/turret_data/ y resources/beam_data/ › rail, rail_fusion y rail_level3
- translations/textos.csv (nombre y descripción del nivel 3)
- docs/design/art.md y docs/design/torretas.md

## Cómo se prueba a mano
1. Colocar un Rail, mejorarlo a nivel 2 y luego a nivel 3 con naves a tiro.
2. Deberían verse los tres diseños nuevos, cada uno disparando, y las dos animaciones de mejora.
