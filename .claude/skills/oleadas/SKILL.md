---
name: oleadas
description: Diseño de oleadas y niveles de Astro Artillery - qué naves salen, en qué grupos, con qué pausas, por qué caminos, cuántas oleadas y con cuánto dinero inicial, y en qué nivel se presenta cada nave. Usar siempre que haya que diseñar, prototipar, revisar, retocar o equilibrar oleadas de cualquier nivel (también dentro de /work, /fix, /add, /ideas y /check), o decidir qué naves trae un nivel.
argument-hint: "[nivel u oleadas a diseñar]"
---

Oleadas: $ARGUMENTS

Esta skill fija **cómo** se diseñan las oleadas y **qué reglas** cumplen. La filosofía y las reglas están en `.claude/skills/oleadas/reglas.md`: léelo entero antes de tocar nada. La referencia de cómo se aplican es el nivel 1 (oleadas 1 a 9), diseñado a mano por el usuario.

## 1. Qué leer (solo lo necesario)
- Las oleadas actuales del nivel: `resources/level_data/level_N.tres` (lista `waves`, `starting_money`, `turrets`) y sus `resources/wave_data/level_N*.tres`. El orden de las oleadas es el de la lista `waves`, no el número del archivo.
- El mapa: `resources/map_data/level_N.txt` (`path` = esquinas de cada camino en casillas de 16 px, `slots` = casillas de torreta, `station`). La longitud de cada camino es la suma de sus tramos × 16 px.
- Las naves: `resources/enemy_data/*.tres` (`hp`, `speed`, `reward`, `base_damage`) y la tabla de `docs/design/enemigos.md` › "Datos" para el papel de cada una. Los `.tres` mandan si no coinciden.
- Las torretas disponibles en el nivel y sus números: `resources/turret_data/` y `docs/design/torretas.md` (solo lo que toque).
- `resources/spawn_spacing.tres`: la separación entre naves de un grupo, por velocidad (no se elige por grupo).
- Las estrellas (`GameState.stars_for_health`): 3 si la estación acaba con toda la vida; 2 si le queda más del 25 %; 1 si no.

## 2. Antes de escribir
1. Saca la **tabla de dinero** del nivel: dinero antes de cada oleada = `starting_money` + botín de las anteriores + 25 € por cada oleada perfecta. Compárala con lo que cuesta llenar las casillas y mejorarlas, y con el punto de llegada de reglas.md › "Curva y dinero".
2. Decide el **papel de cada oleada** en una línea (presentación de X, prueba de X, umbral, final...) y qué torreta o estrategia premia cada una. Comprueba que no se repite el mismo truco dos veces seguidas.
3. Con varios caminos, mide la **amenaza por camino** en cada oleada y en el nivel entero (ver reglas.md › "Varios caminos").
4. Donde importe que unas naves alcancen a otras, calcula dónde (ver reglas.md › "Alcances").

## 3. Escribir
- Se entrega directo en los `.tres`, sin propuestas en tabla: se valida jugando a mano.
- Formato de `WaveData`/`SpawnGroup`: ver `docs/design/niveles.md` › "Datos de nivel". Copia la forma de un `.tres` de oleada que ya exista. No cambies `uid=` ni ids de `ext_resource` existentes; un grupo nuevo es un `sub_resource` con id nuevo; una nave que la oleada no usaba es un `ext_resource` nuevo.
- Una oleada nueva es `resources/wave_data/level_N_K.tres` con el siguiente K libre, sin `uid`, y se añade a `waves` de `level_N.tres` con un `ext_resource` nuevo.
- `health_multiplier` siempre 1.0 (o ausente). Nunca `scripts/tools/make_waves.gd`: sobrescribe el nivel entero.
- No se tocan las naves, las torretas ni `spawn_spacing.tres` para que cuadre una oleada. Si un nivel no funciona sin cambiar una nave o una torreta, para y díselo al usuario.

## 4. Cerrar
- `probador` (carga sin errores) y `/test` en el nivel y la oleada que toque.
- Al usuario: en pocas líneas, el papel de cada oleada, qué debería notar al jugarla y el dinero con el que llega a la penúltima y a la última.
- Actualiza `docs/design/niveles.md` (la fila del nivel y su apartado "Nivel N a mano"), según CLAUDE.md.

## 5. Afinar las reglas
Cada corrección del usuario sobre oleadas ("esto se siente cutre", "aquí sobran Darts", "esto no lo hagas") es una regla: añádela o corrígela en `reglas.md`, en su apartado, con el porqué y un ejemplo del juego, y dile al usuario en una línea qué has apuntado. Si contradice una regla que ya existe, la nueva manda: reescribe la vieja, no las dejes las dos.
