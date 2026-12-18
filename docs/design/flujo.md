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

`GameState` guarda el progreso en 3 ranuras independientes (`SLOT_COUNT`), un `ConfigFile` por ranura en `user://saves/slot_N.cfg` (sección `progress`). `active_slot` (0 = ninguna al arrancar; mientras sea 0, `_save()` no escribe) lo fija `load_slot(slot)`, que carga la ranura (valores por defecto si no tiene archivo; solo acepta un entero >= 1 y un booleano en `current_level` y `tutorial_done`). Cada guardado añade `saved_at` (tiempo Unix). También hay `has_save(slot)`, `delete_slot(slot)` (si era la activa la deja sin ranura y con los valores por defecto) y `get_slot_summary(slot)` (`saved_at`, `play_time`, `sector`, `achievements`, `achievements_total`; vacío sin partida; no toca la partida activa). `_ready` migra el antiguo `user://progress.cfg` a `slot_1.cfg` si no hay ninguna ranura y lo borra. La ranura la elige la pantalla de inicio (`StartScreen`, ver [menu.md](menu.md)), que llama a `load_slot` y, en una ranura vacía, a `flush()` para que quede ocupada; para borrarla llama a `delete_slot`. Ninguna pantalla llama ya a `reset_progress()`. Se guarda en `complete_level`, `complete_tutorial` y `reset_progress`. `GameState` guarda también `play_time` (segundos jugados, que suma `Level._process` en tiempo real) la mejor marca de estrellas de cada nivel en `level_stars` (número de nivel → 1..3; las partidas antiguas sin esta clave cargan sin estrellas; se borra con `_set_defaults`, así que también al borrar la ranura o en `reset_progress`) y los contadores `stats` `spent` (dinero gastado, desde `LevelState.spend_money`) y `built_<torreta>` (torretas construidas, desde `BuildManager`); `reset_progress` los borra. `Settings` guarda las opciones en su propio archivo. Las partidas jugadas van en otro archivo por ranura: ver "Registro de partidas". El progreso se lee y se escribe siempre con `_read_progress(file)` y `_write_progress(slot, progress)` (un diccionario con las claves del archivo): **un campo nuevo** se añade ahí, en `_save()` y en `SaveTransfer._parse_progress()`, o no viajará al importar.

## Registro de partidas

Cada ranura guarda todas sus partidas (una partida = un intento de un nivel, también el de emergencia) en `user://saves/slot_N_runs.json`, para analizar cómo juega la gente. No lleva fecha ni datos personales y no se envía nada. Las partidas de prueba (`DevLaunch`) no se apuntan.

| Pieza | Qué hace |
|---|---|
| `RunLog` (`scripts/level/RunLog.gd`) | El archivo: `save_run(run, finished)` (escribe en otro hilo para no dar tirones), `flush()` (espera a que acabe; llamarlo antes de leer el archivo), `sessions` y `session_time()`. Está en `GameState.run_log` (null sin ranura); lo abre `load_slot` y lo borra `delete_slot` |
| `RunRecorder` (`scripts/level/RunRecorder.gd`) | Nodo del `Level` que apunta la partida. `Game._setup_level` lo crea con `level.start_recording(run_log, sector)`. Solo escucha señales: no cambia nada del combate |
| `DamageRecord` (`scripts/level/DamageRecord.gd`) | Daño y bajas de una torreta o de un poder. Lo lleva `Turret.damage_record` (la mejorada hereda el de la de antes) y cada bala, así que se apunta aunque la torreta ya no esté |
| `BalanceFingerprint` (`scripts/level/BalanceFingerprint.gd`) | `get_code()`: la huella del balance, 8 letras que cambian solas al tocar los números de torretas, naves, oleadas, niveles (también casillas y caminos) o poderes. Sale de los datos cargados, no de los archivos, así que es igual en el editor y en el `.exe`. Textos, dibujos, sonidos y la ficha del radar no cuentan; las constantes sueltas de los scripts (salvo las de `Powers`), tampoco |

- **Cuándo se guarda:** al acabar cada oleada y al acabar la partida (ganar, perder, reiniciar, rendirse o cerrar la ventana). Si el juego se cuelga, queda hasta la última oleada acabada, como `closed`.
- **El archivo** es un JSON normal, pero con una partida por línea y `sessions` al final: guardar solo reescribe la última línea, sin cargar ni reescribir el historial. Si está roto, al entrar en la ranura se rehace con las líneas que se puedan leer. Si su `format` es mayor que `RunLog.FORMAT`, no se toca (y no se apunta nada).
- **Al cambiar el formato**, subir `RunLog.FORMAT` si lo de antes deja de valer (añadir campos no hace falta).
- La versión del juego es `config/version` de `project.godot`.

Ejemplo (en el archivo, cada partida va en una sola línea):

```json
{"format":1,"runs":[
{
  "version":"0.1.0", "balance":"91d94cd7", "session":3, "session_time":412.5,
  "sector":4, "result":"lost", "wave":2, "health":0,
  "waves":[
    {"wave":1, "time":{"prep":21.4,"combat":38.2,"pause":0,"away":0}, "damage":0, "leaks":[]},
    {"wave":2, "time":{"prep":8.1,"combat":44.7,"pause":5.3,"away":72.6}, "damage":100,
     "leaks":[{"ship":"vanguard","count":8,"damage":100}]}],
  "turrets":[
    {"type":"turret", "cell":[9,8], "built":{"wave":1,"phase":"prep","t":6.2},
     "upgrades":[{"wave":2,"phase":"prep","t":3,"type":"turret_fusion"}],
     "sold":{"wave":2,"phase":"combat","t":31.5},
     "waves":[{"wave":1,"damage":420.5,"kills":7},{"wave":2,"damage":310,"kills":2}]}],
  "powers":[
    {"wave":2,"phase":"combat","t":12.1,"power":"meteor","at":[14.25,9.6],"damage":300,"kills":2},
    {"wave":2,"phase":"combat","t":20,"power":"orbital","row":7.5,"damage":450,"kills":3},
    {"wave":2,"phase":"combat","t":25.4,"power":"freeze","damage":0,"kills":0}]
}
],"sessions":3}
```

| Campo | Qué es |
|---|---|
| `session`, `session_time` | Número de sesión (sube cada vez que se abre el juego y se entra en la ranura; volver a entrar sin cerrar el juego es la misma) y segundos reales que llevaba abierta al empezar la partida |
| `sector` | Número del nivel desde 1; 0 = nivel de emergencia |
| `result` | `won`, `lost`, `restarted` (reiniciada a medias), `surrendered` (rendida; en el de emergencia, saltado) o `closed` (juego cerrado a medias). Reiniciar o salir después de ganar o perder no lo cambia |
| `wave`, `health` | Última oleada lanzada (0 = ninguna) y vida final de la estación, de 100. Las estrellas salen de ahí (`GameState.stars_for_health`) |
| `waves[]` | Cada oleada con la preparación de antes. La última puede ser una que se estaba preparando y no se lanzó (`wave` mayor que el de la partida) |
| `waves[].time` | Segundos **reales**, a cualquier velocidad: `prep` (antes de lanzarla), `combat` (desde que se lanza hasta que queda limpia), `pause` y `away`. Fuera del combate, si pasan 60 s o más sin tocar ratón ni teclado, todo ese rato va a `away` |
| `waves[].damage`, `leaks[]` | Vida que perdió la estación y qué naves se la quitaron. El golpe que la destruye cuenta solo lo que le quedaba |
| `turrets[]` | Tipo con el que se construyó, casilla del mapa (`x,y` como en `resources/map_data/`), cuándo se construyó, se mejoró (y a qué) y se vendió (`null` si no). `waves[]`: daño y bajas en cada oleada; las que faltan son 0 |
| `powers[]` | Poder, cuándo, dónde y el daño y las bajas que hizo. `at` (meteorito) y `row` (ataque orbital) van en casillas con decimales: el centro de la casilla 9 es 9.5. Congelar no lleva sitio |
| `wave`, `phase`, `t` de cada momento | Oleada, fase (`prep` o `combat`) y segundos **de juego** desde que empezó esa fase. De juego (a ×1, sin pausas) y no reales para que el mismo instante del combate salga igual a ×1 que a ×4 |

Las naves que mueren por la explosión de una Saboteadora o que se vacían curando (Reparadora) no son baja de nadie, así que las bajas pueden sumar menos que las naves de la oleada. Torretas, naves y poderes van por nombre de archivo o de enum, igual en todos los idiomas.

## Exportar e importar

Pasa una ranura de un juego a otro en un solo archivo (los botones, en [menu.md](menu.md) › "Pantalla de inicio"). `GameState.export_slot(slot, path)` e `import_slot(slot, path)` mueven los archivos y devuelven un `SaveTransfer.Result`; `SaveTransfer` (`scripts/SaveTransfer.gd`, estática) monta el texto y lo comprueba al leerlo.

```json
{"game":"astro-artillery","format":1,"version":"0.1.0","progress":{...},
"runs":{"format":1,"runs":[...],"sessions":3}}
```

- `progress` lleva las mismas claves que `slot_N.cfg` (también `saved_at`: la tarjeta enseña la fecha del juego de origen) y `runs` es el registro de partidas tal cual. Si el registro estaba roto, van las partidas que se puedan leer.
- **El archivo no es de fiar** (lo manda otra persona): solo se lee con `JSON`, nunca con `ConfigFile` ni `str_to_var`, y se comprueba entero antes de escribir nada: tamaño (64 MB como mucho), tipos, rangos, que los nombres de naves, torretas y contadores sean solo minúsculas, números y `_` (nunca una ruta, porque con ellos se cargan recursos) y los campos de cada partida (`RUN_FIELDS`). Un valor mal rechaza el archivo.
- Lo que falta se queda con su valor por defecto y lo que este juego no conoce se salta (logros, torretas y campos del progreso); los campos desconocidos de una partida del registro se guardan.
- Motivos de fallo: `UNREADABLE`, `NOT_A_SAVE`, `BROKEN` (es de los nuestros pero está cortado o tiene algo mal), `NEWER` (`format` del archivo o del registro mayor que el de este juego) y `WRITE_FAILED`.
- Se escribe primero el registro y al final el `.cfg`: hasta entonces la ranura cuenta como vacía, así que nunca queda a medias.
- Subir `SaveTransfer.FORMAT` solo si un juego viejo entendería mal el archivo; añadir campos no hace falta. Si cambia el tipo de un campo de las partidas, actualizar `RUN_FIELDS`.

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
   - `level.start_recording(...)` si hay ranura y no es una prueba (ver "Registro de partidas")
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
