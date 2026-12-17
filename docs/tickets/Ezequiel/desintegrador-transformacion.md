# Disintegrator: animación de mejora del Reactor (nivel 1) a la Pinza (nivel 2)

Creador: Ezequiel
Estado: aceptada
Espera a: desintegrador-nivel2
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al mejorar el Disintegrator del nivel 1 al 2 sale el holograma genérico. Con una transformación propia se ve cómo cada pieza del Reactor se convierte en una de la Pinza, como pasa en las otras familias.

## Qué hay que hacer
- La animación se pone en `upgrade_frames` de `resources/turret_data/disintegrator_fusion.tres`.
- Formato: dos capas, `base` y `cannon`, de 58 frames de 64x64 a 25 fps (2,32 s), igual que la de la Lanza dorada o la del Reactor viejo.
- La generan funciones de transformación en el generador del Aniquilador que crea `desintegrador-nivel2`. Deben recortar en piezas el Reactor (`scripts/tools/make_disintegrator_level3.py`) y la Pinza.
- El primer frame es el Reactor en reposo y el último, la Pinza en reposo.
- Cada pieza del Reactor se convierte en una de la Pinza; nada aparece de la nada.
- Cada pieza se mueve, gira y estira con muestreo del píxel más cercano, y su contorno se vuelve a cerrar en cada frame.

Pasos:
1. **0-0,36 s:** se apagan la luz de la boquilla, las bandas de los condensadores y las cruces de delante de la placa.
2. **0,36-0,80 s:**
   - La boquilla se hunde en el núcleo.
   - El núcleo se encoge hasta el cristal pequeño con aro, mientras el cuerpo crece a su alrededor hasta ser la columna.
   - "Clac" de 1 px con chispas doradas.
3. **0,60-1,00 s:** las cruces de delante se repliegan bajo la placa: se deslizan hacia dentro y las tapa el borde.
4. **0,80-1,40 s:** los dos condensadores traseros giran hacia el eje y se juntan en la barra trasera, con un "clac" y vapor en la junta.
5. **1,00-1,50 s:** la cola se parte en dos por el eje. Cada mitad se desliza hacia arriba y a un lado hasta ser un radiador pegado a la columna, y sus rejillas pasan a ser las de los radiadores.
6. **1,30-1,90 s:** los condensadores delanteros adelgazan hasta 2 px y se curvan hacia delante hasta ser las garras. La tapa de cada uno queda en la punta.
7. **1,90-2,32 s:**
   - Destello de prueba: se encienden las puntas, salen los dos rayos y se forma la bola, que se apaga.
   - "Clac" final de 1 px con chispas y vapor.

Al acabar:
- Documentar los pasos en `docs/design/art.md`, en la entrada del Aniquilador.
- Añadir la línea en `docs/design/torretas.md`, en la lista de torretas con `upgrade_frames`.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › el párrafo de `upgrade_frames` ("Al mejorar, `BuildManager.upgrade_selected()`…")
- docs/design/art.md › las entradas "Reactor" y "Aniquilador"
- scripts/tools/make_disintegrator_level3.py › las funciones de la transformación vieja (Aniquilador → Reactor), que sirven de modelo
- resources/sprite_frames/disintegrator_level3_transform.tres (cómo se montan las dos capas)

## Referencias
Carpeta de notas del chat central: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\aniquilador2\`:
- `tickets_aniquilador.md`, "Ticket 2": los pasos.
- `aniquilador_L.gif` y `estados_L.png`: cómo queda la Pinza.

## Archivos que toca
- scripts/tools/ (el generador del Aniquilador de `desintegrador-nivel2`)
- assets/sprites/turrets/disintegrator_fusion/ (hoja de la transformación, nueva)
- resources/sprite_frames/disintegrator_fusion_transform.tres (nuevo)
- resources/turret_data/disintegrator_fusion.tres
- docs/design/art.md
- docs/design/torretas.md

## Cómo se prueba a mano
1. Jugar el nivel 9 y colocar un Disintegrator (el Reactor dorado).
2. Mejorarlo: en vez del holograma, se ve cómo el Reactor se transforma en la Pinza en unos 2,3 s. Al final hay un destello de prueba con los dos rayos y la bola.
3. Al acabar, la torreta queda igual que la Pinza en reposo y empieza a disparar en cuanto tiene una nave a tiro.
