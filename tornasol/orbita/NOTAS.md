# Órbita

[Abrir](https://franpiaggio.github.io/demos/tornasol/orbita/) · [Con las formas de la portada](https://franpiaggio.github.io/demos/tornasol/orbita/#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Órbita, esferas oscuras envueltas en cintas de luz y unidas por hilos naranjas y lilas" width="100%">](https://franpiaggio.github.io/demos/tornasol/orbita/#7)

[Oleaje](../oleaje/) sigue de largo. Hasta el segundo 26 es la misma pieza, cuadro por cuadro. Ahí el vuelo frena y la cámara sube. Visto desde arriba el suelo parece plano. Un zoom largo lo aleja y la propia perspectiva va mostrando que era una esfera enorme, unida a otras por bandas de luz. La cámara viaja a una vecina y le hace el mismo zoom al revés, hasta que su superficie vuelve a ser el suelo de cintas. Corre sola, sin gestos. La primera pasada dura 55 segundos. Las siguientes arrancan en el segundo 12, con las cintas ya abiertas, y duran 43: cada vuelta es otro mar en otra esfera. Nada se funde ni se borra para cerrar el ciclo. La pieza completa está en [`index.html`](index.html): un fragment shader en WebGL 2, una sola pasada, sin texturas. El sonido se genera en el navegador.

Los gestos, las teclas, el número de formas y los parámetros de la dirección son los de [Oleaje](../oleaje/).

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 a 26 | Oleaje: hilo, cintas, mar y el arranque del vuelo hacia el sol. |
| 26 | El vuelo frena, las olas se aplanan y la cámara sube hasta mirar el suelo desde arriba. El pulso se apaga. |
| 30,5 | Empieza el zoom sobre el suelo visto desde arriba. Las cintas pasan a ser un campo entero. |
| 35 | El campo muestra su borde: era una esfera, con unas cuarenta calles de cintas. Nada se dobla; lo revela la distancia. |
| 38 | Detrás aparecen las vecinas y las bandas de luz que las unen, blandas y onduladas como las cintas. |
| 42 | Zoom máximo: el mundo entre los otros. La cámara viaja a uno vecino. |
| 47 | El mismo zoom al revés: la esfera crece hasta llenar la pantalla y vuelve a ser un campo de cintas, cada vez más cerca. |
| 55,5 | Queda el suelo visto desde arriba, igual que en el segundo 12. La pieza sigue desde ahí: se inclina sobre ese otro mar. |

## Cómo se revela la esfera y cómo cierra el ciclo

1. **Un mundo grande.** Cada mundo con mar es una esfera de radio 2 en la que entran unas cuarenta calles de cintas. Al llegar arriba, la cámara del mar mira el suelo desde una unidad de altura de suelo, que sobre el mundo es 1/12 de unidad: a esa distancia la esfera y el plano se ven iguales. El paso de un dibujo al otro dura 0,8 segundos y no se ve.
2. **El zoom.** La altura crece en escala logarítmica, de 1/12 a 7 unidades, en once segundos. No hay ninguna deformación: primero el suelo llena la pantalla, después aparece el borde y al final la esfera entera, solo por perspectiva.
3. **Dos mundos.** Hay dos, `wa` y `wb`, en dos cruces de la red. La llegada al segundo usa la misma curva que la salida del primero, con el tiempo al revés. Su suelo está armado para que, al terminar el zoom, la imagen sea exactamente la del segundo 12: el plano de cintas visto desde una unidad de altura. Ahí el guion salta a ese segundo y nada cambia en pantalla.
4. **Red.** `net()` da la distancia a las esferas de una red cúbica, una por cruce y de tamaño distinto, y anota el hilo más cercano: hay uno hacia cada vecina, con tres de cada diez ausentes. Lejos de los dos mundos `warp()` tuerce todo.
5. **Hilos de luz.** Los hilos no son sólidos. Ondulan con `curve()`, la curva de las cintas, y el rayo los atraviesa: cada vez que pasa cerca de uno suma una banda con el espectro abierto según la distancia a la que lo cruzó, con `band()`. Por eso tienen el mismo borde blando y degradado que las cintas del principio. Lo que queda pegado a la cámara se apaga.
6. **Esferas.** Cada una se pinta con `field()`, el mismo campo de cintas, proyectado de frente con otro giro.
