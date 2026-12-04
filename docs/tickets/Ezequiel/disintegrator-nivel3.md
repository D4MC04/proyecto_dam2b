# Desintegrador nivel 3: Reactor (reactor en X)

Creador: Ezequiel
Responsable:
Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El nivel 3 del Desintegrador todavía es el provisional: los sprites del Aniquilador con el nombre "Aniquilador III". Pasa a tener aspecto propio, un reactor en X con una silueta que no se parece a la del nivel 2, y sus luces cuentan el nivel del haz. No tiene mecánica nueva: lo ha pedido así el usuario, como excepción a la regla de `/mejora` (igual que la Lámpara de plasma).

## Qué hay que hacer
- **Números**: se quedan los provisionales, que ya están en `resources/focus_beam_data/disintegrator_level3.tres`, `resources/collision_shapes/disintegrator_level3.tres` y `resources/turret_data/disintegrator_level3.tres`: daño 73/160/350 por s, `level_time` 0,375, alcance 136, coste 1800 y `muzzle_offset` (0, -14). No se cambia nada; solo hay que comprobarlo.
- **Haz, boca, impacto y muerte**: los del Aniquilador (dorados, en `disintegrator_fusion/`). No se tocan.
- **Generador nuevo**: `scripts/tools/make_disintegrator_level3.py` (Python y Pillow, como `make_cannon_turrets.py`). Dibuja por piezas, cada una con su contorno `#0c0e16`, y con contorno exterior cerrado al final. Debe sacar en `assets/sprites/turrets/disintegrator_level3/`: `disint_base.png` (copia de la del Aniquilador; la placa no cambia), `disint_cannon_idle_sheet.png`, `disint_cannon_fire_l1_sheet.png`, `disint_cannon_fire_l2_sheet.png`, `disint_cannon_fire_l3_sheet.png` y `disint_full_up.png`.
- **Cañón** (32x32, mirando arriba, centro en 16,15). Colores: metal `#96a2b6` (lado de la luz) y `#606a7c` (sombra), oscuro `#343a4a`, contorno `#0c0e16`; dorado `#8c641e`, `#ecb23c`, `#ffd25a`, `#fff0b4`, `#fff5fc` y blanco.
  - **Núcleo redondo**: radio 6,2 en (16, 15). El aro exterior (r > 5) es metal con luz arriba a la izquierda. Dentro hay un cristal con un brillo arriba a la izquierda y un centro de unos 2 px.
  - **Cuatro condensadores en diagonal (X)**: barras de 4-5 px de ancho, de r = 6 a r = 14,5 del centro. Cada uno tiene una banda de luz a r 8,5-10,5 y una tapa en la punta (r > 12,3).
  - **Boquilla delantera**: x 13-18, filas 2-7, con la fila 1 en x 14-17. En las columnas 15 y 16 tiene una ranura oscura y en la punta (15,1)-(16,1) una luz dorada. El haz sale de ahí.
  - **Cola trasera corta**: x 12-19, filas 22-27, más la fila 28 en x 13-18, con dos rejillas oscuras en las filas 24 y 26.
  - La función `cannon_B()` de `bocetos_v2.py` (ver Referencia) es exactamente este cañón: partir de ella.
- **Animaciones del cañón** (mismos nombres y tiempos que `disintegrator_fusion_cannon.tres`: `default` en bucle y `fire_0` a `fire_2` en bucle, uno por nivel del haz):
  - `default` (sin objetivo): **todo apagado**. Tubos con banda y tapa en `#343a4a` y `#606a7c`, núcleo de cristal gris (`#96a2b6` / `#606a7c` / `#343a4a`), nunca negro, y luz de la boquilla en `#8c641e`. Para que el reposo no sea un frame quieto, un brillo de 1-2 px cruza despacio el cristal del núcleo, sin encender nada.
  - `fire_0` (nivel 1 del haz): se encienden los **dos condensadores traseros** (banda y tapa en `#ffd25a`, latiendo con `#fff0b4`).
  - `fire_1` (nivel 2): traseros y **delanteros** encendidos (`#fff0b4`, latiendo).
  - `fire_2` (nivel 3): los cuatro en `#fff5fc` y el **núcleo encendido** (`#ffffff`, `#fff5fc` y `#fff0b4`), latiendo.
  - Con objetivo, la luz de la boquilla pasa a dorado claro.
- **Recursos**: crear `resources/sprite_frames/disintegrator_level3.tres` (base) y `disintegrator_level3_cannon.tres` copiando las animaciones y velocidades de `disintegrator_fusion*.tres`. Hacer que `disintegrator_level3.tres` los use, con el icono nuevo. Sin tocar `uid=` existentes.
- **Textos** (`translations/textos.csv`): `TURRET_DISINTEGRATOR_LEVEL3_NAME` pasa a "Reactor" / "Reactor". La descripción se queda como está.
- **Docs**: entrada "Reactor" en `docs/design/art.md` (forma, colores, estados y generador). En la tabla del nivel 3 de `docs/design/torretas.md`, poner "Reactor (diseño propio), sin mecánica nueva (excepción pedida)".
- **Preferencia** que anotar en `.claude/skills/design/reglas.md` › "Preferencias vistas": para el nivel 3 del Desintegrador el usuario rechazó tres bocetos porque se parecían demasiado al nivel 2. Quiere un nivel 3 con silueta propia (eligió un reactor en X), no el nivel 2 con piezas cambiadas.
- Referencia: GIF `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\disint3\disint3v3_B.gif` y estados ×4 en `sobrecarga_estados.png`, en la misma carpeta. Allí está también `bocetos_v2.py`, con `cannon_B()`. El nivel 4 de "sobrecarga" que sale en bocetos anteriores **se descartó**.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)" (nivel 3 y su tabla) y "Haz continuo"
- docs/design/art.md › fila "Aniquilador" y entrada "Lanza dorada" (ejemplo de nivel 3)
- resources/turret_data/disintegrator_level3.tres, resources/sprite_frames/disintegrator_fusion.tres y disintegrator_fusion_cannon.tres
- scripts/entities/FocusBeam.gd (cómo elige `default` y `fire_%d`)
- scripts/tools/make_cannon_turrets.py (como ejemplo de generador en Python)

## Archivos que toca
- scripts/tools/make_disintegrator_level3.py (nuevo)
- assets/sprites/turrets/disintegrator_level3/ (nuevo)
- resources/sprite_frames/disintegrator_level3.tres y disintegrator_level3_cannon.tres (nuevos)
- resources/turret_data/disintegrator_level3.tres
- translations/textos.csv
- docs/design/torretas.md, docs/design/art.md, .claude/skills/design/reglas.md

## Cómo se prueba a mano
1. Jugar un nivel con el Disintegrator, colocarlo y mejorarlo dos veces.
2. Sin naves en alcance, debería verse el reactor en X apagado: tubos oscuros y núcleo gris con un brillo que lo cruza.
3. Al disparar a una nave se encienden primero los dos tubos de atrás, a los 0,375 s los de delante y a los 0,75 s el núcleo en blanco. Al cambiar de objetivo vuelve a los tubos de atrás.
4. En la ficha sale "Reactor" con 73/160/350 y alcance 136.
