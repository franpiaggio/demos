# Relámpago

[Abrir](https://franpiaggio.github.io/demos/space/relampago/) · [La máquina](https://franpiaggio.github.io/demos/space/relampago/#11) · [Entre los dientes](https://franpiaggio.github.io/demos/space/relampago/#17) · [El planeta de adentro](https://franpiaggio.github.io/demos/space/relampago/#25) · [La máquina sobre hormigón](https://franpiaggio.github.io/demos/space/relampago/#41) · [Volver a Space](../)

[<img src="cover.jpg" alt="Un planeta de nubes envuelto en un cierre en espiral. Alrededor, la cáscara de hormigón que lo tenía adentro, abierta en una tira con dientes" width="100%">](https://franpiaggio.github.io/demos/space/relampago/)

Este planeta es un solo cierre relámpago: una tira que da cinco vueltas de un polo al otro, cosida con 868 dientes. Una máquina con una ciudad encima va por la costura y la abre.

Adentro cuelga otro planeta, todo de hormigón, con su propio cierre y su propia máquina. Y adentro de ese está otra vez el primero.

Es una sola toma de 60 segundos, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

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
| 0 | El planeta de nubes, en el medio de una cáscara de hormigón que ya se abrió. |
| 9 | La cámara llega a la costura. De cerca las nubes tienen relieve. |
| 12 | La estrella pasa justo por adentro del tirador de la máquina. |
| 18 | La máquina siguió de largo y la cámara entra entre los dientes. |
| 21 | Adentro hay un planeta de hormigón. |
| 30 | El mismo encuadre que al principio, con el otro planeta. |
| 42 | La estrella vuelve a pasar por el tirador, ahora sobre hormigón. |
| 48 | Por adentro, el planeta de hormigón es un techo de casetones con lámparas. |
| 60 | En el medio aparece el planeta de nubes del principio. |

## Cómo está hecha

1. **Una tira enroscada.** `corre()` agarra un punto de una cinta plana y lo lleva a su lugar en la espiral, según cuánto se abrió esa vuelta. La usan la corteza, los dientes, la ciudad, las sombras y la cámara.
2. **Sin modelos.** La placa ubica cada triángulo a partir de su número de orden. La máquina es lo único que se arma antes, con cajas y placas, en `CARRO`.
3. **Un mundo adentro de otro.** Cada uno mide 0,26 veces el de afuera, está girado 100 grados más y se empieza a abrir 30 segundos después. Siempre se dibujan tres. A los 60 segundos ya pasaron los dos tipos, y la cuenta vuelve a empezar con todo en el mismo lugar.
4. **Las nubes.** Al abrir, la placa dibuja el mapa de nubes en las seis caras de un cubo. Después cada rayo avanza 17 pasos por ese relieve, y 7 más hacia la estrella para saber si le da sombra. Del lado de la noche esa cuenta se saltea.
5. **El hormigón.** `placas()` y `calles()` ponen las juntas, los cantos gastados y las luces a varias escalas, así siempre aparece algo más al acercarse. Los bloques altos, las pirámides escalonadas y los casetones sí tienen volumen.
6. **La estrella en el tirador.** Ese encuadre no está puesto a mano. `FRENTE` busca dónde queda el aro a los 12,4 segundos y de ahí sale la posición de la luz.
7. **Las sombras.** Hay dos mapas: uno abarca el planeta entero y el otro lo que está cerca de la cámara. Se actualiza uno por cuadro.
8. **Lo que no se ve no se dibuja.** La tira está cortada en dieciseisavos de vuelta. Antes de cada cuadro se descartan los tramos que quedan afuera o del otro lado de la bola.
9. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso cada punto guarda dónde estaba antes, tanto si se movió la cámara como si se abrió la tira.
10. **Tamaño justo.** La página trae una estimación de cuánto tarda cada parte de la toma. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.

## Referencias

- La [patente del cierre moderno](https://patents.google.com/patent/US1219881), de Gideon Sundback, de 1917.
