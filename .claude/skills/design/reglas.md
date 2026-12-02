# Reglas de diseño visual

Las cumple todo lo visual del juego (assets y visuales hechos en código). Se van afinando solas: ver el apartado 6 de `SKILL.md`. Medidas, paletas y nombres de lo que ya existe: `docs/design/art.md`; medidas de la UI: `docs/design/ui.md`.

## Reglas

### Píxel
- Todo en píxeles enteros: posiciones, tamaños, escalas (×1, ×2, ×3...) y pasos de animación se redondean. Nada de escalas como 1,5 ni sprites a medio píxel. Ejemplo: las posiciones animadas del menú se redondean en cada paso.
- Sin suavizado: texturas con filtro *nearest*, sin antialiasing en `_draw`, diagonales como escaleras de 1 px por fila (como `ClippedBoxStyle`). Excepción: los sprites que giran usan el shader de giro limpio (art.md › "Animación"), que mezcla solo 1 px de pantalla entre texels; girados en *nearest* sueltan píxeles y hacen dientes.
- Monogram solo a 16, 32 o 48 px (a otros tamaños sale borrosa). Ver art.md › "Fuente".

### Estilo
- Paleta: se usan las rampas de art.md › "Paleta". Un color nuevo solo si es el acento de algo nuevo, y entonces como rampa de 3 o 4 tonos que se documenta en art.md.
- Cuerpos (torretas, naves, estación, iconos): contorno exterior de 1 px cerrado en el color oscuro de su familia (`#0c0e16`, en enemigos `#0a0810`), sombreado plano por bloques con rampas de 3 o 4 tonos, sin degradados, sin tramado y sin píxeles semitransparentes.
- Efectos (balas de energía, haces, ondas, impactos): sin contorno oscuro; su borde es el tono más saturado del acento y pueden desvanecerse con transparencia.
- Luz arriba a la izquierda: tono claro arriba y a la izquierda, sombra abajo y a la derecha (biseles, cantos, esferas).
- Lo que emite luz (núcleos, motores, luces de aviso) usa los tonos claros del acento.
- Torretas y naves se dibujan mirando hacia arriba.
- La base de una torreta no gira y el cañón sí: en la base no van luces ni detalles de acento que solo encajan con el cañón mirando arriba, porque al girar quedan sueltos. Ejemplo: en el Lanzacohetes se quitaron las luces naranjas de las esquinas de la base.
- La silueta de la base de las torretas (la placa octogonal) se respeta en todos los niveles: no se rellenan las esquinas ni se cuadra con placas, marcos ni salientes propios. Lo que va encima (cañones, cápsulas, protuberancias, una placa elevada) sí puede sobresalir un poco de ella. Ejemplos: en el nivel 3 del Lanzacohetes se quitó un marco cuadrado; la Lanza dorada perdió sus cuatro placas de esquina y volvió al octógono, y su lanza central sobresale por arriba.
- Cada nivel de una torreta cambia el diseño (otra idea o pieza principal), no solo el tamaño: un nivel que es el anterior más gordo no se distingue. Ejemplo: Lanzacohetes, nivel 2 con el cohete en una ventana y depósitos; nivel 3 con el cohete a la vista sobre raíles, depósitos esféricos y rebufo al disparar.
- Los detalles de una pieza simétrica (luces, aros discontinuos y rejillas de la placa, franjas de una carcasa) son simétricos como ella: en la placa, el mismo dibujo en los cuatro cuartos; en un cuerpo, a izquierda y derecha. Solo la luz y la sombra rompen la simetría. Ejemplo: el aro verde de la placa del Cañón doble destacaba más abajo y a la derecha, y ahora sale del cuarto de arriba a la izquierda reflejado.

### Legibilidad
- Se tiene que leer a ×1 sobre el fondo real del juego, no solo ampliado: la silueta y el color de acento bastan para saber qué es y distinguirlo de lo que tiene al lado.
- Pocos detalles y grandes antes que muchos de 1 px que a ×1 son ruido.
- Lo que el jugador tiene que seguir con la vista (balas, ataques, avisos) lleva halo o estela del acento y una velocidad que deje seguirlo.
- Coherencia de tamaños: lo mismo se ve igual de grande en todas partes (la bala que se carga es la que vuela; los iconos de una misma fila miden lo mismo a la vista).

### Composición y márgenes
- Márgenes uniformes: el mismo hueco a los cuatro lados de un contenido salvo motivo claro, y el mismo hueco entre elementos iguales de una fila o columna. Ejemplo: filas de la ficha con 3 px a cada lado, rejillas de 2 columnas con 4 px de separación.
- Los huecos se miden a la vista, de letra o dibujo a borde, no de caja a caja: Monogram deja aire dentro de la etiqueta (a 40 px, 8 px sobre las mayúsculas y 5 bajo la línea base), y hay que compensarlo para que los huecos se vean iguales. Ejemplo: la página de desbloqueos de la victoria (ui.md).
- Alineado a una misma rejilla: lo que va en columna comparte borde o centro; lo que va en una barra usa todo su ancho útil o se alinea a la de al lado (la rejilla de oleadas está alineada con la de torretas).
- Centrado óptico: un icono o sprite asimétrico se centra por su peso, no por su caja; si hace falta, se recorta a lo que pinta antes de centrarlo.
- Las cajas de una misma fila miden el mismo alto y llenan el ancho que queda; un `Label` con caja necesita `size_flags_vertical = 3` o se encoge al alto del texto. Ejemplo: el centro de `< ×2 >` en la barra.
- Nada cambia de tamaño ni de sitio al cambiar el contenido (textos, páginas, valores): se reserva el sitio del caso más grande.

### Animación
- Una torreta o una nave, se enseñe donde se enseñe (UI, menús, fichas, hologramas, vistas previas), va con su animación de reposo en bucle (torreta: base y cañón; nave: el motor de `up`), nunca un frame suelto. Se usa `IdlePreview` (o sus estáticas `idle_animation`/`play_idle` en sprites o dibujos sueltos). Ejemplo: el escáner de la ficha y las celdas de oleadas enseñaban un frame quieto.
- Las animaciones en bucle cierran: el último frame enlaza con el primero sin salto.
- Las de acción (disparo, carga, generar) acaban antes de que empiece la siguiente y en el mismo frame que el reposo (`default`).
- Los cambios de forma son coherentes: cada pieza se mueve y se convierte en otra; nada aparece de la nada ni se disuelve píxel a píxel salvo que sea energía o humo.
- Al estirar o mover una pieza, sus detalles (franjas, rejillas, bisel) se recalculan con ella en cada frame: al acabar solo puede cambiar el color, nunca dar un salto de forma o de sombra. Ejemplo: las cápsulas del Cañón doble al ensancharse en la mejora.
- Los efectos que marcan un daño en área (explosiones) duran poco y llegan enseguida a su tamaño: si la bola de fuego sigue en pantalla después del daño, se ven naves cruzándola sin recibir nada. Ejemplo: la explosión del Lanzacohetes dura 0,32 s y se forma en 0,1 s.
- Golpes pequeños (1 px de retroceso, un destello) antes que sacudidas o explosiones grandes, salvo que sea el momento fuerte (morir, el meteorito).

### Construcción
- Los sprites salen de un generador en `scripts/tools/` (plantilla de texto de un carácter por píxel, a veces de la mitad izquierda reflejada, o figuras calculadas), no se pintan a mano ni se editan sueltos: así se pueden rehacer y retocar. Los `.gd` se lanzan con `godot --headless --path . -s scripts/tools/<x>.gd`.
- Cajas, marcos y paneles de UI se pintan en código con los estilos que ya hay (`ClippedBoxStyle`, `OverlayFrame`, `TabletFrameStyle`), no como PNG nuevos.

## Preferencias vistas

Tendencias del usuario al elegir entre bocetos, con el ejemplo. Si una sale dos veces, pasa a Reglas.

- Entre bocetos de un nivel 1, prefiere el que es un "hermano menor" de los niveles 2 y 3 (mismo chasis y piezas, menos detalle) frente a formas nuevas (cúpula, proa). Ejemplo: el Cañón de plasma.
- Rechaza las zonas oscuras con contorno en mitad de una pieza que se leen como un agujero (el hueco del centro de la placa del cañón); prefiere una pieza elevada con bisel y luces que sigan su borde, sin tocar la paleta de lo que la rodea. Ejemplo: la placa elevada de la familia del cañón.
- Lo que gira (el cañón) se centra en la placa y en su eje subiendo o bajando la pieza que gira, no recortando la placa para que encaje solo en reposo. Ejemplo: la familia del cañón subió 1 px.
- Rechaza los detalles que forman una cara (una lente con una fila de puntos debajo, dos ranuras a los lados) y los píxeles de sombra o brillo sueltos que no siguen una forma.
- Avisos con objeto propio y animado antes que una caja de texto, y compactos: en el aviso de logro eligió la medalla colgante y la pidió más pequeña (de 237 a 132 px de ancho) y de uno en uno, nunca dos a la vez.
- En movimiento prima la suavidad sobre el píxel perfecto: para girar cañones y naves eligió el muestreo suave (borde mezclado de 1 px de pantalla) frente a RotSprite en la rejilla del juego y a 16 direcciones fijas.
- Pocos detalles en los laterales: los lados recargados cansan aunque cada detalle tenga sentido. Ejemplo: en el nivel 3 del Lanzacohetes se quitaron las franjas de aviso de la base que asomaban junto a los depósitos y los raíles pasaron de 8 luces a 3.
