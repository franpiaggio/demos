# Fanal

[Abrir](https://franpiaggio.github.io/demos/fanal/) · [La torre](https://franpiaggio.github.io/demos/fanal/#21) · [El farero](https://franpiaggio.github.io/demos/fanal/#33) · [El otro mar](https://franpiaggio.github.io/demos/fanal/#38) · [Todas las demos](../)

[<img src="cover.jpg" alt="Un faro altísimo sobre una isla de basalto, en medio de una tormenta. Adelante, un barco chico entre las olas" width="100%">](https://franpiaggio.github.io/demos/fanal/)

Fanal es el farol grande de un puerto, y también la campana de vidrio que cuida una luz del viento. Acá es las dos cosas: un faro de setecientos metros en medio de una tormenta y, adentro de su lámpara, otro mar con otro faro igual, 48 veces más chico.

La cámara pasa al lado de un barco de pesca, sube por la torre y cruza el vidrio. Del otro lado está la misma tormenta y la toma vuelve a empezar. Los rombos que se ven en el cielo son la reja del fanal de afuera.

Es una sola toma de 56 segundos, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pausar o seguir. |
| Mantener apretado | Frenar mientras dura. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Saltar de un momento a otro. |
| `Espacio` | Pausar o seguir. |
| `#33` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## La toma

| Segundo | Qué se ve |
| --- | --- |
| 0 | Un barco de veinte metros entre olas de sesenta. Al fondo, el faro. |
| 12 | La torre desde abajo, con la luz girando arriba. |
| 21 | Las ventanas y la rampa que da vueltas por afuera. |
| 33 | El balcón. Al lado de la lámpara hay alguien parado con una linterna. |
| 38 | Adentro del vidrio hay un mar, y en el medio otro faro. |
| 43 | La cámara cruza la reja. |
| 49 | La otra tormenta, desde arriba. |
| 56 | Otra vez al lado del barco. |

## Cómo está hecha

1. **Un faro adentro de otro.** `faro()` describe el mar, la isla, la torre y la reja. Cada rayo lo recorre en hasta tres medidas: el faro de afuera, el que está en su lámpara y el que está en la lámpara de ese.
2. **El mar.** En cada cuadro se suman cincuenta olas, 22 largas y 28 cortas, y queda guardado un mapa con el alto, las pendientes y la espuma. Cada ola da una cantidad entera de vueltas por bucle, así que el final empalma con el principio.
3. **La isla.** Son columnas de basalto de seis caras. El rayo pasa de una a la de al lado sin revisar las demás.
4. **La luz.** Dos hojas opuestas que giran. Siempre salen del centro del mar más chico, y se ven porque hay bruma, rocío y un techo de nubes en el camino.
5. **El barco.** Se apoya en las mismas olas que se ven: de ahí salen su altura y su inclinación.
6. **Lo que da el tamaño.** Las ventanas, las gaviotas alrededor de la lámpara, la lluvia cerca de la cámara y la persona del balcón.
7. **Volver a empezar.** En el segundo 56 la cámara está en el mar chico justo donde estaba en el grande en el 0, y ahí se cambia la medida: todo pasa a ser 48 veces más grande.
8. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso guarda a qué distancia está cada punto y busca dónde caía antes de que se moviera la cámara.
9. **Tamaño justo.** Al abrir se prueban dos momentos para ver cuánto tarda la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.
