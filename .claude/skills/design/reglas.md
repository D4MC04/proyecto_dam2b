# Reglas de diseño visual

Las cumple todo lo visual del juego (assets y visuales hechos en código). Se van afinando solas: ver el apartado 6 de `SKILL.md`. Medidas, paletas y nombres de lo que ya existe: `docs/design/art.md`; medidas de la UI: `docs/design/ui.md`.

## Reglas

### Píxel
- Todo en píxeles enteros: posiciones, tamaños, escalas (×1, ×2, ×3...) y pasos de animación se redondean. Nada de escalas como 1,5 ni sprites a medio píxel. Ejemplo: las posiciones animadas del menú se redondean en cada paso.
- Diagonales y formas calculadas con pendientes de píxel entero (1:1, 1:2) y medidas desde el centro en píxeles enteros; con pendientes como 10,5:12 salen tramos rectos de 1-2 px junto a los vértices. Y un tono por cara, no por umbral píxel a píxel, o salen píxeles sueltos entre tonos. Ejemplo: el rombo y el borde de la placa de la Tesla de nivel 1.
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
- La silueta de la base de las torretas (la placa octogonal) se respeta en todos los niveles: no se rellenan las esquinas ni se cuadra con placas, marcos ni salientes propios. Lo que va encima (cañones, cápsulas, protuberancias, una placa elevada) sí puede sobresalir un poco de ella. Ejemplos: en el nivel 3 del Lanzacohetes se quitó un marco cuadrado; la Lanza dorada perdió sus cuatro placas de esquina y volvió al octógono, y su lanza central sobresale por arriba. Excepción: un marco redondo que tapa la placa entera, y entonces es redondo del todo (la placa se recorta a su círculo y no asoma). Ejemplo: el Cinturón III.
- Una torreta es una máquina que ocupa su placa, no un aparato suelto encima: el cuerpo llena el hueco de la placa (como el Cryo con su esfera y su aro de luces o el Amplificador con su gema y su cruz). Ejemplo: en la Tesla de nivel 1 se rechazó una escalera de Jacob (dos varillas sobre el pozo negro) porque "no es una torreta".
- Sin vacíos grandes: el pozo oscuro de la placa no queda a la vista más que en franjas de 1 o 2 px. Ejemplo: en la Tesla de nivel 1 se rechazó un cristal pequeño rodeado de negro.
- Las zonas de una torreta (marco de la placa, relleno, piezas) se separan con contorno oscuro `#0c0e16`, como el aro de la Lámpara de plasma: el gris, el gris oscuro y el violeta tienen una luminosidad parecida y sin esa línea se mezclan. Ejemplo: marco de 2 px en 8 piezas, cerrado por dentro con una línea negra, en la Tesla de nivel 1.
- Un marco se pinta como una sola pieza: la luz gira suave alrededor (clara arriba a la izquierda, oscura abajo a la derecha, cambiando a mitad de cara como el aro de la Lámpara) y el canto exterior es un tono más claro que el interior. Un tono distinto por cara y juntas en las esquinas hacen que parezca trozos de metal pegados.
- Las piezas que sujetan (abrazaderas, agarres) rodean lo que sujetan como un collar, con dos cantos oscuros, y no salen hacia fuera en punta ni rompen la silueta. Ejemplo: las cuatro abrazaderas del marco del Cinturón III.
- Nada de píxeles de luz o de sombra sueltos que no sigan una forma (una luz de 1 px en una pieza pequeña, un brillo suelto): una luz es una pieza con su forma (franja, faro, bombilla) o no va. Ejemplos: se quitó la luz de 1 px de las abrazaderas del Cinturón III; y ver "Preferencias vistas" (caras).
- Lo de dentro no toca el marco: deja al menos 1 px de aire entre una punta o pieza y la línea interior del marco. Ejemplo: la punta del cristal de la Tesla de nivel 1.
- La placa también se diseña: la octogonal lisa de siempre se ve genérica. Cada torreta le pone algo propio y grande (juntas, remaches, luces empotradas, un engaste o un chasis), sin recargar los laterales.
- Cada nivel de una torreta cambia el diseño (otra idea o pieza principal), no solo el tamaño: un nivel que es el anterior más gordo no se distingue. Ejemplo: Lanzacohetes, nivel 2 con el cohete en una ventana y depósitos; nivel 3 con el cohete a la vista sobre raíles, depósitos esféricos y rebufo al disparar. De un nivel al siguiente se añade algo grande a los lados y la base gana un poco de detalle, sin salirse de la misma línea, y cada nivel tiene su color (luces, carga y haz). Ejemplo: el Rail, de depósitos (cian) a depósitos con compuertas (carmesí); se rechazaron niveles 1 que eran el 2 encogido y otros con una idea distinta.
- Un nivel nuevo conserva todas las piezas del anterior (o su versión mejorada) y sus medidas: chasis igual de alto, cañones igual de largos o más, los mismos anillos o más, los cargadores... Quitar o acortar algo se siente como una regresión. Ejemplo: en la Lanza dorada se pidió recuperar los cargadores del nivel 2 (ahora con una celda por cañón) y alargar los cañones de dentro hasta la altura de la lanza central, con sus dos aros.
- En una torreta de varios cañones, cada cañón tiene su nodo de luz propio (ojo, ventana, celda), no compartido, que reacciona a su disparo. Ejemplo: la Lanza dorada, con un ojo por cañón de dentro y una ventana con dardo por cañón de fuera.
- Bloques que se tocan van a la misma altura o con una transición (rampa, conector): un escalón suelto entre dos piezas se ve pegado de cualquier manera. Ejemplo: los laterales de la Lanza dorada, que al final quedaron a la altura del bloque central.
- Las franjas de luz y las rejillas de una pieza no van en filas pegadas: deja una fila de metal entre ellas. Ejemplo: el chasis de la familia del cañón creció 1 px para separar la franja central de la Lanza dorada de sus rejillas.
- Los detalles de una pieza simétrica (luces, aros discontinuos y rejillas de la placa, franjas de una carcasa) son simétricos como ella: en la placa, el mismo dibujo en los cuatro cuartos; en un cuerpo, a izquierda y derecha. Solo la luz y la sombra rompen la simetría. Ejemplo: el aro verde de la placa del Cañón doble destacaba más abajo y a la derecha, y ahora sale del cuarto de arriba a la izquierda reflejado.

### Legibilidad
- Lo bloqueado se enseña igual en todas partes (candado, no una silueta negra) y las listas de desbloqueables van en el orden en que se consiguen. Ejemplo: las torretas de la Navedex usan el candado de la tienda.
- Los cambios de aspecto de una nave o torreta durante la partida cuentan su mecánica; si no tienen que ver con ella, no van. Ejemplo: en la Damper (limita el daño por golpe) se quitó que fuera perdiendo planchas con la vida; en la Wildfire (acelera según pierde vida) sí tendría sentido.
- Se tiene que leer a ×1 sobre el fondo real del juego, no solo ampliado: la silueta y el color de acento bastan para saber qué es y distinguirlo de lo que tiene al lado.
- Pocos detalles y grandes antes que muchos de 1 px que a ×1 son ruido.
- Compacto: lo que sale encima del juego (avisos, botones sobre el mapa) lo más pequeño que se siga leyendo, sin escalar el dibujo (se redibuja a menos píxeles). Ejemplos: la medalla de logro pasó de 237 a 132 px de ancho; los botones de Mejorar y Vender se eligieron con iconos de 24 px y se pidieron más pequeños (18 px, botones de 46x40).
- Avisos con objeto propio y animado antes que una caja de texto, y de uno en uno: el aviso de logro es una medalla colgante y nunca salen dos a la vez.
- Simplificar es quitar líneas y piezas repetidas (contornos dobles, aros concéntricos, pilotos de más), no el volumen: el bisel, la luz y las caras se quedan, o queda plano y feo. Ejemplo: en la placa de la Tesla de nivel 1, quitar el rombo y dejar metal liso se rechazó; quitar la línea interior del borde y facetar la placa, no.
- Lo que el jugador tiene que seguir con la vista (balas, ataques, avisos) lleva halo o estela del acento y una velocidad que deje seguirlo.
- Coherencia de tamaños: lo mismo se ve igual de grande en todas partes (la bala que se carga es la que vuela; los iconos de una misma fila miden lo mismo a la vista).

### Composición y márgenes
- Márgenes uniformes: el mismo hueco a los cuatro lados de un contenido salvo motivo claro, y el mismo hueco entre elementos iguales de una fila o columna. Ejemplo: filas de la ficha con 3 px a cada lado, rejillas de 2 columnas con 4 px de separación.
- Al engrosar una línea, borde o marca, se le hace sitio sin pisar el texto ni desbordar el panel (comprobando el caso con más filas). Ejemplo: las líneas de las barras de la Navedex pasaron a 2 px y cada fila ganó 1 px por abajo.
- Los huecos se miden a la vista, de letra o dibujo a borde, no de caja a caja: Monogram deja aire dentro de la etiqueta (a 40 px, 8 px sobre las mayúsculas y 5 bajo la línea base), y hay que compensarlo para que los huecos se vean iguales. Ejemplo: la página de desbloqueos de la victoria (ui.md).
- Alineado a una misma rejilla: lo que va en columna comparte borde o centro; lo que va en una barra usa todo su ancho útil o se alinea a la de al lado (la rejilla de oleadas está alineada con la de torretas).
- Centrado óptico: un icono o sprite asimétrico se centra por su peso, no por su caja; si hace falta, se recorta a lo que pinta antes de centrarlo.
- Las cajas de una misma fila miden el mismo alto y llenan el ancho que queda; un `Label` con caja necesita `size_flags_vertical = 3` o se encoge al alto del texto. Ejemplo: el centro de `< ×2 >` en la barra.
- Nada cambia de tamaño ni de sitio al cambiar el contenido (textos, páginas, valores): se reserva el sitio del caso más grande.

### Animación
- Una torreta o una nave, se enseñe donde se enseñe (UI, menús, fichas, hologramas, vistas previas), va con su animación de reposo en bucle (torreta: base y cañón; nave: el motor de `up`), nunca un frame suelto. Se usa `IdlePreview` (o sus estáticas `idle_animation`/`play_idle` en sprites o dibujos sueltos). Ejemplo: el escáner de la ficha y las celdas de oleadas enseñaban un frame quieto.
- Las animaciones en bucle cierran: el último frame enlaza con el primero sin salto.
- Lo que gira con mitad de delante y de detrás (anillos que pasan por delante y por detrás de algo) solo cierra el bucle con la vuelta entera: media vuelta deja la misma forma pero con los lados cambiados y salta. Y lo que gira siempre va en una capa que no se reinicia al atacar (la base en bucle), con el ataque pintado encima. Ejemplo: los anillos de la Armilla saltaban al cerrar el bucle y al generar cada carga.
- Las de acción (disparo, carga, generar) acaban antes de que empiece la siguiente y en el mismo frame que el reposo (`default`).
- Los cambios de forma son coherentes: cada pieza se mueve y se convierte en otra; nada aparece de la nada ni se disuelve píxel a píxel salvo que sea energía o humo.
- Al estirar o mover una pieza, sus detalles (franjas, rejillas, bisel) se recalculan con ella en cada frame: al acabar solo puede cambiar el color, nunca dar un salto de forma o de sombra. Ejemplo: las cápsulas del Cañón doble al ensancharse en la mejora.
- Los efectos que marcan un daño en área (explosiones) duran poco y llegan enseguida a su tamaño: si la bola de fuego sigue en pantalla después del daño, se ven naves cruzándola sin recibir nada. Ejemplo: la explosión del Lanzacohetes dura 0,32 s y se forma en 0,1 s.
- Golpes pequeños (1 px de retroceso, un destello) antes que sacudidas o explosiones grandes, salvo que sea el momento fuerte (morir, el meteorito).
- Los cambios de energía (cargar, descargarse, enfriarse) son progresivos: muchos frames con los colores mezclados, y el mismo movimiento (ondas de plasma) en todas las fases. Ejemplo: la carga del Rail con 4 colores a saltos y el brillo solo al final se vio mal.
- Un disparo que sale de un cañón es, sin contar el halo, al menos tan ancho como la parte del cañón que se ve con energía. Ejemplo: el haz del Rail.

### Construcción
- Si se piden retoques de algo que ya existe, se parte de sus píxeles y solo se toca lo pedido: no se redibuja ni se "mejora" el resto de paso. Ejemplo: en el Rail de nivel 1 se pidió quitar cuatro puntos y doblar el agarre, y rehacerlo entero se rechazó.
- Los sprites salen de un generador en `scripts/tools/` (plantilla de texto de un carácter por píxel, a veces de la mitad izquierda reflejada, o figuras calculadas), no se pintan a mano ni se editan sueltos: así se pueden rehacer y retocar. Los `.gd` se lanzan con `godot --headless --path . -s scripts/tools/<x>.gd`.
- Lo que tiene varias capas (base y cañón de una torreta, piezas de una nave) pierde opacidad entero, no capa a capa: en un `CanvasGroup` con la transparencia en su `self_modulate` (o un grupo de canvas mientras dure el efecto). Si no, a través del cañón se ve la placa. Ejemplo: vista previa de construir, holograma de `Turret.play_build()` e icono de la tienda sin dinero.
- Cajas, marcos y paneles de UI se pintan en código con los estilos que ya hay (`ClippedBoxStyle`, `OverlayFrame`, `TabletFrameStyle`), no como PNG nuevos.

## Preferencias vistas

Tendencias del usuario al elegir entre bocetos, con el ejemplo. Si una sale dos veces, pasa a Reglas.

- Los iconos van sin marco ni ficha de fondo: el dibujo solo, con su contorno, sobre transparente. Y lo que representa al juego sale de lo que el jugador ve primero (Corsair o Dart), no de naves de niveles avanzados. Ejemplo: el icono del juego, donde se rechazaron la ficha de espacio con las esquinas cortadas y la Vanguard.
- Entre bocetos de un nivel 1, prefiere el que es un "hermano menor" de los niveles 2 y 3 (mismo chasis y piezas, menos detalle) frente a formas nuevas (cúpula, proa). Ejemplo: el Cañón de plasma.
- Rechaza los niveles nuevos que son el anterior recoloreado con una pieza más o con un añadido genérico encima (reactor, corona, aguja): quiere una idea propia con la misma familia de piezas. Para el nivel 3 cuádruple del cañón eligió cuatro módulos, uno por cañón, con su nodo (luego unió los dos de dentro en un bloque con dos ojos).
- Rechaza las zonas oscuras con contorno en mitad de una pieza que se leen como un agujero (el hueco del centro de la placa del cañón); prefiere una pieza elevada con bisel y luces que sigan su borde, sin tocar la paleta de lo que la rodea. Ejemplo: la placa elevada de la familia del cañón.
- Lo que gira (el cañón) se centra en la placa y en su eje subiendo o bajando la pieza que gira, no recortando la placa para que encaje solo en reposo. Ejemplo: la familia del cañón subió 1 px.
- Rechaza los detalles que forman una cara (una lente con una fila de puntos debajo, dos ranuras a los lados).
- En movimiento prima la suavidad sobre el píxel perfecto: para girar cañones y naves eligió el muestreo suave (borde mezclado de 1 px de pantalla) frente a RotSprite en la rejilla del juego y a 16 direcciones fijas.
- Un haz o chorro nace de dentro de la boca con su mismo ancho y se abre en curva; nunca empieza cortado en recto más ancho que ella. Se mira girado, no solo hacia arriba: una curva en píxeles girada parece un serrucho, así que ese trozo va a más resolución. Y mientras sale, el cañón no gira. Ejemplo: el haz del Rail se rechazó porque en la boca se veía el cuadrado de la textura.
- Pocos detalles en los laterales: los lados recargados cansan aunque cada detalle tenga sentido. Ejemplo: en el nivel 3 del Lanzacohetes se quitaron las franjas de aviso de la base que asomaban junto a los depósitos y los raíles pasaron de 8 luces a 3.
- Diseños que continúan la familia de su torreta antes que ideas sueltas: en la Tesla de nivel 1 eligió las bobinas gemelas (2 bobinas → 4 de la Tormenta → la Lámpara) y pidió mezclarlas con el cristal en vez de cambiar de idea.
- Al subir de nivel con "más de lo mismo" (más anillos), quiere un añadido grande que cambie la silueta, no solo más piezas: para el nivel 3 del Orbitador (3 o 4 anillos tipo átomo) eligió la Armilla (los anillos dentro de un marco redondo cerrado y grueso, la más limpia a ×1) frente a los anillos envolviendo la esfera con electrones y a cuatro anillos-cuchilla contrarrotantes.
- Placas con contraste de color y un marco claro antes que metal liso o detalles finos: en la Tesla de nivel 1 eligió el blindaje violeta (paneles violetas dentro de un marco gris de una pieza, con canal de luz) frente a nervios de luz sobre metal oscuro y espiras.
- En las naves, una silueta abierta y con aire (una nave fina entre dos medias conchas) antes que un cuerpo macizo que llena el sprite: en la Shell eligió las valvas frente a la tortuga y al armadillo.
- Los cambios de estado de un botón (confirmar, activo) son suaves: el mismo icono en otra pose y el borde más vivo o parpadeando, no rellenar el botón ni cambiar el color del icono. Ejemplo: al primer clic en Vender, rellenarlo de rojo y poner la papelera blanca se vio demasiado brusco.
- Lo que cambia a menudo (la ficha del panel izquierdo al inspeccionar) cambia de golpe, sin destellos ni efectos de transición: el destello cian de escáner de 2 frames molestaba y se quitó.
- Botones de acción con solo icono y color: fondo oscuro con el color en el borde, el icono y el texto, antes que botones rellenos de color. Ejemplo: Mejorar y Vender.
- Para elegir entre versiones, pestañas con el mini icono de cada una antes que texto: en la Navedex eligió una pestaña por versión con icono y "NV n" y vio feísimas la ruta de nombres ("ORBITADOR › CINTURÓN › ???") y el botón "VER MEJORA".
- Los huecos de lo que aún no se conoce tienen vida y dan curiosidad, no son un aviso: en la Navedex rechazó las filas en "???", un recuadro "SIN DATOS" y un esquema de sectores por sosos y "sin alma"; y luego escenas animadas (NOVA, grabaciones, taller y radar) por demasiado elaboradas: quiere algo simple que tenga sentido dentro de la tablet.
- En una vitrina no se simula nada sin causa a la vista (golpes sin disparo, barras de vida bajando, cuentas de daño escritas): si una nave recibe daño, algo le dispara; si no, solo vuela. Ejemplo: en la Navedex se quitaron los golpes de prueba y el "12 > 7" de la Shell.
- Para destacar algo de una nave, una ficha junto a su texto antes que marcas encima del dibujo, y la nave se enseña volando en horizontal sobre un trozo de mapa: en la vitrina de la Navedex eligió la ficha ámbar de la habilidad y quitó la mirilla.
- En una ficha o vitrina, lo que se enseña se ve a la escala de un nivel y su ataque especial ocurre a la vista, al centro y con su efecto sobre algo: en la Navedex las naves se probaron a ×2 y ×3 (demasiado cerca) y quedaron a ×1, las normales de tres en tres; y la Payload explota en medio apagando dos torretas (antes lo hacía fuera de la pantalla).
- Un nivel 3 con silueta propia, no el nivel 2 con piezas cambiadas: para el nivel 3 del Desintegrador rechazó tres bocetos por parecerse demasiado al Aniquilador y eligió un reactor en X (el Reactor).
