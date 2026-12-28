# Crómlech

[Abrir](https://franpiaggio.github.io/visualizador/space/cromlech/) · [El generador](https://franpiaggio.github.io/visualizador/space/cromlech/#9) · [La pared](https://franpiaggio.github.io/visualizador/space/cromlech/#18) · [El hueco entre dos losas](https://franpiaggio.github.io/visualizador/space/cromlech/#38) · [Desde arriba](https://franpiaggio.github.io/visualizador/space/cromlech/#49) · [Volver a Space](../)

[<img src="cover.jpg" alt="Veinte losas negras paradas en círculo alrededor de un agujero negro, con la luz que sale entre ellas y sombras largas sobre el polvo" width="100%">](https://franpiaggio.github.io/visualizador/space/cromlech/#48)

Un crómlech es un círculo de piedras paradas, como Stonehenge. Acá son veinte losas alrededor de un agujero negro, cada una cien veces más alta que la sala del generador. Juntan la luz del disco y la mandan a los generadores que tienen adentro. La toma empieza en el núcleo de uno de ellos.

La cámara no corta y siempre se aleja: lo que al principio llena la pantalla después es un punto. Cada tamaño se entiende por el anterior. Las luces del generador y de la pared son ciudades.

Dura 80 segundos y corre sola, en bucle. Al final todas las galaxias entran en el núcleo donde empieza la toma, así que no hay corte. La pieza completa está en [`index.html`](index.html), sin modelos, imágenes ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. |
| `←` y `→` | Saltar entre trece momentos. |
| `#38` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | La boca del núcleo, con un universo del otro lado. |
| 3 | El estator: 48 barras de cobre entre dientes de acero. |
| 4 a 9 | Seis bobinas, cada una más grande que la anterior. La luz las recorre de afuera hacia el núcleo. |
| 11 | La sala queda atrás y es apenas un hueco en una pared. |
| 15 | La pared sigue para todos lados, con ciudades y canales de luz. El hueco se achica hasta perderse entre ellas. |
| 24 | Recién ahí se ve dónde termina la pared, y que hay otras a los costados. |
| 35 | Por el hueco entre dos losas aparece la única luz: el disco de un agujero negro. |
| 47 | Las veinte losas desde arriba, con la luz abierta en rayos sobre el polvo. |
| 54 | El círculo queda solo entre las estrellas y se pierde. |
| 60 | Las estrellas eran el centro de una galaxia. |
| 66 | La galaxia, entre miles. |
| 80 | Entra en cuadro la boca del núcleo. Todo eso estaba adentro. |

## Cómo está hecho

1. **Alejarse en logaritmo.** El guion guarda el logaritmo de la distancia y no la distancia. En cada vuelta la cámara termina unas 400 millones de veces más lejos y la velocidad se siente pareja.
2. **Mundos encajados.** Cada escala tiene sus propias unidades: sala, agujero, galaxia y cúmulo. El chico está adentro del grande en un lugar fijo. Así ningún número se queda sin precisión.
3. **Generador.** `sala` es geometría de verdad: `forma()` da la distancia a la superficie más cercana y el rayo avanza de a esa distancia. El medio de la sala es un cono vacío, así que cada rayo lo cruza de un salto y recién ahí empieza a medir. Cada pieza está adentro de una caja, y el detalle se calcula solo al lado de la caja. Va en tres pasadas: una a media resolución averigua hasta dónde no hay nada, la segunda dibuja todo desde ahí y anota en la profundidad dónde hay un borde, y la tercera hace solamente los bordes, con varias muestras.
4. **Pulsos.** `carga()` reparte la luz entre las bobinas. Cada una alumbra a las de al lado, así que cuando pasa el pulso cambia la luz de toda la sala.
5. **Lente.** Frente al hueco entre dos losas la cámara retrocede mientras el zoom se acerca. El hueco se angosta y el agujero negro, que está atrás, crece.
6. **Losas.** Son cajas, con la intersección exacta entre el rayo y cada una. `busca()` averigua qué toca el píxel, que es barato, y `pinta()` lo dibuja una sola vez por cada cosa distinta. Los bordes también van aparte, en una segunda pasada. `cara()` hace la de afuera: placas en relieve, generadores, nubes, ciudades y canales. `zanja()` talla los canales con profundidad y hace correr la luz por el fondo.
7. **Alejarse sin cortes.** Cada detalle se funde antes de medir menos de un píxel. Las luces de las ciudades agrandan su grano de a dobles y pasan de uno al otro sin saltar, así no titilan.
8. **Agujero negro.** `orbitas` calcula una sola vez cómo se dobla la luz para cada distancia de paso y lo guarda en una textura. Con eso cada píxel sabe dónde cruza el disco, de frente y por la vuelta de atrás. Las losas del fondo también se ven con la luz doblada, por eso se arquean.
9. **Una sola luz.** `pasa()` dice si la luz sale por un hueco o la tapa una losa. La usan el polvo del suelo y la bruma, así que las sombras coinciden.
10. **Galaxia.** Un mapa de 2048 × 2048 con estrellas viejas, estrellas jóvenes, nebulosas y polvo. Encima van 260.000 estrellas sueltas, o 150.000 en el teléfono. El mismo mapa dibuja las demás galaxias.
11. **Tamaño justo.** La página trae anotado cuánto tarda cada momento del recorrido en una placa de verdad. Al abrir prueba dos y ve cuánto más rápida o más lenta es la de ese equipo. Con eso la resolución se acomoda antes de llegar a las partes más pesadas, y se corrige mientras corre con el reloj de la placa. Si ni así alcanza, esa parte va a 30 cuadros parejos.
12. **Sonido.** Un órgano en re menor con una reverberación de nueve segundos. En la sala se suma un zumbido que respira con los pulsos, y se oye pasar cada bobina. Hay un golpe grave cada vez que aparece algo más grande.

## Referencias

- La escala y la luz de *Interstellar* y de *Dune*. El diseño es propio.
- Las esferas de Dyson: una máquina alrededor de una estrella para juntar toda su luz.
- Stonehenge y los otros crómlech, de donde sale el nombre.
