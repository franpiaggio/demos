# Cenit

[Abrir](https://franpiaggio.github.io/demos/cenit/) · [La noche](https://franpiaggio.github.io/demos/cenit/#28) · [El tajo](https://franpiaggio.github.io/demos/cenit/#38) · [El primer rayo](https://franpiaggio.github.io/demos/cenit/#58) · [Los rayos se cruzan](https://franpiaggio.github.io/demos/cenit/#65) · [El mediodía](https://franpiaggio.github.io/demos/cenit/#84) · [La salida](https://franpiaggio.github.io/demos/cenit/#97) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Cenit. Una persona en el centro de un disco de piedra, adentro de una columna de luz, bajo una bóveda de hormigón con agujeros que parecen estrellas" width="100%">](https://franpiaggio.github.io/demos/cenit/)

Una esfera de hormigón de dos kilómetros y medio, enterrada hasta la mitad en el desierto. Se entra por un tajo de 900 metros de alto. Adentro es de noche aunque afuera sea de día: casi 250 agujeros hacen de estrellas y el piso es agua negra que las duplica. Cada agujero apunta al centro exacto, así que el sol solo pasa cuando queda alineado con uno, y todos los rayos cruzan el mismo punto. Ahí hay una sola persona. La esfera es un reloj, y al mediodía la luz baja por el óculo en una columna.

Las estrellas de día salen del cenotafio para Newton que dibujó Étienne-Louis Boullée en 1784 y nunca se construyó. Los casetones y el óculo, del Panteón de Roma. El resto del diseño es propio.

Dura dos minutos, que son un día entero, y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las doce partes. |
| `#65` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | La persona camina por el lomo de una duna, justo entre la luz y la sombra. |
| 16 | Se pone el sol y la cámara levanta vuelo. |
| 27 | Noche. La calima cruza por delante de la esfera. |
| 38 | La cámara baja al tajo, entre dos muros. |
| 54 | La bóveda. Al principio se ven pocas estrellas: aparecen a medida que uno se acerca al centro. |
| 58 | Amanece y entra el primer rayo. Rebota en el agua y sube del otro lado. |
| 60 | Cada dos segundos y medio se alinea otra fila. Mientras un agujero se tapa, el siguiente se abre. |
| 78 | Silencio. El sol ya pasó la última fila y todavía no llegó al óculo. |
| 82 | La columna de luz entra por la izquierda y avanza hasta el centro. |
| 90 | Mediodía. La cámara sube por adentro de la luz. |
| 103 | Sale por el óculo. |
| 107 | La esfera y el desierto desde arriba. La cámara se aleja hasta la duna del principio. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **El reloj.** `script()` calcula qué agujeros están alineados con el sol y cuánto dejan pasar. Nunca son más de dos, y miden lo justo para que la suma casi no cambie: lo que pierde uno lo gana el siguiente. La sombra de toda la bóveda se reduce a dos rectángulos y un disco.
2. **Los rayos.** La luz que junta la mirada al cruzar un rayo sale por fórmula, sin avanzar de a pasos, así que no deja grano. La columna del mediodía es la intersección de dos discos: la boca de arriba y la de abajo del óculo.
3. **El agua.** Es un espejo. La luz también rebota: cada rayo se calcula dos veces, una de ellas dada vuelta, y por eso se ven en V.
4. **La bóveda.** Los casetones son cuadrados iguales en proyección de Mercator. Con eso, 32 columnas y 8 filas cuestan lo mismo que una.
5. **La escala.** Dos capas de calima cruzan por delante de la esfera. Son planos con ruido, sin volumen.
6. **Las sombras de afuera.** La de la esfera, la de los muros y la de los anillos rotos salen exactas. La de las dunas se busca en pocos pasos.
7. **Los rayos rasantes.** Adentro del tajo, la distancia a las paredes se calcula en la dirección de la mirada. El promedio ahí bajó de 32 pasos por píxel a 7.
8. **El bucle.** El camino de la cámara es cerrado y el sol da una vuelta entera. No hay corte.
9. **La exposición.** Sigue a la luz del cielo de a poco, como el ojo. En el tajo la luna solo alcanza el borde de una pared, y el resto es lo que se ve de cielo.
10. **Sonido.** Una campana por cada fila que se alinea. Al mediodía, un canto grave y un acorde de notas que se rozan.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- El cenotafio para Newton de Étienne-Louis Boullée, en [Wikipedia](https://en.wikipedia.org/wiki/%C3%89tienne-Louis_Boull%C3%A9e) y en [History of Information](https://historyofinformation.com/detail.php?id=426).
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
