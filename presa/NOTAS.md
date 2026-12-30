# Presa

[Abrir](https://franpiaggio.github.io/demos/presa/) · [En la calzada](https://franpiaggio.github.io/demos/presa/#15.5) · [Frente al muro](https://franpiaggio.github.io/demos/presa/#40) · [En el pozo](https://franpiaggio.github.io/demos/presa/#75) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Presa, un muro de hormigón curvo con seis cascadas, torres encima y una puerta encendida en la base" width="100%">](https://franpiaggio.github.io/demos/presa/)

Un lago negro con un campanario hundido y diez torres que se inclinan hacia el otro lado. Donde termina el agua no hay orilla: hay un muro de 900 metros. Una persona parada al lado de un farol da la medida. El diseño es propio y no copia una presa ni un monumento real.

Dura 92 segundos y corre sola, en bucle. La cámara cae por el muro, entra por la puerta de la base, cruza un túnel y sube por un pozo que desemboca en el mismo lago, así que no hay corte. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las nueve partes. |
| `#40` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | El lago, el campanario y las torres a contraluz de algo que brilla detrás. |
| 9 | Pasa entre las dos torres del medio. |
| 15 | La calzada, dos faroles y una persona. Después, el vacío. |
| 20 | Caída pegada al muro, mirando el fondo. |
| 38 | El muro entero, con seis cascadas y la puerta. |
| 55 | Baja hasta el agua, frente a la puerta. |
| 65 | El túnel, un marco cada 36 metros. |
| 75 | Sube 900 metros por el pozo, con el agua cayendo por las paredes. |
| 88 | Sale por el agujero en el lago. |

## Cómo está hecho

1. **Volúmenes.** Todo son distancias a planos y a un cilindro de 900 metros de radio, sin mallas. `map()` calcula una torre y la repite cada ocho grados y medio.
2. **La puerta.** `gate()` mide contornos de tres rectas por lado, todos semejantes. `relief()` los hunde en el muro de a dos escalones hasta el túnel.
3. **Luz desde abajo.** Ocho reflectores al pie del muro. Casi no tocan el paramento, pero encienden de lleno la cara de abajo de cada escalón y el mentón de las torres.
4. **Haces y niebla del piso.** Se integran de una vez, sin pasos. Cada haz es un cono suave y alcanza con el punto donde el rayo pasa más cerca de su eje. Por eso no tienen grano.
5. **Cascadas.** Las seis están sobre una misma superficie curva, que se separa del muro como un chorro real. Una sola intersección las resuelve, y las vetas bajan con la aceleración de la caída.
6. **Lago.** Un segundo rayo para el reflejo, con olas muy bajas. El pie del muro no espeja cuando se lo mira de lejos.
7. **Antialias temporal y aumento.** La escena se calcula con menos píxeles que la pantalla, corridos un poco distinto en cada cuadro. La segunda pasada busca dónde estaba cada punto en el cuadro anterior y suma la muestra nueva en su lugar exacto, en una imagen del tamaño de la pantalla.
8. **Cámara.** Una spline cúbica periódica. Mientras sube por el pozo da media vuelta, y así llega al lago mirando para adelante.
9. **Bucle.** Las nubes y la niebla usan un tiempo que va y vuelve, para que el último cuadro coincida con el primero.
10. **Sonido.** Campana hundida, rugido del agua, zumbido eléctrico de 50 Hz en el túnel y un tono que sube con la cámara por el pozo. Al salir se corta todo.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
