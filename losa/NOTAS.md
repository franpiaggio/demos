# Losa

[Abrir](https://franpiaggio.github.io/demos/losa/) · [Desde arriba](https://franpiaggio.github.io/demos/losa/#16) · [El desierto de arriba](https://franpiaggio.github.io/demos/losa/#33) · [La sombra](https://franpiaggio.github.io/demos/losa/#45) · [La luz vuelve](https://franpiaggio.github.io/demos/losa/#70) · [El pilar](https://franpiaggio.github.io/demos/losa/#93.5) · [Con el código en pantalla](codigo/NOTAS.md) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Losa, una persona sube una duna debajo de un techo de hormigón, y por un hueco caen el sol y la arena" width="100%">](https://franpiaggio.github.io/demos/losa/)

Un techo de hormigón sin fin, a 400 metros de altura. Lo sostienen pilares que miden 52 metros de ancho en el pie y 220 arriba, como pirámides escalonadas puestas al revés. Por los huecos cae la arena del desierto que hay encima y entra el sol. Una sola persona sube la duna. Una tormenta la tapa, y cuando vuelve la luz está otra vez abajo, subiendo. El diseño es propio y no copia un monumento real.

Dura dos minutos y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las doce partes. |
| `#45` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | La persona sube por el lomo de la duna. |
| 17 | La cámara pasa por encima de ella y se ven las dunas que siguen. |
| 21 | Entra en el haz, de frente al sol. |
| 31 | Arriba hay otro desierto. Las puntas de los pilares asoman como lápidas. |
| 35 | En el horizonte aparece una franja de polvo, que crece. |
| 47 | La sombra de la tormenta cruza el campo de pilares. |
| 52 | El polvo tapa todo y la cámara vuelve a bajar por el hueco. |
| 59 | A oscuras. La arena cae por todo el borde. Hay dos relámpagos. |
| 68 | La luz vuelve desde el fondo, hueco por hueco. |
| 82 | Llega a la duna. La persona está otra vez abajo. |
| 94 | Un pilar, visto desde el pie. |
| 107 | La duna otra vez. |

## Cómo está hecho

El hormigón, el antialias temporal y el bucle son los de [Vela](../vela/NOTAS.md). Esto es lo nuevo:

1. **Los haces.** Cada uno es un cilindro inclinado. `under()` calcula exacto el tramo de cada rayo que lo cruza, sin avanzar de a pasos, así que no deja grano. Las vetas de adentro son un ruido que solo cambia de un rayo de sol a otro.
2. **El ángulo del sol.** La luz que entra por un hueco cae en la duna del hueco anterior. Para saber si un punto tiene sol alcanza con dos distancias: una a la boca de arriba y otra a la de abajo.
3. **La arena que cae.** `falls()` cruza el rayo con una cortina y le suma ruido que baja a 26 metros por segundo. El dibujo se repite una cantidad justa de veces en dos minutos, por eso no salta al volver a empezar.
4. **La duna.** El lomo es una curva en S. La persona camina sobre esa misma curva y sus huellas también salen de ahí. El antialias la busca donde estaba en el cuadro anterior y promedia vecinos a su alrededor, para que no quede borroneada ni punteada.
5. **La tormenta.** El muro es una superficie deformada con bultos de ruido, no un volumen. Lo ilumina el cielo desde arriba, y el sol se ve a través del borde. Empieza a cuatro kilómetros y medio, bajo y casi borrado por la bruma, y gana altura mientras se acerca. El polvo suelto llega antes que el muro.
6. **La sombra.** `lightAt()` dice cuánta luz entra por cada hueco. La usan los haces, el rebote en los pilares y el desierto de arriba.
7. **Sonido.** Cada hueco tiene una voz de un mismo acorde. Cuando la tormenta lo tapa se calla, y cuando vuelve la luz se suma otra vez. También hay arena, viento, dos truenos, pasos y el quejido de un pilar.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
