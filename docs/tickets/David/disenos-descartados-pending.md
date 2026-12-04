# Los diseños descartados se guardan solos en pending

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Los diseños que no se eligen se pierden, salvo que el usuario pida guardarlos. Tienen que ir siempre a `assets/pending/`, y esa carpeta tiene que estar ordenada.

## Qué hay que hacer
- En la skill `design`: al acabar una tarea de diseño, todas las opciones descartadas y los assets que dejan de usarse van a `assets/pending/`, sin preguntar ni esperar la orden. Vale también para las mejoras de torretas (skill `mejora`).
- Ordenar `assets/pending/` por carpetas según lo que sea cada diseño: UI, naves, torretas, la oficina, fondos, etc. Dentro, una carpeta por diseño, como ahora.
- Mover `armadillo/` a la carpeta de naves.

## Qué leer
- `.claude/skills/design/SKILL.md` › "Referencias", "Bocetos" e "Implementar"
- docs/design/art.md › "Assets pendientes"

## Archivos que toca
- .claude/skills/design/SKILL.md (no tocar `reglas.md` ni la skill `mejora`: los está cambiando `rail-tres-niveles`)
- assets/pending/
- docs/design/art.md

## Cómo se prueba a mano
1. Mirar `assets/pending/`: el armadillo debería estar en la carpeta de naves.
2. En la próxima tarea de diseño, los bocetos no elegidos deberían acabar ahí sin pedirlo.
