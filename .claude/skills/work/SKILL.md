---
name: work
description: Implementa un ticket aceptado de docs/tickets/, lo prueba en headless y deja pasos para probarlo a mano.
disable-model-invocation: true
argument-hint: "nombre-del-ticket"
---

Implementa el ticket `$ARGUMENTS`. Está en la carpeta de su creador: búscalo con `ls docs/tickets/*/$ARGUMENTS.md`.

1. Lee el ticket. Si no existe o no pone `Estado: aceptada`, para y díselo al usuario (si en este chat ha dicho "acepto $ARGUMENTS", cambia tú el estado a `aceptada` y sigue).
2. Comprueba con `git status` que no hay cambios sin guardar de otra cosa. Si los hay, para y pregunta. Crea la rama `ticket/$ARGUMENTS` desde el `main` de GitHub: `git fetch origin && git checkout -b ticket/$ARGUMENTS origin/main` (si ya existe, cámbiate a ella). Desde `origin/main` y no desde la rama del chat: si lo lanzó el chat de otro ticket al subir, el worktree puede venir de la rama de ese otro.
3. Comprueba que el ticket no contradice la sección "Decidido" de `docs/DESIGN.md`. Si contradice, para y avisa.
4. Lee solo lo que pone "Qué leer" del ticket. Nunca un `docs/design/` entero (algunos son enormes): saca sus títulos con Grep (`^#`) y lee la sección con offset y limit. De los scripts, la función o el trozo indicado, no el archivo entero si es largo. Si el ticket no tiene "Qué leer", busca con Grep y lee solo trozos. Implementa siguiendo CLAUDE.md. Si el ticket toca algo visual, sigue además `.claude/skills/design/SKILL.md` (si es un diseño sin boceto elegido, primero los bocetos y espera a que el usuario elija).
5. Revisa el panel de balanceo (`.claude/skills/commit/SKILL.md` › "Panel de balanceo") y, si se ha quedado atrás, actualízalo. Hasta que esté bien, ni documentación ni commit.
6. Actualiza la sección afectada de `docs/design/` (y `docs/DESIGN.md` si cambia algo general), borra el archivo del ticket y guarda con `/commit` (sigue `.claude/skills/commit/SKILL.md`: ya lanza el `probador`, no lo lances aparte). Si se para por errores, arréglalos y repite `/commit`. Para lo que pida el usuario después, `/fix`.
7. Abre Godot con `/test` (sigue `.claude/skills/test/SKILL.md`), sin pedir nada al usuario: cierra el de esta carpeta y abre el editor y el juego ya en el punto donde se prueba este ticket. Haz lo mismo cada vez que cambies algo que el usuario tenga que volver a probar.
8. No subas nada. Termina con:
   - Qué has cambiado, en 2-3 líneas claras.
   - El panel de balanceo, en una línea: si seguía bien o qué le has actualizado.
   - Qué ha abierto ya `/test` (por ejemplo "el juego en el nivel 3, oleada 5, con dinero de sobra") y los pasos para probarlo ahí: qué hacer y qué debería verse. Si `/test` dijo que algo no salió, dilo. Nada de rutas ni ramas: el usuario solo juega.
   - "Si te vale, escribe `/merge`: lo subo, abro el PR y lo fusiono en main. Si no, escribe `/fix` y qué falla."
