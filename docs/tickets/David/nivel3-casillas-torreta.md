# Recolocar los asteroides de torreta del nivel 3

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El usuario quiere cambiar dónde están los asteroides en los que se ponen torretas en el nivel 3.

## Qué hay que hacer
- **Antes de empezar, pedir al usuario la referencia visual** (la adjunta él en el chat) y esperar. Sin ella no tocar nada ni proponer posiciones.
- Pasar la referencia a casillas, y enseñarle la lista (cuáles se mueven, se quitan o se añaden) sobre una captura del mapa si alguna no se lee con seguridad.
- Cambiar `slots` en `resources/map_data/level_3.txt` y regenerar solo el mapa 3 con el generador. No editar el `.tscn` a mano ni tocar los caminos, la estación ni los otros mapas.
- Comprobar que cada asteroide cae donde marca la referencia, que no pisa el pasillo y que no le queda ninguna roca encima. El generador vuelve a repartir las rocas de decoración: avisar si el resto del campo cambia mucho.
- No retocar las oleadas. Si con las casillas nuevas el nivel queda claramente más fácil o más difícil, decírselo.

## Qué leer
- docs/design/niveles.md › "Mapas de los niveles" (fila del nivel 3 y criterio de las casillas de torreta) y "Generador de mapas"
- scripts/tools/map_generator.gd › cabecera (formato de los datos)
- resources/map_data/level_3.txt

## Archivos que toca
- resources/map_data/level_3.txt
- scenes/maps/levels/Level3.tscn (generado)
- docs/design/niveles.md (si cambia algo de lo que dice)

## Cómo se prueba a mano
1. Abrir el nivel 3 con dinero de sobra.
2. Comparar con la referencia: los asteroides de torreta están donde se marcó.
3. Poner una torreta en cada uno: se puede construir en todos y las naves no los atraviesan.
