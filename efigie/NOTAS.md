# Efigie

[Abrir](https://franpiaggio.github.io/visualizador/efigie/) · [La estatua](https://franpiaggio.github.io/visualizador/efigie/#26) · [La mano y el águila](https://franpiaggio.github.io/visualizador/efigie/#42) · [La cara](https://franpiaggio.github.io/visualizador/efigie/#52) · [La mole](https://franpiaggio.github.io/visualizador/efigie/#70) · [El pozo](https://franpiaggio.github.io/visualizador/efigie/#96) · [Contra el sol](https://franpiaggio.github.io/visualizador/efigie/#136) · [En Shadertoy](https://www.shadertoy.com/view/7csfDB) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Efigie. Una estatua de piedra sentada en un trono de hormigón, con una esfera y un águila en la mano, sobre una ciudad de arena, y un edificio escalonado detrás entre la bruma" width="100%">](https://franpiaggio.github.io/visualizador/efigie/)

La estatua de un tirano, de novecientos metros, sentada en medio de una ciudad de arena. Tiene los dos antebrazos sobre los apoyabrazos. Con una mano agarra la punta redonda de la piedra. En la otra sostiene una esfera que se raja bajo los dedos, con un águila parada encima. El trono tiene tres hojas de hormigón a cada lado, que le pasan la cabeza por más de trescientos cincuenta metros. Detrás, al final de una avenida, hay una mole escalonada de 1600 metros con un pozo negro en la cima. Hay una sola persona en todo el lugar.

Es un homenaje a *Dune*, la novela de Frank Herbert, y a la idea de un hombre al que convierten en ídolo. La figura, el trono, la esfera y el águila son un diseño propio, y no copian los de ninguna película.

Dura dos minutos y cuarenta y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin modelos, texturas ni descargas. La escultura se calcula al abrir la página. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las dieciséis partes. |
| `#42` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | La persona camina hacia la estatua, entre dos hileras de hojas de piedra. |
| 14 | La cámara sube y aparece la ciudad. |
| 26 | La figura entera, con la mole atrás. |
| 42 | La mano con la esfera y el águila. La persona está parada entre las garras. |
| 52 | La cara, de frente. |
| 60 | Pasa por detrás del hombro y sale hacia la avenida. |
| 70 | La mole, con la rampa que sube hasta la cima. |
| 88 | Los contrafuertes y las ventanas, de cerca. |
| 96 | El pozo. |
| 108 | La vuelta sobre la ciudad. |
| 118 | El trono, de espaldas. |
| 128 | Pasa por encima del brazo izquierdo, con el sol de frente. |
| 136 | El sol entre las alas del águila. La persona está en la punta de una de ellas. |
| 147 | Da la vuelta por el lado de la sombra y baja otra vez al camino. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **La escultura.** El cuerpo, la cabeza, las manos, la coraza y las hombreras son fórmulas de distancia, demasiado pesadas para medirlas en cada cuadro. Se calculan una sola vez al abrir la página y quedan guardadas en siete volúmenes. Primero se hace cada uno a un cuarto de tamaño, y así la pasada fina se saltea todo lo que está lejos de la piedra.
2. **Lo más fino que el volumen.** Las uñas, las arrugas de los nudillos, las rajas de la esfera, el águila entera y el trono no entran en esos volúmenes: se miden en el momento, con fórmulas exactas.
3. **Las manos.** Las dos salen de las mismas medidas. Un cálculo aparte cierra cada dedo hasta que la yema apoya: en una mano, sobre la esfera; en la otra, sobre la punta redonda del apoyabrazos. De cada punto de apoyo en la esfera sale una raja.
4. **La ciudad.** Son más de cien mil casas y no se miden con distancias. El rayo salta de barrio en barrio y de lote en lote, y prueba la caja de cada una.
5. **La mole.** Cajas de paredes inclinadas, resueltas con una cuenta. Las ventanas, los nichos y el pozo se dibujan al sombrear, pero tienen fondo de verdad: se ven sus paredes de adentro y la luz entra hasta donde llega.
6. **Las sombras.** Todo le hace sombra a todo: la figura, el trono, las hojas, la mole y las casas. La sombra que queda colgada en el polvo está guardada en otro volumen, que también se calcula una sola vez.
7. **La persona.** Está siempre lejos. La cámara nunca se le acerca a menos de 90 metros.
8. **La exposición.** Es parte del camino de la cámara y cambia de a poco. El sol no se mueve, así que no hay saltos de luz.
9. **Sonido.** Una respiración muy lenta, viento con arena, un coro grave y un tambor lejano que marca el paso. Frente a la cara y sobre el pozo, un murmullo que no dice nada.

[La versión de Shadertoy](https://www.shadertoy.com/view/7csfDB) está repartida en seis pasadas. Allá los volúmenes de la escultura van cortados en láminas, sobre las seis caras de un cubemap.

## Referencias

- *Dune*, de Frank Herbert (1965).
- La postura de los brazos y la mano izquierda, de la [estatua de Abraham Lincoln](https://commons.wikimedia.org/wiki/File:Lincoln_statue,_Lincoln_Memorial.jpg) de Daniel Chester French. La otra mano, de [una foto de una mano con una pelota de tenis](https://commons.wikimedia.org/wiki/File:Tennis_ball_in_hand_-_2011_Japan_Open.jpg).
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
