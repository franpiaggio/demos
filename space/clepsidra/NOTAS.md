# Clepsidra

[Abrir](https://franpiaggio.github.io/visualizador/space/clepsidra/) · [La estrella detrás de la columna](https://franpiaggio.github.io/visualizador/space/clepsidra/#6) · [La nave](https://franpiaggio.github.io/visualizador/space/clepsidra/#26) · [El huracán de arriba](https://franpiaggio.github.io/visualizador/space/clepsidra/#41) · [De día](https://franpiaggio.github.io/visualizador/space/clepsidra/#60) · [Volver a Space](../)

[<img src="cover.jpg" alt="Dos planetas de nubes casi pegados. Una columna de vapor cae de uno al otro en el centro de un huracán, y una nave de carga chica pasa por delante" width="100%">](https://franpiaggio.github.io/visualizador/space/clepsidra/)

Una clepsidra es un reloj de agua: el tiempo se mide por lo que pasa de un recipiente al otro. Acá los recipientes son dos planetas casi pegados, y lo que pasa son las nubes.

Con estrellas ocurre de verdad. En algunas parejas muy juntas, una le va sacando el gas a la otra.

Es una sola toma de 96 segundos, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pausar o seguir. |
| Mantener apretado | Frenar mientras dura. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Saltar de un momento a otro. |
| `Espacio` | Pausar o seguir. |
| `#41` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## La toma

| Segundo | Qué se ve |
| --- | --- |
| 0 | Dos aros de luz y nada más. La estrella entra desde abajo. |
| 8 | La estrella cruza por el hueco entre los dos planetas, justo detrás de la columna. |
| 16 | La cámara baja hacia la columna, a contraluz. |
| 26 | Una nave de carga pasa pegada y se va hasta la columna. En diez segundos es un punto. |
| 41 | La cámara levanta la vista: arriba hay otro huracán, dado vuelta. |
| 48 | Otra nave viene de frente y queda atrás. |
| 60 | Los dos planetas de día. |
| 74 | La noche los va tapando a los dos juntos, hasta que quedan los aros. |

## Cómo está hecha

1. **Un mapa, dos planetas.** Al abrir se calculan seis caras de 1024 × 1024 con la altura, cuánto hierve cada zona y el tono. En un teléfono son de 640. Los dos planetas usan el mismo mapa: el de arriba está dado vuelta y pintado de arena y óxido; el de abajo, de pizarra y petróleo.
2. **El huracán.** Está justo en el polo donde se apoya la columna. Sus brazos salen de estirar el ruido en espiral. `torce()` lo hace girar más rápido en el centro que en el borde.
3. **Nubes con volumen.** `planeta()` junta la altura del mapa con bolas sobre bolas de ruido y `camina()` avanza cada rayo hasta chocar con eso. Las torres recortan el borde del planeta y tiran sombra.
4. **La columna.** No tiene piel. `vapor()` dice qué tan espeso es el aire en cada punto: tres ruidos que giran con ella y caen a distinta velocidad. Donde se afina, se deshilacha. Cada rayo la cruza en 34 paradas y en cada una se fija cuánta luz le llega desde afuera.
5. **El aire.** Cada planeta tiene el suyo. La luz rasante pierde primero el azul, y por eso el borde pasa de blanco a dorado y a rojo antes de la noche. Al pie de la columna hay una bruma más baja que la apoya.
6. **La estrella.** La pueden tapar los dos planetas y la columna. En el segundo 8 la altura de la cámara está elegida para que pase justo por el medio del hueco.
7. **Las naves.** Miden todas lo mismo: ocho milésimas del radio del planeta de abajo. Si una se ve grande es porque está al lado de la cámara.
8. **Una sola toma.** Doce momentos con giro, distancia, altura y lente, unidos por una curva suave que se cierra sobre sí misma. La inclinación es distinta en las pantallas altas: ahí los planetas quedan uno arriba del otro.
9. **Volver a empezar.** Los huracanes giran siempre para el mismo lado mientras se ven. Vuelven a su lugar cuando la cámara está lejos y a oscuras, así el bucle no salta.
10. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso guarda a qué distancia está cada punto y busca dónde caía antes de que se moviera la cámara.
11. **Tamaño justo.** La página trae una estimación de cuánto tarda cada parte de la toma. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.

## Referencias

- Un [video de lantian9454891](https://x.com/lantian9454891/status/2137545957700952391), por el contraluz y la manera de mostrar un planeta de lejos. Los planetas y la toma son propios.
