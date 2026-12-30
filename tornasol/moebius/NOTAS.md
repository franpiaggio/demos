# Möbius

[Abrir la pieza](https://franpiaggio.github.io/demos/tornasol/moebius/?v=2#7) · [Ir al corte](https://franpiaggio.github.io/demos/tornasol/moebius/?desde=38&v=2#7) · [Volver a Tornasol](../)

[<img src="cover.jpg?v=2" alt="El mar de luz rubí y turquesa se abre por el centro de la cinta de Möbius" width="100%">](https://franpiaggio.github.io/demos/tornasol/moebius/?desde=38&v=2#7)

El vuelo empieza sobre las olas de [Órbita](../orbita/). Cuando la cámara se aleja, se ve la media vuelta que da la superficie antes de cerrarse. La cinta se abre a lo largo de su línea central. Las dos mitades siguen unidas por la torsión y forman un solo lazo del doble de largo.

## Recorrido

| Segundos | Imagen y sonido |
| --- | --- |
| 0 a 12 | Un hilo blanco se abre en hebras rubí, turquesa y doradas. Aparecen las primeras notas del piano. |
| 12 a 26 | Las hebras se levantan como olas. Los acordes se acortan a medida que el vuelo gana velocidad. |
| 26 a 38 | La cámara sube hasta que entra la cinta entera en cuadro. Se sostienen las cuerdas. |
| 38 a 48 | La cinta se abre. Suena una frase de seis notas a la izquierda y vuelve en orden inverso a la derecha. La música casi se apaga. |
| 48 a 55 | Entra un acorde de re mayor. El lazo se repite en profundidad y la cámara atraviesa los pliegues. |
| 55 a 64 | La cámara se acerca a una hebra hasta que vuelve a ocupar toda la pantalla. El piano retoma la frase que precedía al vuelo. |

La primera pasada dura 64 segundos. Las siguientes empiezan en el segundo 12 y duran 52 segundos. Las ondas siguen moviéndose durante el empalme.

## Controles

Tocá la pantalla para activar o silenciar el sonido. En el teclado, **Espacio** pausa, **←** y **→** saltan entre momentos del recorrido y **M** controla el sonido. Con la opción de reducir movimiento activada, la imagen queda en pausa hasta que toques la pantalla o pulses Espacio.

Con `?desde=38` podés empezar en el segundo 38. El número en `#7` elige las formas de la portada. También funcionan los [parámetros de Tornasol](../NOTAS.md#variantes).

En navegadores sin WebGL 2 se reproduce [una grabación](recorrido.mp4?v=2) con la semilla 7 en horizontal. Conserva el sonido, las teclas, el ritmo y el segundo de inicio. La paleta y las formas están fijas. Los navegadores que dibujan la escena en tiempo real no descargan el video.

## Cómo se abre la cinta

La versión en tiempo real está completa en [index.html](index.html). El bloque `scene` es un fragment shader de una pasada, sin texturas. Se puede pegar en **Image** de Shadertoy. La página sintetiza la música con Web Audio.

La sección transversal gira un ángulo `h(a) = a/2 + TWIST · sin(a)`. Al avanzar una vuelta, la sección da media vuelta y el punto de coordenada transversal `v` pasa a ocupar el lugar de `−v`. La función `section` calcula esas coordenadas para cada rayo. Al abrir el corte, se descartan las muestras de la franja central donde `abs(v) < hole`. Las dos franjas restantes se conectan al cabo de una vuelta y vuelven al punto de partida tras dos.

Durante el vuelo por el centro, la misma forma se repite a distintas profundidades. Cada copia gira respecto de la anterior. Al llegar al último pliegue, la cámara vuelve a mirar la superficie de cerca y los hilos de luz se convierten otra vez en olas.
