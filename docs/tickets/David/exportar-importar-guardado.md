# Exportar e importar partidas desde la pantalla de ranuras

Estado: aceptada
Espera a: registro-partidas
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high
Bocetos: 3 · imagen

## Por qué
Quien pruebe el juego tiene que poder mandarle a David su partida en un archivo, y él (o cualquiera) cargarla en su juego.

Depende del ticket `registro-partidas`: el archivo exportado lleva también ese registro.

## Qué hay que hacer
- Un botón por ranura, además del de borrar: **exportar** si tiene partida, **importar** si está vacía. Nunca los dos a la vez, y nunca se pisa una partida (para importar encima, antes se borra).
- **Bocetos** (3, en imagen) del icono y la colocación de los dos botones en las tarjetas, y de cómo se avisa de que ha ido bien o mal, antes de tocar el juego.
- **Exportar:** abre el diálogo de Windows para elegir dónde guardarlo, con un nombre propuesto (por ejemplo `astro-artillery-ranura-1.json`). Un solo archivo con el progreso de la ranura y su registro de partidas completo.
- **Importar:** abre el diálogo para elegir el archivo, lo deja en esa ranura y la tarjeta se actualiza con su resumen. La partida queda igual que en el juego de origen: sectores, estrellas, logros, estadísticas y registro.
- Cancelar el diálogo no hace nada.
- **El archivo viene de otra persona, así que no es de fiar:** va en JSON y se comprueba campo a campo (tipos y rangos, como ya hace `load_slot()`). No leerlo con `ConfigFile`, `str_to_var` ni nada que pueda crear objetos o cargar recursos o scripts. Si no es un guardado del juego, está roto o es de un formato más nuevo, sale un aviso y la ranura sigue vacía, sin nada a medias.
- Solo se lee o escribe el archivo que elige el jugador; no se envía nada por internet.
- Los textos nuevos, con claves en `translations/textos.csv` (solo en español; el inglés se hace antes del release).

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/menu.md › "Pantalla de inicio" (con "SlotCard")
- docs/design/flujo.md › "Autoloads" (guardado y formato del registro)
- docs/design/art.md › "Paleta" y los botones de "Interfaz"
- scripts/screens/StartScreen.gd › `_build_slots()`, `_refresh_slots()`, `_draw_cross()`, `_open_confirm()`, `_input()`
- scripts/main_menu/SlotCard.gd
- scripts/autoloads/GameState.gd › `load_slot()`, `has_save()`, `delete_slot()`, `get_slot_summary()`, `_save()`

## Archivos que toca
- scripts/screens/StartScreen.gd
- scenes/StartScreen.tscn
- scripts/autoloads/GameState.gd
- translations/textos.csv
- assets/ui/ (iconos, si no se pintan en código)
- docs/design/menu.md, docs/design/flujo.md

## Cómo se prueba a mano
1. En la pantalla de ranuras, la que tiene partida enseña exportar y la vacía, importar.
2. Exportar una partida al escritorio e importarla en una ranura vacía: la tarjeta enseña el mismo sector, logros y tiempo jugado.
3. Entrar en la importada: mismos sectores desbloqueados, estrellas y medallas.
4. Importar un archivo cualquiera (una foto renombrada a `.json`, o el exportado con la mitad borrada): sale el aviso y la ranura sigue vacía.
5. Abrir el diálogo y cancelarlo: no cambia nada.
