# Tesla: animación de mejora de la Tormenta a la Lámpara de plasma

Creador: Ezequiel
Responsable:
Estado: aceptada
Espera a: tesla-nivel3
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al mejorar la Tormenta al nivel 3, ahora solo sale el holograma de `play_build()`. Con esta animación se ve cómo cada pieza de la Tormenta se convierte en una pieza de la Lámpara de plasma.

## Qué hay que hacer
- Va después de `tesla-nivel3`, porque usa sus sprites.
- Animación de unos 2,3 s, sin bucle, en `upgrade_frames` de `resources/turret_data/tesla_level3.tres`. Mientras dura, la torreta no dispara.
- Hoja de 64x64 por frame, a 25 fps, como la del Cañón de asedio y la de la Lanza dorada. La genera un script nuevo, `scripts/tools/make_tesla_lamp_transform.gd`, a partir de los sprites de los dos niveles (igual que `make_quad_lance_transform.gd`). Guardar la hoja en `assets/sprites/turrets/tesla_level3/` y el recurso en `resources/sprite_frames/tesla_level3_transform.tres`.
- Pasos:
  1. Se apaga el arco de reposo y las 4 luces de la base pasan de violeta a cian una a una, en círculo.
  2. Las cuatro torres de bobina se recogen por sus brazos hacia la esfera, con un "clac" de 1 px y chispas.
  3. Los brazos se curvan y se unen en el donut, que encaja con otro "clac" y vapor en las juntas. Las luces de las esquinas se redondean hasta ser las mini bombillas y se encienden una a una.
  4. La capa de fuera de la esfera crece hasta ser el cristal de la bola (aparece el brillo del borde) y la de dentro se encoge hasta ser el núcleo.
  5. Se encienden uno a uno los segmentos del donut, aparece el primer filamento y luego tres.
- El último frame es igual que la Lámpara de plasma en reposo.
- Nada aparece de la nada ni se disuelve píxel a píxel. La base se queda en su sitio. Nada de explosiones.
- Referencia: los GIF de `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\tesla3\` (`tesla3_D_lampara_v9.gif`).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › párrafo de `play_upgrade()` / `upgrade_frames`
- docs/design/art.md › fila "Tormenta" y entrada "Lanza dorada"
- scripts/tools/make_quad_lance_transform.gd (como ejemplo)
- scripts/entities/Turret.gd › `play_upgrade()`

## Archivos que toca
- scripts/tools/make_tesla_lamp_transform.gd (nuevo)
- assets/sprites/turrets/tesla_level3/ (hoja de la transformación)
- resources/sprite_frames/tesla_level3_transform.tres (nuevo)
- resources/turret_data/tesla_level3.tres
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con la Tesla (del 6 en adelante), colocarla y mejorarla a Tormenta.
2. Mejorarla otra vez.
3. Debería verse en unos 2,3 s cómo las torres se recogen y forman el donut, las luces se vuelven bombillas y la esfera se convierte en la bola con su núcleo. Al acabar, la Lámpara empieza a disparar.
