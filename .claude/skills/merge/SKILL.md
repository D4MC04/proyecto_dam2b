---
name: merge
description: Lleva la rama del ticket a main sin revisión manual: commitea lo pendiente, trae main y resuelve conflictos, sube la rama, abre el PR y lo fusiona con squash. Con "todo", desde el chat central, lo hace con todos los worktrees.
disable-model-invocation: true
argument-hint: "[todo]"
---

Lleva la rama actual a main. `main` de GitHub tiene que poder descargarse y abrirse sin errores. Nunca `--force` ni descartar cambios de nadie.

Argumento (puede estar vacío): $ARGUMENTS. Si es "todo" y estás en la carpeta principal: haz los pasos 1-7 en cada worktree de `.claude/worktrees/` (con `git -C <carpeta>`), uno detrás de otro, y después, por cada uno, el primer punto del paso 8 (lanzar los que esperaban) y la limpieza del chat central (ver `.claude/skills/hub/SKILL.md`). Si uno se para, sáltalo, sigue y al final di cuáles se pararon y por qué.

1. Si estás en `main`, para: no hay nada que subir.
2. Si hay cambios sin commitear, sigue `.claude/skills/commit/SKILL.md`. Si se para, para tú también.
3. `git fetch origin`. Si la rama no tiene commits que no estén en `origin/main`, para: no hay nada que subir.
4. Si `origin/main` no está ya en la rama (`git merge-base --is-ancestor origin/main HEAD`), `git merge origin/main`. Si hay conflictos:
   - Los dos cambios se pueden sumar (textos, docs, cosas distintas añadidas en la misma zona): combínalos tú.
   - `.tscn`/`.tres` con cambios en nodos o zonas distintas, o solo reordenados por el editor: combínalos tú, sin tocar uid= ni ids de ext_resource.
   - Los dos cambiaron la misma lógica, o la misma propiedad del mismo nodo, de formas distintas; o es un archivo binario (imagen, audio): para. No subas. Explica las dos versiones en lenguaje claro y pregunta cuál vale o cómo combinarlas (AskUserQuestion).
   Con todo resuelto, commit de la fusión.
5. Solo si hubo fusión en el paso 4, lanza el agente `probador` (lo commiteado ya pasó por `/commit`). Si da errores, intenta arreglarlos una vez con `/commit`; si siguen, para y explícalos.
6. Sube y fusiona:
   - `git push -u origin <rama>`.
   - Si no hay PR abierto para la rama (`gh pr view <rama>`), créalo: `gh pr create --base main --head <rama>` con título = qué cambia en el juego, y cuerpo = resumen para alguien que está aprendiendo + lista de commits de la rama.
   - `gh pr merge <rama> --squash` (sin `--delete-branch`: desde un worktree falla al cambiar a `main` en local y no llega a borrar la rama remota). Si GitHub dice que no se puede fusionar porque `main` avanzó, vuelve al paso 3 (como mucho 2 veces).
7. Comprueba con `gh pr view <rama> --json state,url` que el estado es `MERGED`. Solo entonces borra la rama remota: `git push origin --delete <rama>` (si dice que ya no existe, sigue).
8. Lanzar los tickets que esperaban a este y dejar lo local en solo `main`:
   - Tickets en espera: `git grep -l "^Espera a: <nombre>$" origin/main -- docs/tickets/` (nombre = la rama sin `ticket/`). Por cada uno que siga en `Estado: aceptada`, lánzalo en su chat como en el paso 2 de `.claude/skills/accept/SKILL.md`: `start_session` con `initiation` "user_asked" (nunca tarjetas), `context` "fresh", worktree, el modelo y el esfuerzo del ticket, título = nombre y `prompt` `/work nombre`. Después sácalo de debajo de este chat con `detach_session`, para que no se archive con él. Si la app no te deja lanzarlo, apúntalo para el aviso. Sin `start_session`, di al usuario que lance `/work nombre` en un chat nuevo.
   - En la carpeta principal: `git checkout main` y haz la limpieza del chat central de `.claude/skills/hub/SKILL.md` (sin archivar ni quitar worktree si no hay).
   - Si entraste con `EnterWorktree`: sal con `ExitWorktree` (`remove`) y haz lo de arriba.
   - En un chat con worktree abierto por el chat central: no puedes tocar la carpeta principal. Avisa al chat central con `SendMessage` a su id (`local_...`), nunca al nombre `central`, que puede no existir. El id es el `parentSessionId` que da `get_session` con "self", si ese chat se llama "Chat central" y no está archivado; si no (lo abrió otro ticket o hubo relevo), busca el que se llama "Chat central" con `list_sessions`. Si no hay ninguno, díselo al usuario. El aviso: "Subido <rama> desde <carpeta del worktree>. Lanzados: X, Y" (o "Ninguno esperaba"; y "No se pudo lanzar: Z" si alguno falló). Él limpia.

Termina con una línea: el enlace del PR fusionado y los tickets que lanzaste, o en qué paso se paró y por qué.
