# Vigilia

[Abrir](https://franpiaggio.github.io/demos/vigilia/) · [La oscuridad](https://franpiaggio.github.io/demos/vigilia/#22.5) · [Los faroles desde arriba](https://franpiaggio.github.io/demos/vigilia/#42) · [El primer rayo](https://franpiaggio.github.io/demos/vigilia/#65.5) · [Los haces de costado](https://franpiaggio.github.io/demos/vigilia/#99) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Vigilia, dos alas de hormigón con tres anillos entre la bruma, y un haz de luz que cae sobre una multitud" width="100%">](https://franpiaggio.github.io/demos/vigilia/)

Dos alas de hormigón sostienen tres anillos macizos, apoyados uno sobre el otro. La más alta pasa los 1.200 metros y el anillo grande mide más de 700. La luz pasa por los huecos, cruza la bruma y cae sobre casi 25.000 personas que esperan un eclipse. Cuando el sol se tapa, más de la mitad enciende un farol, y desde arriba se ve qué forman: el dibujo de la luz que las iluminaba. Hay una sola persona afuera. El diseño es propio y no copia un monumento real.

Dura dos minutos y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las once partes. |
| `#42` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Una persona en la sombra. Más allá, la multitud bajo el haz. |
| 12 | La cámara entra en la luz y aparece el sol, que ya se está tapando. |
| 23 | El último destello y la oscuridad. |
| 26 | Los faroles se encienden desde el centro hacia afuera. |
| 42 | El punto más alto, con el eclipse sobre las alas y los faroles en medialunas. |
| 57 | De frente al hueco, con el sol negro en el medio. |
| 66 | El primer rayo. |
| 77 | La cámara entra en el anillo chico y da la vuelta ahí adentro. |
| 87 | Sale por la sombra, mirando a la multitud. |
| 99 | Los haces de costado, con la estructura detrás. |
| 111 | Baja hasta la persona del comienzo. |

## Cómo está hecho

1. **Volúmenes.** Toda la estructura está extruida en la dirección del sol. `rings()` y `blades()` miden distancias en un plano y `map()` les da profundidad. No se mueve nada: cambian la luz, la bruma y la cámara.
2. **Sombras en un plano.** Como cada pieza es paralela al sol, `gap()` alcanza para saber si un punto del aire o del suelo está iluminado. No hay rayos de sombra, y la penumbra crece con la distancia.
3. **Bruma.** `air()` avanza en dieciséis pasos por una capa alta y pareja. La capa pegada al suelo es muy fina, así que cada paso la integra entera y mira donde más pesa.
4. **Jirones.** Cinco láminas de niebla casi verticales. El rayo las cruza en un solo punto, y por eso no dejan grano. La sombra de la estructura las corta y ahí aparecen los haces.
5. **La multitud.** El suelo es una cuadrícula de tres metros y el rayo recorre las celdas mientras pasa a la altura de una persona. Cada una es una silueta con su porte y su sombra. Sólo hay gente donde cae la luz.
6. **Faroles.** No todos llevan uno y no todos alumbran igual. Se prenden en una onda que sale del centro.
7. **El eclipse.** Dos discos, una corona con unos pocos penachos y una sombra que llega caminando por la llanura.
8. **Suelo.** Cemento húmedo. Devuelve el brillo de los huecos con un reflejo estirado hacia abajo.
9. **Antialias temporal y aumento.** La escena se calcula con menos píxeles que la pantalla, corridos un poco distinto en cada cuadro, y se reconstruye a tamaño completo con los cuadros anteriores.
10. **Cámara y bucle.** Una spline cúbica periódica, con una vuelta completa por ciclo. En pantallas verticales mira un poco más arriba. Las nubes y la niebla usan un tiempo que va y vuelve, para que el último cuadro coincida con el primero.
11. **Sonido.** Viento, murmullo y tres resonancias graves, como el aire que pasa por una botella enorme. Con la oscuridad la gente se calla, los faroles suenan como notas cortas y el primer rayo abre el acorde de menor a mayor.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
