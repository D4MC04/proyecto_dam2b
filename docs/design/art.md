# Arte

Descripción de lo que hay en `assets/`. Los tamaños y colores están medidos sobre los PNG.

En `assets/` conviven dos estilos: uno propio, con paleta corta y contorno uniforme, y varios packs con otra paleta y otra resolución. Este documento describe el primero como estilo del juego y lista los demás aparte.

## Tamaños

La casilla del mapa es de 16x16 px. Los sprites de juego son múltiplos de esa medida, no 16x16:

| Elemento | Tamaño de frame |
|---|---|
| Torretas (base, cañón, icono `_full_up`) | 32x32 |
| Enemigos pequeños (Dart, Wasp, Streak) | 24x24 |
| Fragmentos de la Divisora | 20x20 |
| Enemigos medianos y grandes (Vanguard, Corsair, Frigate, Cruiser, Ram, Juggernaut, Mothership, Mender, Payload, Divisora, Specter) | 32x32 |
| Estación (`base/estacion/`) | 80x80 centrada en frames de 96x96 |
| Escudo de la estación | 64x64 (escalado a 1,25 en juego) |
| Bala del Cañón doble y trazadora de la Minigun | 4x8 (tira de 8x8 con 2 frames) |
| Proyectil del Cañón pesado | 8x14 (tira de 16x14) |
| Bala del Cañón de asedio | 8x3 con halo de 1 px (10x5); estela de 12x5 y humo de 7x7 |
| Carga del Orbitador | 10x10 (tira de 40x10 con 4 frames) |
| Impactos de bala | 16x16 y 24x24 |
| Efectos sobre un enemigo (impacto, escarcha, muerte) | 32x32 |
| Meteorito (`assets/sprites/effects/meteor/`): roca en llamas 48x24 (4 frames, cabeza a la derecha), chispa 8x8 (4), explosión 112x112 (12), marca de aviso 96x96, marca de quemado 64x64 |
| Ataque orbital (`assets/sprites/effects/orbital/`): carga 32x32 (6 frames), emisor 32x32 (4), impacto 32x24 (4), chispa 8x8 (4), destello final 64x64 (8), tramo de estela quemada 8x14 (3 variantes) |
| Onda del Cryo | 128x128 |
| Congelar (`assets/sprites/effects/freeze/`): copo 7x7 (3 variantes), escarcha de esquina 112x112 (copos de 6 brazos y polvo); la onda se pinta en código |
| Texturas de haz y rayo (se repiten a lo largo de una línea) | 32 px de ancho y 3 a 15 de alto |
| Tiles de espacio | 16x16, con piezas de 2x1, 1x2, 2x2, 3x2 y 3x3 casillas |
| Asteroides de las casillas de torreta | 32x32 (2x2 casillas) |
| Fondos de espacio | 640x272; planeta gigante 224x224 |

## Paleta

Estilo propio (torretas, enemigos nuevos, estación, tileset de espacio). Cada sprite usa entre 6 y 15 colores.

- **Contorno**: `#0c0e16` en torretas, estación, satélite y tiles de espacio; `#0a0810` en enemigos.
- **Metal gris azulado** (rampa de 3 tonos, de sombra a luz): `#343a4a`, `#606a7c`, `#96a2b6`. En enemigos: `#2c303e`, `#545c6e`, `#8c96aa`, `#d2dceb`.
- **Morado de las naves enemigas**: `#221632`, `#462c62`, `#785096`.
- **Color de acento por torreta**, usado en luces, proyectiles y efectos:

| Torreta | Acento (de oscuro a claro) |
|---|---|
| Cañón doble | cian `#1c7496`, `#40e0f0`, `#befaff` |
| Cañón pesado | ámbar `#96641e`, `#ecb23c`, `#ffe082`; explosión `#dc461e`, `#ff8c32`, `#ffe28c` |
| Minigun | naranja trazadora `#a8401a`, `#ff7326`, `#ffc890`, `#fff4e0` |
| Cryo | azul hielo `#245296`, `#54a0e2`, `#a6defa`, `#ecfaff` |
| Tesla | cobre `#783e20`, `#ce743c`; rayo `#5a3caa`, `#40e0f0`, `#f0faff` |
| Rail | ámbar `#ecb23c`; haz `#1c7496`, `#40e0f0`, `#f0faff` con borde `#aa78ff` |
| Disintegrator | magenta `#6e1a64`, `#be30a0`, `#ff5ad2`, `#ffafeb`, `#fff5fc` |
| Amplificador | ámbar `#96641e`, `#ecb23c`, `#ffe082`, `#fff8e6`; ondas del aura en `#ffe082`, `#ecb23c` y `#96641e` |
| Orbitador | violeta `#3c2a8a`, `#7a5ae6`, `#c0aaff`, `#f4f0ff`; cristal de la esfera `#1a1430` |
| Minero | luces de cobre `#783e20`, `#ce743c`; oro de las tolvas y las pepitas `#523710`, `#96641e`, `#ecb23c`, `#ffe082`, `#fff8e6`; esquirlas de roca `#707688`, `#7c5842` |

- **Torretas fusionadas** (`assets/sprites/turrets/<torreta>_fusion/`, mismos tamaños, frames y nombres que la base, p. ej. `turret_fusion/t1_base.png`): misma familia que la base, más detalladas, con acento nuevo.

| Fusionada | Acento nuevo |
|---|---|
| Cañón cuádruple | verde `#1c7440`, `#3cb860`, `#7ee89a`, `#c4f5d0`; dos vainas laterales con dos cañones cada una (los de dentro más largos, con freno de boca verde), cuerpo central estrecho con lente verde y aro discontinuo verde en la base. Fogonazo verde sobre la boca de dentro de cada lado, con retroceso de 1 px |
| Minigun pesada | rojo `#961432`, `#ff3c5a`, `#ffaabe`; el diseño industrial (seis tubos gruesos, carcasa con rotor, dos cajas laterales de munición) frente a la Minigun casera, y aro discontinuo alrededor del hueco de la base con luces grandes en las esquinas |
| Cryo ventisca | blanco y hielo sobre metal oscuro; vórtice: aro con 4 rodillos que gira, onda con 6 brazos de ventisca |
| Cañón de asedio | rojo `#dc461e`; dos cañones con pistón, franjas de aviso en las vainas, balas de latón a la vista; impactos de 32x32 |
| Tormenta | violeta `#5a3caa`, rayos lilas y cian; esfera de plasma en el centro y cuatro torres de bobina pequeñas en las diagonales, unidas por brazos. En reposo salta un arco de una torre a la esfera, cada frame en una; al cargar se encienden las cuatro y arquean hacia el centro; al descargar salen seis rayos blancos y cian alrededor. Su rayo (`tesla_bolt_0` a `_3`, 32x13) es quebrado en picos bruscos de hasta 4 px: núcleo blanco de 2 px, borde lila `#c0aaff`, contorno violeta `#7a5ae6`, halo `#5a3caa` semitransparente y dos ramas cortas por tramo con la punta cian |
| Rail Gauss | cian; riel doble blindado con dos condensadores y canal que se carga en dorado; haz dorado de 32x15 |
| Aniquilador | dorado y blanco (`#8c641e`, `#ecb23c`, `#ffd25a`, `#fff0b4`, `#fff5fc`); cuerpo macizo con un depósito redondo a cada lado, dos garras hacia delante con una luz en la punta y, entre ellas, dos prismas en rombo juntos; el haz sale de la chispa que hay entre sus puntas. Los prismas laten en reposo y se encienden más con cada nivel del haz (blancos en el 3). El haz es un núcleo blanco con dos hebras doradas enroscadas que avanzan (una vuelta cada 32 px, 8 px por frame), la de delante clara y la de detrás oscura |
| Amplificador mayor | el mismo ámbar; aro discontinuo en la base y, en vez del disco resonador, un altavoz: marco de metal con cuatro tornillos de ámbar, cono con pliegues que vibran y cúpula de ámbar que late |
| Excavadora | aro discontinuo de cobre y luces de oro en la base (la del Amplificador mayor). En vez de pozo y tolvas, un taladro gigante: broca cónica de tres estrías en espiral que ocupa casi toda la torreta, dentro de un cabezal de metal con ocho tornillos de cobre, sujeto al suelo por cuatro pistones hidráulicos amarillos (`#96641e`, `#ecb23c`) hacia las esquinas, y una bandeja de monedas abajo. En reposo la broca gira y los pistones se mueven 1 px; al generar la punta y las estrías se ponen doradas, salen grietas doradas del suelo, dos monedas saltan por los lados del cabezal y caen en la bandeja, que brilla y queda más llena |
| Cinturón | el mismo violeta con blanco `#ffffff`; aro discontinuo en la base, esfera más pequeña sin abrazaderas rodeada por dos aros de giroscopio cruzados que giran, tres brazos de remolino y núcleo, cargas e impacto con el centro blanco, para no confundirse con la Tormenta |

- **Lanza dorada** (nivel 3 del Cañón doble, `turrets/turret_level3/`, mismos nombres que `turret_fusion/`): acento oro `#4a3210`, `#96641e`, `#ecb23c`, `#ffe082`, `#fff8e6` en vez del verde. Base: la del Cañón cuádruple con el verde en oro y placas de blindaje que rellenan las cuatro esquinas (contorno y una luz oro cada una), así que la silueta es cuadrada. Cañón (plantilla de texto de la mitad izquierda, reflejada): dos lanzas (tubos de 4 px hasta la fila 0, bocas en las columnas 8,5 y 22,5) con freno de boca oro de 6 px ranurado, cuchillas en diagonal hacia delante a los lados de las cápsulas (filas 7-13), cuña central en punta con franja oro y dos cargadores detrás (filas 23-26). Cada cápsula tiene una ventana de 7x2 (filas 15-16) con el dardo cargado (blanco, crema, oro claro, oro, oro oscuro). `t1_cannon_sheet.png` tiene 7 frames: reposo y, por lanza, fogonazo oro con retroceso de 1 px y ventana vacía, dardo entrando y dardo dentro con la abrazadera (filas 14 y 17) en oro claro. `fire_0` (izquierda) y `fire_1` (derecha) son esos tres más el reposo, a 34 fps (0,12 s). El dardo en vuelo es el de la ventana de pie (2x7, punta blanca) con halo oro de 1 px (4x9, 2 frames), estela de 2x5 (3 frames) y chispazo oro de 16x16 (4 frames). El icono es la base con el cañón en reposo. Generados con un script de Python (`gen_lanza.py`, fuera del repo) a partir de las plantillas del boceto. La animación de mejora desde el Cañón cuádruple (`t1_transform_sheet.png`, 56 frames de 64x64, y `resources/sprite_frames/turret_level3_transform.tres`) la genera `scripts/tools/make_quad_lance_transform.gd` (`godot --headless --path . -s scripts/tools/make_quad_lance_transform.gd`) a partir de los sprites de los dos niveles.
- **Lámpara de plasma** (nivel 3 de la Tesla, `turrets/tesla_level3/`, mismos nombres que `tesla_fusion/`; rayo e impacto de la Tormenta): todo centrado en 15,5. Base fija: donut de metal (radio 14,5 por fuera, 11 por dentro; `#606a7c` con luz `#96a2b6` arriba a la izquierda y sombra `#343a4a` abajo a la derecha) partido en 8 segmentos por radios `#0c0e16`. Cañón (no gira, la cadena es estática): bola de cristal `#1c1238` con interior `#2a1c5a` (`#3c2a8a` con la carga a medias y al disparar), brillo lila arriba a la izquierda, núcleo de 3-4 px lila y blanco, y filamentos quebrados de 1 px hasta el cristal con punta blanca que giran retorciéndose; 4 mini bombillas de 7x7 en (2,2), (23,2), (2,23) y (23,23) (contorno, aro `#96a2b6` con brillo `#c4cede`, cristal 3x3 y núcleo 1 px): apagadas `#1c1238` con núcleo `#5a3caa`; encendidas, cristal `#7a5ae6` (cian `#40e0f0` al cargar), brillo blanco y un arco cian corto desde la bola. Hojas: reposo 16 frames a 11 fps (3 filamentos lilas, un segmento violeta que gira, una bombilla encendida que rota cada 4 frames), carga 3 (segmentos y bombillas encendiéndose, 4 a 6 filamentos, todo cian en el último), disparo 2 (8 segmentos cian, 4 bombillas con núcleo blanco, 8 filamentos cian, núcleo blanco), enfriado 2 (todo apagado, 2 filamentos); `fire_0` = carga, disparo, disparo 1, disparo 0 y enfriado a 16 fps con `fire_frame` 3, como la Tormenta. Las hojas del cañón solo llevan lo que cambia respecto a la base. El icono es la base con el reposo. Generado por `scripts/tools/make_tesla_lamp.py` (`python scripts/tools/make_tesla_lamp.py`, admite `--preview=<carpeta>`).
- **Motores y luces de enemigos**: `#8c1628`, `#f0323c`, `#ff8c5a`, `#ffdc78`.
- **Naranja de la Divisora** (casco, de sombra a luz): `#7a3014`, `#d2641e`, `#f59a3c`, `#ffd08a`; cabina `#1e244a`, `#344682`. Tres módulos: casco central con cabina, punta roja y bodega con luz, y dos vainas laterales con aleta y motor propio, sujetas con abrazaderas de metal. Al morir se parte en tres trozos de 20x20 recortados de su dibujo (cada vaina, y el casco central sin la bodega) y antes enseña `divisora_crack.png`, con las abrazaderas partidas en luz (`#ffdc78`, `#fffae6`). Todo lo genera `scripts/tools/make_divisora_sprites.gd` (mitad izquierda en texto, reflejada).
- **Minigun y Minigun pesada** (`turrets/minigun/` y `turrets/minigun_fusion/`, mismos nombres en las dos): no se dibujan a mano, las genera `scripts/tools/make_minigun.gd` (`godot --headless --path . -s scripts/tools/make_minigun.gd`). Se dibujan con plantillas de texto (un carácter por píxel). La base es la misma silueta y luz que `turret/t1_base.png`, con luces de acento en las esquinas, arriba y abajo y ranuras de ventilación a los lados. Las dos comparten carcasa (rotor de núcleo de acento, franja y rejilla) y el haz de tubos se dibuja como un cilindro visto de lado (los tubos se desplazan de lado y se estrechan en los bordes al girar). La Minigun (nivel 1) es casera: cinco tubos finos (x 11 a 20, bocas en la fila 1) con una abrazadera de acento y otra de metal, chapas remachadas sobre la carcasa (juntas oscuras, remaches claros y dos manchas de óxido `#7c5842`), un asa corta atornillada sobre la parte de atrás con cinta en la empuñadura, una caja de munición a la izquierda y una lata de munición soldada a la derecha con franja de acento y la cinta de balas de latón entrando en la carcasa. La pesada (nivel 2) es el diseño industrial: seis tubos gruesos (x 9 a 22, bocas en la fila 4) con una abrazadera de acento y dos cajas laterales con la cinta de munición a la vista. `minigun_cannon_sheet.png` tiene 4 frames de giro (un cuarto de tubo cada uno, con la cinta avanzando); el primero es también el reposo (`default`) y los cuatro forman `spin`, en bucle. Fogonazo hacia arriba (3 frames de 16x16), trazadora de 2x6 px dentro del frame de 4x8 e impacto de chispas en anillo (4 frames de 16x16), sin contorno.
- **Cañón de asedio** (`turrets/turret2_fusion/`): lo genera `scripts/tools/make_siege_cannon.gd` (`godot --headless --path . -s scripts/tools/make_siege_cannon.gd`), que también escribe `resources/sprite_frames/rocket_launcher_fusion_cannon.tres`. La base es la que había con franjas de aviso en diagonal (`#dc461e` y `#0c0e16`) en las dos vainas y ocho remaches `#96a2b6`. El cañón son dos cañones gruesos con boca roja, cada uno con un pistón por fuera (cilindro fijo y vástago con brazo que retrocede con el cañón), sobre una recámara común con una ventana por cañón donde se ve su bala (3x8 vista desde arriba: punta roja, banda oscura y vaina de latón `#ecb23c`/`#96641e`/`#ffe082`) y un cerrojo debajo (`#96a2b6` cerrado, `#343a4a` abierto). `t2_cannon_sheet.png` tiene un frame por estado distinto de la salva (26); `fire_0` va a 100 fps y cada frame dura lo que dura su estado: el cañón izquierdo retrocede 3 px y vuelve de 1 en 1 cada 0,06 s, el derecho igual 0,15 s después; cada ventana queda vacía y 0,12 s después su bala entra desde atrás, píxel a píxel con suavizado, durante 1,65 s; al llegar el cerrojo se cierra. Acaba a 1,92 s, antes del disparo siguiente (2,1 s), en el mismo frame que `default`. La bala en vuelo es la misma tumbada (8x3) con halo naranja `#ff8c32` semitransparente de 1 px; la estela (`t2_trail_sheet.png`, 3 frames en bucle) es una llama que parpadea y brasas de `#ffe28c` a `#8c2a14` que se desvanecen; el humo (`t2_smoke_sheet.png`, 4 frames) es un disco gris que crece y se desvanece. El icono es la base con el cañón cargado.
- **Rail Gauss** (`turrets/rail_fusion/`): la genera `scripts/tools/make_rail_gauss.gd` (`godot --headless --path . -s scripts/tools/make_rail_gauss.gd`), que también escribe `resources/sprite_frames/rail_fusion_cannon.tres`. Base: la de antes sin los dos cuadrados de las esquinas delanteras (filas 3-6, columnas 3-6 y 25-28), con el borde del octógono cerrado como en la base del Cañón doble. Cañón (plantilla de texto de la mitad izquierda, reflejada con la luz cambiada): riel doble blindado, dos rieles gruesos con placas de blindaje a los lados y un canal ancho entre ellos, y detrás dos condensadores con un medidor de 4 celdas cada uno. Canal apagado `#343a4a` con la punta cian `#40e0f0`; celdas apagadas `#1c7496`. `default` (`rail_cannon_idle_sheet.png`, 4 frames a 6,7 fps, en bucle): las celdas destellan en `#befaff` una tras otra. `fire_0` va a 10 fps y dispara en el frame 8 (1,6 s): carga (`_charge_sheet`, 8 frames de 0,2 s), el canal pasa de apagado a dorado en 5 pasos (`#96641e`, `#ecb23c`, `#ffe082`, `#fff8e6`) y las celdas se encienden en `#ffe082` de 1 a 4; disparo (`_fire_sheet`, 0,3 s), canal blanco-dorado `#fafcff`, celdas apagadas y el cañón 1 px atrás; enfriado (`_recover_sheet`), canal naranja `#ff8c32` 0,5 s y marrón `#8c4628` 0,5 s. Acaba a 2,9 s, antes del disparo siguiente (4,5 s). El icono es la base con el cañón en reposo.
- **Cryo ventisca** (`turrets/cryo_fusion/`, diseño Vórtice): la genera `scripts/tools/make_cryo_vortex.gd` (`godot --headless --path . -s scripts/tools/make_cryo_vortex.gd`), que también escribe `resources/sprite_frames/cryo_fusion_cannon.tres` y el `fire_frame` de `resources/pulse_data/cryo_fusion.tres`. Base: la de la Cryo con las luces azules en blanco y `#a6defa`. Cañón, desde el centro: núcleo de cristal de 13 px, contorno, banda de hielo de 1 px, contorno, aro de metal oscuro (`#232838`, `#3c465c`, `#6c7a94`, `#b4c2da`) de 3 px con 8 ranuras y contorno; encima del aro, a radio 11, 4 rodillos de 5 px con luz de hielo. Dentro del cristal, un remolino blanco semitransparente, y 14 copos entran en espiral del borde al núcleo. El aro, los rodillos, el remolino y la nieve giran juntos (solo aspecto); la figura se repite cada 90° (12 frames de ángulo). `default` (`cryo_cannon_idle_sheet.png`) gira a 560°/s en bucle. `fire_0` va a 100 fps, cada frame dura lo que dura su estado y acaba a 1,95 s (antes del pulso siguiente, 2,0 s) en el ángulo del primer frame de `default`: carga (`_charge_sheet`, 0,21 s, núcleo brillante) y pulso (`_pulse_sheet`, 0,15 s, núcleo y banda blancos) a 560°/s, enfriado (0,14 s, núcleo con rampa oscura) a 200°/s y recarga (`_cool_sheet` con el enfriado), donde el giro sube de 40°/s a 460°/s con p² y la banda pasa de `#245296` a `#54a0e2`, `#a6defa` y `#ecfaff` (30, 60 y 90 %). La onda (8 frames de 128x128, mismos radios que antes) tiene frente blanco de 1 px, eco `#a6defa` de 1 px y 6 brazos de ventisca en espiral que se desvanecen hasta 22 px de pantalla por detrás y giran 25° por frame; al final el frente se rompe y se apaga. El icono es la base con el cañón cargado.
- **Amplificador y Amplificador mayor** (`turrets/amplifier/` y `turrets/amplifier_fusion/`, mismos nombres en las dos): no se dibujan a mano, los genera `scripts/tools/make_amplifier.gd` (`godot --headless --path . -s scripts/tools/make_amplifier.gd`), que también hace `assets/ui/stat_icons/amp.png`. La base es la plantilla del Cañón doble con las luces en ámbar. En vez de cañón lleva un emisor que no gira (`amplifier_cannon_idle_sheet.png`, 4 frames en bucle), con la estructura de la placa de la Tesla: aro de metal de 2 px (banda de fuera más clara, luz arriba a la izquierda) sujeto a la base con cuatro abrazaderas con ranura, cuatro luces de ámbar en diagonal sobre el aro, junta oscura y un disco resonador de ámbar con bandas concéntricas, partido en 8 segmentos por radios oscuros, con un cristal en rombo de cuatro caras en el centro. En cada frame se encienden los segmentos y la luz que tocan (giran como un faro) y el cristal late (oscuro, medio, claro, medio). El mayor añade a la base un aro discontinuo de ámbar (como la Minigun pesada) y luces más grandes en las esquinas, y su emisor es un altavoz visto desde arriba: marco de metal de 2 px con cuatro tornillos de ámbar en diagonal (se encienden en frames alternos), cono con pliegues concéntricos cada 2,5 px, más claro abajo a la derecha porque es cóncavo, que vibran (se desplazan 0, 0,7, 1,4 y 0,7 px hacia fuera) y cúpula central de ámbar que crece un poco y late. El icono (`amplifier_full_up.png`) enseña el cristal encendido.
- **Orbitador y Cinturón** (`turrets/orbiter/` y `turrets/orbiter_fusion/`, mismos nombres en las dos): no se dibujan a mano, los genera `scripts/tools/make_orbiter.gd` (`godot --headless --path . -s scripts/tools/make_orbiter.gd`). La base es la plantilla del Cañón doble con las luces en violeta. El emisor no gira: aro de metal de 2 px con luz arriba a la izquierda, tres abrazaderas con una luz violeta en la punta, junta oscura y una esfera de contención de cristal oscuro con dos brazos de remolino de plasma que giran (`orbiter_cannon_idle_sheet.png`, 4 frames en bucle) y un núcleo claro. En el Cinturón la esfera es más pequeña (aro de radio 8,6) y no lleva abrazaderas: la rodean dos aros de giroscopio elípticos (14x6 px de semiejes), a 90° entre sí y por debajo de la esfera, con la banda de metal, el borde violeta y una punta blanca en cada extremo; giran 22,5° por frame, así que el bucle cierra en los mismos 4 frames. Al generar una carga (`orbiter_cannon_fire_sheet.png`, 6 frames) el núcleo crece, en el frame 3 la esfera entera destella y vuelve al reposo. La carga (`orbiter_bullet_sheet.png`) es una bola de plasma sin contorno: halo violeta semitransparente, bola en dos tonos y un brillo que da vueltas. La del Cinturón es un giroscopio en pequeño: halo más tenue, bola violeta con el núcleo blanco y un aro inclinado en `#f4f0ff` con las puntas blancas que gira 45° por frame; la mitad de atrás del aro queda tapada por la bola. El impacto (`orbiter_impact_sheet.png`, 6 frames de 24x24, a escala 2 en juego) es un destello que se abre en un anillo violeta y se deshace en chispas.
- **Mender** (`enemies/reparadora/reparadora_<nivel>_<frame>`, 5 niveles de 3 frames): no se dibuja a mano, la genera `scripts/tools/make_reparadora.gd` (`godot --headless --path . -s scripts/tools/make_reparadora.gd`), que también escribe sus `SpriteFrames` (`reparadora.tres`, llena, y `reparadora_1` a `_4`). Figura calculada (elipses, polígonos y líneas) con la paleta y la luz de las naves base: insecto chupador con una aguja de metal delante con la punta verde (de ahí sale el rayo), cabeza con dos ojos rojos, tórax morado con la columna granate, alas finas en flecha con el borde claro, una franja granate y luz roja en la punta, una tobera metida en el borde de salida de cada ala y, colgando detrás, un saco de vida en la rampa verde de `HealEffect` (`#0e3a24`, `#1c7440`, `#3cb860`, `#7ee89a`, `#c4f5d0`) con dos bandas de membrana granate curvadas y un brillo. Los 5 niveles son el saco cada vez más pequeño (radio de 7 a 3 px) y oscuro, arrugado en el último: la nave adelgaza al vaciarse. Los frames cambian la punta de la aguja (late), el brillo del saco y la llama.
- **Payload** (`enemies/saboteadora/saboteadora_0` a `_2`): no se dibuja a mano, la genera `scripts/tools/make_saboteadora.gd` (`godot --headless --path . -s scripts/tools/make_saboteadora.gd`; con `-- --preview=<carpeta>` solo escribe los PNG ahí, para enseñar bocetos), que también escribe sus `SpriteFrames`. Figura calculada, como la Mender, con la paleta y la luz de las naves base: bomba aérea en gota (morro redondo y cola que se estrecha) en morado, espoleta de metal en el morro con la luz roja apagada, una ventanilla con aro de metal y el núcleo azul eléctrico del EMP (`#16307a`, `#2a6ae6`, `#78bcff`), franja de peligro de rayas granate en diagonal, costura granate en la cola y dos aletas en flecha con franja granate y punta roja, y una tobera de metal en el centro. Que parezca una bomba sin nada raro. Los 3 frames solo cambian la llama: el latido del núcleo y la luz de la espoleta los pinta `EmpCharge` encima (ver [enemigos.md](enemigos.md)).
- **Naves base** (`enemies/<carpeta>/<carpeta>_0` a `_2`: `dart`, `wasp`, `streak`, `vanguard`, `nave_normal` (Corsair), `nave_agresiva` (Frigate), `cruiser`, `ariete` (Ram), `acorazado` (Juggernaut) y `nodriza` (Mothership)): no se dibujan a mano, las genera `scripts/tools/make_base_ships.gd` (`godot --headless --path . -s scripts/tools/make_base_ships.gd`), que también escribe sus `SpriteFrames`. Plantilla de texto de la mitad izquierda reflejada con la derecha en sombra (luz desde la izquierda). Estética común maligna y corrupta: casco morado oscuro (`#221632`, `#462c62`, `#785096`, brillo `#a882c8`), franjas, puntas y piezas en granate (`#2a0a1a`, `#561428`, `#8a2238`, `#c0384e`), cabinas y luces rojas, toberas en el metal de los enemigos y llamas `#ffdc78`/`#ff8c5a`/`#f0323c`. Cada motor tiene su llama (`FLAMES`, `SHORT_FLAMES`, `LONG_FLAMES`, `HOT_FLAMES` y `CORE_FLAMES`, las dos últimas con núcleo casi blanco `#fff4dc`). Acento por nicho: naranja en las rápidas (puntas de ala de la Streak y la Vanguard), rojo en las estándar y metal gris en las pesadas (blindaje del Juggernaut; la Vanguard, rápida y dura, lleva los dos). Siluetas: Dart, flecha pequeña con dos garras hacia delante; Wasp, cuerpo central y dos vainas con aguijón y motor; Streak, aguja muy fina de alas finas en flecha y estela larga; Vanguard, flecha ancha con proa y bordes blindados y dos motores metidos en el casco (paneles granate en punta, sin contorno propio, que acaban en una copa de tobera pequeña con brillo) y chorro largo con el núcleo casi blanco (`#fff4dc`); Corsair, caza de alas en flecha con franjas granate y dos toberas; Frigate, el Corsair con canards, blindaje en el borde del ala y un motor más en cada ala; Cruiser, el Corsair más ancho, con proa roma, placas de metal a los lados del casco y cuatro motores; Ram, espolón en media luna sin ángulos rectos (resta de dos elipses: arco por fuera y por dentro), morado con el borde delantero de metal, una costura granate y cuerno rojo delante, el cuerpo detrás redondeado con dos franjas rojas y un motor en forma de gota colgando de cada punta; Juggernaut, cuña ancha con bordes blindados y franja roja en el centro; Mothership, disco (elipse) con borde granate por segmentos y luces naranja, aro interior claro, costuras radiales, ventanillas rojas y ventana roja arriba, el reactor (aro de metal con cuatro tornillos, halo rojo y núcleo blanco) asomando por debajo y dos patas-motor redondeadas a los lados. Ram y Mothership no son plantillas escritas a mano sino figuras calculadas (elipses) que el prototipo pasó a plantilla. Los 3 frames solo cambian la llama.
- **Escudo de la base**: `#40e0f0`, `#aaf5ff`, `#ebffff`, semitransparente.
- **Fondo de espacio**: azules y morados muy oscuros (`#0a1226`, `#14102e`, `#1e163e`, `#2a1e50`); estrellas en `#ffecc8`, `#befffa`, `#c8dcff` y blanco.
- **Gravilla** (`assets/tilesets/espacio/espacio_gravilla.png`, 128x48, fuente 3 de `tileset_espacio.tres`): el suelo del campo de asteroides de los mapas; el pasillo de los caminos no lleva. No se dibuja a mano: la genera `scripts/tools/make_gravel_tiles.gd` (`godot --headless --path . -s scripts/tools/make_gravel_tiles.gd`). Granos de 1 px y esquirlas de 2x2 (luz arriba a la izquierda, sombra abajo a la derecha), sin contorno y sin transparencia, separados al menos 1 px entre sí y del borde de la pieza. Una fila por paleta, con los tres tonos más oscuros de la roca pequeña de esa familia: gris (`#2c2a38`, `#444252`, `#625e70`), marrón (`#382622`, `#583c30`, `#7c5842`) y oscura (`#1c1c28`, `#2a2a38`, `#3c3c4e`). En cada fila, las columnas 0 a 3 tienen poca gravilla (3 a 5 granos y hasta 1 esquirla) y las 4 a 7, mucha (7 a 10 granos y 2 o 3 esquirlas).
- **Asteroides con plataforma** (`assets/tilesets/espacio/espacio_casillas_torreta.png`, 128x224, fuente 4 de `tileset_espacio.tres`): la pieza de cada casilla de torreta de los mapas. No se dibuja a mano: la genera `scripts/tools/make_turret_slot_tiles.gd` (`godot --headless --path . -s scripts/tools/make_turret_slot_tiles.gd`). Roca redonda e irregular de casi 32 px con contorno `#0c0e16`, luz arriba a la izquierda en 4 tonos y tres cráteres de 2x2; encima, una placa octogonal de 16 px en el metal gris azulado (borde de luz arriba a la izquierda y de sombra abajo a la derecha) con una luz cian en el centro (`#1c7496`, `#40e0f0`), y entre la placa y el borde de la roca un aro de 8 trazos cian `#40e0f0`. Una fila por familia de roca (gris, marrón, oscura, mineral, hielo, cristal y lava), con la rampa sacada de los colores más frecuentes de su roca de 2x2 del atlas de rocas; mineral, cristal y lava llevan además 5 vetas de 2 px con el color más vivo de su roca. 4 formas de roca por fila. Con una torreta encima, la torreta la tapa entera salvo algún píxel de contorno.
- **Naves del tileset de espacio**: la nave estrellada (`espacio_animados.png`, casilla (0, 8), 3x3, 6 frames) y el casco roto de los restos (`espacio_rocas.png`, casilla (6, 6), 2x2) no se dibujan a mano: las genera `scripts/tools/make_ship_wrecks.gd` (`godot --headless --path . -s scripts/tools/make_ship_wrecks.gd`) con las plantillas de las naves base, sin llamas. La nave estrellada es el Cruiser girado con la proa clavada en la roca gris de 2x2 del atlas de rocas, la punta de un ala arrancada (borde del corte con contorno y metal al aire), quemaduras en `#140c1e` y trozos de casco sueltos; por frame suben tres bocanadas de humo gris desde el choque, un motor chisporrotea y la cabina parpadea. El casco roto es el Juggernaut partido en diagonal (el ala izquierda, la franja roja y las toberas apagadas), con el mismo borde arrancado y quemaduras.
- **Alternativas del tileset de espacio**: en el atlas de rocas y en el de animados, las piezas con algún lado par (2x2, 2x1, 1x2 y 3x2) tienen la alternativa 1 desplazada media casilla (`texture_origin` de -8 en ese eje), para que tapen casillas enteras. Las piezas de 1x1 del atlas de rocas (rocas, piedrecitas y chatarra; el polvo no) tienen las alternativas 1 a 4 desplazadas (3, 2), (-3, 3), (2, -3) y (-3, -2) px. Las rocas de 2x2 (también las animadas de cristal y lava) y de 3x3 tienen, tras la de sin desplazar (la 1 en las de 2x2, la 0 en las de 3x3), 8 alternativas más desplazadas 4 px: (4, 0), (-4, 0), (0, 4), (0, -4), (4, 4), (-4, 4), (4, -4) y (-4, -4); solo las usa la orilla de las curvas del generador de mapas.
- **Interfaz** (`assets/ui/menu_theme.tres`): fondo azul casi negro y bordes de 1 px en la rampa cian. Los botones no son PNG: `ClippedBoxStyle` los pinta en código, en píxeles enteros, como una caja con las esquinas de arriba a la izquierda y de abajo a la derecha recortadas 3 px en diagonal (escalera de 1 px por fila). Sin corchetes ni `>`. Ver [ui.md](ui.md).

| Botón del tema | Fondo | Borde | Texto |
|---|---|---|---|
| Normal | `#081626` | `#1c7496` | `#cce6ff` |
| Ratón encima | `#1c5d6d` (`#081626` mezclado al 35 % con `#40e0f0`) | `#40e0f0` | `#befaff` |
| Pulsado | `#144252` (mezclado al 22 %) | `#40e0f0` | `#befaff` |
| Desactivado | `#060b14` | `#1c4a60` | `#5a7a96` |
| `DangerButton` normal | `#081626` | `#ff3c5a` | `#ff3c5a` |
| `DangerButton` ratón encima / armado | `#961432` | `#ff3c5a` | `#ffaabe` |

  Los interruptores de Opciones (variación de tema `ToggleButton`) usan el relleno del ratón encima cuando están en ON y el normal en OFF.

  Deslizadores (`HSlider`): pista `#081626` con borde `#1c7496`, parte llena `#40e0f0` y tirador de 3x7 en `#befaff` (blanco con el ratón encima). `PanelContainer` del tema: fondo `#0a0f1a` y borde `#1c7496`.

  Las opciones de las pantallas superpuestas son el mismo botón en el acento de su pantalla (fondos y bordes de `#060b14` mezclado con el acento, relleno al 35 % con el ratón encima y texto en el tono claro del acento). Los botones de las barras (pestañas, INICIAR, AUTO, flechas, torretas y celdas de enemigo) tienen la misma forma con sus propios colores.

- **Panel holograma** (pausa, derrota, victoria, y en el menú principal los paneles que abre la oficina y "¿Volver al inicio?"): no es PNG; lo pinta `OverlayFrame` en código, en píxeles enteros, a partir del acento de cada pantalla (cian `#40e0f0`, rojo `#ff3c5a`, ámbar `#ecb23c`) y de su tono claro (`#befaff`, `#ffaabe`, `#ffe082`). Esquinas de arriba a la izquierda y de abajo a la derecha recortadas 6 px en diagonal. Ver [ui.md](ui.md).

| Parte | Color |
|---|---|
| Brillo exterior (1 px) | `#0a0f1a` mezclado al 25 % con el acento |
| Borde exterior (1 px) | acento |
| Hueco (1 px) | color del fondo |
| Borde interior (1 px) | `#0a0f1a` mezclado al 35 % |
| Fondo | `#0a0f1a` mezclado al 15 %, al 85 % de opacidad; líneas de barrido con una fila de cada dos un 25 % más oscura |
| Regla de marcas | `#0a0f1a` mezclado al 50 % |
| Corchetes de fuera (L de 6 px a 3 px del panel) | tono claro del acento |
| Pie ("SISTEMA EN ESPERA", "SIN SEÑAL", "MISIÓN CUMPLIDA", "SISTEMA LISTO", "SECTORES X/Y", "CONFIGURACIÓN") | `#0a0f1a` mezclado al 60 % |
- **Iconos de interfaz** (`assets/ui/`, 16x16, contorno `#0c0e16`, sombreado plano): `tab_turrets.png` (cañón de artillería de perfil: base ancha abajo, torreta redonda y cañón largo inclinado hacia arriba a la derecha en pendiente 2:1, en la rampa de metal gris azulado `#343a4a`, `#606a7c`, `#96a2b6`, con un anillo cian cerca de la boca y una mirilla y dos luces cian en `#1c7496`, `#40e0f0`, `#befaff`) y `tab_waves.png` (una sola nave enemiga roja apuntando hacia abajo que ocupa casi todo el icono, alas en flecha y cabina oscura, en `#961432`, `#ff3c5a` y `#ffaabe`, con tres líneas de estela detrás, sin contorno, que se oscurecen al alejarse), los iconos de las pestañas de la barra derecha; `wave_next.png` (doble flecha ▶▶ con la rampa cian del Cañón doble, mitad superior clara y mitad inferior en sombra) y `wave_auto.png` (rayo con la rampa ámbar `#96641e`, `#ecb23c`, `#ffe082`), los controles de la pestaña Oleadas; `power_meteor.png` (roca gris en `#343a4a`, `#606a7c`, `#96a2b6` abajo a la derecha con una estela de fuego en diagonal hacia arriba a la izquierda y chispas sueltas, sin contorno, en la rampa de fuego `#a8401a`, `#dc461e`, `#ff8c32`, `#ffe28c`; lo genera `make_meteor.gd`) y `power_orbital.png` (satélite arriba, cuerpo de metal `#343a4a`, `#606a7c`, `#96a2b6` con paneles `#1c7496`/`#40e0f0`, que dispara un rayo vertical de núcleo `#f0faff` y bordes `#40e0f0` hasta una salpicadura ovalada en el suelo, con dos ramas y chispas sueltas sin contorno; lo genera `make_orbital.gd`), `power_freeze.png` (copo de nieve de seis brazos, uno vertical y cuatro en diagonal 2:1, con ramas en V cerca de las puntas, en la rampa Cryo de blanco `#ecfaff` en el centro a `#54a0e2` en las puntas y borde azul `#245296` en lugar del contorno oscuro; lo genera `make_freeze.gd`), los botones de poder de la ficha. `upgrade.png`, `sell_closed.png` y `sell_open.png` son de 12x12, no de 16x16 (para que quepan en el botón sin cortarse). `upgrade.png` (flecha gruesa hacia arriba en la rampa verde `#1c7440`, `#3cb860`, `#c4f5d0`), `sell_closed.png` y `sell_open.png` (papelera de metal `#343a4a`, `#606a7c`, `#96a2b6` con ranuras, asa y tapa cerrada; en la abierta la tapa se levanta en diagonal con la bisagra a la izquierda), los iconos de Mejorar y Vender de `TurretActions`.
- **Retrato del guía** (`assets/ui/guide_portrait.png`, 32x32, contorno `#0c0e16`): astronauta de busto con casco redondo en el metal claro (`#343a4a`, `#606a7c`, `#96a2b6`, `#d2dceb`, luz arriba a la izquierda), visor con la cara visible (piel `#e0a882` y sombra `#b0705a`, ojos de 1x2 en el contorno, mejillas `#e88a7a`, boca `#7a3c3c`) y franja de cristal `#1c4a60` arriba, luces cian a los lados del casco y placa de pecho con luces cian, ámbar y roja. Es el retrato del tutorial.
- **Icono de plegar** (`assets/ui/fold.png`, 8x8, sin contorno, cian `#40e0f0` con la diagonal en `#befaff`): una esquina en L arriba a la izquierda y una diagonal hacia ella; es el botón de plegar de la pausa.
- **Iconos de logro** (`assets/ui/achievements/<id>.png`, 16x16, uno por logro de `GameState.ACHIEVEMENTS`): disco de metal `#343a4a` con contorno `#0c0e16` y un símbolo de hasta 8x8 centrado, sin contorno, en la rampa ámbar (victorias y mejoras), roja (bajas) o cian (resto) de los iconos de interfaz. Símbolos: estrella (`first_win`), escudo de 6 de ancho (`flawless`), bandera (`all_levels`), copa con asas (`wins`), calavera con cuencas y nariz huecas (`kills`), ojo (`seen`), torreta (`turrets`), dos galones (`fusions`), rayo (`powers`) y marca de hecho (`perfect_waves`). El estado "sin conseguir" no tiene sprite: la fila se oscurece con `modulate`.
- **Iconos de stat** (`assets/ui/stat_icons/`, 8x8, contorno `#0c0e16` de 1 px solo en cruz alrededor del relleno, sombreado plano), para las filas de la ficha y del resumen de partida. Cada uno combina una forma y un color propios para distinguirse a 8 px:

| Archivo | Dibujo | Colores |
|---|---|---|
| `cost.png` | moneda | ámbar `#96641e`, `#ecb23c`, `#ffe082` |
| `credits.png` | moneda pequeña (cabecera CRÉDITOS de la barra derecha; circular de 7x7, pegada a la izquierda del lienzo y con la altura del corazón de `station.png`, para que los dos iconos de la barra se vean igual de grandes) | ámbar `#96641e`, `#ecb23c`, `#ffe082` |
| `range.png` | anillo con punto central | cian `#40e0f0`, `#befaff` |
| `cooldown.png` | reloj con agujas oscuras | metal claro `#8c96aa`, `#d2dceb` |
| `damage.png` | estallido | rojo `#961432`, `#ff3c5a`, `#ffaabe` |
| `speed.png` | flecha a la derecha con marca de movimiento | metal claro `#8c96aa`, `#d2dceb` |
| `slow.png` | copo de nieve | hielo `#54a0e2`, `#a6defa`, `#ecfaff` |
| `duration.png` | reloj de arena | marco `#96a2b6`, cristal `#a6defa`, arena `#54a0e2` |
| `targets.png` | tres puntos (enemigos) | rojo `#961432`, `#ff3c5a` |
| `jump.png` | rayo en zigzag | `#40e0f0`, `#f0faff` |
| `pierce.png` | haz que atraviesa una placa | placa `#96a2b6`, haz `#40e0f0` y `#aa78ff` |
| `dps.png` | llama | magenta `#be30a0`, `#ff5ad2`, `#ffafeb` |
| `splash.png` | explosión en disco (daño en área) | rojo `#dc461e`, naranja `#ff8c32`, crema `#ffe28c` |
| `level_time.png` | tres barras de nivel crecientes | magenta `#be30a0`, `#ff5ad2`, `#ffafeb` |
| `amp.png` | dos chevrones hacia arriba (fila de amplificación de la ficha) | ámbar `#96641e`, `#ecb23c`, `#ffe082` |
| `health.png` | corazón | verde `#1c7440`, `#3cb860`, `#c4f5d0` |
| `station.png` | corazón (vida de la estación, en la barra derecha) | cian `#1c7496`, `#40e0f0`, `#befaff` |
| `reward.png` | lingote de oro | ámbar `#96641e`, `#ecb23c`, `#ffe082` |
| `wave.png` | nave enemiga mirando hacia arriba con la llama del motor (oleada alcanzada, en el resumen de partida) | morado `#221632`, `#462c62`, `#785096`; motor `#f0323c` |
| `kills.png` | calavera (enemigos destruidos, en el resumen de partida) | metal claro `#8c96aa`, `#d2dceb`; ojos en el contorno |

- **Barras laterales (tablet)**: no son PNG; `TabletFrameStyle`, `ScreenHeader`, `StatRow` y la cabecera de créditos las pintan en código, en píxeles enteros. Ver [ui.md](ui.md).

| Parte | Colores |
|---|---|
| Marco de metal | contorno `#0c0e16`; rampa del metal gris azulado: luz `#96a2b6` arriba y a la izquierda, cuerpo `#606a7c`, sombra `#343a4a` abajo y a la derecha |
| Tornillos (3x3) y rejilla de altavoz | `#343a4a`, con luz `#96a2b6` en los tornillos |
| Pantalla | líneas de barrido alternas `#08111f` y `#060d18`; corchetes de las esquinas `#40e0f0` |
| Cabeceras `// TEXTO` | texto `#40e0f0`; regla de marcas `#1c7496` |
| Pie de la barra izquierda ("MK3") | `#1c7496` |
| Ficha: esquinas del icono y etiqueta de tipo | cian `#40e0f0` en todas las torretas, rojo `#f0323c` en todos los enemigos |
| Filas de stat | fondos alternos `#0b2132` y `#091d2c`; nombre `#5a7a96`; valor `#cce6ff` |
| Ficha | nombre del objetivo `#befaff`; descripción `#5a7a96` |
| Cabecera de créditos | fondo `#221e19`, borde `#96641e`, "CRÉDITOS" `#ecb23c`, cantidad `#ffe082` |
| Torreta seleccionada en la tienda | borde y corchetes exteriores `#ecb23c`, fondo `#0e1626` mezclado al 25 % con ese ámbar |

- **Escáner de la ficha**: no es un PNG; `ScannerDisplay` lo pinta píxel a píxel en código (57x57, sin antialiasing), con los azules de la interfaz: disco `#0e1626`, anillos y cruz `#1c4a60`, anillo exterior `#1c7496`, marcas y ecos `#40e0f0`, barrido `#befaff`, estela `#1c7496` y `#14304a`. Ver [ui.md](ui.md).

- **Oficina del menú**: PNG dibujados píxel a píxel por un generador (`scripts/tools/office/make_office.py`, ver [menu.md](menu.md)) en `assets/sprites/office/`, a la misma escala de píxel que el juego (1 px de arte = 1 px de la vista de 960x540; nada ampliado). En código solo se pintan las pantallas animadas y las luces.
  - **Volumen, no líneas:** contornos de 2 px `#0c0e16` en los objetos grandes, biseles de 2 o 3 px con rampa de 3 tonos (luz arriba a la izquierda), recuadros hundidos con la luz al revés (canto de arriba en sombra), sombra proyectada de 4 px, remaches de 5x5 y pomos sombreados como semiesferas. Pocos detalles y grandes. Las líneas de las pantallas, de 2 px.
  - **Sin** rayas de aviso amarillas y negras ni carteles con texto: nada que parezca de seguridad.
  - Los marcos se sombrean por perfiles (distancia al borde -> color) y los detalles pequeños son plantillas de texto (un carácter por píxel), en `pixkit.py`.

| Parte | Colores |
|---|---|
| Contorno | `#0c0e16` |
| Metal de los objetos (marco del ventanal por fuera, radar, módulo de opciones, asas y botones de la tablet, panel de acceso, pomos) | `#343a4a`, `#606a7c`, `#96a2b6`, `#d2dceb` |
| Metal oscuro de estructura (paredes, techo, suelo, consola, carcasa de la tablet, puerta, monitor de stats, vitrina, peana) | `#10141c`, `#151a24`, `#1d2330`, `#242b3a`, `#2c3446`, `#3a4256`, `#4f596d` |
| Luces, juntas y pantallas | cian `#14304a`, `#1c7496`, `#40e0f0`, `#befaff`; pantallas `#060d18` y `#08111f` |
| Oro (vitrina, insignia, medallas, apliques) | `#523710`, `#96641e`, `#ecb23c`, `#ffe082`, `#fff8e6` |
| Terciopelo del fondo de la vitrina | `#070c17`, `#0b1322`, `#101b30` |
| Medallas | cinta de rayas en la rampa ámbar, roja o cian según el logro; disco dorado con el símbolo del icono del logro (sin su placa de metal), ampliado ×3 con Scale3x y con contorno de 1 px. Los que así no caben o no se ven bien se dibujan aparte en `gen_right.py`: `MEDAL_SYMBOL` (a escala 1 y luego ×3: escudo más pequeño, bandera de palo corto, copa más pequeña, marca de palo corto) y `MEDAL_DRAWN` (ya a su tamaño, sin ampliar: calavera simétrica de ancho par y rayo de trazo grueso); `MEDAL_NUDGE` mueve algunos para centrarlos a la vista (estrella y galones, más arriba; marca, a la izquierda). Todos dejan margen con el canto; las que faltan dejan el alfiler y una marca tenue `#131e34` |
| Corchetes del objeto con el ratón encima (sin rótulo) | `#befaff` |

## Contorno

- Contorno exterior de 1 px, de un solo color muy oscuro, cerrado por todo el borde de la figura. En bases de torreta, iconos y estación el 100 % de los píxeles de borde son `#0c0e16`.
- En los enemigos el contorno es `#0a0810` en entre el 81 % y el 100 % del borde; el resto son llamas de motor y luces que sobresalen sin contorno.
- El mismo color oscuro separa las piezas interiores (paneles, cañones).
- Los efectos (balas de energía, haces, impactos, ondas, escarcha) no llevan contorno oscuro: su borde es el tono más saturado del acento.

## Luz y sombreado

- Sombreado plano por bloques con rampas de 3 o 4 tonos. Sin degradados ni tramado.
- Sin antialiasing en los cuerpos: los sprites de torretas y enemigos no tienen píxeles semitransparentes.
- Los efectos sí usan transparencia parcial para desvanecerse.
- Las partes que emiten luz (núcleos, motores, luces de aviso) usan los tonos claros del acento.

## Animación

- Cañones de torreta: `default` (reposo) y `fire_0`, `fire_1`... (disparo, sin bucle). `default` está en bucle en Cryo, Tesla, Rail y Disintegrator. El Cañón doble tiene `fire_0` y `fire_1`. La Minigun no tiene animación de disparo: tiene `spin`, en bucle, cuya velocidad lleva el código (ver [torretas.md](torretas.md)). En el Disintegrator, `fire_0` a `fire_2` son un bucle por nivel de haz. El Minero tiene `default` (4 frames, en bucle) y `generate` (7 frames, sin bucle).
- Enemigos: todos tienen 3 frames. Las cuatro animaciones `up`, `down`, `left` y `right` existen en todos; en los que tienen el dibujo mirando hacia arriba, el giro se hace por código.
- Los sprites de torreta y enemigo se dibujan mirando hacia arriba.

## Convención de nombres

- Carpetas: `assets/sprites/<categoría>/<nombre>/`, con categorías `turrets`, `enemies`, `base`, `bullets`, `planets`, `backgrounds`. Tilesets en `assets/tilesets/`.
- Minúsculas con guion bajo.
- Torretas: `<prefijo>_<parte>[_<estado>][_sheet].png`.
  - Partes: `base`, `cannon`, `full_up` (icono con base y cañón), `bullet`, `beam`, `bolt`, `impact`, `muzzle`, `flash`, `wave`, `frost`, `death`.
  - Estados del cañón: `idle`, `charge`, `fire`, `pulse`, `cool`, `recover`, `generate`.
  - Niveles del Disintegrator: `l1`, `l2`, `l3`.
- `_sheet`: tira horizontal de frames en una sola fila.
- `_0`, `_1`, `_2`...: frames o variantes en archivos sueltos.
- Estación: `estacion_fase_<n>_sheet.png` (fases de daño 0 a 3, 96 frames en bucle: una vuelta del anillo; las genera `scripts/tools/make_estacion.py`), `estacion_explosion_sheet.png` (10 frames) y `estacion_destruida.png` (1 frame).
- Enemigos nuevos: `<nombre>_<frame>.png`.
- Los `SpriteFrames` que agrupan estos PNG están en `resources/sprite_frames/` con el nombre de la torreta o el enemigo.

## Fuente

Monogram (`assets/fonts/Monogram.ttf`) es la única fuente del juego, puesta como `default_font` en `menu_theme.tres`. Su tamaño nativo es 16 px: a 16, 32 y 48 sale nítida y a cualquier otro tamaño sale borrosa, así que solo se usan esos tres (16 el texto normal, 32 los subtítulos, 48 los títulos grandes). A 16 px cada carácter avanza 6 px y la línea mide 13 px. La importación va sin suavizado, sin hinting y sin posición subpíxel para que cada píxel de la fuente caiga en un píxel de pantalla. Tiene tildes, Ñ, €, ×, ◀, ▶, `>` y `_`.

## Otros estilos presentes

- `assets/tilesets/` (hierba, piedra, plantas, objetos, estructuras, muros): pack de exteriores en verdes oliva y marrones, con miles de colores por hoja y sombras semitransparentes. Lo usan los mapas de hierba (niveles 1, 3 y 4).
- `planets/`: tiras de 50 o 60 frames cuadrados de 30 a 210 px, con 3 a 11 colores y sin contorno. Se usan en el menú, reducidos por escala.
- `bullets/red_bullet.png` (16x16, 129 colores) y `bullets/bullets.png` (1536x1024).
- `base/space_station.png` (48x48, 41 colores).
- `backgrounds/fondo_1` a `fondo_6` y `fondo_nebula_1` y `_2`: 480x272, 9 a 34 colores.
- `backgrounds/espacio/fondo_nebulosa_tall.png` (640x544): la `fondo_nebulosa.png` (640x272) arriba y la misma volteada en vertical debajo, para que case consigo misma por arriba y por abajo. Generada con `scripts/tools/make_tall_nebula.gd` (`godot --headless --path . -s scripts/tools/make_tall_nebula.gd`).
- `backgrounds/menu/` (`menu_nebula.png` 960x540, `menu_planet.png` 320x240 y `menu_vignette.png` 960x540): el fondo propio del menú principal, nebulosa verde azulada (`#050d14` a `#1b4b45`) y gigante gaseoso ámbar con anillos (`#120b0a` a `#a87438`). Generadas con `scripts/tools/make_menu_background.gd`; ver [menu.md](menu.md).

## Dudas

- `CLAUDE.md` dice "Pixel art 16x16", pero ningún sprite de torreta o enemigo mide 16x16: son de 24, 32 o 34 px sobre una casilla de 16.
- No he podido determinar una dirección de luz: no la he medido, y a simple vista los sprites de torreta y enemigo parecen simétricos respecto a su eje vertical.
- El contorno usa dos colores casi iguales (`#0c0e16` y `#0a0810`) según sea torreta o enemigo.
- Prefijos de torreta que no coinciden con el nombre de su carpeta o de su recurso: `turret/t1_*`, `turret2/t2_*` (recurso `rocket_launcher`), `disintegrator/disint_*`.
- Mezcla de idiomas en los nombres: `acorazado`, `ariete`, `nodriza`, `nave_normal`, `dart_rojo` frente a `wasp`, `cryo`, `rail`.
- Nombres sin guion bajo en `planets/`: `planetagaseoso`, `planetalava1`, `planetaluna`, `planetarojo`, `saturnin`.
- Archivos que ninguna escena, recurso o script referencia: `turrets/turret.png`, `bullets/bullets.png`, `backgrounds/fondo_1` a `fondo_6`, `fondo_nebula_1`, `fondo_nebula_2`, `Fondointernet.webp`, y en `planets/`: `planeta_2` a `planeta_11`, `planetagaseoso`, `planetalava` y `planetaluna`.
