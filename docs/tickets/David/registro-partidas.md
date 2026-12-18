# Guardar un registro de todas las partidas jugadas

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
David quiere recibir los archivos de guardado de quien pruebe el juego y analizar qué torretas son mejores, si cada nivel se puede pasar con varias estrategias, si hay casillas clave y cuánto rato juega la gente antes de dejarlo.

## Qué hay que hacer
Cada ranura guarda un registro de todas sus partidas (una partida = un intento de un nivel, también el de emergencia). De cada una:
- **Partida:** versión del juego y huella del balance, sector, en qué oleada acabó, vida final de la estación y cómo acabó: ganada, perdida, reiniciada, rendida o juego cerrado a medias (sin esto, las tres últimas no se distinguen). Sin fecha. Las estrellas no se guardan: salen de la vida final.
  - La versión va en `config/version` de `project.godot` (hoy no hay). La huella se calcula sola a partir de los datos de torretas, naves y niveles, así que cambia al tocar el balance sin acordarse de nada, y tiene que salir igual en el editor y en el `.exe`.
- **Torretas:** cada una con tipo, casilla del mapa, y oleada y momento en que se construyó, se mejoró (a qué) y se vendió, si pasó. Daño y bajas **de cada oleada**, no solo el total. Al mejorar, sigue siendo la misma torreta en el registro aunque el nodo cambie. El daño de una bala que llega después de vender o mejorar su torreta también se le apunta.
- **Oleadas:** daño recibido por la estación y qué naves lo hicieron (tipo, cuántas y cuánto daño).
- **Poderes:** cuál, oleada y momento, dónde (meteorito: punto; ataque orbital: fila; congelar: sin sitio), y daño y bajas que hizo (congelar no hace daño). Las coordenadas, relativas al mapa, no a la pantalla.
- **Tiempo**, en segundos reales aunque el juego vaya a ×2, separado por oleada en: combate, preparación (entre oleadas), pausa y **ausente** (sin tocar ratón ni teclado durante 60 s o más fuera del combate), para que dejar el juego abierto no infle lo jugado.
- **Sesión:** un número que sube cada vez que se abre el juego y se entra en la ranura, y los segundos que llevaba abierta al empezar la partida, para ver cuánto juegan de un tirón y en qué punto lo dejan.

Cómo:
- En un archivo aparte junto al de la ranura (por ejemplo `user://saves/slot_N_runs.json`), en JSON, para no cargar ni reescribir el historial con cada guardado del progreso. Con un número de versión del formato. Se borra al borrar la ranura.
- Se guarda al acabar cada oleada y al acabar la partida, así cerrar el juego a medias no la pierde.
- Las torretas, naves y poderes van por nombre de archivo o de enum, no por el nombre traducido. En español o inglés el registro es igual.
- Un archivo roto o que falta no impide cargar la partida. Las ranuras de antes empiezan con el registro vacío.
- No cambia nada del combate (va en pasos fijos y es determinista) ni se nota en los fps.
- No se apuntan las partidas de prueba de `DevLaunch`.
- No se envía nada por internet ni se guardan datos personales (ni nombre del equipo ni rutas).
- Documentar el formato en `docs/design/flujo.md`, con un ejemplo corto: es lo que se usará para analizarlo.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/flujo.md › "Autoloads" y "Escena Game"
- docs/design/niveles.md › "Escena Level", "Poderes", "LevelState" y "Spawner" (con "Pasos fijos" y "Señales")
- scripts/autoloads/GameState.gd › `load_slot()`, `delete_slot()`, `flush()`, `_save()`, `_slot_path()`
- scripts/level/Level.gd › `_ready()`, `setup()`, `_on_wave_cleared()`, `_lose()`, `_win()`
- scripts/level/BuildManager.gd › `_try_place()`, `upgrade_selected()`
- scripts/level/LevelState.gd › `sell_selected_turret()`
- scripts/level/Spawner.gd › señales y `_on_enemy_reached_end()`
- scripts/level/Powers.gd › `power_used`, `_drop_meteor()`, `_fire_orbital()`, `_freeze()`, `_physics_process()` y el golpe del meteorito
- scripts/entities/Turret.gd › `register_damage()` y scripts/entities/Enemy.gd › `take_damage()`
- scripts/screens/Game.gd › `_setup_level()`, `_on_level_lost()`, `_on_level_won()`, `_restart_level()`, `_quit_to_menu()`

## Archivos que toca
- scripts/level/ (clase nueva del registro, `Level.gd`, `BuildManager.gd`, `LevelState.gd`, `Spawner.gd`, `Powers.gd`)
- scripts/entities/Turret.gd, scripts/entities/Enemy.gd
- scripts/screens/Game.gd
- scripts/autoloads/GameState.gd
- project.godot (`config/version`)
- docs/design/flujo.md, docs/design/niveles.md

## Cómo se prueba a mano
1. Entrar en un sector, construir tres torretas, jugar dos oleadas, mejorar una y vender otra, y dejar que pase alguna nave.
2. Reiniciar el nivel, jugar una oleada y cerrar el juego a medias.
3. Con un sector que ya tenga poderes, lanzar un meteorito y un congelar.
4. Abrir el archivo del registro: deben salir las tres partidas, con sus casillas, oleadas, daños, naves que pasaron, poderes y tiempos, y cada una con cómo acabó.
5. Borrar la ranura: su registro también desaparece.
