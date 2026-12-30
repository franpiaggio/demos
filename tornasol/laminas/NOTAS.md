# Láminas

[Abrir](https://franpiaggio.github.io/demos/tornasol/laminas/) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Láminas, ocho estudios de luz en mosaico, uno por familia" width="100%">](https://franpiaggio.github.io/demos/tornasol/laminas/)

Cincuenta estudios de luz en shader 2D, en ocho familias. Son composiciones propias: cada familia explora una técnica, con otra paleta, otra semilla y otros parámetros en cada lámina. Cada lámina es una plantilla con su color propio y puede llevar cualquiera de los colores de su familia. Se mueven apenas. El tiempo solo entra como un vaivén chico, así que respiran pero no cambian de composición.

Todo está en [`index.html`](index.html): un solo fragment shader en WebGL 2, sin texturas, y una tabla con las cincuenta láminas. Las formas salen de curvas suaves y caídas de luz, sin ruido. La terminación es la misma para todas: hombro y pie de película, un grano fino de un píxel que pesa en los medios tonos y casi no toca el negro, y un polvo escaso que solo se ve donde hay luz.

| Familia | Láminas | Qué es |
| --- | --- | --- |
| Brasa | 1 a 6 | Siete lomas en capas con una luz adentro, en el valle. No se ve la luz sino lo que enciende: las caras de las lomas de atrás. Las de adelante son siluetas con el filo tibio. |
| Prisma | 7 a 13 | Velos de luz fría que siguen un mismo flujo, anchos unos y casi hilos otros. Contra el borde firme cada uno se abre en un arco iris angosto. Llevan hebras finas, algunos tramos se entibian y un velo cruza a los demás. |
| Aurora | 14 a 19 | Trazos de luz fuera de foco: un arco frío largo con un hilo claro por dentro, una mancha caliente contra él y unos ecos chicos alrededor. |
| Trama | 20 a 25 | Una franja de luz dibujada con puntos: gordos donde hay más luz, mínimos donde se apaga, nítidos en el foco y blandos hacia las puntas. Hacia los bordes cada punto separa sus colores. |
| Cometa | 26 a 31 | Una estela blanca con un flanco tibio. Del otro lado se le despegan hebras de luz que se abren en abanico hacia la cola, unas en foco y otras no, y se enfrían mientras se apagan. |
| Seda | 32 a 38 | Cintas de raso de color pleno, cada una en su flujo: un borde firme que se irisa, el otro que se pierde y un lustre que aparece donde la cinta toma cierto rumbo. |
| Bruma | 39 a 44 | Un solo color: la luz se junta contra un cauce oscuro y se pierde lejos de él. Un foco casi blanco, un acento tibio en su borde y un filo a lo lejos. |
| Destello | 45 a 50 | Diez olas oscuras hasta el horizonte. La luz cae en medialunas sobre la ladera que mira hacia ella, con el filo encendido, un reflejo tibio al pie y destellos de lente en las crestas. |

## Cómo se recorre

El índice muestra las cincuenta plantillas agrupadas por familia, cada una con su color propio, y un botón por familia para saltar. Las miniaturas se dibujan una vez con el mismo shader y quedan quietas.

Al tocar una se abre a pantalla completa, con dos controles separados:

- **Plantilla.** A los costados: flechas, deslizar o los botones. Pasa a la plantilla de la familia siguiente, así cada paso cambia el tipo de shader. Después de la octava familia sigue con la tanda siguiente, hasta recorrer las cincuenta.
- **Color.** Los círculos de abajo, deslizar hacia arriba o abajo, o las flechas verticales. Cambia la paleta sin tocar la composición. Los colores disponibles son los de las láminas de esa familia.

Escape, la cruz o el botón atrás vuelven al índice. La dirección lleva el número de lámina y, si no es el propio, el color, como en `#27` o `#27-3`. Así cada combinación tiene su enlace.

En vertical la composición gira para usar el lado largo. Las dos familias con horizonte, Brasa y Destello, se quedan derechas.

## Sumar una lámina

Cada fila de `plates` es una lámina: familia, semilla, tres colores, los dos juegos de parámetros `iP` e `iQ` y la terminación, que es cuánto grano y cuánto polvo. El comentario de cada familia en el shader dice qué significa cada parámetro. Para sumar una alcanza con agregar una fila. Su terna de colores queda disponible para todas las láminas de la familia.
