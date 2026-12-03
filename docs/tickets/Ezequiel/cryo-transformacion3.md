# Cryo nivel 3: animación de mejora de la Cryo ventisca al Doble remolino

Creador: Ezequiel
Responsable: 
Estado: aceptada
Espera a: cryo-nivel3
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Al mejorar la Cryo ventisca al nivel 3 ahora sale el holograma genérico. Con una transformación propia se ve cómo cada pieza del vórtice del nivel 2 se convierte en una del Doble remolino, igual que en la Lámpara de plasma.

## Qué hay que hacer
Va después de `cryo-nivel3`, porque necesita sus sprites. Referencia del resultado final: `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\cryo3\cryo3_B2.gif`, con el nivel 2 y el 3 comparados en `compare.png`, en la misma carpeta.

- **Generar la hoja con un script** `scripts/tools/make_cryo_twin_transform.gd`, como `make_tesla_lamp_transform.gd`. Recorta en piezas el reposo de la Cryo ventisca y del Doble remolino.
  - Una sola capa (animación `default`), porque la Cryo no gira el cañón.
  - Frames de 64x64 con la torreta en el centro, a 25 fps, unos 2,3 s (58 frames) y sin bucle.
  - El primer frame es igual que la Cryo ventisca en reposo y el último, igual que el Doble remolino en reposo.
  - Sale en `assets/sprites/turrets/cryo_level3/cryo_transform_sheet.png` y `resources/sprite_frames/cryo_level3_transform.tres`.
  - Ponerla como `upgrade_frames` en `resources/turret_data/cryo_level3.tres`.
- **Pasos.** Cada pieza del nivel 2 se mueve y se convierte en una del nivel 3. Nada aparece de la nada ni se disuelve, y la base no se mueve de su sitio:
  1. El aro del vórtice frena hasta pararse. Los 14 copos se meten en el núcleo y el remolino se apaga. Las luces de la base se apagan y se vuelven a encender una a una, en círculo.
  2. Los 4 rodillos se hunden en el aro con una bocanada de vapor cada uno.
  3. La banda de hielo de 1 px que rodea el cristal se ensancha hacia fuera hasta ser el **aro interior**. El cristal se encoge 0,5 px y queda dentro.
  4. Entre los dos aros se abre el hueco de 1 px con un "clac" de 1 px y chispas de hielo. Unas placas se deslizan sobre las 8 ranuras del aro viejo y lo dejan con 6, y lo mismo se ve en el aro interior.
  5. El borde exterior del aro se parte en 6 segmentos, que salen hacia fuera 3,5 px y se estrechan hasta ser los **6 dientes**. Encajan con otro "clac" y chispas en la raíz. La escarcha sube de la raíz a la punta hasta dejarlas heladas.
  6. Los dos aros arrancan en sentidos contrarios y aceleran. Al alinearse por primera vez, las ranuras de dentro y las puntas de los dientes destellan en blanco y quedan en el reposo del Doble remolino.
- Pequeños golpes de 1 px, chispas y vapor en los encajes. Nada de explosiones.
- **Documentación:**
  - `docs/design/torretas.md` › párrafo de `play_upgrade()` / `upgrade_frames`: añadir el Doble remolino (hoja, frames, duración y pasos).
  - `docs/design/art.md`: el script que la genera.

## Qué leer
- docs/design/torretas.md › párrafo de `play_upgrade()` / `upgrade_frames` (sobre todo la Lámpara de plasma, que también es de una capa)
- scripts/tools/make_tesla_lamp_transform.gd (estructura, tiempos, chispas y vapor, y cómo escribe la hoja y el `.tres`)
- scripts/entities/Turret.gd › `play_upgrade()`
- assets/sprites/turrets/cryo_fusion/ (nivel 2) y cryo_level3/ (nivel 3)

## Archivos que toca
- scripts/tools/make_cryo_twin_transform.gd (nuevo)
- assets/sprites/turrets/cryo_level3/cryo_transform_sheet.png (nuevo)
- resources/sprite_frames/cryo_level3_transform.tres (nuevo)
- resources/turret_data/cryo_level3.tres
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con dinero suficiente, colocar una Cryo y mejorarla a Cryo ventisca.
2. Mejorarla otra vez. En lugar del holograma, durante unos 2,3 s se ven los pasos en orden: el aro frena, los rodillos se hunden, la banda se convierte en el aro interior, se abre el hueco, salen los dientes y los aros arrancan.
3. Mientras dura no lanza ondas. Al acabar queda el Doble remolino en reposo, sin ningún salto, y empieza a atacar.
