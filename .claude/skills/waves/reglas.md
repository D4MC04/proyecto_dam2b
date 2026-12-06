# Reglas de diseño de oleadas

Filosofía del usuario, sacada del nivel 1 (oleadas 1-9) y de sus respuestas. Se van afinando: ver el apartado 5 de `SKILL.md`.

## Principio
Es un juego de prueba y error. Lo normal es perder unas cuantas veces en cada nivel, ir pillándolo y acabar pasándolo con 2 estrellas (o con 1 por los pelos). 3 estrellas es la gran optimización: muy rara vez a la primera, y algo destacable cuando sale. **Siempre tiene que ser posible sacar 3 estrellas**: ningún nivel puede ser imposible de pasar sin recibir daño. Referencia: en el nivel 1, el propio usuario, que se lo sabe de memoria, a veces deja pasar una Frigate.

La dificultad sale de **las oleadas** (qué naves, cuántas, en qué orden, con qué pausas, por qué camino), nunca de cambiar los números de las naves. El jugador puede ver los números de cada nave y de cada torreta, y las interacciones entre ellos tienen que seguir siendo verdad todo el nivel. Ejemplo: si el Streak tiene 35 de vida y el Lanzacohetes hace 35, el Lanzacohetes lo mata siempre. Por eso `health_multiplier` va siempre a 1.

## Mapas
Los mapas ya están hechos y no se tocan: se diseñan las oleadas sobre el mapa que hay (caminos, longitudes y casillas como vienen). Si algún día hace falta un mapa nuevo, lo dirá el usuario.

## Estructura de una oleada
- Una oleada son **mini oleadas** (grupos `SpawnGroup`) con estructura, nunca naves al azar.
- **Números redondos (siempre).** Ver un 6 de algo da TOC.
  - Tamaño de un grupo (mini oleada): 3 o un múltiplo de 5 (5, 10, 15, 20...). 1 solo para la Mothership; nunca 1 de una nave normal, ni 2, 4, 6, 8...
  - Total de cada nave en una oleada, y total de naves de la oleada: 1 (solo Mothership), 3, 5, 8 y, desde 10, los que acaban en 0, 2, 5 u 8 (10, 12, 15, 18, 20, 22, 25, 28, 30...). Un grupo de 3 y otro de 5 de la misma nave valen (8); dos de 3 no (6). Ejemplo: en la 4 del nivel 2, 3 + 3 Corsairs se quedó en 3 Corsairs y la segunda pasada la abren 5 Wasps.
  - Se comprueba en cada oleada que se toque antes de darla por buena.
- Las naves frágiles y baratas van en grupos grandes. Los Darts van de 10 en 10, porque 5 apenas aparentan amenaza. Su papel es distraer a las torretas, y eso pesa más cuantos más caminos hay. Por eso van detrás de algo que aguante: si abren la oleada sin nada delante, solo salen para morir (pasó en la 9 del nivel 1 con 20 Darts al principio). La excepción son las primeras oleadas, que presentan el Dart.
- Dos grupos seguidos de la misma nave por el mismo camino no tienen sentido: son un grupo más grande. Por caminos distintos, sí.
- **Motivos**: una secuencia de grupos que se repite, 2 o 3 veces, para dar estructura. Ejemplo: la 6 del nivel 1, (5 Frigate · 10 Dart) ×2. Una sola pasada vale si es larga, si es una oleada temprana o si tiene un objetivo puntual (la 3 del nivel 1).
- Pausas (`pause_after`) siempre en múltiplos de 0,25 s, también las negativas.
- Las pausas son una herramienta de diseño, no un relleno:
  - Separan los motivos.
  - Deciden dónde alcanzan las rápidas a las lentas y, con ello, qué casillas valen más para el daño en área.
  - Pueden pillar al jugador desprevenido.
  - Si son largas, dejan libres a las torretas de disparo único.
- No hay duración máxima: si el diseño lo pide, una oleada puede durar un minuto o más. Las oleadas van siendo más densas y más largas a lo largo del nivel.
- Número de oleadas: 10 en todos los niveles por ahora. Si un nivel lo pide se puede subir, siempre a un múltiplo de 5 (15, 20, 25...). Si lo propongo, lo justifico.

## Contextos variados (que ninguna torreta monopolice)
- **Tanques delante y rápidas detrás**: las lentas y duras atraen el fuego y las rápidas, que salen después, pasan sin recibir daño. Además, en algún punto las rápidas alcanzan a las lentas y el área sale premiada. Es el patrón base del nivel 1 (Corsair o Frigate delante y Darts o Wasps detrás).
- **Grupos separados que no interactúan**: favorecen las torretas de buen DPS sin área. Hacen falta para que el área no se quede con todo el papel de DPS.
- Hay que alternar los dos contextos, y otros. Si la dinámica es siempre la misma (siempre solapado, siempre separado), una familia de torretas gana a todas las demás. Pero tampoco puede ser monótono: grupos separados que nunca interactúan aburren.
- Regla de oro: no hay counters exclusivos. Una torreta puede contrarrestar especialmente a una nave (el Orbitador contra grupos de Specters, sin estar pensado para eso), pero tiene que seguir siendo útil cuando esa nave no está. Y ninguna nave se diseña para que solo la mate una torreta.

## Sorpresa y mixups
- Lo que ya ha funcionado una vez no se repite en la siguiente oleada: el jugador ya se lo espera y se siente poco pensado. Ejemplo: el Streak abre la 8 del nivel 1 por sorpresa, y abrir también la 9 con Streaks se siente cutre. Hay que cambiar algo: el sitio de la oleada, el camino, lo que lo acompaña...
- El "remate" (un grupo rápido al final, cuando el jugador cree que ya ha terminado) es el truco natural del Streak, pero se puede usar con otras naves en otros niveles. Igual que todo lo demás, sin repetirlo seguido.
- Los datos de las naves son el aviso, y la práctica es la preparación de verdad. Que el jugador vea "es la más rápida" no quiere decir que entienda la amenaza: la oleada tiene que enseñársela.

## Naves nuevas
- Una nave nueva se **presenta**: aparece en un punto lógico de la oleada y de forma que se entienda qué amenaza supone y cuál es su punto débil. Antes de presentarla, el jugador tiene que tener las herramientas para responder.
  - Streak (la más rápida, escurridiza): sale la primera de su oleada, sola, y las torretas no la alcanzan. Pone en alerta al jugador. Castiga al que ha abusado del Lanzacohetes (bueno contra grupos) y premia al Cañón de plasma.
  - Frigate: se presenta cuando el jugador ya conoce el Corsair, así que se lee como "un Corsair mejorado", y en una oleada bastante difícil, para que se note la amenaza.
- Presentar no es una tontería: corta, clara y usando bien la nave. Ejemplo: la 3 del nivel 1, con 3 Corsairs y 5 Wasps, enseña que el Corsair aguanta mucho más que lo visto hasta entonces.
- Después de presentar viene la **prueba**: en la oleada siguiente, o como mucho saltándose una. Si en la prueba el jugador no neutraliza la nave, es culpa suya.
- Aparte están la **prueba de umbral** (comprueba que dominas todo lo presentado hasta ahí; en el nivel 1, la 5: "con Corsair, Wasp y Dart esto es lo mejor que puedo montar, ¿puedes con ello?") y la **prueba final** (la última oleada).
- Las primeras oleadas de un nivel pueden ser presentaciones seguidas (en el nivel 1: la 1 presenta el Dart, la 2 el Wasp y la 3 el Corsair).
- Como mucho 2 naves nuevas por nivel desde el nivel 3. El nivel 1 presenta varias y el 2, tres (Ram, Juggernaut y Cruiser).

## Qué trae cada nivel (plan general, sin cerrar)
- Nivel 1: las naves que dependen solo de sus números (Dart, Wasp, Corsair, Frigate y Streak).
- Nivel 2: los tanques (Ram, Juggernaut y Cruiser). Gira en torno al Rail, pensado para lidiar con ellos, y es el primero con un camino que se bifurca.
- Del nivel 3 en adelante, las naves con mecánica. Primero las más sencillas (las que tapan mucho daño o reducen todo el daño un tanto), luego las más puñeteras pero generales, y al final las concretas (Payload, Specter).
- Si se puede, la torreta que responde bien a una nave difícil sale en el mismo nivel que esa nave (Specter y Orbitador), sin que sea un counter exclusivo. Hay naves difíciles sin torreta que las conteste: la respuesta es espabilar (la Payload).
- Orden actual de torretas: `GameData.turret_order` (ver `docs/design/niveles.md`).

## Curva y dinero
- No hay respiros: el jugador tiene que currárselo siempre. Sí puede haber picos (pruebas de umbral) y la final.
- La **última oleada** es la prueba final: la más difícil, la más larga y con todo lo que ha planteado el nivel.
- **Salto a la final: el doble, no el triple.** La última oleada ronda el doble que la penúltima, midiendo a la vez la vida total y el número de naves (los tanques inflan la vida, así que la vida sola engaña desde el nivel 2). Más es un abuso: la 10 del nivel 1 pasó de 150 naves y 12100 de vida (el triple que la 9) a 120 y 8475. Y las finales de niveles seguidos se tienen que sentir parecidas: la del nivel 2, que se quedaba floja al lado de la del 1, subió a 118 naves (52 en la 9).
- **Un mal principio no puede condenar el nivel.** Ya no hay dinero por oleada perfecta, y cada nave que entra es daño y botín perdido: si las primeras oleadas van al límite, un fallo se encadena (menos torretas, más fugas) y se pierde aunque luego se juegue bien. Las primeras oleadas dejan margen (algo de dinero de más con naves frágiles, presentaciones sin naves rápidas que alcancen a la nueva) y se tiene que poder ganar habiendo recibido daño al principio. Ejemplo: en el nivel 1, guardar 200 € las dos primeras oleadas costaba la partida en la 7; con 75 € más en la 1 y la 2 y la 3 más limpia, se gana con 10-25 de vida.
- Más naves dan más dinero, y más dinero hace más fuerte al jugador: la curva tiene que tener eso en cuenta.
- **Punto de llegada**, medido antes de la última oleada y con una build con sentido:
  - Nivel 1: todas las casillas llenas y la mitad, o algo menos, en nivel 2.
  - Niveles más altos: cada vez más avanzado, de forma lineal. Hacia el final del juego, casi todo en nivel 2 y algunas en nivel 3 (o más de la mitad).
  - El punto exacto de cada nivel lo decido yo siguiendo esa recta, y el usuario lo corrige jugando.
- Nunca se llega a la 8 con todo lleno y mejorado al máximo. Como mucho a la penúltima, y solo con una build muy optimizada.
- `starting_money`: se puede tocar, en múltiplos de 50. Solo debería subir con los niveles por tener más caminos que cubrir, no para compensar dificultad (las torretas no tienen power creep).

## Varios caminos
- El reparto entre caminos es proporcional en **amenaza** (no en número de naves), en cada oleada y en el nivel entero. No vale una oleada entera con casi todo por un camino.
- Los caminos más cortos (más cerca de la estación) reciben menos amenaza, en proporción a su longitud. Un camino a un tercio de distancia no puede recibir lo mismo que el largo.
- Que lo que viene por cada camino no se pueda dar por sabido: si por A vienen siempre tanques y por B siempre masas, el jugador especializa y el nivel lo gana saber lo que viene, no la estrategia. Hay que invertir las pruebas (pocos tanques por A y muchas rápidas frágiles por B, y luego al revés), dentro de una oleada o entre oleadas. Saber lo que viene ayuda, pero no resuelve el nivel ni trozos de él.
- Solapar grupos por varios caminos a la vez (pausa negativa) se alterna con grupos que van de uno en uno: si siempre se solapa, el área gana a todo.

## Alcances
Una nave rápida (velocidad `vr`) que sale `t` segundos después de una lenta (`vl`) la alcanza a `d = t · vr · vl / (vr − vl)` px del inicio del camino. Si `d` es mayor que la longitud del camino, no la alcanza. El tiempo `t` va de la salida de la última lenta a la de la primera rápida: separación del grupo (`spawn_spacing.tres`) × (naves − 1) + `pause_after`. Con este cálculo se elige en qué tramo del camino, y cerca de qué casillas, se juntan.
