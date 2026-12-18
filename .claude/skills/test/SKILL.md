---
name: test
description: Abre Godot para probar a mano, a la primera y delante de todo - solo el juego (sin editor) ya colocado en el punto donde se prueba lo cambiado en este chat. Usar tras /work y /fix.
argument-hint: "[qué probar u otros argumentos de prueba]"
---

Abre Godot para probar lo de este chat. Nota del usuario (puede estar vacía): $ARGUMENTS

1. **Punto de prueba.** Elige los argumentos de prueba del juego (solo funcionan en depuración, no cargan ranura y no guardan nada; los lee `scripts/screens/DevLaunch.gd`):
   - `--level=N`: nivel N (1 = primer sector) ya empezado. `--level=emergency`: el nivel de emergencia.
   - `--wave=N` (con `--level`): las oleadas anteriores a la N se dan por jugadas; la siguiente es la N (y con N mayor que 1 no sale el mini tutorial de los poderes).
   - `--money=N` (con `--level`): dinero inicial. Para probar torretas, mejoras o fusiones, pon de sobra (`--money=99999`).
   - `--office`: la oficina sin tutoriales. `--office-tutorial`: la oficina con su tutorial.
   - `--progress=N`: nivel más alto desbloqueado (radar y sectores de la oficina).
   - `--turrets=archivo@x,y;...` (con `--level`): torretas ya puestas, gratis (archivo de `resources/turret_data/` sin `.tres`; `x,y` = casilla de `resources/map_data/level_N.txt`). Con `@grados` detrás, el cañón empieza girado así (0 = arriba, en el sentido del reloj): `turret@9,8@234.5`. Para repetir un setup de una captura; si tiene que ser idéntico, saca los ángulos comparando la captura con la torreta dibujada a cada ángulo, no a ojo.
   - `--speed=N` (con `--level`): velocidad de partida (1, 2 o 4), también al repetir con `--retry`.
   - `--retry` (con `--level`): «Rendirse» vuelve a empezar en la misma oleada, con el mismo dinero y torretas.
   - `--victory` (con `--level`): el nivel se gana nada más empezar, con las 3 estrellas y sus avisos de desbloqueo (los da el nivel más alto desbloqueado: `--level=1`, o `--level=N --progress=N`).
   - `--subtitle=N`: la pantalla de título con el subtítulo N en vez de uno al azar (11 = el easter egg `1337`).
   - `--medals` (con `--office`): todos los logros conseguidos, en bronce, plata y oro por turnos, para ver la vitrina de medallas.
   - `--ships=N` (con `--office`): las N primeras naves de la Navedex ya vistas, para probar la ficha de naves con unas descubiertas y otras con candado.
   - `--wave-data=res://...tres` (con `--level`): la siguiente oleada es ese `WaveData`. Para probar un enemigo en una oleada hecha a mano (guárdala en `scenes/dev_preview/`, que no se sube).

   Elige el que lleve directo a lo cambiado en este chat (o a lo que diga la nota): una torreta o enemigo → un nivel donde salga, con dinero de sobra y, si es un enemigo, la oleada donde aparece (búscalo con Grep en `resources/level_data/` y `resources/wave_data/`); la oficina o sus paneles → `--office`; el nivel de emergencia o sus pistas → `--level=emergency`. Si el cambio es muy general (pantalla de inicio, ranuras) o no hay un punto claro, sin argumentos. Si hace falta un argumento que no existe para llegar a un punto de prueba habitual, añádelo a `DevLaunch.gd` (solo en depuración) y documéntalo aquí.

   Escenas de prueba propias solo si ahorran mucho tiempo frente a llegar desde el juego: van en `scenes/dev_preview/` y `scripts/dev_preview/` (ignoradas por git) y se borran antes de `/merge`. Aun así, los pasos para probar siempre incluyen uno dentro del juego real.

2. **Abrir.** Un solo comando de PowerShell, desde la carpeta de este chat (el worktree si lo hay):
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/test/open-godot.ps1 -Path "<carpeta de este chat>" -GameArgs "<argumentos>"
   ```
   Sin argumentos de prueba, quita `-GameArgs`. Si lo que se prueba se ve en una escena concreta (por ejemplo una de `scenes/dev_preview/`), añade `-Scene res://scenes/...tscn` para abrirla como juego. Nunca se abre el editor. El script cierra solo el Godot de esa carpeta (no los de otras), lanza el juego desacoplado (no muere al acabar la llamada), espera a que tenga ventana, reintenta una vez si no sale y lo trae al frente.

3. **Comprobar.** Lee lo que imprime: `JUEGO OK` es que está abierto y delante. Si sale `NO SALE` o `NO DELANTE`, dilo tal cual al usuario (por ejemplo: "El juego no ha salido: el proceso se cerró solo" o "Está abierto pero detrás: búscalo en la barra de tareas"). Nunca digas que Godot está abierto si el script no lo confirma.

4. **Panel de balanceo.** Si lo cambiado se prueba (también) en el panel (`tools/balance/`), ábrelo con el lanzador de la carpeta de este chat, que lo carga ya con esa carpeta (nunca pidas al usuario que elija carpeta con «Abrir proyecto»):
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -File tools/balance/abrir-panel.ps1 -Detach
   ```
   `PANEL OK <dirección>` es que el servidor está en marcha (oculto; se para solo al cerrar el panel) y el panel abierto en el navegador. Si sale `ERROR`, dilo tal cual.

Termina con, en pocas líneas: qué se ha abierto y dónde está el juego (por ejemplo "nivel 3, oleada 5, con 99999 de dinero"), qué hacer ahí y qué debería verse. Si el usuario cierra el juego, puede volver a lanzarlo escribiendo `/test` otra vez.
