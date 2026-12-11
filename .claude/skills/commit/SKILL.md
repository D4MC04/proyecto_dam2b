---
name: commit
description: Revisa lo que no está commiteado, lo prueba en headless y, si sale bien, lo commitea en la rama actual con un mensaje que explica el cambio. No sube nada.
disable-model-invocation: true
argument-hint: "[nota opcional para el mensaje]"
---

Guarda en un commit los cambios sin commitear de la rama actual. Nota del usuario para el mensaje (puede estar vacía): $ARGUMENTS

1. En un solo comando: `git rev-parse --abbrev-ref HEAD && git status --short && git diff HEAD`. Si la rama es `main`, para: en main no se trabaja. Si no hay cambios, di "Nada que commitear" y para.
2. Revisa solo esos cambios (no la rama entera): lógica rota, referencias en .tscn/.tres que no se actualizaron al renombrar, uid= o ids de ext_resource cambiados, tile_map_data escrito a mano, reglas de CLAUDE.md incumplidas.
3. Si en este chat no se ha revisado ya el panel de balanceo con estos cambios, revísalo ahora (ver abajo). Si lo actualizas, entra en este mismo commit.
4. Lanza el agente `probador`.
5. Si hay problemas, el panel no está al día o el probador da errores, para y enséñalos (archivo:línea y por qué). No commitees.
6. Si todo va bien: `git add -A` y commit. Mensaje en español: una primera línea corta con qué cambia en el juego (no qué archivos), y debajo, si hace falta, 1-3 líneas con el porqué o los detalles que no se ven en el código.

Termina con una línea: el mensaje del commit, o qué falló.

## Panel de balanceo
El panel (`tools/balance/`) lee y escribe los `.tres` y repite cuentas del juego, así que muchos cambios lo dejan roto o anticuado. Se revisa al acabar cada tarea, **antes** de actualizar la documentación y de commitear.

1. Mira en los cambios si hay algo que el panel lee, enseña, calcula o guarda:
   - Campos `@export` nuevos, renombrados, borrados o que ahora se calculan (`scripts/resources/`).
   - Naves, torretas, niveles, oleadas o tipos de ataque nuevos, y `.tres` movidos, renombrados o con otro formato.
   - Cuentas o constantes del juego que el panel repite: costes, venta, daño, DPS, dinero, separación y tiempos de las oleadas.
2. Busca esos nombres en `tools/balance/` con Grep y compara con el juego. Un número nuevo que sirva para equilibrar tiene que verse y poder editarse (ejemplo: `max_hit`, el tope por golpe de la Damper, se quedó sin columna).
3. Si algo falta, sobra o da otro resultado, arréglalo en el panel dentro de esta misma tarea y pasa `node --check` a cada `.js` que toques. Añade a los pasos para probar a mano qué mirar en el panel (`/test` lo abre ya con la carpeta de este chat).
4. Si los cambios no tocan nada de eso (por ejemplo, solo sprites o textos), el panel está bien: sigue.
