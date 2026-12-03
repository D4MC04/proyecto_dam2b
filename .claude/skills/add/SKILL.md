---
name: add
description: Convierte las ideas del usuario (arreglos o cosas nuevas) en tickets de docs/tickets/ con Estado propuesta, listos para aceptar.
disable-model-invocation: true
argument-hint: "idea 1; idea 2; ..."
---

Crea tickets con las ideas del usuario: $ARGUMENTS

1. Separa las ideas (por `;`, líneas o números). Si no hay ninguna, pregunta qué quiere. Una idea que no cabe en una sesión se parte en varios tickets; dos ideas pequeñas que tocan lo mismo pueden ir juntas.
2. Mira los tickets que ya hay en `docs/tickets/*/` (una carpeta por creador) para no repetirlos (si ya existe, dilo en vez de duplicarlo).
3. Comprueba la sección "Decidido" de `docs/DESIGN.md`. Si una idea la contradice, no escribas su ticket: avisa al usuario y sigue con las demás.
4. Busca en el código dónde está lo que hay que cambiar (Grep y trozos, no archivos enteros), solo lo justo para rellenar "Qué hay que hacer", "Qué leer" (secciones de `docs/design/` como archivo › título, y funciones o nodos concretos) y "Archivos que toca". Si una idea es tan vaga que no sabes qué cambiar, pregunta con AskUserQuestion en vez de adivinar.
5. El creador es la variable de entorno `AUTHOR` (`echo "$AUTHOR"`, junto con otro comando): no preguntes quién eres. Si está vacía, pregunta una vez con AskUserQuestion (Renzo, David, Ezequiel) y explica en una línea cómo ponerla (`"AUTHOR": "tu-nombre"` en el `"env"` de `.claude/settings.local.json`, junto a `GODOT`; ver `docs/CLAUDE-CODE.md`). No lo deduzcas del usuario de git ni del correo.
6. Escribe cada ticket en `docs/tickets/<creador>/nombre-en-kebab-case.md` (crea la carpeta si no existe) con el formato de `docs/tickets/_plantilla.md` y `Estado: propuesta`. Respeta lo que pidió el usuario: no añadas extras. Si una idea es un diseño visual (algo nuevo o un rediseño, ver `.claude/skills/design/SKILL.md` › "Qué tipo de cambio es"), pon la línea `Bocetos:` con lo que pida el usuario (pregúntalo en el AskUserQuestion del paso 4 si hace falta; por defecto `3 · <vista recomendada>`). Modelo y esfuerzo según `docs/CLAUDE-CODE.md`. `Prioridad` media salvo que el usuario diga otra.
7. No toques código ni otros archivos.

Al acabar, una línea por ticket (archivo + qué arregla) y termina con las casillas de `.claude/skills/accept/SKILL.md`.
