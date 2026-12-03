# Cryo nivel 3: Doble remolino (aspecto de engranaje y mejores números)

Creador: Ezequiel
Responsable: 
Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
Ahora mismo el nivel 3 de la Cryo (Cryo ventisca III) es el nivel 2 con otros números y el mismo aspecto. El Doble remolino tiene una silueta propia: un engranaje de 6 dientes con dos aros que giran en sentidos contrarios. Además pega más fuerte y más a menudo. Por decisión del usuario no añade mecánica nueva: sigue lanzando una sola onda, como el nivel 2, y lo que justifica los 1000 € son los números.

## Qué hay que hacer
Referencia visual: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\cryo3\cryo3_B2.gif`. En la misma carpeta están `compare.png` (el nivel 2 y el Doble remolino en la recarga: al empezar, a mitad, cargado y en el pulso) y `boceto_cryo3.py`, que tiene el cañón en píxeles en `cannon_B()`. `cryo3_B.gif` es una versión antigua con onda de vuelta: **no** se hace. Partir de `cannon_B()` y pulirlo sin cambiar la silueta.

- **Números:**
  - `resources/turret_data/cryo_level3.tres`: coste 1000 (no cambia) y `attack_cooldown` 2,0 → **1,8**.
  - `resources/pulse_data/cryo_level3.tres`:
    - `damage` 15 → **18**.
    - `slow_factor` 0,25 → **0,30**. Con el Amplificador baja al tope de 0,25.
    - `slow_time` **5,0**.
    - `wave_scale` **1,75**.
    - `start_radius` 12 → **14** y `growth` 12 → **14**, para que el borde llegue a 112 en el último frame (14 + 14 × 7) y coincida con el sprite escalado. Con 12 y 12 el borde se queda en 96 y no alcanza a las naves que están entre 96 y 112.
  - `resources/collision_shapes/cryo_level3.tres`: radio **112**, ya está.
  - `amp_effect`: no cambia.
  - Respecto al nivel 2 (12 de daño cada 2,0 s, 96 de alcance, frena al 35 % durante 4,5 s), queda en 10 de daño por segundo a cada nave en vez de 6, con un área un 36 % mayor.
- **Sprites nuevos** en `assets/sprites/turrets/cryo_level3/`, con los mismos nombres y frames que `cryo_fusion/`: `cryo_cannon_idle_sheet.png`, `_charge_sheet.png`, `_pulse_sheet.png`, `_cool_sheet.png` y `cryo_full_up.png`. Los sprites de los niveles 1 y 2 no se tocan.
  - **Generarlos con un script** `scripts/tools/make_cryo_twin_vortex.gd`, como `make_cryo_vortex.gd`. También escribe `resources/sprite_frames/cryo_level3_cannon.tres` y el `fire_frame` de `resources/pulse_data/cryo_level3.tres`. Los `uid` se fijan en constantes para que no cambien al regenerar.
  - **Base:** la del nivel 2 (`cryo_fusion/cryo_base.png`), sin cambios. El `sprite_frames` de la base sigue siendo `cryo_fusion.tres`.
  - **Cañón**, desde el centro, con centro en 16,16 y radios en px; paleta de art.md, metal `#232838`, `#3c465c`, `#6c7a94`, `#b4c2da` y hielo `#245296`, `#54a0e2`, `#a6defa`, `#ecfaff`:
    - Núcleo de cristal de radio 6, con brillo arriba a la izquierda y un remolino.
    - **Aro interior** (r 6,6 a 9) de metal con 6 ranuras de 12°. Gira **al revés** que el exterior.
    - Hueco de 1 px (r 9 a 10).
    - **Aro exterior** (r 10 a 12,6) con 6 ranuras de 12° y luz arriba a la izquierda.
    - **6 dientes trapeciales** (r 12,6 a 16,2): 26° de ancho en la raíz, estrechándose unos 2,2° por px; bordes en `#3c465c` y punta helada (r > 14,8) en `#a6defa`.
    - Contorno de 1 px por fuera, como en el boceto.
    - La figura se repite cada 60°: 12 frames de ángulo, de 5° cada uno.
  - **Recarga visible:**
    - Los dos aros aceleran a la vez, cada uno hacia su lado, de 40°/s a 560°/s con p².
    - Al llegar a tope, las ranuras del aro interior se alinean con las del exterior y se encienden en `#ecfaff`, y las puntas de los dientes pasan a `#ecfaff`.
    - El núcleo se aclara con la recarga, como la banda del nivel 2.
  - **Animaciones:**
    - `default`: cargada, a tope y en bucle.
    - `fire_0`: a 100 fps, igual que el nivel 2. Carga (núcleo brillante), pulso (núcleo blanco, ranuras y puntas en blanco), enfriado (los aros frenan) y recarga. Tiene que acabar a **1,75 s**, antes del pulso siguiente (1,8 s), en el ángulo del primer frame de `default`. La onda nace en el frame del pulso (`fire_frame`).
  - **Icono** `cryo_full_up.png`: la base con el cañón cargado.
- **Onda, impacto y escarcha:** los del nivel 2 (los recursos `cryo_fusion_*` que ya usa `pulse_data/cryo_level3.tres`), escalados a 1,75.
- **`resources/turret_data/cryo_level3.tres`:** que apunte a `cryo_level3_cannon.tres` y al icono nuevo. No cambiar los `uid` ni los `id` de los `ext_resource` existentes.
- **Textos** en `translations/textos.csv`:
  - `TURRET_CRYO_LEVEL3_NAME`: "Doble remolino" / "Twin Vortex".
  - `TURRET_CRYO_LEVEL3_DESC`: "Dos remolinos que giran en sentidos contrarios y desatan una ventisca más fuerte y más rápida." / "Two counter-rotating vortices that unleash a stronger, faster blizzard."
- **Documentación:**
  - `docs/design/torretas.md`, fila de la Cryo ventisca III en "Nivel 3": pasa a ser el Doble remolino, con diseño propio y no provisional, y sus números. En el párrafo "Nivel 3 (provisional)", añadirlo a la lista de las que ya tienen diseño propio. En la tabla de balance (DPS), su fila.
  - `docs/design/art.md`: fila del Doble remolino en la tabla de acentos y una entrada como la de la Cryo ventisca con el script que la genera.

## Qué leer
- docs/design/torretas.md › "Mejorar (fusión)" (tabla de "Nivel 3" y "Nivel 3 (provisional)") y "Tipos de ataque" › Onda
- docs/design/art.md › entrada "Cryo ventisca" (diseño Vórtice)
- scripts/tools/make_cryo_vortex.gd (estructura, tiempos de `fire_0`, `uid` fijos y cómo escribe el `.tres` y el `fire_frame`)
- scripts/entities/Pulse.gd › `_hit_ring()`; scripts/resources/PulseData.gd
- resources/turret_data/cryo_level3.tres, resources/pulse_data/cryo_level3.tres

## Archivos que toca
- scripts/tools/make_cryo_twin_vortex.gd (nuevo)
- assets/sprites/turrets/cryo_level3/ (nuevo)
- resources/sprite_frames/cryo_level3_cannon.tres (nuevo)
- resources/turret_data/cryo_level3.tres
- resources/pulse_data/cryo_level3.tres
- translations/textos.csv
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con dinero suficiente, colocar una Cryo y mejorarla dos veces (500 € y 1000 €).
2. El nivel 3 tiene que verse como un engranaje de 6 dientes con dos aros que giran en sentidos contrarios, claramente distinto del aro redondo de la Cryo ventisca.
3. Durante la recarga los dos aros aceleran. Justo antes del pulso, las ranuras de dentro se encienden en blanco y las puntas de los dientes también.
4. Cada 1,8 s sale una sola onda, que llega al borde del alcance (112) y frena a todo lo que toca. Las naves del borde del círculo también reciben daño.
5. La ficha enseña daño 18, frenado −70 %, duración 5 s, alcance 112 y cadencia 1,8.
