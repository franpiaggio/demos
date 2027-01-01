# Péndola

[Abrir](https://franpiaggio.github.io/demos/space/pendola/) · [La pared de ventanas](https://franpiaggio.github.io/demos/space/pendola/#10) · [Los cañones](https://franpiaggio.github.io/demos/space/pendola/#14) · [El dibujo entero](https://franpiaggio.github.io/demos/space/pendola/#18) · [El desierto de arriba](https://franpiaggio.github.io/demos/space/pendola/#27) · [Volver a Space](../)

[<img src="cover.jpg" alt="Un peso de hormigón colgado de ocho tensores sobre un desierto cruzado por cañones curvos. En el medio del dibujo hay una ciudad redonda" width="100%">](https://franpiaggio.github.io/demos/space/pendola/)

La péndola es la pieza que va y viene en un reloj. También se llaman así las varillas que sostienen el piso de un puente colgante. Acá es un peso de hormigón del tamaño de una montaña, colgado sobre un desierto de sal. Cada vez que pasa, la punta deja un cañón.

Con arena se hizo de verdad. En 1851 Foucault colgó una bola de plomo con una punta abajo, que marcaba cada pasada. A los pocos minutos las marcas ya se cruzaban.

Arriba del peso hay otro desierto igual, 48 veces más chico, con su propia péndola. La cámara baja ahí y la toma vuelve a empezar.

Es una sola toma de 36 segundos, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pausar o seguir. |
| Mantener apretado | Frenar mientras dura. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Saltar de un momento a otro. |
| `Espacio` | Pausar o seguir. |
| `#18` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## La toma

| Segundo | Qué se ve |
| --- | --- |
| 0 | El peso viene a contraluz, con la estrella al lado. |
| 3 | Tapa la estrella y su sombra cruza la ciudad. |
| 10 | Pasa por arriba de la cámara: una pared de ventanas. |
| 12 | Se aleja, ahora con la luz de frente. |
| 14 | La cámara sube inclinada y aparecen los cañones. |
| 18 | El dibujo entero, con la ciudad en el medio. |
| 25 | Arriba del peso hay otro desierto con el mismo dibujo. |
| 29 | La cámara pasa entre los tensores. El mundo de afuera se va apagando. |
| 34 | Otra vez al ras del suelo, en el desierto chico, con la estrella de nuevo a la vista. |

## Cómo está hecha

1. **Un objeto adentro de otro.** `peso()` describe el peso con su desierto arriba, y se dibuja tres veces: el que hace de mundo, el que cuelga y el más chico. Las cuentas se hacen siempre desde el centro del desierto de arriba, para no perder decimales.
2. **El dibujo.** `figura()` es una elipse que gira 30 grados en cada ida y vuelta. A las doce se cierra. Como nunca pasa por el medio, ahí queda lugar para la ciudad.
3. **Los cañones.** Al abrir, la placa dibuja el recorrido en 2400 tramos y guarda a qué distancia está cada punto. De ahí salen la profundidad, los bordes levantados y las paredes gastadas.
4. **Caminar rápido.** Cada punto del suelo guarda qué tan abierto es el cono vacío que tiene encima. Con eso el rayo sabe cuánto puede avanzar sin saltearse un borde. Antes hay una pasada gruesa, a un octavo de la resolución, que saltea el aire.
5. **La ciudad.** `ciudadela()` acomoda manzanas en anillos alrededor de una torre. Los techos y las ventanas no son volumen: se calculan al pintar, y de lejos se juntan en un tono.
6. **La luz.** La estrella no se mueve, así que el horizonte de cada punto del desierto se calcula una sola vez. La sombra del peso es una cuenta exacta y también corta la bruma.
7. **La bruma y el polvo.** Está pegada al suelo y se suma en doce paradas por rayo. La punta levanta polvo por donde acaba de pasar.
8. **Lo que da el tamaño.** Pueblos en los bordes de los cañones, ventanas en las caras oscuras, balizas en los tensores y barcos que dan vueltas alrededor del peso. Son puntos sueltos que se esconden detrás de lo que tengan adelante.
9. **Volver a empezar.** El péndulo da menos de una vuelta por bucle. En el segundo 36 el chico está justo donde estaba el grande en el 0, y ahí se cambia la medida: todo pasa a ser 48 veces más grande.
10. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso guarda a qué distancia está cada punto y busca dónde caía antes de que se moviera la cámara.
11. **Tamaño justo.** La página trae una estimación de cuánto tarda cada parte de la toma. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.

## Referencias

- El [péndulo de Foucault](https://artsandculture.google.com/asset/pendulum/cAH7GBni4zbMZA) del Musée des Arts et Métiers, por la punta que marca la arena.
