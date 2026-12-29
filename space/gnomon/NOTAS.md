# Gnomon

[Abrir](https://franpiaggio.github.io/visualizador/space/gnomon/) · [La fila](https://franpiaggio.github.io/visualizador/space/gnomon/#13) · [La torre](https://franpiaggio.github.io/visualizador/space/gnomon/#29) · [La estrella](https://franpiaggio.github.io/visualizador/space/gnomon/#44) · [El reloj](https://franpiaggio.github.io/visualizador/space/gnomon/#50) · [Volver a Space](../)

[<img src="cover.jpg" alt="Una torre negra partida al medio con una estrella justo arriba de la punta. Su sombra cae hacia adelante, entre dos losas con ciudades prendidas" width="100%">](https://franpiaggio.github.io/visualizador/space/gnomon/#44)

El gnomon es la pieza de un reloj de sol que hace la sombra. Acá es una torre de catorce kilómetros partida al medio, parada sobre un disco de sesenta. La luz de la estrella pasa por la ranura y marca una línea en el suelo. Por esa línea camina una fila de gente con faroles, y la toma empieza adentro de uno.

La cámara no corta y siempre se aleja: lo que al principio llena la pantalla después es un punto. Cada tamaño se entiende por el anterior.

Dura 80 segundos y corre sola, en bucle. Al final la estrella y todos sus relojes quedan adentro del farol donde empieza la toma, así que no hay corte. El dibujo está entero en [`index.html`](index.html), sin modelos, imágenes ni librerías. La música es un archivo aparte, [`musica.mp3`](musica.mp3), que se baja recién cuando se prende el sonido.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. |
| `←` y `→` | Saltar entre trece momentos. |
| `#29` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Una esfera de vidrio adentro de un farol, con una estrella en el medio. |
| 5 | El farol lo lleva alguien, que camina detrás de otro. |
| 9 | Son una fila que camina sobre una línea de luz, cada uno con su farol. Atrás hay una pared que no termina. |
| 24 | La fila se pierde. A los costados de la línea hay ciudades. |
| 29 | La pared tiene bordes: es una torre partida al medio. La línea es la luz que pasa por la ranura. |
| 36 | Las ciudades están en la sombra de la torre. Más allá es de día. |
| 44 | La cámara sale entre dos losas y la estrella aparece sobre la punta. |
| 49 | Desde arriba es un reloj de sol. La torre es la aguja y las veinticuatro losas son las horas. |
| 52 | La estrella se corre. La ranura se apaga y la sombra barre el disco. |
| 58 | De atrás del disco salen otros relojes, y por los bordes entran más. Son cientos. |
| 69 | Todos están alrededor de la misma estrella. |
| 76 | Y alrededor de todos hay un vidrio: es el farol del principio. |

## Cómo está hecho

1. **Alejarse en logaritmo.** El guion guarda el logaritmo de la distancia y no la distancia. En cada vuelta la cámara termina unas 14 millones de veces más lejos y la velocidad se siente pareja.
2. **Dos medidas.** La fila se calcula en metros y el reloj en radios del disco. La cámara lleva su posición en las dos, así la arena no tiembla de cerca y el reloj entra entero de lejos.
3. **Caminar.** `huesos()` arma el paso: un pie queda apoyado y se va para atrás con el piso mientras el otro vuelve, la cadera sube y baja, y los hombros giran al revés. El bastón también se clava y se queda atrás. `vaiven()` mueve la mano del farol con cada paso y hace que el farol se hamaque un poco después.
4. **Tela.** La capa, la capucha y las mangas son grillas de puntos unidos por hilos. `vestir()` las simula al abrir la página: caen sobre el cuerpo, chocan con cada hueso, las empuja el viento y dan una vuelta entera del paso. Cada cuadro de esa vuelta queda guardado en una textura. Hay dos personas distintas, una con bastón y otra con un bulto en la espalda, y cada una de la fila arranca en otro momento del paso.
5. **La mano.** `mano()` dobla las tres falanges de cada dedo hasta que tocan la manija, y de ahí sale dónde va el nudillo. `malla()` convierte esa forma en triángulos. Cada tanto los dedos aflojan y vuelven a agarrar, uno atrás del otro.
6. **De cerca y de lejos.** Cada persona tiene cinco versiones, con más o menos puntos. Todas conservan la mano, el farol, las piernas y el bastón, así el cambio no se nota y la fila termina siendo un hilo de luces.
7. **Contraluz.** Las sombras largas son la silueta de cada persona en ese momento del paso, más borrosa cuanto más lejos cae. La tela deja pasar un poco de luz donde no hay cuerpo atrás, por eso se adivinan las piernas. `faroles()` suma la luz de los cinco faroles más cercanos.
8. **Arena que se vuelve piedra.** Un mapa de 1024 × 1024, calculado al abrir, guarda la pendiente de las ondas. Se usa a varias escalas a la vez y se funde con las placas talladas cuando la cámara se aleja.
9. **Torre y losas.** Cada mitad de la torre es lo que queda entre seis planos, y cada losa es una caja. `busca()` averigua qué toca el píxel, que es barato, y `pinta()` lo dibuja una sola vez por cada cosa distinta. Los bordes van aparte, en una segunda pasada con varias muestras.
10. **Una sola sombra.** `sombra()` dice cuánto de la estrella tapa la torre desde cada punto. La usan el suelo, las losas y el polvo del aire, así que coinciden. Donde hay sombra se prenden las ciudades.
11. **La línea de luz.** Mide seis metros de ancho y nunca se dibuja con menos de un píxel, por eso se la sigue viendo desde arriba. Existe mientras la estrella está justo detrás de la ranura.
12. **Piedra rastrillada.** Cada gajo del disco tiene los surcos en otra dirección. Cuando gira la luz, unos se aclaran y otros se oscurecen. De lejos queda el promedio de lo que recibe cada ladera.
13. **Los otros relojes.** Son 579, repartidos en una esfera alrededor de la estrella. Cada uno es un rectángulo que calcula adentro su disco, su aguja, sus losas y sus sombras. En el segundo 57 no se ve ninguno: están fuera de cuadro o tapados por el nuestro. Los 69 que en ese momento quedarían a la vista vienen girando alrededor de la estrella y llegan a su lugar en el 70, así ninguno aparece de la nada. `GIROS` guarda cuánto le falta a cada uno, calculado para que no se choquen en el camino y para que funcione igual en una pantalla ancha y en un teléfono.
14. **El vidrio.** Es una ventana. Primero se dibujan la estrella y los relojes, y encima va la gente, que no se dibuja donde queda detrás de la esfera. La cámara sale por ahí y la vuelta empieza de nuevo.
15. **Tamaño justo.** La página trae una estimación de cuánto tarda cada momento del recorrido. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. Con eso la resolución se acomoda antes de llegar a las partes más pesadas, y se corrige mientras corre con el reloj de la placa. Si ni así alcanza, esa parte va a 30 cuadros parejos.
16. **Música.** Está en re menor, a 66 pulsos por minuto: 22 compases, que son los 80 segundos justos. Empieza con un piano solo, los chelos toman el tema con la fila, el órgano abre todo cuando aparece la estrella y un violín solo acompaña a los otros relojes. Está armada nota por nota con las grabaciones de VSCO 2. El archivo trae un segundo de más en cada punta, así el bucle empalma. Mientras suena, la imagen sigue a la música: si se atrasa un poco, se acomoda de a poquito.

## Referencias

- La escala y la luz de *Interstellar* y de *Dune*. El diseño es propio.
- Los relojes de sol de piedra, de donde sale el nombre.
- Los instrumentos son de [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE), de Versilian Studios, en dominio público (CC0).
