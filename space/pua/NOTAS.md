# Púa

[Abrir](https://franpiaggio.github.io/demos/space/pua/) · [La púa en el surco dorado](https://franpiaggio.github.io/demos/space/pua/#14) · [La cápsula y el planeta](https://franpiaggio.github.io/demos/space/pua/#25) · [El disco dorado entero](https://franpiaggio.github.io/demos/space/pua/#43) · [La púa en el surco negro](https://franpiaggio.github.io/demos/space/pua/#61) · [Volver a Space](../)

[<img src="cover.jpg" alt="Un disco dorado con un planeta celeste de etiqueta. Un brazo enorme, con una ciudad encima y una luna de contrapeso, apoya en el surco una púa de diamante" width="100%">](https://franpiaggio.github.io/demos/space/pua/)

Un planeta con anillos que es un disco. Los anillos son un solo surco en espiral, el planeta hace de etiqueta y un brazo, con una luna de contrapeso, apoya la púa.

La cámara siempre se aleja. Al salir se ve que todo eso estaba adentro del diamante de otra púa, apoyada en un disco dorado. Y ese también está adentro de un diamante, apoyado en el disco negro del principio.

Es una sola toma de 92 segundos, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pausar o seguir. |
| Mantener apretado | Frenar mientras dura. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Saltar de un momento a otro. |
| `Espacio` | Pausar o seguir. |
| `#25` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## La toma

| Segundo | Qué se ve |
| --- | --- |
| 0 | El disco negro entero, con el planeta de etiqueta y la luna de contrapeso. |
| 8 | La cámara atraviesa una cara del diamante. Las líneas finas que cruzaban el cielo eran sus aristas. |
| 15 | La púa apoyada en el surco dorado, con la estrella atrás. |
| 25 | Arriba pasa la cápsula y atrás asoma el otro planeta. |
| 33 | El brazo entero sobre el disco, que espeja al planeta. |
| 46 | El disco dorado completo, en el mismo encuadre que el del principio. |
| 61 | La púa otra vez de cerca, ahora en el surco negro. |
| 92 | El disco negro del principio. |

## Cómo está hecha

1. **Un disco adentro del otro.** Cada uno mide 0,0022 veces el de afuera y tiene su propio reloj, que arranca 46 segundos después. La cámara se mueve alrededor del único punto que queda en el mismo lugar al pasar de uno a otro, así que alejarse es sumar siempre el mismo número. A los 92 segundos ya pasaron los dos.
2. **El surco.** El disco es un aro plano. Al pintar, cada píxel baja con unos pocos rayos hasta la pared del surco y ahí se calcula la luz. De cerca se ven cañones. De lejos, la misma cuenta da el brillo en abanico que tienen los discos.
3. **Lo que está grabado.** `musica()` corre las paredes con tres ondas de distinto largo, más fuertes en unas partes que en otras.
4. **El diamante.** Son 33 planos. De esa lista salen los triángulos, los rebotes de la luz adentro, las manchas claras que deja en el surco y la cuenta de si la cámara está adentro o afuera.
5. **El cruce.** Primero se dibuja el mundo de adentro. Después el de afuera, y el diamante lee la primera imagen. Recién salida la cámara, la cara ocupa todo el cuadro y todavía no dobla la luz. La va doblando de a poco, a medida que queda lejos, y por eso el cambio no se nota.
6. **Los reflejos.** `entorno()` contesta qué hay en una dirección: el planeta, el disco o el cielo. La usan el metal y el diamante. El disco pregunta sólo por el planeta, y por eso lo espeja en los surcos.
7. **El planeta.** Al abrir, la placa dibuja las franjas y los remolinos en las seis caras de un cubo. En el polo hay un remolino de seis lados, que hace de agujero del disco.
8. **La velocidad.** El disco gira más despacio cuanto más cerca está la cámara. Si no, el surco pasaría volando.
9. **Una sola luz.** La estrella se corre unos grados a lo largo de la toma. De cerca queda atrás de la púa y de lejos entra más de costado.
10. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso cada punto guarda dónde estaba antes, también los que giran con el disco.
11. **Tamaño justo.** La página trae una estimación de cuánto tarda cada parte de la toma. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.

## Referencias

- El [disco de oro de las Voyager](https://science.nasa.gov/mission/voyager/voyager-golden-record-overview), por el disco dorado.
- El [hexágono de Saturno](https://science.nasa.gov/mission/cassini/science/saturn/hexagon-in-motion), por el remolino del polo.
