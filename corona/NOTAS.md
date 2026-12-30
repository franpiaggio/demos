# Corona

[Abrir](https://franpiaggio.github.io/demos/corona/) · [Arriba de las nubes](https://franpiaggio.github.io/demos/corona/#44) · [En el remolino](https://franpiaggio.github.io/demos/corona/#62) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Corona, veinte cuchillas de hormigón unidas por un anillo sobre un mar de nubes, con la luna y su halo detrás" width="100%">](https://franpiaggio.github.io/demos/corona/)

Veinte cuchillas de hormigón, las más altas de un kilómetro, unidas por un anillo que desde el piso no se ve. Abajo hay tormenta y parecen torres sueltas. Arriba de las nubes son una sola pieza. Una persona parada frente a una puerta da la medida. El diseño es propio y no copia un monumento real.

Dura 89 segundos y corre sola, en bucle. La vuelta termina del otro lado del anillo, que es igual, así que no hay corte. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las siete partes. |
| `#44` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Tormenta de nieve. Una puerta encendida al pie de una cuchilla y una persona con la sombra larga. |
| 11 | La cámara sube pegada al hormigón. |
| 26 | Sale de la nube. Aparecen la luna y el anillo, con tres filas de ventanas. |
| 35 | Retroceso hasta ver la corona completa. |
| 51 | Vuelo por encima. En el centro las nubes giran y se hunden. |
| 63 | Caída por el remolino, hacia un círculo de faroles en el piso. |
| 76 | Otra vez la tormenta. Pasa entre dos torres y llega a la puerta del lado opuesto. |

## Cómo está hecho

1. **Volúmenes.** Todo son distancias a planos, sin mallas. `map()` calcula una sola cuchilla y la repite en veinte sectores. `horn()` la arma con tres tramos inclinados, una punta que vuelve y un espolón. Una de cada diez está rota.
2. **Mar de nubes.** `top()` da la altura de la nube y cerca del centro la hace girar y bajar hasta el piso. `mar()` suma la densidad por debajo de esa altura, con pasos cortos en la superficie y largos adentro. La sombra de las cuchillas se calcula una vez por cada entrada en la nube.
3. **Halo.** El anillo de 22 grados que forman los cristales de hielo. `sky()` usa un radio apenas distinto para cada color y por eso el borde de adentro queda rojizo.
4. **Dos aires.** En la tormenta la niebla es una fórmula. Arriba es un volumen. El cambio pasa adentro de la nube, donde no se nota.
5. **Nieve.** Cuatro capas de copos en la última pasada, después del antialias, porque se mueven demasiado para promediarlos.
6. **Antialias temporal y aumento.** La escena se calcula con menos píxeles que la pantalla, corridos un poco distinto en cada cuadro. La segunda pasada busca dónde estaba cada punto en el cuadro anterior y suma la muestra nueva en su lugar exacto, en una imagen del tamaño de la pantalla. En pocos cuadros aparece el detalle completo. Cuando el bucle cierra, gira media vuelta la imagen anterior para que coincida.
7. **Cámara.** Una spline cúbica periódica con diecisiete claves. La altura va de 4 a 1190 metros y se interpola en logaritmo.
8. **Sonido.** Bordón en re, viento, golpes lejanos, campanas y una reverberación de diez segundos. Arriba de las nubes el viento baja y entra un acorde de re menor.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
