# Astro Artillery: diseño actual

Describe lo que hace el código hoy. El detalle de cada sistema está en `docs/design/`.

## Visión general

Turret defense 2D hecho en Godot 4.7 con GDScript. El jugador elige un nivel, compra torretas con dinero y las coloca en casillas fijas del mapa. Los enemigos llegan por oleadas, que el jugador lanza con un botón o su atajo; dentro de cada oleada salen según una lista de tiempos y recorren caminos fijos. Matar enemigos da dinero. Cada enemigo que llega al final de su camino quita vida a la estación espacial; si la estación llega a 0, se pierde la partida; si se limpia la última oleada, se gana el nivel.

- Resolución base: 960x540 px (ventana 1920x1080, escala ×2, escalado `canvas_items` con `scale_mode` entero y aspecto `keep`: en pantallas mayores salen bandas negras en vez de estirar), filtro de texturas "nearest".
- Tamaño de casilla: 16x16 px.
- Escena inicial: `scenes/StartScreen.tscn`.
- Los datos de juego (niveles, oleadas, enemigos, torretas, ataques) son `Resource` en `resources/`; los scripts de `scripts/resources/` definen sus campos.

## Flujo de pantallas

1. `StartScreen`: título, "haz clic o pulsa Intro" y elección de una de las 3 ranuras de guardado (o borrarla, exportarla a un archivo o importar una). Al elegir una pasa a `MainMenu` con un efecto de entrada.
2. `MainMenu`: la oficina del comandante, con tres vistas que se cambian girando la silla; cada objeto de la oficina abre un panel (selección de sector, Navedex, logros, estadísticas, opciones) y la puerta sale del juego.
3. `Game`: contiene un `Level` (mapa, enemigos, torretas) y un `LevelUI` en tres columnas: barra izquierda de 128 px, área de juego de 704x540 px con el mapa centrado en los dos ejes (y la pausa, la derrota y la victoria) y barra derecha de 128 px.
4. Desde pausa o derrota se reinicia el nivel o se vuelve a la oficina (con el barrido de la pantalla de inicio; a un nivel se va con el salto al hiperespacio, visto por el ventanal); la derrota llega tras una cámara lenta y un glitch, con la oleada alcanzada y qué destruyó la estación. Al limpiar la última oleada, tras un breve respiro, entra la victoria deslizando, con las estrellas, los avisos de lo desbloqueado (con rayos de luz detrás de la caja) y "Volver" (a la oficina: entre sectores se pasa siempre por ella).

## Sistemas principales

- [Flujo y autoloads](design/flujo.md): autoloads `GameData`, `GameState`, `Settings` y `MusicManager`, y la escena `Game` que monta, reinicia y cierra un nivel.
- [Niveles](design/niveles.md): `Level`, dinero, cuadrícula de construcción, mapas, caminos y aparición de enemigos por oleadas.
- [Enemigos](design/enemigos.md): movimiento por el camino, vida, ralentización, recompensa, rayo de cura de la Mender, camuflaje del Espectro, explosión EMP de la Payload y los tipos definidos.
- [Torretas](design/torretas.md): colocación, apuntado, los 6 tipos de ataque, las 8 torretas que atacan y las de apoyo: el Amplificador y el Minero (da dinero durante las oleadas).
- [Base](design/base.md): la estación espacial que hay en los mapas, con vida y escudo.
- [UI de nivel](design/ui.md): columnas, ficha de la barra izquierda, barra lateral de compra, menú de pausa, pantallas de derrota y victoria y resumen de la derrota.
- [Menú principal](design/menu.md): pantalla de inicio con las ranuras de guardado, oficina del comandante, selección de nivel (radar de sectores), logros, opciones (audio, pantalla, juego e idioma, guardadas en disco), textos en español e inglés (`translations/textos.csv`), música y fondo animado.
- [Arte](design/art.md): tamaños, paleta, contorno, luz y nombres de los sprites de `assets/`.

## Decidido

- Las oleadas no se solapan: la siguiente solo se puede lanzar (con el botón o su atajo) cuando no quedan enemigos de la anterior por salir ni vivos.
- Los caminos de los mapas no se dibujan (ni carriles, ni bandas, ni flechas): los marca el espacio libre por donde se ve que pueden pasar las naves entre los asteroides.

## Abierto
