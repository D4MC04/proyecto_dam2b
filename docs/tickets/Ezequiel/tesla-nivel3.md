# Tesla nivel 3: Lámpara de plasma

Creador: Ezequiel
Responsable:
Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El nivel 3 de la Tesla todavía es el provisional: los sprites de la Tormenta con otro nombre. Pasa a tener aspecto propio, el de una lámpara de plasma. No tiene mecánica nueva: lo ha pedido así el usuario, como excepción a la regla de `/mejora`.

## Qué hay que hacer
- **Números** (`resources/chain_data/tesla_level3.tres` y `resources/collision_shapes/tesla_level3.tres`): 60 de daño, **7 objetivos** (bajar `max_targets` de 8 a 7), saltos de 88 px, alcance 125, recarga 1,3 s y coste 1400. Lo único que cambia es `max_targets`.
- **Sprites nuevos** en `assets/sprites/turrets/tesla_level3/`, con los mismos nombres que `tesla_fusion/`: base, `tesla_cannon_idle/charge/fire/cool_sheet.png` y `tesla_full_up.png`. El rayo (`tesla_bolt_*`) y el impacto son los de la Tormenta. Crear `resources/sprite_frames/tesla_level3.tres` y `tesla_level3_cannon.tres` con las mismas animaciones (y los mismos `fire_frame` y tiempos) que `tesla_fusion*.tres`, y hacer que `tesla_level3.tres` use esos dos recursos y el icono nuevo.
- **Base** (fija): un donut de metal que ocupa todo el sprite (radio de fuera unos 14,5 px, hueco de dentro unos 11 px). Tiene la luz arriba a la izquierda, la sombra abajo a la derecha y está partido en 8 segmentos por radios oscuros. **Todos los círculos van exactamente centrados** en el sprite de 32x32, simétricos respecto a 15,5.
- **Bola** (en el centro, también centrada): cristal violeta oscuro (`#1c1238`, interior `#2a1c5a`, unos 22 px) que llena el hueco del donut sin dejar negro alrededor. Brillo lila arriba a la izquierda y núcleo blanco y lila de 3 a 4 px. Del núcleo salen filamentos quebrados de 1 px que llegan al cristal, con punta blanca, y giran despacio retorciéndose.
- **4 mini bombillas de plasma** de 7x7 en las esquinas, en (2,2), (23,2), (2,23) y (23,23), dibujadas a mano: contorno oscuro redondeado, aro de metal claro con brillo arriba a la izquierda, cristal de 3x3 y núcleo de 1 px. Plantilla (K contorno, M aro, G cristal, C núcleo):
  ```
  ..KKK..
  .KMMMK.
  KMGGGMK
  KMGCGMK
  KMGGGMK
  .KMMMK.
  ..KKK..
  ```
  Apagada: cristal `#1c1238` y núcleo violeta oscuro. Encendida: cristal violeta (cian al cargar), núcleo lila o cian, brillo blanco arriba a la izquierda y un arco cian corto del cristal de la bola a la bombilla, con un filamento blanco de dentro de la bola apuntando hacia ella.
- **Animaciones del cañón**:
  - Reposo (`default`, en bucle): 3 filamentos lilas. Un segmento del donut encendido en violeta va girando. Una bombilla encendida, que va rotando de una a otra.
  - Carga: los segmentos del donut se encienden uno a uno, en violeta y en cian con la carga llena. Las bombillas se encienden una a una. Los filamentos suben hasta 6 y se vuelven cian con la carga llena.
  - Disparo: los 8 segmentos en cian, las 4 bombillas con cristal cian y núcleo blanco, 8 filamentos y núcleo blanco. El rayo sale del núcleo.
  - Enfriado: segmentos y bombillas apagados, 2 filamentos.
- **Textos** (`translations/textos.csv`): `TURRET_TESLA_LEVEL3_NAME` pasa a "Lámpara de plasma" / "Plasma Lamp". En `TURRET_TESLA_LEVEL3_DESC` hay que poner siete enemigos, no seis.
- Referencia: GIF `C:\Users\Jotaro\AppData\Local\Claude-Data\claude_pzs8sxrjxfjjc\side-session-notes\local_6f9fb21a-cefb-448f-845f-57a32a5f0967\tesla3\tesla3_D_lampara_v9.gif`. Al lado está `bocetos.py`, con `head_D5()`, que es la cabeza del boceto con sus colores y estados.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)" (nivel 3 y su tabla)
- docs/design/torretas.md › "Cadena"
- docs/design/art.md › fila "Tormenta" y entrada "Lanza dorada" (ejemplo de nivel 3)
- resources/turret_data/tesla_level3.tres, resources/sprite_frames/tesla_fusion.tres y tesla_fusion_cannon.tres

## Archivos que toca
- assets/sprites/turrets/tesla_level3/ (nuevo)
- resources/sprite_frames/tesla_level3.tres y tesla_level3_cannon.tres (nuevos)
- resources/turret_data/tesla_level3.tres
- resources/chain_data/tesla_level3.tres
- translations/textos.csv
- docs/design/torretas.md, docs/design/art.md

## Cómo se prueba a mano
1. Jugar un nivel con la Tesla (del 6 en adelante), colocarla y mejorarla dos veces.
2. Debería verse la lámpara: el donut con las 4 bombillas y la bola con los filamentos, todo centrado. Al cargar se encienden los segmentos y las bombillas; al disparar se pone todo en cian y blanco, y el rayo sale del núcleo.
3. El rayo salta a 7 naves como mucho. En la ficha sale "Lámpara de plasma" con 7 objetivos.
