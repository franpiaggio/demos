# Geoda

[Abrir](https://franpiaggio.github.io/visualizador/geoda/) · [La boca](https://franpiaggio.github.io/visualizador/geoda/#2) · [El rayo de sol](https://franpiaggio.github.io/visualizador/geoda/#6.5) · [El pasaje](https://franpiaggio.github.io/visualizador/geoda/#12.6) · [Los cubos](https://franpiaggio.github.io/visualizador/geoda/#17) · [El pozo](https://franpiaggio.github.io/visualizador/geoda/#22.6) · [La cámara](https://franpiaggio.github.io/visualizador/geoda/#24.2) · [La caída](https://franpiaggio.github.io/visualizador/geoda/#31) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Geoda. Un pozo oscuro lleno de huecos cuadrados se abre a una cámara blanca que se repite cada vez más chica hacia el fondo" width="100%">](https://franpiaggio.github.io/visualizador/geoda/)

Una cueva que se va ordenando a medida que la cámara entra. Primero es roca, con estalactitas y un rayo de sol. Después la roca se parte en cubos, los cubos se llenan de huecos cuadrados y al final no queda nada irregular: es una cámara fractal de 162 metros de ancho. Ahí la cámara cae, y cae cada vez más rápido. Cada hueco en el que se mete es tres veces más chico que el anterior y adentro está todo otra vez.

La caída da diecisiete vueltas. Al final lo que se ve es unos doscientos millones de veces más chico que la cámara del comienzo.

Corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin modelos, texturas ni descargas. La luz se calcula al abrir la página. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las catorce partes. |
| `#24` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Niebla. Aparece un acantilado con una boca, y en la boca una sola persona con un farol. |
| 5 | La sala grande, con estalagmitas y un rayo de sol que entra por el techo. |
| 10 | El pasaje angosto, casi a oscuras, con un resplandor adelante. |
| 15 | La roca empieza a partirse en cubos, y cada cubo tiene huecos. |
| 20 | Ya no queda roca. La luz sale de los huecos. |
| 22 | El pozo, de 18 metros de lado. |
| 24 | La cámara, de 162 metros. |
| 28 | La primera vuelta de la caída. Cada una dura menos que la anterior. |
| 50 | La niebla tapa todo y vuelve a empezar. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **La cueva.** Es un tubo que sigue el camino de la cámara y cambia de ancho. Se guarda una sola vez, en un volumen chico que dice hacia dónde queda la pared y a cuánto.
2. **La roca.** El relieve son capas casi horizontales, con grietas, manchas y rincones. Se dibuja una vez en un volumen que se repite y se pega sobre la pared, así ninguna piedra queda flotando.
3. **Las estalactitas.** Cada una sale de un punto de la roca y su tamaño depende solo de ese punto, así que ninguna queda cortada.
4. **De la roca al fractal.** Los cubos están en la misma grilla que el fractal de abajo. Primero asoman algunos sueltos y después cubren toda la pared. Si un cubo está o no se decide en su centro, por eso siempre están enteros. Los huecos más chicos aparecen más arriba y los más grandes más abajo.
5. **La caída sin fin.** La forma es una esponja de Menger, que es igual a sí misma tres veces más chica. Después de tres giros la cámara queda en el mismo lugar que antes, a un tercio del tamaño. Ahí todo se multiplica por tres y sigue. Los números nunca se achican, así que la precisión no se termina.
6. **La luz de la caída.** Como la forma se repite, alcanza con guardar la luz de un solo cubo de 162 metros. En cada vuelta la luz pasa de a poco de un tamaño al siguiente. El sol entra en diagonal por los túneles más grandes, y su sombra se calcula en cada píxel.
7. **El rayo de sol.** La bruma lleva ocho muestras por píxel, y el rayo otras siete, repartidas solo en el tramo donde la mirada lo cruza.
8. **La luz que rebota en la cueva.** Al abrir la página cada punto del aire mira en 24 direcciones y junta lo que ve, en quince pasadas, o nueve en el teléfono.
9. **Los rayos.** Avanzan a pasos grandes con una copia de la forma guardada cada 2 metros, y solo cerca de la piedra usan la exacta. Si se pasan de una cara, buscan el borde partiendo el paso al medio.
10. **Lo que no se ve no se dibuja.** Los huecos más chicos que un píxel se apagan de a poco.
11. **La estela.** En la caída cada píxel se estira en la dirección en que se mueve, como en una foto sacada a 1/90 de segundo.
12. **La persona.** Hay una sola, en la boca de la cueva. Mide un metro ochenta.
13. **El arranque.** Antes de mostrar nada mide seis momentos del recorrido y elige cuántas muestras calcular en ese equipo.
14. **Sonido.** En la cueva hay gotas, viento y un coro lejano que desafina. Cuando todo es recto las notas quedan exactas, cada una tres veces más aguda que la anterior. En la caída hay un tono que baja siempre y no llega nunca, y un golpe por cada vuelta.

## Referencias

- La [esponja de Menger](https://en.wikipedia.org/wiki/Menger_sponge), de Karl Menger (1926).
- El sonido que baja sin fin es de Roger Shepard, y la versión continua, de Jean-Claude Risset. En [Wikipedia](https://en.wikipedia.org/wiki/Shepard_tone).
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí sale la idea de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
