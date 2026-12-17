# Aniquilador (nivel 2 del Disintegrator) con aspecto de Pinza con rayos en diagonal

Creador: Ezequiel
Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Con el orden nuevo de la familia (nivel 1 = Reactor dorado, nivel 3 = Disintegrator magenta), el nivel 2 necesita un aspecto que venga del Reactor. El usuario eligió el diseño L · Pinza: sin cañón, y el haz sale de una bola de energía que forman los rayos de dos garras finas.

## Qué hay que hacer
Solo cambia el aspecto. Los números no cambian: coste 900, DPS 60/130/280, `level_time` 0,75 y alcance 128. El haz, la boca, el impacto y la muerte siguen siendo los del Aniquilador. `muzzle_offset` sigue en (0, -14); comprobar que la boca coincide con la bola, centrada en (16, 1,5) del sprite del cañón.

Generador nuevo en `scripts/tools/` (python, como `make_disintegrator_level3.py`: pinta por piezas, con contorno `#0c0e16` y el contorno exterior cerrado). Regenera los sprites del cañón (`disint_cannon_idle_sheet`, `fire_l1..l3`), la placa y el icono (`disint_full_up.png`) en `assets/sprites/turrets/disintegrator_fusion/`. No cambiar nombres, tamaños ni número de frames, ni los `uid` de los `.import` y `.tres`.

**Placa** (`disintegrator_fusion/disint_base.png`): la del Aniquilador sin las dos cruces doradas de las esquinas de delante ni su contorno; los píxeles dorados que quedaban dentro de la placa pasan a `#96a2b6`. Las cruces de atrás se quedan. Comprobar que el nivel 1 (Reactor) no usa este mismo archivo; si lo usa, separarlos para que el Reactor conserve sus cruces.

**Cañón** de 32x32 mirando arriba, centrado en (16, 15).
- Metal: `#c4cede`, `#96a2b6`, `#606a7c`, `#343a4a`.
- Oro: `#8c641e`, `#ecb23c`, `#ffd25a`, `#fff0b4`, `#fff5fc`, blanco.
- Se pinta en este orden: barra trasera, garras, radiadores, columna, aro y cristal.

Las piezas:
- **Barra trasera:**
  - Ocupa las columnas 12-19 de las filas 20-28, y las columnas 13-18 de la fila 29.
  - Canto `#c4cede` en la columna 12; `#96a2b6` a la izquierda de x=16 y `#606a7c` a la derecha.
  - Banda de luz en las filas 23-24 y tapa en las 27-29. Apagadas, la banda es `#343a4a` y la tapa `#606a7c`.
- **Garras:** trazo de 2 px de ancho constante.
  - Garra izquierda (fila: columnas): 12: 9-10 · 11: 8-9 · 10: 7-8 · 9: 6-7 · 8: 6-7 · 7: 6-7 · 6: 7-8 · 5: 8-9. La derecha es su reflejo (x → 31 − x).
  - El píxel de fuera es `#c4cede` y el de dentro `#96a2b6`.
  - Llevan luz solo en la punta, filas 5 y 6 (`#8c641e` en reposo).
- **Radiadores:** cortos, pegados a la columna y sin luces.
  - El izquierdo ocupa las columnas 7-11 y el derecho las 20-24, en las filas 12-19, sin las esquinas de fuera.
  - Rejillas `#343a4a` en las filas 14, 16 y 18, sin tocar ningún borde.
  - Fila 12 con canto `#c4cede` el izquierdo y `#96a2b6` el derecho.
- **Columna:**
  - Ocupa las columnas 11-20 de las filas 10-21, sin las 4 esquinas.
  - Fila 10 con canto `#c4cede` a la izquierda.
- **Cristal:**
  - Aro de metal de radio 4,6 en (16, 15): `#96a2b6` en la mitad de la luz y `#606a7c` en la otra.
  - Cristal de radio 3,4, gris apagado (nunca negro).
  - En reposo lo cruza en diagonal el brillo `#c4cede` del Reactor.
- **Sin cañón ni boquilla.**

**Efectos al disparar.** Van sin contorno, encima del cañón, y giran con él.
- **Rayos:**
  - Cada punta lanza un rayo en diagonal 1:1 hacia el eje. El izquierdo va de (10, 4) a (14, 0) y el derecho es su reflejo.
  - Núcleo del color del nivel. Un píxel de cada tres va en el tono del borde y avanza, para que parpadee.
  - Halo de 1 px semitransparente debajo.
- **Bola de energía:** se forma donde se juntan los rayos, centrada en (16, 1,5), y de ella sale el haz.

| Nivel del haz | Radio | Centro | Borde |
|---|---|---|---|
| 1 | 1,3 | `#fff0b4` | `#ecb23c` |
| 2 | 1,8 | `#fff5fc` | `#ffd25a` |
| 3 | 2,2 | blanco | `#fff0b4` |

En el frame que late, el radio crece 0,25.

**Estados.** Mismas animaciones y velocidades que ahora.
- **`default`** (4 frames a 6,7 fps, en bucle): puntas de las garras en `#8c641e` y barra trasera apagada. Cristal gris con el brillo en 3 posiciones y un frame sin brillo. Sin rayos ni bola.
- **`fire_0` a `fire_2`** (2 frames a 20 fps que laten):
  - Colores por nivel: 1 `#ffd25a`/`#fff0b4`, 2 `#fff0b4`/`#fff5fc`, 3 `#fff5fc`/blanco.
  - Haz 1: se encienden las puntas de las garras.
  - Haz 2: además, la banda y la tapa de la barra trasera.
  - Haz 3: además, el cristal (blanco, `#fff5fc`, `#fff0b4`; pasa a blanco al latir).
  - Los rayos y la bola salen en los tres niveles, cada vez más grandes y claros.
- **Icono:** la placa con el reposo.

**Docs.** Actualizar en `docs/design/art.md` la fila del Aniquilador de la tabla de paletas y su entrada con las medidas; también `torretas.md` si hace falta. Afinar `.claude/skills/design/reglas.md` (ver `.claude/skills/design/SKILL.md` › "Afinar las reglas"):
- **Preferencia:** en el nivel 2 del Disintegrator pidió:
  - partir del nivel 1 sin calcarlo;
  - quitar el cañón y que el haz salga de una bola de energía formada por los rayos de dos garras finas, de ancho constante y con luz solo en la punta;
  - quitar los adornos que sobran junto a lo que dispara (las cruces de delante de la placa);
  - poner los radiadores pegados al cuerpo, cortos y sin luces.
- **Regla candidata** (ya ha salido varias veces: menos luces): una pieza fina lleva una sola luz, en la punta.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/art.md › "Paleta" (filas Aniquilador y Reactor), "Contorno", "Luz y sombreado" y la entrada "Reactor"
- scripts/tools/make_disintegrator_level3.py (cómo pinta por piezas y cierra el contorno)
- resources/sprite_frames/disintegrator_fusion.tres y disintegrator_fusion_cannon.tres

## Referencias
Carpeta de notas del chat central: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\aniquilador2\`:
- `aniquilador_L.gif`: la Pinza disparando a una fila de naves, con la ficha ×4 entre el Reactor y el magenta.
- `estados_L.png`: reposo y haz 1, 2 y 3, a ×8 y a ×1.
- `bocetos_aniq.py`: medidas exactas (`cannon_L`, `claw_px`, `CLAW_L_ROWS`, `plate_without_front_crosses`).
- `tickets_aniquilador.md`, "Ticket 1": la especificación completa.

## Archivos que toca
- scripts/tools/ (generador nuevo del Aniquilador)
- assets/sprites/turrets/disintegrator_fusion/ (PNG generados)
- docs/design/art.md
- .claude/skills/design/reglas.md

## Cómo se prueba a mano
1. Jugar el nivel 9 y colocar un Disintegrator (el Reactor dorado).
2. Mejorarlo: el nivel 2 se ve como la Pinza, con dos garras finas, radiadores a los lados, barra trasera y cristal pequeño, y sin cañón. En la placa ya no están las cruces de delante.
3. Al disparar, las puntas de las garras lanzan dos rayos en diagonal que forman una bola delante. El haz sale de la bola, y la bola crece y se aclara con cada nivel del haz.
4. Comprobar en la ficha que el precio, el daño y el alcance son los de antes.
