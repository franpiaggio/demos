# Celajes

[Ver los celajes](https://franpiaggio.github.io/demos/tornasol/celajes/) · [Volver a Tornasol](../)

Veintidós cielos de aerógrafo en WebGL 2, sin texturas de imagen y sin sonido. Son cinco familias, y cada lámina puede llevar cualquiera de ocho colores. Se mueven apenas: las nubes respiran, las hebras de lluvia bajan despacio y la brillantina titila, pero la composición no cambia.

Las composiciones son propias. Lo que tienen en común es el oficio: formas blandas, bordes que se deshacen en puntos, grano de papel y brillantina.

## Familias

| Familia | Qué es | Láminas |
| --- | --- | --- |
| Nimbo | Nubes pintadas como volumen, con la luz de costado o de atrás, y rocío debajo. | 1 a 6 |
| Iris | Nubes con un velo de arco iris ancho y blando que pasa por detrás. | 7 a 10 |
| Lluvia | Nubes que sueltan hebras de luz: un trazo tenue con cuentas que bajan y algún destello. | 11 a 14 |
| Velo | Ondas anchas de luz sobre la noche, con los colores del arco iris lavados por tramos. | 15 a 18 |
| Fulgor | Sin formas: una banda clara y un resplandor cálido sobre un degradado. | 19 a 22 |

## Colores

Ocho, cada uno con tres tintas. El número es el que va en la dirección.

| # | Nombre | Cenit | Medio | Horizonte |
| --- | --- | --- | --- | --- |
| 1 | Ocaso | `#123a9c` | `#3f7fe0` | `#ff7a2e` |
| 2 | Noche | `#070b24` | `#1c3f9e` | `#7fb6ff` |
| 3 | Rosa | `#3b2a8f` | `#f07ab0` | `#ffd08a` |
| 4 | Menta | `#0a4a5c` | `#3fc7a6` | `#fff0b8` |
| 5 | Brasa | `#3d0a1c` | `#e2452a` | `#ffc247` |
| 6 | Lila | `#1c1466` | `#8c7bf0` | `#ffb3d1` |
| 7 | Alba | `#2f6fd6` | `#9cc7f5` | `#ffe1a6` |
| 8 | Tinta | `#05070d` | `#15324a` | `#7de0c3` |

## Cómo se recorre

- El índice muestra las miniaturas por familia. Tocar una la abre a pantalla completa.
- A los costados, con las flechas, deslizando o con los botones, cambia la plantilla, que entra con su color propio.
- Los círculos de abajo, o arriba y abajo, cambian el color sin tocar la composición.
- La dirección guarda la lámina y el color: `#7` es la lámina 7 con su color propio y `#7-3` es la misma con el color 3.
- Escape, el botón de cerrar o atrás vuelven al índice.

## Cómo está hecho

El mismo shader se compila dos veces y cada lámina se pinta en dos pasadas.

- **Primera pasada: la luz de las nubes.** Con `SOFT` definido, el shader recorre cada nube como un volumen: 40 pasos por píxel, y en cada uno mide cuánta nube hay hacia el sol. No guarda color sino luz, en una textura de dos tercios del tamaño de la lámina: sol en el rojo, ambiente en el verde, opacidad en el azul y rocío en el alfa.
- **Las nubes.** Cada una es un cuerpo ancho y bajo más tres torres, con la base recta. Un ruido celular en tres escalas le come el borde y deja los copos: grandes, medianos y chicos. La sombra propia se mide de cerca con los copos medianos y de lejos con los grandes, y el ambiente baja en los pliegues entre copos.
- **Borrador y franjas.** Al abrir una lámina, la textura de las nubes se pinta entera en borrador, con menos pasos, para que aparezca enseguida. Después se afina una franja por cuadro, de abajo hacia arriba, y sigue así: por eso las nubes respiran sin costar un cuadro entero.
- **Segunda pasada: la lámina.** Pinta el cielo y le pone color a la luz de las nubes: el cuerpo va de un rosa claro arriba a un malva en la base y en los pliegues, y donde le da el sol pasa por un filo cálido y llega a una luz crema, no a blanco puro. Encima van el arco, la lluvia, la brillantina, las estrellas y el grano, a tamaño completo.
- **Borde.** La textura de las nubes se lee con un temblor al azar muy chico, que le da al borde el punteado del aerógrafo sin desdibujarlo.
- **Tinta, no luz.** Los colores entran en gamma y se mezclan así, como pigmento. No hay curva de película.
- **Grano de papel.** Es quieto: sale de la posición del píxel, en dos tamaños, y no cambia con el tiempo.
- **Brillantina y estrellas.** Pocas. `glitter()` siembra puntos finos, algo más juntos alrededor de las nubes, del arco y de las hebras, y cada lámina lleva de una a tres estrellas con destello en cruz.

Cada lámina es una fila de datos: familia, semilla, color propio, `iP`, `iQ`, `iR`, `iU` y terminación (grano, brillantina).

| Uniforme | Qué lleva |
| --- | --- |
| `iP` | Nubes: x, y de la base, medio ancho, alto. Velo: ángulo, amplitud, frecuencia, cantidad de ondas. Fulgor: ángulo, corrimiento, ancho y curvatura de la banda. |
| `iQ` | Nubes: ángulo de la luz, cuánto viene de atrás, nubes de más, largo del rocío. Velo: separación, largo del cuerpo, ancho de la franja de color, corrimiento. Fulgor: x, y del resplandor, radio, estiramiento. |
| `iR` | Cielo: altura del medio, bruma, noche, cantidad de estrellas. |
| `iU` | Iris: x, y de la cima del arco, radio, ancho. Lluvia: inclinación, largo, hebras, destellos. Fulgor: ángulo del fondo, fuerza de la banda, ángulo del resplandor. |

Si el equipo no llega a 40 cuadros por segundo, la página afina franjas más angostas, después achica la textura de las nubes y recién al final, la lámina. Con `prefers-reduced-motion` las láminas quedan quietas.
