# Zigurat

[Abrir](https://franpiaggio.github.io/demos/zigurat/) · [La rampa de luz](https://franpiaggio.github.io/demos/zigurat/#24) · [La ciudad](https://franpiaggio.github.io/demos/zigurat/#40) · [La escalera](https://franpiaggio.github.io/demos/zigurat/#56) · [La sala](https://franpiaggio.github.io/demos/zigurat/#70) · [El pozo](https://franpiaggio.github.io/demos/zigurat/#96) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Zigurat. Una persona camina por una avenida de arena hacia dos zigurats enfrentados, uno al revés sobre el otro, y el sol pasa por la ranura que los separa" width="100%">](https://franpiaggio.github.io/demos/zigurat/)

Dos zigurats de hormigón y piedra, de 1.150 metros en total: uno parado y otro invertido encima. Los separa una sala de columnas de 84 metros de alto. Al atardecer el sol pasa por esa ranura y baja una rampa de luz sobre una ciudad de casas bajas, hasta una sola persona. La cámara cruza la ciudad, sube la escalera, entra en la sala y termina en un pozo escalonado con agua, donde la noche pasa en el reflejo.

La idea sale de la arquitectura del desierto de *Dune: Part Three*: la pirámide invertida, los pozos de luz, las paredes inclinadas contra el viento y las casas con techo de duna. No copia ningún edificio de la película. El diseño es propio.

Dura dos minutos y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las doce partes. |
| `#70` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Cielo con polvo. La estructura asoma desde abajo del cuadro. |
| 12 | El sol empieza a pasar entre las columnas y se abren los rayos. |
| 24 | La rampa de luz llega a la persona, que tira una sombra de doce metros. |
| 34 | La cámara levanta vuelo sobre la avenida. |
| 44 | La ciudad desde arriba, con bloques más grandes cada tanto. |
| 56 | La escalera, debajo del voladizo. |
| 67 | La sala de columnas. Del otro lado sigue el desierto. |
| 82 | Se pone el sol, justo en el eje. |
| 86 | La cámara se asoma al pozo. |
| 95 | La luna cruza la boca del pozo de luz y barre los escalones. |
| 110 | El cuadrado de cielo reflejado en el agua crece y vuelve el día. |
| 118 | El reflejo llena el cuadro. Es el cielo del principio. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **La sombra exacta.** El sol está sobre el eje de la estructura. Por eso `open()` no recorre ningún rayo para saber si un punto tiene sol: compara su altura con el borde de abajo y el de arriba de la ranura, y después con el peine de columnas.
2. **El aire.** Veinte muestras de polvo por rayo, y cada una pregunta por `open()`. De ahí salen la rampa, los rayos entre columnas y la sombra que la estructura deja en el aire. Cerca de la sala, la mitad de las muestras va adentro.
3. **Los zigurats.** Los escalones salen de una sola medida, así que toda la estructura cuesta lo mismo que unas pocas cajas.
4. **El piso.** Es plano dentro de la ciudad y se calcula aparte, exacto. Los rayos rasantes de la avenida no gastan pasos en él.
5. **La ciudad.** Cada lote tiene una casa distinta, con paredes inclinadas y techo de una sola agua. Un rayo que sube por encima de los techos se los saltea. Con esto y con el piso exacto, el promedio en la avenida bajó de 34 pasos por píxel a 11.
6. **El agua.** Es un espejo negro con una gota cada siete segundos y medio. Las estrellas solo existen en el reflejo.
7. **El bucle.** El reflejo del cielo crece hasta llenar el cuadro, y ese cielo es el del primer segundo.
8. **Sonido.** Un canto grave sin palabras, un acorde de notas muy juntas que se abre cuando baja la luz, el aire que silba entre las columnas y las gotas, que caen en el mismo momento que en la imagen.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- Patrice Vermette, diseñador de producción de *Dune: Part Three*, en [Motion Pictures](https://www.motionpictures.org/2026/12/a-monument-to-power-dune-part-three-production-designer-patrice-vermette-on-rebuilding-arrakis/) y en [Concordia](https://www.concordia.ca/cunews/offices/advancement/2026/12/17/oscar-winning-production-designer-patrice-vermette-creates-a-bold-new-world-for-dune-part-three.html).
- [La arquitectura de Dune: Part Three](https://parametric-architecture.com/dune-part-three-architecture-design/), en Parametric Architecture.
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
