# Babel

[Abrir](https://franpiaggio.github.io/demos/babel/) · [La torre](https://franpiaggio.github.io/demos/babel/#21) · [El mar de nubes](https://franpiaggio.github.io/demos/babel/#33) · [Los caminos de luz](https://franpiaggio.github.io/demos/babel/#47) · [La persona contra el sol](https://franpiaggio.github.io/demos/babel/#65) · [El pozo](https://franpiaggio.github.io/demos/babel/#78) · [La puerta](https://franpiaggio.github.io/demos/babel/#103) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Babel. Una torre redonda de hormigón sale de un mar de nubes y se pierde en otro, con el sol detrás y la luz que la atraviesa por ranuras" width="100%">](https://franpiaggio.github.io/demos/babel/)

Una torre redonda y hueca de dos kilómetros de ancho. No se le ve ni la base ni la punta: sale de un mar de nubes y se mete en otro. La recorre una sola escalinata en espiral, con columnas de cien metros. El sol está siempre bajo y no se mueve. En cada vuelta la atraviesa de lado a lado por una ranura, sale por la cara en sombra y deja un camino de luz sobre las nubes. Adentro hay un pozo con un puente por vuelta, y en uno de esos puentes hay una sola persona.

La cámara sube los dos minutos enteros y no llega. Cruza las nubes, encuentra una puerta encendida y sale a la misma escalinata, con la misma persona, tres kilómetros más arriba.

La torre sale de la que pintó Pieter Bruegel en 1563, que también es una sola rampa. El pozo de galerías que no termina hacia ningún lado, de *La biblioteca de Babel*, de Jorge Luis Borges. El resto del diseño es propio.

Dura dos minutos y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las trece partes. |
| `#65` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | La persona sube por la escalinata, entre las barras de luz que dejan las columnas. |
| 12 | La cámara sale por el hueco entre dos columnas. |
| 21 | La torre entre los dos mares de nubes. |
| 33 | Da la vuelta hacia el lado de la sombra. |
| 47 | El sol se tapa y aparecen los caminos de luz. |
| 54 | Entra en uno. El sol vuelve a verse del otro lado de la torre. |
| 65 | La persona en el puente, justo delante del sol. |
| 78 | El pozo hacia abajo. |
| 88 | Sube al lado de la luz. Cada puente está girado 36 grados respecto del anterior. |
| 97 | Cruza el mar de nubes de arriba. |
| 103 | Una sola puerta encendida en la pared del pozo. |
| 109 | El pasaje que lleva a la escalinata. |
| 116 | La misma persona, tres kilómetros más arriba. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **La espiral.** La torre entera se dibuja con dos medidas: el ángulo, y la altura contada desde la rampa. Así una vuelta cuesta lo mismo que todas y la espiral no tiene costura.
2. **El bucle.** Todo se repite cada cinco vueltas, que son 3000 metros. La cámara termina 3000 metros más arriba de donde empezó y el lugar es idéntico. La historia del antialias descuenta ese salto, así que tampoco se nota ahí.
3. **Las sombras.** La luz no tiene componente lateral: un rayo entra con la misma x con la que llega. Con eso la sombra de las columnas, las vigas, los contrafuertes y las losas sale en una cuenta, sin seguir otro rayo hasta el sol. La revisé en doce momentos contra un cálculo que sí lo sigue: difieren en el uno por ciento de la imagen o menos, y siempre en bordes.
4. **La escalinata.** La rampa sube casi con la misma inclinación que el sol. En rigor, cada escalón le haría sombra al de abajo y se iluminaría solo un borde de treinta centímetros. Acá se ilumina casi la mitad de cada huella, para que se lean las barras de luz. Por la misma razón no hay baranda: una de un metro dejaría a oscuras casi todo el piso. Los escalones se dibujan al sombrear y no están en la geometría.
5. **Los caminos de luz.** Lo que junta la mirada al cruzarlos se integra por fórmula, como un tren de pulsos con bordes suaves. No deja grano. Cada puente deja detrás una lámina de sombra. La sombra de la torre en el aire es una franja, y el rayo se parte en los tramos con y sin sol.
6. **Las nubes.** Las de abajo tienen volumen y se recorren en pasos. Las de arriba son un plano con relieve, y la torre toma su color a medida que se acerca: por eso no se ve dónde termina.
7. **La persona contra el sol.** Entre los segundos 57 y 70 la cámara sube exactamente con la inclinación de la luz. El sol queda siempre detrás de ella. Nunca está a menos de 90 metros.
8. **Los rayos rasantes.** La distancia al piso, al techo y a las paredes planas se calcula en la dirección de la mirada. El promedio queda entre 2 y 12 pasos por píxel.
9. **La exposición.** Es parte del camino de la cámara y cambia de a poco. El sol no se mueve, así que no hay saltos de luz.
10. **Sonido.** Una nota que sube siempre y no llega nunca: siete octavas que suben juntas, y mientras las de arriba se apagan entran otras por abajo. Hace una octava cada cuarenta segundos, así que al cerrar el bucle dio tres justas. Encima, un coro oscuro y viento.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- *La torre de Babel*, de Pieter Bruegel el Viejo (1563), en el [Kunsthistorisches Museum](https://www.khm.at/en/objectdb/detail/323/).
- *La biblioteca de Babel*, de Jorge Luis Borges (1941), en [History of Information](https://historyofinformation.com/detail.php?id=2149).
- El sonido que sube sin fin es de Roger Shepard, y la versión continua, de Jean-Claude Risset. En [Wikipedia](https://en.wikipedia.org/wiki/Shepard_tone).
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
