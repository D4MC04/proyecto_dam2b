# Torretas y ataques

## Colocación: BuildManager

`scripts/level/BuildManager.gd` (clase `BuildManager`), nodo hijo de `Level`. Exporta `grid: Grid` y `turret_scene` (`scenes/entities/Turret.tscn`). `Level` le asigna `state: LevelState`.

En `_unhandled_input`:

La casilla bajo el ratón se busca con `Grid.slot_at(punto)`: cuenta como hueco si el punto cae dentro del asteroide dibujado (círculo de `Grid.SLOT_CLICK_RADIUS` = 15 px alrededor del centro de la casilla; el tile es de 32x32 centrado en ella), no solo en su casilla de 16x16. Si dos asteroides se tocan gana el de centro más cercano. Fuera de todo asteroide devuelve la casilla normal.

- **Mover el ratón**: si hay torreta seleccionada y la casilla bajo el cursor es construible, muestra una vista previa en el centro de la casilla: la torreta en reposo (base y cañón en bucle, como en el mapa) al 60 % de opacidad, en un `CanvasGroup` para que la transparencia sea de la torreta entera y la base no se vea a través del cañón; al cambiar de casilla el reposo sigue sin reiniciarse y su rango dibujado en blanco al 15 % (el Amplificador, su aura en ámbar, ver "Amplificador"). Si no, la oculta. Mientras la vista previa está sobre una casilla, su asteroide de `TurretSlots` no se ve (`Grid.set_preview_cell()`); al apartar el ratón o soltar la torreta vuelve.
- **Clic izquierdo**: si hay torreta seleccionada, `grid.can_build(cell)` y `state.spend_money(data.cost)`, instancia la torreta como hija de `BuildManager`, la coloca en el centro de la casilla y la registra en `Grid`.
- **Clic izquierdo sobre una torreta ya colocada** (se mira antes que lo de colocar): siempre `state.inspect_placed(turret)` (no fusiona por clic); la ficha enseña la torreta y sale encima de ella el recuadro `TurretActions` con vender y, si tiene `fusion`, mejorar (ver abajo). Además suelta la torreta de la tienda (`state.selected_turret = null`) y oculta la vista previa, si el tutorial permite `RELEASE_TURRET`.
- **Clic izquierdo donde no se puede construir** (el espacio, o cualquier casilla vacía sin torreta de la tienda elegida): `_deselect_all()` suelta todo, como el clic derecho y además la torreta colocada: `state.selected_turret = null`, `state.inspected = null` (la ficha vuelve al escáner, sin botones ni alcance) y oculta la vista previa.
- **Clic derecho**: pone `state.selected_turret = null` y oculta la vista previa.

**Asteroide de la casilla**: `Grid._refresh_slot_art(c)` quita la celda de la capa `TurretSlots` (guardando su tile en `_hidden_art`) mientras hay una torreta registrada en la casilla o la vista previa encima, y la repone al venderla o quedar libre, siempre en tiempo de juego sin tocar el mapa guardado.

`stop_building()` oculta la vista previa y hace que `_unhandled_input` deje de hacer nada el resto de la partida. Lo llama `Level` al perder o ganar.

Tras colocar una torreta la selección se mantiene, así que se pueden colocar varias seguidas.

## Mejorar (fusión)

Se selecciona una torreta colocada que tenga `TurretData.fusion` y se pulsa la flecha de mejora (-X€) en el recuadro `TurretActions` sobre la torreta (`TurretActions.upgrade_requested` -> `LevelUI` -> `LevelState.upgrade_requested` -> `BuildManager.upgrade_selected`, solo en `PLAYING`). Gasta `fusion.cost` (sin dinero el botón se ve apagado y no hace nada), quita la torreta vieja (`remove_child` + `queue_free`, para que `Grid` libere la casilla antes de registrar la nueva), instancia la fusionada en la misma casilla, la registra en `Grid` y la inspecciona. La selección de la tienda no cambia. Cada torreta tiene de uno a tres niveles encadenados por `fusion`: nivel 1 (la de la tienda) → nivel 2 (`<x>_fusion.tres`) → nivel 3 (`<x>_level3.tres`). De momento el Amplificador y el Minero solo tienen el 1 y el Rail llega al 2; las demás tienen los tres. Nada debe dar por hecho cuántos hay: se sigue `fusion` hasta que es null. El nivel 2 cuesta 2 × el nivel 1 y el nivel 3 2 × el nivel 2 (4 × la base), calculado (ver Datos); si la torreta está disponible se puede subir hasta su último nivel sin más condiciones. El último nivel no tiene `fusion`, así que no enseña el botón ni se vuelve a mejorar. Los niveles 2 y 3 no salen en la tienda. En la Navedex hay una pestaña por nivel que tenga la torreta. El logro de fusiones (`GameState.register_fusion`) solo cuenta el nivel 2, y su oro pide todas las torretas que se pueden mejorar (`GameState._fusion_files`).

La fusionada es otro `TurretData` (`resources/turret_data/<x>_fusion.tres`) con sprites en `assets/sprites/turrets/<x>_fusion/` y ataque propio; el campo `fusion` de la base la enlaza:

| Fusionada | Sustituye a | Coste | Daño | Alcance | Cadencia (s) | Diferencia |
|---|---|---|---|---|---|---|
| Cañón doble | Cañón de plasma | 200 | 5 | 70 | 0,15 | Tres lanzas que se turnan (`muzzle_offsets`), ráfaga rápida |
| Ametralladora II | Ametralladora | 400 | 5 | 85 | 0,3 → 0,04 | Sobrecalentamiento mejor: 125 disparos, parada de 2 s |
| Cryo ventisca | Cryo | 500 | 12 | 96 | 2,0 | Onda mayor (`wave_scale` 1,5), frena al 35 % durante 4,5 s. Aspecto de vórtice: el aro del cañón acelera durante la recarga (ver [art.md](art.md)) |
| Lanzamisiles | Lanzacohetes | 500 | 100 | 80 | 1,5 | Un solo cohete más gordo que el del nivel 1 (antes era una salva de 2 × 50) que explota en área de 25 px. Cohete de 300 px/s con estela y humo |
| Tormenta | Tesla | 700 | 50 | 120 | 1,3 | Cadena de 6 objetivos, saltos de 80 px |
| Cinturón | Orbitador | 700 | 85 | 96 | 1,0 | Dos anillos elípticos cruzados en X en vez de uno redondo, 3 cargas por anillo, giran a 110°/s |
| Rail Gauss | Rail | 1000 | 300 | 175 | 2,5 | Haz de 1000 px y `half_width` 16 |
| Aniquilador | Disintegrator | 900 | 60/130/280 por s | 128 | no se usa | Sube de nivel en la mitad de tiempo (`level_time` 0,75) |

**Nivel 3 (provisional).** De momento cada `<x>_level3.tres` usa los sprites y el ataque del nivel 2 (sin `upgrade_frames`), con nombre "<nivel 2> III" y la misma descripción; cada torreta lo sustituirá por su propio diseño (la Lanza dorada, la Lámpara de plasma, el Doble remolino y el aspecto del Disintegrator ya lo tiene, y el Cinturón III y la Minigun pesada III su aspecto). Sus números siguen el mismo camino que la mejora 1 → 2 pero con medio paso: cada stat que cambió del nivel 1 al 2 vuelve a cambiar en la misma dirección la mitad (nivel 3 = nivel 2 + (nivel 2 − nivel 1) / 2). Los stats propios van en recursos `<x>_level3` (`collision_shapes/`, `bullet_data/<x>_level3_bullet`, `pulse_data/`, `chain_data/`, `beam_data/`, `focus_beam_data/`, `orbit_data/`). No se repite lo que en el nivel 2 empeoró para compensar una mecánica nueva (cadencia del Lanzamisiles por la salva) ni lo visual (velocidad de bala, `growth`, `fire_frame`, `tint`).

| Nivel 3 | Coste | Cambios respecto al nivel 2 |
|---|---|---|
| Lanza dorada (diseño propio) | 400 | Cuatro cañones que disparan por turnos, de izquierda a derecha (`muzzle_offsets`); daño 5 → 7, cadencia 0,15 → 0,12 s, alcance 70 → 80; dardo de 340 px/s con estela (`trail_frames`) y chispazo oro (`impact_frames`). Sprites propios en `turret_level3/` (ver [art.md](art.md)) |
| Ametralladora III | 800 | Cadencia 0,3 → 0,25 (mínima 0,04 → 0,03), 150 disparos hasta sobrecalentarse, parada 1,5 s, tubos 0,25 s. Sprites, bala, impacto y animación de mejora propios (`minigun_level3/`, ver [art.md](art.md) › "Minigun pesada III"); el ataque no cambia |
| Lanzamisiles II | 1000 | Un solo cohete gigante de 120 de daño (antes salva de 2 × 60), alcance 80 → 90 (área y velocidad igual que el nivel 2). Ya tiene sus sprites propios (`turret2_level3/`) y su animación de mejora |
| Doble remolino (diseño propio) | 1000 | Daño 12 → 18, cadencia 2,0 → 1,8 s, alcance 96 → 112 (`wave_scale` 1,75, `start_radius` y `growth` 14 para que el borde llegue a 112), frena al 30 % durante 5 s (con el Amplificador, al tope de 0,25). Sin mecánica nueva (decisión del usuario): una sola onda, como el nivel 2. Sprites propios en `cryo_level3/` (engranaje de 6 dientes con dos aros que giran en sentidos contrarios, ver [art.md](art.md)); onda, impacto y escarcha del nivel 2 |
| Lámpara de plasma (diseño propio) | 1400 | Daño 50 → 60, 7 objetivos (8 por la fórmula, se deja en 7), saltos de 88 px, alcance 120 → 125. Sin mecánica nueva (excepción pedida). Sprites propios en `tesla_level3/` (ver [art.md](art.md)) |
| Cinturón III (diseño propio) | 1400 | Tres anillos elípticos tipo átomo, 4 cargas por anillo; cadencia 1,0 → 0,7 s, daño 85 → 103, alcance 96 → 104, 120°/s. Sprites propios en `orbiter_level3/` (diseño "Armilla", ver [art.md](art.md)) y animación de mejora |
| Disintegrator nivel 3 (aspecto magenta del nivel 1 de antes), sin mecánica nueva (excepción pedida) | 1800 | 73/160/350 por s, `level_time` 0,375, alcance 128 → 136. Sprites, haz, boca, impacto y muerte magenta de `disintegrator/`; sin `upgrade_frames`. El nivel 1 (450 €) lleva el aspecto del Reactor (`disintegrator_level3/`, reactor en X dorado, ver [art.md](art.md)) con el haz del Aniquilador |

## Vender

Al construir en una casilla libre, `BuildManager` emite `LevelState.turret_placed` (no al mejorar); la escucha el tutorial.

`LevelState.sellable_turret` es la torreta colocada seleccionada. `inspect_placed` la fija junto con `inspected`; cualquier otro cambio de `inspected` la suelta. `BuildManager._try_place` suelta todo (`_deselect_all`) al pulsar la que ya está seleccionada, y cualquier clic sobre la interfaz también la suelta (`LevelUI._input`), menos en el recuadro de Mejorar y Vender; Mejorar la suelta después de mejorar. `LevelState.sell_selected_turret()` suma `Turret.get_sell_value()` (mitad del precio del nivel que tiene, `data.cost`, redondeada hacia abajo, sin contar lo pagado por los niveles anteriores: Lanzacohetes 125, Lanzamisiles 250, Lanzamisiles II 500), hace `queue_free` de la torreta (al salir del árbol `Grid.register_turret` libera la casilla) y suelta la selección. Al vender sale un `+X€` flotante sobre la casilla (`FloatingText`, ver [enemigos.md](enemigos.md)). No cuenta en el resumen de partida. Solo vende en `PLAYING` (lo comprueba `LevelUI`).

## Escena y script

`scenes/entities/Turret.tscn` + `scripts/entities/Turret.gd` (clase `Turret`).

- `Body` (`Node2D`, en el origen): agrupa base y cañón para el holograma de construir (ver "Animaciones de construir, fusionar y vender"); en el script, `body`, `sprite` y `cannon`.
  - `AnimatedSprite2D`: base fija.
  - `Cannon` (`AnimatedSprite2D`): cañón, dibujado mirando hacia arriba.
- `RangeDetector/CollisionShape2D` (`Area2D`): rango de ataque.

En `_ready` copia de `data: TurretData` los sprites, la forma del rango y `attack_cooldown`. El cooldown es `_cooldown_left`, no un `Timer`.

Si la opción `show_turret_range` de `Settings` está activada, `_draw` pinta el rango de la torreta bajo sus sprites (la forma del detector, que crece con el efecto de alcance del Amplificador), con el mismo estilo que la vista previa: relleno cian casi transparente y borde cian `#40e0f0` de 1 px sin antialias, dibujado por `BuildManager.draw_range_circle` (`RANGE_FILL_COLOR`, `RANGE_BORDER_COLOR`). Con `TurretData.min_range` > 0 (Orbitador) el alcance es un anillo: el relleno va solo entre `min_range` y el radio del detector, y el borde se pinta en los dos radios; igual en la vista previa. Cada torreta escucha `Settings.changed` y se redibuja, así que el rango aparece o desaparece al cambiar la opción en plena partida. Además, con el ratón sobre la torreta (`_process`, casilla de 16 px) también lo dibuja aunque la opción esté apagada, esté seleccionada o no. La selección en el mapa (`selected`, que pone `LevelState.sellable_turret`) no dibuja el alcance: pinta un contorno ámbar `#ecb23c` de 1 px pegado por fuera a la silueta opaca de la base y el cañón, sin antialias (nodo hijo `_selection_border`, `z_index` 1, por encima de los sprites; se recalcula al cambiar de giro o de frame desde las imágenes de las texturas, cacheadas, para seguir el giro y la animación del cañón), el mismo color que el `TurretButton` seleccionado.

### Combate determinista

El mismo setup da siempre el mismo resultado, sin importar los fps, la velocidad, la espera antes de lanzar la oleada ni el orden en que se construyó.

- Todo lo que decide el combate (moverse, apuntar, disparar, chocar, frenar, apagar) va en `_physics_process`, en pasos de 1/60 s de juego a cualquier velocidad (`GameSpeed`, ver [niveles.md](niveles.md) › "Pasos fijos"). Nada de eso puede salir de `_process`, un `Timer`, un `Tween` normal (sí con `TWEEN_PROCESS_PHYSICS`) ni un frame de animación: las animaciones solo se ven.
- Las torretas empiezan cada oleada en el mismo estado. `start_wave()` (al lanzarla) enciende las apagadas por un EMP y llena y coloca las órbitas (`Orbit.align()`); `get_ready()` (al salir la primera nave) las deja listas, frías y con los tubos parados. Los llama `Level`, que también quita las balas perdidas de la oleada anterior.
- Los empates se deciden por orden de salida (`Enemy.spawned_before`) y las torretas cuelgan de `BuildManager` ordenadas por casilla (`_add_turret`).
- Naves, balas, cañones y cargas en órbita se dibujan interpolados entre pasos (`physics_interpolation_mode`); el resto del juego no (`Settings` lo apaga en la raíz). Al colocar o teletransportar uno, `reset_physics_interpolation()`.
- Lo comprueba `scenes/tests/DeterminismTest.tscn` (`godot --headless res://scenes/tests/DeterminismTest.tscn`): juega varios setups con distintos fps, velocidades, esperas y orden, y sale con 1 si algo cambia. Pasarla tras tocar el combate.

### Objetivo

- `enemies_in_range` se mantiene con las señales `area_entered` y `area_exited` del detector.
- `_get_target()` conserva el objetivo mientras siga vivo y dentro del rango. Si no, elige el enemigo al que menos le falta para llegar a la estación (`Enemy.get_remaining_distance()`), aunque esté en otro camino; a igual distancia, el que salió antes.
- Con `TurretData.min_range` > 0 el rango es un anillo: `_is_too_close()` descarta como objetivo a los enemigos a menos de `min_range` del centro.

### Apuntado

En cada paso el cañón gira hacia el objetivo a `turn_speed` grados/s, un único valor para todas las torretas con cañón (300 °/s): `TurretAim` (`scripts/resources/TurretAim.gd`, recurso `resources/turret_aim.tres`; `Turret.AIM`). No es un stat de cada torreta: se edita en el panel de balanceo, pestaña Torretas, en la fila de arriba. Sin objetivo se queda donde está. Se considera alineado dentro de 12° (`AIM_TOLERANCE`).

No gira siempre por el camino más corto: elige el sentido (horario o antihorario) con el que alcanza antes al enemigo. Calcula la velocidad angular del enemigo alrededor de la torreta (`Enemy.get_move_velocity()`: tangente del camino por velocidad y ralentización) y, para cada sentido, tiempo = ángulo a recorrer / (velocidad de giro ∓ velocidad angular del enemigo). Un sentido en el que el enemigo escapa más rápido de lo que gira el cañón se descarta; si ninguno lo alcanza, gira hacia donde va el enemigo. El sentido elegido se mantiene mientras el objetivo sea el mismo, salvo que el contrario tarde menos del 70 % (`TURN_SWITCH_RATIO`). Ya alineado (dentro de `AIM_TOLERANCE`) sigue al enemigo por el camino corto.

### Disparo

Al cumplirse el cooldown la torreta queda lista y espera así lo que haga falta (el Rail va aparte, ver "Haz"). Dispara en cuanto tiene objetivo, el cañón está alineado y los tubos, si los lleva, girando; entonces el cooldown vuelve a empezar. Lo que el cooldown se pasa de 0 dentro del paso se descuenta del siguiente, así que la cadencia media es exacta.

Las de onda, rayo y órbita (y el Minero) empiezan su animación (`_start_strike`) y el ataque sale a los `_strike_delay` s, lo que tarda en llegar a `fire_frame` (`_strike`).

### Sobrecalentamiento

Opcional, solo torretas de bala (Ametralladora y sus mejoras). Lo activa `TurretData.overheat_shots > 0`; sin configurar no cambia nada.

- `Turret._heat` va de 0 a 1 y sube `1 / overheat_shots` en cada disparo. El siguiente cooldown es `lerp(attack_cooldown, overheat_min_cooldown, t²)` con `t = min(balas / warmup_shots, 1)` (`balas = _heat × overheat_shots`): empieza lento, acelera, y tras `warmup_shots` disparos seguidos dispara a tope hasta sobrecalentarse. `warmup_shots` no puede pasar de `overheat_shots` (con 0 o de más se usa `overheat_shots`); subir `overheat_shots` no retrasa la llegada, solo alarga el tramo a tope. Tras enfriarse un poco sin objetivo, el calor parcial sigue contando como balas.
- Al llegar a 1 se sobrecalienta: no apunta ni dispara durante `overheat_time` s (la Parada). Luego `_heat` vuelve a 0 y dispara a la cadencia base.
- Sin objetivo se enfría poco a poco: pierde todo el calor en `overheat_cool_time` s.
- **Calor a la vista** ("al rojo vivo"), solo visual, con dos nodos que `Turret._show_heat()` crea con el primer calor y alimenta en cada paso con `_heat` y el avance de la Parada (de 0 a 1, o -1 si no está parada). La duración sale de `overheat_time`, así que sigue al panel de balanceo. La base y el resto del cañón no se tiñen.
  - `HotCannon` (`scripts/entities/HotCannon.gd`, hijo del cañón, encima de `UnlitCannon`, con el material del cañón: gira con el shader de giro limpio): si el `SpriteFrames` del cañón trae la animación `neck` (los frames apagados con solo el cuello, de su generador), pone el cuello al rojo fila a fila. Temperatura a la altura `d` (0 en la punta, 1 junto a la campana): disparando, `1,75 × calor − 0,12 − 1,05 × d` (el rojo baja desde la punta según se calienta); en la Parada, al máximo y se enfría primero junto a la campana, hasta apagarse del todo al acabar. En 24 pasos por fila. Cada tono del metal pasa por tres colores (rojo oscuro, naranja y amarillo casi blanco; ver `METAL_STOPS`), los aros de pintura algo menos (×0,8), y las rendijas entre tubos y las bocas al rojo oscuro. Al sobrecalentarse, un destello blanco de 0,12 s. Además da luz naranja (sin cambiar el brillo) a las piezas a menos de 3 px del cuello y pinta un halo `#ff6420` de 3 px pegado a él por fuera. Pinta una imagen nueva solo cuando cambia algo (frame, luz encendida, temperaturas) y duerme sin calor.
  - `HeatGlow` (`scripts/entities/HeatGlow.gd`, hijo de la torreta, no del cañón): dos hilos de humo gris que salen de las bocas de los tubos (`HotCannon.mouth_spread()`) en la dirección del cañón, con vaivén, y se pintan sin girar en la rejilla de píxeles del juego como una sola nube de discos (sombra, cuerpo y luz arriba a la izquierda). Disparando humea solo por encima del 70 % de calor; en la Parada sale a tope y se aclara en la segunda mitad, y deja de salir al 88 %. Duerme sin humo.
- Con el EMP todo esto se congela (no se enfría ni cuenta la parada; el humo se queda quieto).
- Valores: Ametralladora 0,35 → 0,05 s, 100 disparos (calentamiento 25), parada 2,5 s; Ametralladora II 0,3 → 0,04 s, 125 disparos (calentamiento 25), parada 2 s; Ametralladora III 0,25 → 0,03 s, 150 disparos (calentamiento 25), parada 1,5 s. Las tres se enfrían en 5 s.

### Tubos rotativos

Opcional, solo torretas de bala (Ametralladora y sus mejoras). Lo activa `TurretData.spin_up_time > 0`; el cañón tiene, en vez de `fire_0`/`fire_1`, una animación `spin` en bucle (4 frames a 12 FPS) que se reproduce siempre y cuya velocidad (`speed_scale`) lleva `Turret._update_spin`.

- `Turret._spin` va de 0 (parados) a 1 (listos). Con objetivo y sin sobrecalentar sube en `spin_up_time` s (Ametralladora 0,35, II 0,3, III 0,25); si no, baja en `SPIN_DOWN_TIME` (0,6 s).
- Hasta que `_spin` llega a 1 no dispara: se queda lista y la bala sale en cuanto los tubos están a tope y el cañón alineado. Así los tubos empiezan a girar un momento antes del primer disparo.
- La velocidad de la animación es `_spin × attack_cooldown / cooldown actual` (con sobrecalentamiento, el de `_heat_cooldown`), con tope `SPIN_MAX_SCALE` (5, unos 60 FPS): gira más deprisa cuanto más rápido dispara, y frena al enfriarse o quedarse sin objetivo. Al pararse sigue, como mínimo a `SPIN_SETTLE_SCALE` (0,4), hasta el primer frame, el único con los tubos simétricos: así el reposo es siempre el mismo.
- Sobrecalentada frena hasta pararse y, al volver, tiene que arrancar otra vez. Un EMP los para en seco (`_spin = 0`).
- **Luz apagada en reposo** (en los tres niveles de la Minigun): si el `SpriteFrames` del cañón trae la animación `off` (los frames de `spin` con la luz apagada), `Turret` le cuelga un `UnlitCannon` (`scripts/entities/UnlitCannon.gd`), que la pinta encima siguiendo su frame, con opacidad `1 - _spin`: apagada del todo con los tubos parados, sobrecalentada o con un EMP, y encendida al disparar. Usa el material y el tinte del cañón, así que los efectos (holograma, escaneo) lo tratan igual. Es solo visual. Fuera del mapa (tienda, ficha, vistas previas) se ve igual de apagada: su `default` es el primer frame de `off`.

### Apagada por EMP

`Turret.disable(seconds)` (lo llama la explosión EMP de la Payload al morir, ver [enemigos.md](enemigos.md)). Todas las torretas están en el grupo `turrets`.

- `disabled = true`: no apunta, el cooldown se para (conserva lo que le quedaba) y el haz continuo (`FocusBeam`) se corta. Si el cañón estaba cargando o disparando vuelve a `default`, y el frame de disparo de onda, cadena o haz no se lanza.
- Base y cañón se tiñen de azul muy oscuro (`DISABLED_TINT`) y el cañón se queda quieto (`speed_scale` 0).
- Mientras dura, `EmpSparks` (`scripts/entities/EmpSparks.gd`) pinta en píxeles sin antialiasing 4 zigzags de chispas en `#2a6ae6`, `#78bcff` y `#e6f6ff` (de 4 a 7 px, bajando) que cambian de sitio cada frame, centrados en la torreta: cada zigzag empieza más arriba cuanto más largo. Sin icono encima (se quitó el rayo tachado).
- A los `seconds` segundos (`_disable_left`), o antes si se lanza una oleada, vuelve a funcionar con un destello blanco de 0,3 s en base y cañón. Otro pulso mientras está apagada renueva la duración, no se acumula.

### Sonido

`Turret` crea un `AudioStreamPlayer2D` (bus `SFX`, polifonía 2) con `TurretData.shoot_sound`. Suena en cada disparo: al lanzar la bala, y en el `fire_frame` de la onda, la cadena y el haz (así el sonido va con el efecto, no con la carga). En el haz continuo (`FocusBeam`) suena mientras el haz está activo: se repite si el audio acaba antes y se corta al soltar. `BulletData.hit_sound` (opcional, solo el Lanzacohetes y su fusión) suena al impactar, en un reproductor aparte porque la bala se libera.

**Corte del disparo:** cuando la torreta se queda sin objetivo (las de onda y rayo, cuando están listas) o la apaga un EMP, el disparo que siga sonando baja `volume_db` a -40 dB en 0,12 s (`Tween`) y se para. Un disparo nuevo cancela el fundido y devuelve `volume_db` a 0. El Rail (haz) no se corta, para que su disparo no se apague justo al matar al objetivo; el haz continuo lo gestiona `FocusBeam`.

**Carga:** `TurretData.charge_sound` (opcional) crea un segundo reproductor (bus `SFX`). Suena al empezar `fire_0` (las estáticas) o al cargar (el haz) y se para en el `fire_frame`, cuando sale el disparo, o al apagarla un EMP. Lo llevan el Rail y la Tesla con sus fusiones (`RailgunCharging`, `CharginTurret`). La Cryo no, porque `IceCharging` dura 9,6 s. Los sonidos son más largos que la carga (Rail: 1,6 s de 4,1 s; Tesla: 0,19 s de 1,16 s), así que se oye solo su inicio.

Las torretas de onda y de cadena no giran el cañón.

## Datos

`TurretData` (`scripts/resources/TurretData.gd`): `name`, `cost`, `attack_cooldown`, `icon`, `sprite_frames`, `attack_range`, `muzzle_flash`, `muzzle_offset`, `muzzle_offsets` (opcional: una boca por cañón, en orden de disparo), `cannon`, y uno de estos campos, que decide el tipo de ataque: `bullet_data`, `pulse`, `chain`, `beam`, `focus_beam`, `orbit`. `min_range`: radio mínimo opcional; con más de 0 el alcance es un anillo entre él y `attack_range` (ver Objetivo). `overheat_shots`, `warmup_shots`, `overheat_min_cooldown`, `overheat_time`, `overheat_cool_time`: sobrecalentamiento opcional (ver Disparo). `spin_up_time`: tubos rotativos opcionales (ver Tubos rotativos). `salvo_count`, `salvo_delay`: salva opcional (ver Tipos de ataque › Bala). `shoot_sound`: sonido del disparo. `amp_effect`: lo que gana dentro del aura de un Amplificador; `amplifier_level`: mayor que 0 en los Amplificadores (ver "Amplificador"). `money_amount`: mayor que 0 en los Mineros, el dinero que dan cada `attack_cooldown` s (ver "Minero"). `fusion`: el `TurretData` del nivel siguiente al mejorarla (null en el último nivel que tenga). Además `description`, una frase corta opcional que sale al final de la ficha (ver [ui.md](ui.md)); las 8 torretas que atacan la tienen. La ficha pinta todas las torretas en cian `#40e0f0` (`TurretData.ACCENT_COLOR`, ver [ui.md](ui.md)).

`cost` solo se guarda en el `.tres` del nivel 1. Al cargarse, cada `TurretData` pone el de su `fusion` a `cost × UPGRADE_COST_FACTOR` (2), así que los `_fusion` y `_level3` no llevan `cost`. El panel de balanceo hace la misma cuenta (`levelCost()` en `tools/balance/turrets.js`) y solo deja editar el coste del nivel 1.

Funciones para la ficha:

- `get_stats() -> Array[StatEntry]`: en el Amplificador solo COSTE y AURA (radio de `attack_range`). En el Minero, COSTE, GANANCIA (`money_amount`, icono `reward`) e INTERVALO (`attack_cooldown`). En las demás, filas comunes (COSTE con `€`, ALCANCE = radio del `CircleShape2D` de `attack_range` (con `min_range`, "mínimo-máximo", p. ej. `76-100`), CADENCIA = `attack_cooldown` en segundos salvo en el haz continuo; con salva, SALVA (`salvo_count`); con sobrecalentamiento, además CAD. MÁX, AGUANTE (disparos) y PARADA) seguidas de las del ataque. Los nombres de fila son cortos y en mayúsculas (9 caracteres como mucho, ver `StatEntry` en [ui.md](ui.md)).
- `get_attack() -> Resource`: el `*Data` de ataque que tenga (o null).
- `get_attack_label()`: "BALA", "ONDA", "CADENA", "HAZ", "HAZ CONT.", "ÓRBITA" o "APOYO" (Amplificador, `is_amplifier()`, y Minero, `is_miner()`).
- Cada `*Data` de ataque tiene su `get_stats()`:

| Clase | Filas |
|---|---|
| `BulletData` | DAÑO, VEL. BALA, y PERFORA (`pierce`) y ÁREA (`splash_radius`) solo si son > 0; con `slow_duration` > 0, FRENADO (`-90%` con `slow_factor` 0,1) y DURACIÓN |
| `PulseData` | DAÑO, FRENADO (`-45%` con `slow_factor` 0,55), DURACIÓN (de la ralentización) |
| `ChainData` | DAÑO, OBJETIVOS (`max_targets`), SALTO (`jump_range`) |
| `BeamData` | DAÑO, PERFORA ("TODOS") |
| `OrbitData` | DAÑO, CARGAS (`orbs_per_ring`, con varios anillos «`ring_count` × `orbs_per_ring`»), GIRO (`orbit_speed`, en °/s) |
| `FocusBeamData` | DPS (`35/70` si cabe en `StatEntry.MAX_VALUE_CHARS`, 7 caracteres; si no, una fila por nivel: DPS N1 `35`, DPS N2 `70`, DPS N3 `140`), T. NIVEL |

Los valores usan `UiFormat.abbreviate`, `UiFormat.number` y `UiFormat.seconds`. Un stat nuevo es una entrada más en el `get_stats()` que toque; la ficha no cambia.

Recursos en `resources/turret_data/`:

| Archivo | Nombre | Coste | Cooldown (s) | Rango (px) | Giro (°/s) | Ataque |
|---|---|---|---|---|---|---|
| `turret` | Cañón de plasma | 100 | 0,25 | 60 | 300 | Bala: 5 de daño, 300 px/s |
| `minigun` | Ametralladora | 200 | 0,35 | 85 | 300 | Bala trazadora: 5 de daño, 400 px/s. Sobrecalentamiento: 0,35 → 0,05 s, 100 disparos (a tope desde el 25), parada de 2,5 s. Sonido provisional: `Turret/DobleLaserShoot.wav` |
| `cryo` | Cryo | 250 | 2,0 | 64 | no gira | Onda: 6 de daño, velocidad al 55 % durante 3,5 s |
| `rocket_launcher` | Lanzacohetes | 250 | 1,5 | 100 | 300 | Cohete: 35 de daño y explota en área de 25 px, 300 px/s |
| `tesla` | Tesla | 350 | 1,3 | 110 | no gira | Cadena: 30 de daño, 3 enemigos, saltos de 64 px |
| `rail` | Rail | 500 | 2,5 | 150 | 300 | Haz: 200 de daño a toda la línea (no mata una Ram de un disparo), 1000 px de largo (cruza la pantalla entera) |
| `disintegrator` | Disintegrator | 450 | no se usa | 112 | 300 | Haz continuo: 35, 70 y 140 de daño/s |
| `orbiter` | Orbitador | 350 | 1,6 | 88 (un anillo redondo) | no gira | Órbita: cargas de 50 de daño a un solo enemigo, 4 en su anillo, a 90°/s. Mejora: Cinturón (`orbiter_fusion`, 700): 1,0 s, 85 de daño, alcance 96, 2 anillos × 3 cargas, a 110°/s. Sin sonido |
| `amplifier` | Amplificador | 400 | no se usa | aura 100 | no gira | Ninguno: amplifica a las torretas de alrededor |
| `miner` | Minero | 300 | 5,0 (intervalo) | no tiene | no gira | Ninguno: +10€ cada 5 s de oleada |

Balance de costes: de 100 € la torreta base (Cañón de plasma) a 500 € la más cara (Rail); las demás entre 200 y 400 salvo el Disintegrator (450). Los costes siguen el orden de desbloqueo antiguo (Cañón de plasma, Minigun, Cryo, Lanzacohetes, Minero, Tesla, Orbitador, Amplificador, Disintegrator y Rail: 100, 200, 250, 300, 300, 350, 350, 400, 450 y 500 €), no el actual de `GameData.turret_order` y cada mejora cuesta el doble que el nivel anterior (nivel 2: 2 × la base, nivel 3: 4 × la base; una de nivel 3 suma 7 × la base invertido). Las torretas destacan por su mecánica, no por tener más números que las anteriores. El DPS contra un único enemigo **no** se fija en un rango: se reparte según lo fácil que sea que la torreta golpee a varios a la vez.

- **El DPS a un objetivo baja con el área.** Una torreta que pega a varios a la vez tiene que hacer poco daño a cada uno, y se aprovecha más cuanto más junto va el enemigo (las oleadas del final sacan 30-58 naves por varios caminos). La referencia es el Cañón de plasma (0,20 DPS/€ a un objetivo, sin área). Con área pequeña y fiable (Lanzacohetes, Tesla, Orbitador) el DPS/€ a un objetivo ronda 0,04-0,09 y el efectivo con el nº de objetivos habituales queda en 0,15-0,20; con área enorme (Cryo) cae a 0,01 a un objetivo y 0,07 efectivo, porque ahí lo que se paga es el frenado y el pico de 20 enemigos de un pulso, no el daño. Igualar el DPS a un objetivo haría de la Cryo la mejor torreta del juego.
- **El DPS solo no vale.** Se mira además la utilidad (la Cryo da +82 % de tiempo en alcance a todas las torretas que cubren la zona, pero no se acumula: con una por zona basta; el Orbitador pega a los camuflados; la Tesla no falla y alcanza a los camuflados al saltar; el Amplificador y el Minero no atacan), la situacionalidad (Minigun: el DPS depende de la rampa y la parada; Disintegrator: depende del tiempo sobre el mismo enemigo), el alcance y el posicionamiento.
- **Situacionales.** La Ametralladora parte de 14 DPS y solo llega a su pico (100 DPS) tras unos 9 s seguidos con objetivo, durante 1,25 s, antes de parar 2,5 s: su DPS medio de ciclo (39) es lo que se compara, no el pico. El Disintegrator hace 35 contra lo que muere rápido y 140 contra un enemigo duro que no suelta, así que se compara con la media de 6 s sobre el mismo enemigo (96). El Orbitador guarda 4 cargas entre oleadas (ráfaga de 200 de daño base), pero su ritmo sostenido son 0,6 cargas/s.
- **El Rail sí tiene mucho DPS** (80 a un objetivo y 160 efectivo, 0,32 DPS/€, bastante más que las demás): cuesta lo más, tarda 2,5 s entre disparos y su haz solo aprovecha varios enemigos si están alineados, así que exige colocarlo bien; contra naves pequeñas el daño sobrante se pierde (200 contra un Dart de 25 de vida), y se luce contra lo duro (Acorazado, Ariete, Nodriza). El Rail Gauss multiplica eso.
- **Lo que justifica la cara es la casilla.** Los huecos son limitados (17-30 por nivel, ver `resources/map_data/`): en niveles avanzados se prefiere la cara porque saca más de una casilla (DPS por casilla de 20 en el Cañón de plasma a 234-350 en el Aniquilador y el Rail Gauss) y suma alcance, área o perforación, no porque las baratas sean malas por euro.
- **Cañón de plasma:** básico pero digno. Alcance de 60 px (el menor), 5 de daño y sin área; su mejora llega a 72 px. Rinde 20 DPS por 100 € (3 Cañones de plasma ≈ 1 Lanzacohetes a 300 € contra grupos, y mejor contra un único enemigo duro), pero ocupa tres casillas y necesita estar pegado al camino. Sirve para aprender; con pocas casillas ya no tiene argumentos.
- **Minero:** da +10 € cada 5 s con oleada en curso. Cuesta 300 €, así que se paga en unos 150 s de oleada: el retorno no depende del precio del resto de torretas. No es una torreta de combate, pero ocupa casilla: el coste de ponerlo es lo que se deja de defender.
- **Amplificador (400 €):** con 2-4 torretas en su aura de 100 px suma entre +25 % y +50 % a cada una (Tesla +2 objetivos, Lanzacohetes +50 % de área, Minigun llega antes a su cadencia máxima, Cryo +20 % de frenado): sale a cuenta con 3 torretas de 60-100 DPS dentro. Excepciones conocidas: en el Rail `CHARGE` solo adelanta el disparo, no sube su cadencia (el cooldown va aparte), y el frenado de la Cryo ventisca ya está en el mínimo (`MIN_SLOW_FACTOR` 0,25).

Los efectos del Amplificador (`amp_effect`) no cambian: multiplican lo que ya hace cada torreta, así que mantienen la proporción entre ellas.

DPS efectivo = DPS a un objetivo × objetivos que se estiman golpeados por disparo en una oleada normal de los niveles 6-9 (naves a 20-30 px unas de otras, de 1 a 8 caminos). La Minigun usa la media de un ciclo completo (rampa + parada), el Disintegrator la de los 6 primeros segundos sobre el mismo enemigo, y el Orbitador el ritmo al que genera cargas. DPS/€ divide por lo invertido (base + mejora). DPS/casilla = DPS efectivo, porque todas ocupan una. Valores de ahora, con los de antes entre paréntesis:

| Torreta | Invertido (€) | Objetivos | DPS a 1 objetivo | DPS efectivo = por casilla | DPS/€ (1 obj.) | DPS/€ (efectivo) |
|---|---|---|---|---|---|---|
| Cañón de plasma | 100 (100) | 1 | 20 (20) | 20 (20) | 0,20 (0,20) | 0,20 (0,20) |
| Cañón doble | 300 (300) | 1 | 53 (47) | 53 (47) | 0,18 (0,16) | 0,18 (0,16) |
| Lanza dorada | 700 (700) | 1 | 58 (50) | 58 (50) | 0,08 (0,07) | 0,08 (0,07) |
| Ametralladora | 200 (200) | 1 | 39 (35), pico 100 | 39 (35) | 0,20 (0,18) | 0,20 (0,18) |
| Ametralladora II | 600 (600) | 1 | 55 (91), pico 125 | 55 (91) | 0,09 (0,15) | 0,09 (0,15) |
| Cryo | 250 (250) | 6 | 3 (2) | 18 (15) + frena 45 % | 0,012 (0,010) | 0,07 (0,06) |
| Cryo ventisca | 750 (750) | 9 | 6 (4) | 54 (36) + frena 65 % | 0,008 (0,005) | 0,07 (0,05) |
| Doble remolino | 1750 (1750) | 12 | 10 (8) | 120 (90) + frena 70 % | 0,006 (0,004) | 0,07 (0,05) |
| Lanzacohetes | 200 (300) | 2,2 | 23 (27) | 51 (59) | 0,12 (0,09) | 0,26 (0,20) |
| Lanzamisiles | 600 (900) | 2,8 | 67 (52) + frena | 187 (147) + frena | 0,11 (0,06) | 0,31 (0,16) |
| Tesla | 350 (400) | 2,6 | 23 (23) | 60 (60) | 0,07 (0,06) | 0,17 (0,15) |
| Tormenta | 1050 (1200) | 4,5 | 38 (35) | 173 (156) | 0,04 (0,03) | 0,16 (0,13) |
| Orbitador | 350 (450) | 1,7 | 31 (25) | 53 (42) | 0,09 (0,06) | 0,15 (0,09) |
| Cinturón | 1050 (1350) | 2 | 85 (60) | 170 (120) | 0,08 (0,04) | 0,16 (0,09) |
| Disintegrator | 450 (650) | 1 | 35 → 96 → 140 (40 → 110 → 160) | 96 (110) | 0,21 (0,17) | 0,21 (0,17) |
| Aniquilador | 1350 (1950) | 1 | 60 → 234 → 280 (70 → 268 → 320) | 234 (268) | 0,17 (0,14) | 0,17 (0,14) |
| Rail | 500 (750) | 2 | 80 (40) | 160 (80) | 0,16 (0,05) | 0,32 (0,11) |
| Rail Gauss | 1500 (2250) | 2,5 | 120 (89) | 300 (222) | 0,08 (0,04) | 0,20 (0,10) |

En el Disintegrator y el Aniquilador, las tres cifras son el nivel 1 del haz (lo que hace contra lo que muere deprisa), la media de 6 s sobre el mismo enemigo y el nivel 3.

## Amplificador

Torreta de apoyo (`amplifier.tres`, desde el nivel 8). De momento solo tiene un nivel: el código acepta `amplifier_level` 2 (el "mayor") y 3, pero ninguna torreta los usa. Su `TurretData` no tiene ataque y lleva `amplifier_level` 1. `Turret._ready` la deja sin apuntar, sin sonido y con el emisor (`cannon`, animación `default` en bucle) siempre animado; el EMP la apaga igual que a las demás.

- **Aura**: círculo de `attack_range` (100 px, `collision_shapes/amplifier.tres`, igual en el mayor) alrededor del Amplificador. Una torreta está amplificada si su centro cae dentro del aura de un Amplificador encendido. Varios no se suman: cuenta el de más nivel. Lo calcula `Grid._update_amplification()`, que llama a `Turret.set_amplification(nivel)` en todas las torretas; se pide (`_queue_amplification`, una vez por frame como mucho) al registrar una torreta, al salir una del árbol (vender, mejorar) y cuando un Amplificador emite `Turret.power_changed` (se apaga por un EMP o vuelve). Las casillas de torreta de los mapas están separadas al menos 3 casillas y a distancias variadas, así que el aura no se mide en casillas.
- **Efecto**: cada torreta que ataca tiene en `TurretData.amp_effect` un `AmpEffect` (`scripts/resources/AmpEffect.gd`, recursos en `resources/amp_effects/`) con `kind`, `normal` (Amplificador) y `major` (Amplificador mayor); con el de nivel 3 vale `major` + (`major` − `normal`) / 2 (`AmpEffect.get_value`). Las fusionadas usan el de su base. `Turret.amp_value(kind, fallback)` da el valor si está amplificada y su efecto es de ese tipo; si no, `fallback`. **Toda torreta nueva que ataque necesita su efecto.**

| Torreta | `kind` | Normal / mayor | Dónde se aplica |
|---|---|---|---|
| Cañón de plasma | `RANGE` | +25 % / +40 % de alcance | `Turret._update_range`: el detector usa un círculo propio más grande (la forma de `data` es compartida) |
| Lanzacohetes | `SPLASH` | +50 % / +80 % de área | `Bullet`: radio de la explosión, que se genera a ese radio (ver "Bala") |
| Ametralladora | `HEAT` | ×2 / ×3 | `Turret._heat_cooldown`: `warmup_shots` se divide; llega a la cadencia máxima en 13 / 8 disparos (los tres niveles tienen `warmup_shots` 25) |
| Cryo | `SLOW` | +20 % / +30 % de frenado | `Pulse._slow_factor`: velocidad × (1 − valor), sin bajar de `AmpEffect.MIN_SLOW_FACTOR` (0,25) |
| Tesla | `TARGETS` | +2 / +3 objetivos | `Chain.spawn` |
| Rail | `CHARGE` | ×2 / ×3 | `Turret._update_beam`: se carga (y se descarga) así de rápido |
| Disintegrator | `LEVEL_TIME` | ×2 / ×3 | `FocusBeam`: `level_time` se divide |
| Orbitador | `ORBIT_SPEED` | ×1,5 / ×2 | `Orbit`: las cargas giran más rápido |

- **Visual**: `AmpAura` (`scripts/entities/AmpAura.gd`, hijo del Amplificador, detrás de sus sprites, como la onda de la Cryo) suelta una onda cada 2,5 s (la primera a los 0,4 s): un anillo de 1 px sin antialias que crece en 1,1 s desde el borde del emisor (10 px) hasta el radio del aura, frenando al final, con el frente en `#ffe082` y dos ecos 2 y 4 px por dentro en `#ecb23c` y `#96641e`, y se apaga al llegar. La del Amplificador mayor (`amplifier_level` 2) se nota más fuerte: el frente lleva por fuera otro anillo casi blanco `#fff8e6` (2 px en total), 16 marcas cortas en `#ffe082` 3 px por fuera que giran 45° mientras crece, y sale un segundo golpe igual 0,22 s después, más tenue (55 %), como el latido de un altavoz; solo la primera onda hace brillar las torretas. Al pasar por una torreta amplificada le lanza `Turret.flash_amp`, una versión ligera y en ámbar del escaneo de construir (`resources/shaders/amp_scan.gdshader`, 0,45 s): la torreta sigue sólida, una línea ámbar casi blanca sube por filas de píxeles con 3 filas de estela (la última punteada) y el contorno del sprite brilla en ámbar y se apaga en 3 pasos. No pisa la animación de construir, y construir o mejorar la corta. Con el Amplificador apagado por un EMP no salen ondas. El alcance fijo (relleno casi transparente y borde `#ecb23c`, `AmpAura.draw_circle_aura`) solo se pinta donde las demás torretas pintan el suyo: al pasar el ratón, con la torreta seleccionada, con la opción de mostrar alcances y en la vista previa de `BuildManager`.
- **Ficha**: la de una torreta amplificada añade una fila con lo que gana (`AmpEffect.get_stat`, icono `amp.png`: ALCANCE, ÁREA, ACELERA, FRENADO, OBJETIVOS, CARGA o SUBE NIV. o GIRO). `Turret.amplification_changed` la rehace si cambia el aura con la ficha abierta (ver [ui.md](ui.md)).

## Minero

Torreta de apoyo que da dinero (`miner.tres`, desde el nivel 5). De momento solo tiene un nivel. Su `TurretData` no tiene ataque ni alcance y lleva `money_amount` 10 y `attack_cooldown` 5 s. Sirve para invertir pronto: se paga sola en unos 150 s de oleada.

- **Cuándo genera**: solo con una oleada en curso. `LevelState.wave_in_progress` se pone a true con `Spawner.wave_started` y a false con `Spawner.wave_cleared` (lo hace `Level`). El cooldown solo corre con oleada y encendida (`Turret._update_miner`); entre oleadas conserva lo que le quedaba.
- **Animación**: el cañón (`miner_cannon.tres`) anima `default` en bucle (4 frames a 6 fps: la broca gira dentro del pozo y saltan esquirlas de roca). La vuelta de `default` va un poco más rápida o más lenta para acabar justo al cumplirse el cooldown, y entonces reproduce `generate` (7 frames a 10 fps, sin bucle): la punta se pone dorada y suelta chispas, sale una pepita del pozo que se parte en dos y cada mitad cae en una tolva, que brilla y queda un poco más llena. En el frame 4 (`MINE_PAYOUT_FRAME`, cuando caen las pepitas) da el dinero con `LevelState.add_money` y saca el `+X€` con `FloatingText` sobre la torreta.
- **EMP**: la explosión de la Payload la apaga como a las demás: corta `generate` antes del cobro, pierde esa generación y el cooldown se queda en pausa hasta que vuelve.
- No se amplifica (no tiene `amp_effect`) y no pinta alcance.

## Tipos de ataque

### Bala

`scenes/entities/Bullet.tscn` + `scripts/entities/Bullet.gd` + `BulletData`.

- Sale de `muzzle_offset` girado con el cañón. Si `muzzle_offset.x` no es 0 (Cañón de plasma), los disparos alternan de lado. Con `muzzle_offsets` (lista de bocas: tres en el Cañón doble y cuatro en la Lanza dorada) sale por cada una en orden, en bucle.
- Persigue al objetivo: corrige la dirección en cada paso mientras el objetivo exista; si desaparece sigue recta.
- Daña al primer `Enemy` cuya área toque, sea o no el objetivo (si toca a varios a la vez, al que salió antes), deja la animación `impact_frames` y se libera.
- Se libera sola a los 5 s.
- Opcionales de `BulletData`: `trail_frames` (estela pegada a la cola, hija del sprite), `smoke_frames` (deja una bocanada `Effect` cada 6 px, 14 px por detrás, que se queda en el camino) y `slow_factor`/`slow_duration` (frena con `Enemy.slow()` a cada enemigo que daña, antes del daño; como cualquier `slow()`, sustituye a la ralentización que tuviera).
- Salva (`TurretData.salvo_count` > 1; ahora no la usa ninguna torreta): cada disparo saca la primera bala y, cada `salvo_delay` s, las demás por el otro lado (`_update_salvo`), sin frenar (`Bullet.slows` = false). Si el objetivo se pierde a media salva, las que faltan no salen, pero cuentan para que la siguiente salva empiece por el mismo cañón. Con un EMP la salva y la animación de recarga se congelan con el cooldown en vez de volver a `default`.
- Explosión generada (`BulletData.explosion`, un `ExplosionStyle`, con `splash_radius` > 0; la usan los tres niveles del Lanzacohetes): en vez de `impact_frames`, deja una explosión circular como la del meteorito con la onda justo en el radio del área (`splash_radius` × el aumento del Amplificador), en píxeles enteros y sin escalar. La genera `ExplosionCache` (`scripts/ExplosionCache.gd`): destello, bola de fuego con `lobes` lóbulos que se enfría hacia el humo morado, onda que acaba en el radio, `sparks` chispas y, con `inner_wave`, una segunda onda blanca por dentro; `frames` frames en 0,32 s (corta a propósito: la bola de fuego se forma en 0,1 s y se apaga enseguida, para que no se vean naves cruzando el fuego sin recibir daño). Cada estilo y radio se genera una vez y se guarda; `Level.setup()` llama a `ExplosionCache.warm_up()` con las torretas del nivel (y sus mejoras, con y sin Amplificador) para que no haya tirones en partida (en paralelo, en otros hilos, unos 0,45 s; desde la oficina se adelantan durante el salto al hiperespacio, ver [menu.md](menu.md)). Así el área se balancea solo en el `.tres`.
- El cañón reproduce `fire_0`, `fire_1`... alternando en cada disparo (solo cuenta las animaciones `fire_N`; los tubos rotativos no tienen y siguen con su `spin`).

### Onda

`scripts/entities/Pulse.gd` + `PulseData`. Torreta: Cryo.

- Al cumplirse el cooldown el cañón reproduce `fire_0`; la onda nace en el frame `fire_frame`.
- La onda es una animación centrada en la torreta. En cada frame su radio es `start_radius + growth * frame`; el daño sigue los mismos tiempos, pero en pasos de física.
- Cada enemigo del rango que queda entre el radio anterior y el actual recibe el daño y, si sobrevive, la ralentización.

### Cadena

`scripts/entities/Chain.gd` + `ChainData`. Torreta: Tesla.

- Igual que la onda, sale en el frame `fire_frame` de `fire_0`.
- Daña al objetivo y salta al enemigo más cercano al último alcanzado, dentro de `jump_range` y sin repetir, hasta `max_targets`.
- Dibuja un `Line2D` con textura que sigue a los enemigos durante `bolt_time` segundos.

### Haz

`scripts/entities/Beam.gd` + `BeamData`. Torreta: Rail.

- Lista (cooldown cumplido, o nada más construirse), carga en cuanto hay un enemigo a tiro, aunque el cañón aún esté girando (`Turret._update_beam`). La carga es un valor de 0 a 1 que elige el frame de `fire_0` (los anteriores a `fire_frame`). No se ve ninguna línea de puntería.
- Si el objetivo muere y hay otro, la carga sigue. Si se llena antes de que el cañón llegue al enemigo, se guarda (el cañón reproduce `hold` en bucle: el plasma sube por el canal) y dispara al alinearse (`_is_beam_aimed`: la nave dentro de la mitad central del haz).
- Sin enemigos a tiro se descarga al mismo ritmo, y si aparece otro sigue desde donde iba. Nunca dispara al aire.
- La cadencia cuenta la carga: entre disparos seguidos pasa `attack_cooldown`.
- Daña a todos los enemigos del grupo `enemies` que estén a menos de `half_width` de la línea y dentro de `length`.
- El haz se desvanece pasando por `beam_textures`, una cada `frame_time` segundos, con su arranque (`mouth_textures`) saliendo del canal. Mientras se ve, el cañón no gira, para que no se despegue de él.

### Haz continuo

`scripts/entities/FocusBeam.gd` + `FocusBeamData`. Torreta: Disintegrator.

- Es un nodo hijo de la torreta; no usa el cooldown.
- Mientras el cañón está alineado con el objetivo, le hace daño en cada paso.
- El nivel del haz es `tiempo sobre el mismo enemigo / level_time`, hasta el último nivel. Cambia el daño por segundo, las texturas del haz, el brillo de la boca, el impacto y cuánto se tiñe el enemigo.
- Al cambiar de objetivo el tiempo vuelve a 0. Si solo se pierde la alineación, el haz se corta pero el tiempo acumulado se conserva.
- Si el haz mata al enemigo deja la animación `death_frames`.

### Órbita

`scripts/entities/Orbit.gd` + `OrbitData`. Torreta: Orbitador (y sus mejoras, el Cinturón y el Cinturón III).

- No apunta ni elige objetivo. El emisor no gira (`_is_static`) y `default` está en bucle. En cada cooldown (`attack_cooldown`, la velocidad a la que salen las cargas), si queda sitio en algún anillo (`OrbitData.max_orbs()` = `ring_count` × `orbs_per_ring`), reproduce `fire_0` y en `fire_frame` (3) genera una; con todos llenos se queda lista y genera en cuanto choca una. Genera también sin enemigos; al lanzar una oleada saca de golpe las que falten y, antes de que salga la primera nave, las coloca repartidas por igual (`align()` y `settle()`).
- **Anillos.** Las cargas giran por `ring_count` anillos, elipses con el eje corto = `ring_ratio` × el largo, el primero inclinado `ring_tilt` grados y los demás repartidos a 180° ÷ `ring_count` (`OrbitData.ring_point()`). Orbitador: 1 anillo redondo. Cinturón: 2 elipses (0,45) cruzadas en X (45° y 135°), como sus giroscopios. Cinturón III: 3 elipses (0,4) tipo átomo (90°, 150° y 210°), como sus anillos. El alcance (radio de `attack_range`) es el del círculo que rodea todos los anillos: el eje largo de cada elipse mide eso, así que al subirlo (en los datos o con el Amplificador) se estiran todos. Orbitador 88 px, Cinturón 96 y Cinturón III 104 (cada uno con su `collision_shapes/`). Ya no usan `min_range`.
- **Reparto.** Cada carga nueva va al anillo con menos cargas y, con empate, al primero: con los anillos vacíos se reparten por turnos (una al primero, una al segundo, una al tercero, otra al primero...) y, cuando una choca, la siguiente rellena ese anillo. Dentro de su anillo se coloca en medio del hueco más grande entre las que ya giran.
- `Orbit` es un nodo hijo de la torreta (por encima de torretas y enemigos) y sus hijos son las cargas (`AnimatedSprite2D` con `orb_frames`). Todas avanzan a la vez `orbit_speed` °/s en el ángulo de su elipse. Cada carga nueva sale desde el borde del emisor (6 px) hasta su punto del anillo en `deploy_time` s, frenando al final.
- Ya en su anillo, choca con el primer enemigo vivo cuyo centro quede a menos de `hit_radius` (10 px), aunque esté camuflado (no apunta, choca). Mientras sale no choca.
- **Un solo objetivo.** Al chocar hace `damage` solo a ese enemigo, deja `impact_frames` sobre él (a escala 1, un chispazo de 16x16 como los impactos de bala) y la carga desaparece.
- **Rango visible.** Con el ratón encima, en la vista previa de colocar y con la opción de ver alcances, las torretas de órbita no pintan un círculo: pintan cada anillo como la franja en la que chocan sus cargas (`hit_radius` a cada lado), con el relleno y el borde cian de siempre (`OrbitData.draw_rings()`).
- **Panel de balanceo**: en la pestaña Torretas se editan el alcance, el cooldown, el daño, «Anillos» (`ring_count`), «Por anillo» (`orbs_per_ring`), «Vel. giro» (`orbit_speed`) y «Choque» (`hit_radius`).
- Con un EMP las cargas se quedan quietas y no chocan; al venderla o mejorarla, las cargas desaparecen con ella.

### Effect

`scripts/Effect.gd`: `Effect.spawn(parent, frames, pos, size)` crea un `AnimatedSprite2D` que reproduce una animación una vez y se libera. Lo usan todos los ataques para impactos y fogonazos.

Límite: `Effect` y `HealEffect` se apuntan al grupo `effects`; `Effect.has_room(tree)` comprueba que haya menos de `MAX_EFFECTS` (60) vivos, o `MAX_EFFECTS_LOW` (20) si el juego va por debajo de `LOW_FPS` (45 FPS): se ajusta solo, sin opción en el menú. Si no hay hueco, el efecto no se crea. `EmpSparks` (uno por torreta, no ráfagas) no cuenta.

## Comunicación con el resto

- `BuildManager` lee y gasta dinero en `LevelState` y consulta `Grid`.
- Las torretas llaman a `Enemy.take_damage`, `Enemy.slow`, `Enemy.flash` y `Enemy.effect_scale`.
- Balas, haces y cadenas se añaden como hijos del padre de la torreta (`BuildManager`).

## Dudas

- Una torreta colocada solo se puede mejorar (fusión) o vender; no hay más mejoras.
- El nombre de archivo `rocket_launcher` corresponde a la torreta que se llama "Lanzacohetes", y `turret` a "Cañón de plasma". La carpeta es `turret_data` y la clase `TurretData`.

## Animaciones de construir, fusionar y vender

`Turret.play_build()` (se llama tras añadirla al árbol, al colocar y al mejorar por igual): aplica a `sprite` y `cannon` un `ShaderMaterial` (`resources/shaders/hologram_build.gdshader`) y anima `progress` de 0 a 1 en 0,8 s (`BUILD_TIME`). Una línea de escaneo sube de abajo arriba por filas de píxeles del mundo (así base y cañón, que gira, comparten línea y no hay antialiasing); recorre la altura real del sprite (mitad del frame, 16 px) más `BUILD_TRAIL` filas de estela. La línea es un núcleo blanco, una fila cian `#40e0f0` y una estela punteada en 3 pasos sobre la torreta ya sólida. Por encima es un holograma: el relieve del sprite pasa a una rampa de 4 tonos de cian (se lee igual sobre torretas de cualquier color), borde brillante, scanlines que se desplazan, filas que se apagan y parpadeo general. Ese movimiento sale de `progress` (`build_time` y `clock_start`, distinto en cada torreta) y no de `TIME`, que sigue corriendo en pausa: al pausar, el holograma se queda quieto del todo. Respeta los tintes de EMP y calor (`modulate`): la parte sólida los conserva y el holograma se oscurece con ellos. La transparencia es de la torreta entera, como en la vista previa: mientras dura, el nodo `Body` (base y cañón) se pinta como un grupo de canvas (`Turret._set_canvas_group()`, que usa la estática `set_hologram_group(item, enabled)`: `RenderingServer.canvas_item_set_canvas_group_mode` en modo transparente, lo mismo que hace un `CanvasGroup`) y el shader escribe sin mezclar (`blend_disabled`, en premultiplicado), así que cada píxel es el de la capa de arriba (el cañón tapa la placa) y la transparencia se aplica al componer el grupo. Al acabar se quita el material y el modo grupo (con `queue_redraw()` de `Body`: si no, Godot deja un rectángulo blanco donde estaba el grupo). El grupo es `Body` y no la torreta porque Godot compone el grupo con el dibujo propio del nodo dueño: el rango que pinta `_draw()` de la torreta (ratón encima o «mostrar rango») tapaba el holograma y no se veía ni la torreta ni el rango hasta acabar. Así el rango queda fuera del grupo y debajo de los sprites, como siempre. Todo el que pinte ese material fuera de `Body` necesita su propio grupo (`is_hologram(material)` lo dice): el foco del tutorial y la copia que se encoge al vender, que lleva base y cañón en un nodo aparte de las chispas. Si se vuelve a llamar antes de acabar, el tween anterior (`_build_tween`) se corta.

Al mejorar, `BuildManager.upgrade_selected()` le pasa a la torreta nueva la rotación del cañón de la vieja si las dos giran el cañón (`Turret.aims_cannon()`: no las de onda, rayo u órbita, el Amplificador ni el Minero), así que el cañón no salta al empezar ni al acabar la mejora, y luego llama a `Turret.play_upgrade()`: si la fusionada tiene `TurretData.upgrade_frames`, en vez del holograma oculta base y cañón y reproduce esa animación (sin bucle); mientras dura no apunta ni dispara (`_transforming`). Al acabar la animación de mejora (la transformación o, sin `upgrade_frames`, los `BUILD_TIME` del holograma) `Turret._resume_attack()` reinicia el temporizador de ataque y atiende ya el disparo (`_on_attack_timeout()`), así que todas reaccionan a la vez en cuanto acaba; antes el temporizador seguía corriendo sin que se notara y la primera reacción esperaba al siguiente tick (hasta un cooldown más tarde: ~0,6 s el Lanzacohetes, ~1,2 s la Cryo, ~3,5 s el Rail). No se reinicia en el Amplificador, el Minero ni el haz continuo (Disintegrator), ni si ya disparó durante el holograma. La escena `scenes/tests/UpgradeDelayTest.tscn` (script `scripts/tools/UpgradeDelayTest.gd`) mide ese retardo en las dos mejoras de cada familia con una nave quieta a tiro (`godot --headless --path . res://scenes/tests/UpgradeDelayTest.tscn`) e imprime la tabla. Si el `SpriteFrames` trae las animaciones `base` y `cannon` (las de las familias del Cañón y del Lanzacohetes), van en dos `AnimatedSprite2D` hijos: la del cañón (todo lo que va sobre la base, con las chispas y el vapor) gira con la rotación del cañón y lleva su material de giro limpio, y la de la base no gira; los generadores ponen en la misma hoja los frames de la base y detrás los del cañón, y juntas dan los mismos frames que la animación de una capa. Si solo trae `default` (las de la Tesla, que no gira el cañón), va en un solo sprite. Sin `upgrade_frames` hace `play_build()`, con el cañón ya girado. La tienen el Rail Gauss (`rail_fusion_transform.tres`, dos capas, generada con `scripts/tools/make_rail.py`; pasos en [art.md](art.md)), el Lanzamisiles, el Lanzamisiles II, el Cañón doble y la Lanza dorada (niveles 2 y 3 del Cañón de plasma), la Lámpara de plasma (nivel 3 de la Tesla), el Doble remolino (nivel 3 de la Cryo) y el Cinturón y el Cinturón III (niveles 2 y 3 del Orbitador, de una capa: `orbiter_fusion_transform.tres` y `orbiter_level3_transform.tres`, 58 frames de 64x64 a 25 fps, 2,32 s, generadas con `scripts/tools/make_orbiter.gd`; pasos en [art.md](art.md)), y la Minigun pesada y su nivel 3 (`minigun_fusion_transform.tres` y `minigun_level3_transform.tres`, dos capas, 56 frames, generadas con `scripts/tools/make_minigun_heavy.py` y `make_minigun_level3.py`; pasos en [art.md](art.md)). La del Lanzamisiles (`rocket_launcher_fusion_transform.tres`, 60 frames de 64x64 a 25 fps, unos 2,4 s, hoja `t2_transform_sheet.png` generada con `scripts/tools/make_siege_transform.gd`, que usa las piezas de `make_heavy_cannon.gd`; si cambian los sprites de nivel 1 o 2, volver a lanzarlo). Las piezas del Lanzacohetes se convierten en las del Lanzamisiles: el cohete sale de la ventana por abajo y se abre el cerrojo; "clac" (baja 1 px con chispas); los vástagos se hunden en los pistones y los brazos se meten en el cañón; los pistones se apartan y crecen hasta ser los depósitos, el cañón se ensancha y se acorta hasta ser el tubo, la recámara crece hasta ser el cuerpo, la ventana se agranda y las hombreras salen de debajo del tubo; suben las cúpulas rojas de los depósitos con vapor; bajan las franjas de aviso de las vainas de la base y se encienden una a una las luces de los lados; entra el cohete grande, se llenan el combustible y la barra y se cierra con otro "clac", chispas y vapor. El último frame de cada capa es igual que la base y el cañón del nivel 2 en reposo. La del Lanzamisiles II (`rocket_launcher_level3_transform.tres`, 60 frames de 64x64 a 25 fps, unos 2,4 s, hoja `turret2_level3/t2_transform_sheet.png` generada con `scripts/tools/make_level3_transform.gd`, que usa las piezas de `make_heavy_cannon.gd` y las chispas y el vapor de `make_siege_transform.gd`) convierte las piezas del nivel 2 en las del 3: el cohete sale de la ventana por abajo y se vacía la barra; las cúpulas de los depósitos se hunden con vapor y se vacía el combustible; "clac" con chispas y el tubo y el cuerpo se parten a lo largo: cada mitad se aparta y se convierte en una mordaza (con la punta roja que era media boca) y un raíl, y entre ellas queda la cuna; las hombreras se meten bajo las mordazas, los depósitos se encogen hasta ser las cápsulas y se apagan las luces de los lados; la parte de abajo del cuerpo se convierte en el travesaño; suben las franjas de aviso de la base; se encienden las luces de los raíles; sube el cohete gigante desde detrás del travesaño mientras se llenan las cápsulas y las mordazas se cierran con otro "clac", chispas y vapor. El último frame es igual que el nivel 3 en reposo. Las del Cañón doble y la Lanza dorada (`turret_fusion_transform.tres` y `turret_level3_transform.tres`, 56 frames de 64x64 a 25 fps, 2,24 s) las genera `scripts/tools/make_cannon_turrets.py` con las piezas de los tres niveles (si cambian, volver a lanzarlo): cada pieza del nivel anterior se mueve hasta su sitio en el nuevo, sin que nada aparezca de la nada ni la placa se mueva. Del 1 al 2 el cañón se parte a lo largo en los dos cañones; del 2 al 3 de la lente sale la lanza central. Detalle de los pasos en [art.md](art.md) › "Familia del cañón". El último frame es igual que la torreta nueva en reposo. La de la Lámpara de plasma (`tesla_level3_transform.tres`, 58 frames de 64x64 a 25 fps, 2,32 s, hoja `tesla_level3/tesla_transform_sheet.png` generada con `scripts/tools/make_tesla_lamp_transform.gd`, que recorta en piezas la base y el reposo de la Tormenta y de la Lámpara; si cambian, volver a lanzarlo) convierte cada pieza de la Tormenta en una de la Lámpara, sin que la base se mueva: se apaga el arco y las 4 luces violetas de la base pasan a cian una a una en círculo; las cuatro torres de bobina se recogen en diagonal hacia la esfera y hacen "clac" de 1 px con chispas cian; los brazos salen hasta el aro y se curvan por él hasta unirse en el donut, que encaja con otro "clac" y vapor en las cuatro juntas; las luces de las esquinas se redondean hasta ser las mini bombillas y se encienden una a una en círculo hasta quedar la de arriba a la izquierda; la capa de fuera de la esfera crece hasta ser el cristal de la bola (tapa las torres recogidas) y aparece el brillo del borde, mientras la de dentro se encoge hasta el núcleo; un segmento encendido da la vuelta al donut, aparece el primer filamento, luego tres, y por último el filamento y el arco de la bombilla encendida. El último frame es igual que la Lámpara en reposo. La del Doble remolino (nivel 3 de la Cryo, `cryo_level3_transform.tres`, 58 frames de 64x64 a 25 fps, 2,32 s, hoja `cryo_level3/cryo_transform_sheet.png` generada con `scripts/tools/make_cryo_twin_transform.gd`, que pinta el cañón con las medidas y rampas de los generadores de los dos niveles; si cambian, volver a lanzarlo) convierte cada pieza de la Cryo ventisca en una del Doble remolino, de una capa y sin que la base se mueva: el aro frena hasta pararse, los 14 copos se meten en el núcleo y el remolino se apaga, y las luces de la base se apagan y se encienden una a una en círculo; los 4 rodillos se hunden en el aro con una bocanada de vapor cada uno; la banda de hielo se ensancha hasta ser el aro interior (el cristal se encoge 0,5 px) y se vuelve metal; se abre el hueco de 1 px entre los aros ("clac" de 1 px del cañón y chispas de hielo) y las placas dejan el aro viejo con 6 ranuras (6 de las 8 se deslizan a su sitio y 2 se cierran) y abren las 6 del interior; el borde del aro sale en 6 segmentos que se estrechan hasta ser los dientes, encajan con otro "clac" y chispas en la raíz, y la escarcha sube hasta dejar heladas las puntas; los dos aros arrancan en sentidos contrarios y aceleran hasta los 560°/s del reposo (120° en 0,43 s) y, al alinearse por primera vez, las ranuras de dentro y las puntas destellan en blanco. El primer frame es igual que la Cryo ventisca en reposo y el último, que el Doble remolino. La del Reactor (`disintegrator_level3_transform.tres`, **ya sin uso**: el Reactor es ahora el nivel 1 y el nivel 3 no tiene `upgrade_frames`; se conserva el recurso, dos capas, 58 frames de 64x64 a 25 fps, 2,32 s, hoja `disintegrator_level3/disint_transform_sheet.png` generada con `scripts/tools/make_disintegrator_level3.py`, que recorta en piezas el cañón del Aniquilador y usa las del Reactor; si cambian, volver a lanzarlo) convierte cada pieza del Aniquilador en una del Reactor sin que la base se mueva: se apagan los prismas, las luces de las garras y de los depósitos; los prismas se juntan y se redondean en el cristal ("clac" con chispas doradas) y el aro sale del cuerpo; las garras giran hasta la diagonal de delante y los depósitos hasta la de atrás y se convierten en los condensadores; el cuerpo baja y se estrecha hasta la cola y sube la boquilla; otro "clac" con chispas y vapor en las cuatro juntas. Pasos en [art.md](art.md) › "Reactor". El primer frame es igual que el Aniquilador en reposo y el último, que el Reactor.

`Turret.play_sell()` (la llama `LevelState.sell_selected_turret` antes del `queue_free`) deja una copia visual de la torreta que se encoge en 0,25 s con chispas (`CPUParticles2D`, sin gravedad, en todas direcciones y con frenado `damping` de 40) y se libera sola; la casilla queda libre al instante.

## Bajas y daño por torreta

`Turret.kills` y `Turret.damage_dealt` cuentan lo que ha hecho cada torreta. Todos sus ataques (`Bullet.source`, `Beam`, `Chain`, `Pulse`, `FocusBeam`) llaman a `Enemy.take_damage(amount, source)`, que avisa con `Turret.register_damage(dealt, killed)` (el daño es lo que de verdad quitó, sin pasarse de la vida que quedaba). Los poderes no pasan torreta y no cuentan. La fusión hereda ambos contadores. Aparte, `take_damage` lo apunta también en el `DamageRecord` de la torreta, de la bala o del poder, para el registro de partidas (ver [flujo.md](flujo.md) › "Registro de partidas").
