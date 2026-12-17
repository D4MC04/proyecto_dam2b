# Flujo de juego y autoloads

## Autoloads

Definidos en `project.godot`, en este orden:

| Nombre | Origen | Qué guarda |
|---|---|---|
| `GameData` | `scenes/GameData.tscn` + `scripts/autoloads/GameData.gd` | `levels: Array[LevelData]`, la lista de niveles del juego |
| `GameState` | `scripts/autoloads/GameState.gd` | `current_level: int` (número, desde 1, del nivel más alto desbloqueado; empieza en 1), `is_unlocked(i)` (`i < current_level`), `tutorial_done: bool` (ya se pasó por el nivel de emergencia: ganado, saltado o abandonado), `tutorial_won: bool` (cómo acabó: true si se ganó), `office_tutorial_done: bool` (ya se hizo el tutorial de la oficina; en una ranura de antes que no lo guarda, vale lo que `tutorial_done`), `complete_level(number)` y `complete_emergency()` (devuelven lo que se desbloquea como `Array[UnlockInfo]`, ver "Victoria"), `complete_tutorial(won)`, `complete_office_tutorial()` y `reset_progress()` (vuelve a 1, reactiva el nivel de emergencia, guarda y emite la señal `progress_reset`); `i` es el índice desde 0 en `GameData.levels` |
| `Settings` | `scripts/autoloads/Settings.gd` | Las opciones del jugador, guardadas en `user://settings.cfg`; ver [menu.md](menu.md) |
| `MusicManager` | `scripts/autoloads/MusicManager.gd` | La música; ver [menu.md](menu.md) |

`GameData.levels` tiene 6 entradas. Su contenido está en [niveles.md](niveles.md).

`GameState` guarda el progreso en 3 ranuras independientes (`SLOT_COUNT`), un `ConfigFile` por ranura en `user://saves/slot_N.cfg` (sección `progress`). `active_slot` (0 = ninguna al arrancar; mientras sea 0, `_save()` no escribe) lo fija `load_slot(slot)`, que carga la ranura (valores por defecto si no tiene archivo; solo acepta un entero >= 1 y un booleano en `current_level` y `tutorial_done`). Cada guardado añade `saved_at` (tiempo Unix). También hay `has_save(slot)`, `delete_slot(slot)` (si era la activa la deja sin ranura y con los valores por defecto) y `get_slot_summary(slot)` (`saved_at`, `play_time`, `sector`, `achievements`, `achievements_total`; vacío sin partida; no toca la partida activa). `_ready` migra el antiguo `user://progress.cfg` a `slot_1.cfg` si no hay ninguna ranura y lo borra. La ranura la elige la pantalla de inicio (`StartScreen`, ver [menu.md](menu.md)), que llama a `load_slot` y, en una ranura vacía, a `flush()` para que quede ocupada; para borrarla llama a `delete_slot`. Ninguna pantalla llama ya a `reset_progress()`. Se guarda en `complete_level`, `complete_tutorial` y `reset_progress`. `GameState` guarda también `play_time` (segundos jugados, que suma `Level._process` en tiempo real) la mejor marca de estrellas de cada nivel en `level_stars` (número de nivel → 1..3; las partidas antiguas sin esta clave cargan sin estrellas; se borra con `_set_defaults`, así que también al borrar la ranura o en `reset_progress`) y los contadores `stats` `spent` (dinero gastado, desde `LevelState.spend_money`) y `built_<torreta>` (torretas construidas, desde `BuildManager`); `reset_progress` los borra. `Settings` guarda las opciones en su propio archivo.

## Escena Game

`scenes/Game.tscn` + `scripts/screens/Game.gd` (clase `Game`). Nodos hijos:

- `LevelUI`: instancia de `scenes/level_ui/LevelUI.tscn`.
- `Level`: instancia de `scenes/Level.tscn`.

`Game` tiene la propiedad `level_data: LevelData`, que le asigna el menú antes de añadirlo al árbol, y `from_hyperspace: bool`: si es true, el mapa entra con un fundido desde blanco de 0,2 s (`_fade_in_from_white`) tras el salto al hiperespacio del menú (qué se carga durante el salto: [menu.md](menu.md) › "Salto al hiperespacio"). `_fade_white(desde, hasta, capa)` es el fundido común: `CanvasLayer` 100 con un `ColorRect` blanco que bloquea el ratón, tween que sigue con el árbol en pausa y que se libera al llegar a alfa 0.

### Arranque

En `_ready`:

1. Guarda la `PackedScene` de `Level` para poder volver a instanciarla.
2. Conecta `ui.action_requested` a `_on_action_requested`. Es la única señal de la UI que escucha.
3. Llama a `_setup_level()`:
   - `level.setup(level_data)`
   - conecta `level.lost` a `_on_level_lost` y `level.won` a `_on_level_won`
   - `ui.setup_powers(...)` con el `Powers` del nivel y después `ui.setup(level.game_state, level.turrets, level_number, level.spawner, level.base)`, que conecta la UI con el `LevelState` y el `Spawner` del nivel (ver [ui.md](ui.md)).

### Acciones de la UI

`_on_action_requested(action)` decide con un `match` sobre `LevelUI.Action`: `RESTART` llama a `_restart_level()`, y `QUIT` a `_quit_to_menu()`. Cuando llega la señal, `LevelUI` ya ha pasado a `PLAYING`, así que no hay pantalla ni pausa.

### Pérdida de foco

`Game._notification` recibe `NOTIFICATION_APPLICATION_FOCUS_OUT` (Alt+Tab, clic fuera de la ventana) y llama a `ui.pause_if_playing()`, que abre la pausa normal solo si se está jugando: en pausa, derrota, victoria (también durante la cámara lenta y el respiro) no hace nada. Tampoco durante el barrido de reinicio o siguiente nivel (`_transitioning`). Se desactiva con la opción `pause_on_focus_loss` de `Settings` (activada por defecto, ver [menu.md](menu.md)). Al volver el foco el juego sigue en pausa hasta pulsar Continuar o Escape.

### Derrota

Cuando la estación se destruye, `Level` deja de construir y ya no puede ganar, espera a que acabe su explosión y emite `lost` (una sola vez por partida). `_on_level_lost()` pasa el resumen (oleada alcanzada y qué destruyó la estación) a la UI con `ui.show_run_stats(level.get_run_stats())` y después llama a `ui.set_state(LevelUI.UiState.LOST)`. La UI frena el juego con una cámara lenta de algo más de 1 s, vuelve a velocidad normal, pausa el árbol y muestra la pantalla de derrota con un glitch de entrada (ver [ui.md](ui.md)). "Reintentar" usa `RESTART` y "Volver" usa `QUIT`; las dos pasan antes a `PLAYING`, que deja `Engine.time_scale` en 1.

### Victoria

`Level` emite `won` al limpiar la última oleada (y solo si no ha emitido `lost`) y `Game` llama a `ui.set_state(LevelUI.UiState.WON)`; la victoria no lleva resumen, solo las estrellas. La UI no congela el juego al momento: durante un respiro de 0,6 s sigue a velocidad normal (se ve explotar al último enemigo), sin selección de torreta ni Escape, y después pausa el árbol y muestra `VictoryScreen`, que entra deslizando (ver [ui.md](ui.md)). La victoria no ofrece "Siguiente sector": "Volver" usa `QUIT` y lleva a la oficina. `_on_level_won` llama antes a `GameState.complete_level(número del nivel)`: si era el más alto desbloqueado y no es el último, sube `current_level` y guarda; si no, no hace nada. Así el sector nuevo ya está desbloqueado al volver a la oficina. Al subir `current_level`, `complete_level` devuelve lo que se desbloquea, en orden, como `Array[UnlockInfo]`: la torreta de índice número + 1 de `GameData.turret_order` (si existe), el poder que da ese sector si da alguno (`POWER_UNLOCK_SECTORS`, ver [niveles.md](niveles.md) › "Poderes") y el sector nuevo. Los desbloqueos van **un sector por delante**: el nivel N ya ofrece las N + 1 primeras torretas, así que ganarlo anuncia la que sale desde el siguiente. El nivel de emergencia (sector 0, número 0) usa `GameState.complete_emergency()`: la primera vez que se gana (`tutorial_done` aún false) da la segunda torreta (el Lanzacohetes, que sale desde el nivel 1); no desbloquea sector. Repetir un sector ya ganado, o ganar el último, no da nada. `Game` pasa la lista a `ui.show_victory(estrellas, desbloqueos)` y la pantalla de victoria los enseña uno tras otro dentro de su marco, con "Siguiente" hasta el último y "Volver" al final (ver [ui.md](ui.md) › "VictoryScreen"); la oficina ya no enseña avisos de desbloqueo y no hay cola guardada (una ranura vieja con `pending_unlocks` lo ignora). Después calcula `GameState.stars_for_health(base.health, base.max_health)`, lo guarda con `GameState.record_level_stars(número, estrellas)` y lo pasa a la pantalla de victoria con `ui.show_victory(estrellas, desbloqueos)`, que pinta tres estrellas pixel bajo el título (ámbar las ganadas, oscuras las que faltan): 3 estrellas si la estación no perdió vida, 2 si le queda más del 25 % de la vida (`TWO_STARS_HEALTH_FRACTION`), 1 si gana con el 25 % o menos; solo se guarda si mejora la marca del nivel (nunca baja). `GameState.get_level_stars(número)` devuelve la mejor marca (0 si no se ha ganado); la usará la selección de nivel.

### Reinicio

`_restart_level()` (que también usa el paso al siguiente nivel) hace primero un barrido a blanco de 0,2 s, con la pantalla tapada quita y libera el `Level` actual, instancia uno nuevo en la misma posición del árbol y repite `_setup_level()`, y vuelve a fundir de blanco a transparente (0,2 s). Mientras dura el barrido, `_transitioning` ignora otro reinicio. El dinero vuelve a su valor inicial porque `LevelState` es hijo del `Level` nuevo. Las conexiones con el `LevelState` y el `Spawner` anteriores las deshace `LevelUI.setup`.

### Salir al menú

`_quit_to_menu()` (una sola vez: `_transitioning`) vuelve siempre a la oficina, también del nivel de emergencia, con el barrido de `ScreenWipe`: congela el nivel (`process_mode` desactivado, para que no se gane ni se pierda mientras se tapa), espera a que se dibuje sin la pantalla de pausa, victoria o derrota y lo cambia por una foto suya (`_freeze_to_snapshot`: un `TextureRect` con la imagen de la ventana en un `CanvasLayer` justo debajo del barrido, con la transformación de la ventana deshecha; el `Level` y el `LevelUI` se liberan), que cuesta mucho menos de dibujar. Después el barrido tapa desde el centro (`MENU_COVER_TIME`, 0,7 s), instancia `scenes/MainMenu.tscn` con `arrival_wipe` = ese barrido, lo añade a la raíz, lo marca como `current_scene` y libera la escena `Game`; la oficina lo destapa al llegar (ver [menu.md](menu.md) › "Vuelta de un nivel"). No pausa el árbol: en pausa `Settings` baja los fps (`IDLE_FPS`) y el barrido iba a saltos.

## Cambio de escena

`MainMenu._open_level`, `MainMenu._go_to_start_screen` (puerta y "Salir" de la oficina, vuelven a `StartScreen`) y `Game._quit_to_menu` cambian de escena a mano (añadir a `root`, asignar `current_scene`, `queue_free` de la anterior) porque necesitan asignar una propiedad a la escena nueva antes de que entre en el árbol. No se usa `change_scene_to_file`.

## Enemigos vistos

`Spawner._spawn_enemy` llama a `GameState.mark_enemy_seen(data)`, que guarda en la ranura activa (clave `seen_enemies`) el nombre de archivo del `EnemyData` la primera vez que sale. `reset_progress` los borra. Los usa el Navedex (ver [menu.md](menu.md)).

## Rendimiento

`Settings` (con `process_mode` ALWAYS) fija `Engine.max_fps` en cada fotograma según la pausa del árbol y el foco de la ventana (`NOTIFICATION_APPLICATION_FOCUS_OUT`/`IN`):

| Estado | Tope |
|---|---|
| Normal (menús y jugando) | La frecuencia de la pantalla dividida entre el entero que la deja más cerca de 60 sin bajar de 60: 60 Hz → 60, 144 Hz → 72, 165 Hz → 82. Si la pantalla no da su frecuencia, 60 |
| Árbol en pausa (pausa, derrota, victoria) o ventana sin foco | 30 |
| En pausa y sin foco | 10 |

El tope vale con VSync o sin él, así que apagar VSync no dispara los FPS. Al ser un divisor exacto de la frecuencia, con VSync cada fotograma dura los mismos refrescos y no hay tirones. La frecuencia se lee una vez al arrancar. Medido en un portátil de 144 Hz: los FPS bajan de ~110-144 a 72 jugando y a 30 en pausa, y la CPU del juego, a casi la mitad. El gasto se va casi todo en dibujar cada fotograma, así que es lo que más cuenta; el renderer de compatibilidad no ahorraba nada y no se usa.
