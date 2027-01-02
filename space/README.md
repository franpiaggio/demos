# [Space](https://franpiaggio.github.io/demos/space/)

Una nave cruza los tres planos. Buscá el punto de luz azul que se aleja del planeta hacia la espiral. Vuelve a aparecer por encima de los anillos y frente al agujero negro.

[Ver los tres planos seguidos · 1 min 12 s](https://franpiaggio.github.io/demos/space/viaje/)

| Plano | Cómo se forma la imagen | Capas |
| --- | --- | --- |
| [Espira](https://franpiaggio.github.io/demos/space/viaje/?plano=espira) | El borde del planeta sale por la esquina inferior derecha. La cámara mira un disco inclinado a través de varias capas de estrellas y polvo. Los brazos cercanos ocultan parte del núcleo. | [Núcleo, brazos, polvo y estrellas](https://franpiaggio.github.io/demos/space/viaje/?plano=espira&making=1) |
| [Roche](https://franpiaggio.github.io/demos/space/viaje/?plano=roche) | Los anillos pasan por delante del planeta y desaparecen detrás de él. Las intersecciones de cada rayo con la esfera y los anillos determinan qué queda en sombra. | [Esfera, anillos, bandas y atmósfera](https://franpiaggio.github.io/demos/space/viaje/?plano=roche&making=1) |
| [Horizonte](https://franpiaggio.github.io/demos/space/viaje/?plano=horizonte) | La cámara retrocede hasta mostrar cómo la luz del disco llega por dos caminos. El shader integra los rayos en una geometría de Schwarzschild. El fondo estelar y el resplandor son aproximaciones visuales. | [Captura, lente, disco y resplandor](https://franpiaggio.github.io/demos/space/viaje/?plano=horizonte&making=1) |

Cada plano dura 24 segundos. El recorrido usa cortes directos. Las posiciones y las escalas son decisiones de encuadre.

## Controles

Tocá la pantalla o mové el mouse para ver la barra. Arrastrá para cambiar el ángulo y usá dos dedos o la rueda para acercarte. La cámara retoma su encuadre al soltar.

- Doble toque o espacio para pausar y seguir.
- Flechas para moverte dos segundos y R para volver al principio.
- 1, 2 y 3 para repetir un plano. 0 para volver al recorrido.
- M para explorar las capas con las flechas de la barra. F para pantalla completa si el navegador lo permite.

Podés abrir [la galaxia en pausa](https://franpiaggio.github.io/demos/space/viaje/?plano=espira&t=14&pausa=1). El parámetro `t` indica segundos desde el comienzo del plano elegido o del recorrido completo.

## Código

Abrí [viaje/index.html](viaje/index.html) con WebGL 2. El visor contiene el código de los tres fragment shaders en los bloques `glsl-espira`, `glsl-roche` y `glsl-horizonte`. Cada cuadro se calcula en un triángulo de pantalla completa sin cargar modelos ni texturas. Las portadas son fotogramas del render y se usan como vista previa mientras inicia WebGL.

La resolución se adapta al tiempo entre cuadros. El visor respeta la preferencia de movimiento reducido e inicia en pausa cuando está activa.

Si WebGL 2 está desactivado, el visor reproduce una versión horizontal en video de cada plano. La pausa, la velocidad y la barra de tiempo siguen disponibles. La cámara libre y las capas requieren el render en tiempo real.

## Crómlech

[<img src="cromlech/cover.jpg" alt="Veinte losas negras paradas en círculo alrededor de un agujero negro, con la luz que sale entre ellas y sombras largas sobre el polvo" width="100%">](https://franpiaggio.github.io/demos/space/cromlech/)

[Crómlech](https://franpiaggio.github.io/demos/space/cromlech/) es una pieza aparte, de 80 segundos y con sonido. Una sola toma que siempre se aleja: el núcleo de un generador, la pared con ciudades que lo tiene adentro, y esa pared es una de veinte losas alrededor de un agujero negro. El recorrido, los gestos y cómo está hecha están en [sus notas](cromlech/NOTAS.md).

## Gnomon

[<img src="gnomon/cover.jpg" alt="Una torre negra partida al medio con una estrella justo arriba de la punta. Su sombra cae hacia adelante, entre dos losas con ciudades prendidas" width="100%">](https://franpiaggio.github.io/demos/space/gnomon/)

[Gnomon](https://franpiaggio.github.io/demos/space/gnomon/) también es una sola toma de 80 segundos que siempre se aleja, con sonido. Empieza en el farol de alguien que camina en una fila, sobre una línea de luz. La línea sale de una torre partida, la torre es la aguja de un reloj de sol y el reloj es uno de cientos alrededor de una estrella. El recorrido, los gestos y cómo está hecha están en [sus notas](gnomon/NOTAS.md).

## Limbo

[<img src="limbo/cover.jpg" alt="Un planeta de nubes a contraluz, casi todo en sombra. Un anillo de cientos de hilos le pasa por delante y se corta donde cae la sombra del planeta" width="100%">](https://franpiaggio.github.io/demos/space/limbo/)

[Limbo](https://franpiaggio.github.io/demos/space/limbo/) son siete planos lentos de un gigante de nubes con anillos, casi todos de lejos: el anillo de canto que se abre, una tormenta, la cara de noche, una luna que barre un hueco, torres a contraluz y un eclipse. Dura 80 segundos. Los gestos y cómo está hecha están en [sus notas](limbo/NOTAS.md).

## Clepsidra

[<img src="clepsidra/cover.jpg" alt="Dos planetas de nubes casi pegados. Una columna de vapor cae de uno al otro en el centro de un huracán, y una nave de carga chica pasa por delante" width="100%">](https://franpiaggio.github.io/demos/space/clepsidra/)

[Clepsidra](https://franpiaggio.github.io/demos/space/clepsidra/) es una sola toma de 96 segundos. Dos planetas casi se tocan y las nubes de uno caen en el otro por una columna que gira. La estrella cruza justo por detrás, la cámara se mete entre los dos huracanes y al alejarse se ven pasar las fases. Los gestos y cómo está hecha están en [sus notas](clepsidra/NOTAS.md).

## Péndola

[<img src="pendola/cover.jpg" alt="Un peso de hormigón colgado de ocho tensores sobre un desierto cruzado por cañones curvos. En el medio del dibujo hay una ciudad redonda" width="100%">](https://franpiaggio.github.io/demos/space/pendola/)

[Péndola](https://franpiaggio.github.io/demos/space/pendola/) es una sola toma de 36 segundos. Un peso de hormigón del tamaño de una montaña va y viene colgado de un cable, y su punta deja cañones en un desierto de sal. Al subir se ve el dibujo entero, con una ciudad en el medio. Arriba del peso hay otro desierto igual, 48 veces más chico, y la cámara baja ahí para volver a empezar. Los gestos y cómo está hecha están en [sus notas](pendola/NOTAS.md).

## Relámpago

[<img src="relampago/cover.jpg" alt="Un planeta de nubes envuelto en un cierre en espiral. Alrededor, la cáscara de hormigón que lo tenía adentro, abierta en una tira con dientes" width="100%">](https://franpiaggio.github.io/demos/space/relampago/)

[Relámpago](https://franpiaggio.github.io/demos/space/relampago/) es una sola toma lenta de 60 segundos. Un planeta de nubes es un solo cierre en espiral, y una máquina con una ciudad encima lo recorre y lo abre. Adentro cuelga otro, todo de hormigón, con su propio cierre, y adentro de ese está otra vez el primero. Los gestos y cómo está hecha están en [sus notas](relampago/NOTAS.md).

## Púa

[<img src="pua/cover.jpg" alt="Un disco dorado con un planeta celeste de etiqueta. Un brazo enorme, con una ciudad encima y una luna de contrapeso, apoya en el surco una púa de diamante" width="100%">](https://franpiaggio.github.io/demos/space/pua/)

[Púa](https://franpiaggio.github.io/demos/space/pua/) es una sola toma lenta de 92 segundos. Un planeta con anillos es un disco, con un solo surco en espiral y un brazo que apoya la púa. La cámara se aleja y todo eso estaba adentro del diamante de otra púa, apoyada en un disco dorado, que a su vez está adentro del diamante de la que toca el disco negro del principio. Los gestos y cómo está hecha están en [sus notas](pua/NOTAS.md).
