# Atlas

[Abrir](https://franpiaggio.github.io/demos/tornasol/atlas/) · [Con las formas de la portada](https://franpiaggio.github.io/demos/tornasol/atlas/#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Atlas, un mundo cubierto de curvas de nivel verdes, mares azules y costas de cobre, entre otras esferas unidas por bandas de luz" width="100%">](https://franpiaggio.github.io/demos/tornasol/atlas/#7)

El recorrido de [Órbita](../orbita/) con otro dibujo. Acá la luz no son cintas: son curvas de nivel. Un mapa emerge desde su cima, curva por curva. La cámara se inclina y el mapa resulta ser un relieve: se vuela bajo sobre tierra, lagos y mar, hacia el sol. Después el vuelo frena y la cámara sube. Desde arriba vuelve a ser un mapa, y un zoom largo va mostrando sierras, continentes y, al final, la curva de un mundo unido a otros por bandas de luz. La cámara viaja a un vecino y le hace el mismo zoom al revés, hasta que su superficie vuelve a ser el mapa.

Corre sola, sin gestos. La primera pasada dura 55 segundos. Las siguientes arrancan en el segundo 12, con el mapa ya entero, y duran 43. Nada se funde ni se borra para cerrar el ciclo. La pieza completa está en [`index.html`](index.html): un fragment shader en WebGL 2, una sola pasada, sin texturas. El sonido es el de Órbita y se genera en el navegador.

Un toque activa o apaga el sonido. Espacio pausa, `←` y `→` saltan de acto y `M` silencia.

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Un punto de luz en la cima. |
| 1,5 | El mapa emerge desde ese punto. La marea baja y cada curva de nivel aparece con su borde encendido. |
| 10,5 | El mapa está entero. |
| 12 | La cámara se inclina y el mapa sube: era un relieve. |
| 17 | Vuelo bajo hacia el sol, sobre tierra alta con lagos. La cámara planea sobre las sierras. |
| 26 | El vuelo frena, el relieve se aplana y la cámara sube hasta mirar el suelo desde arriba. El pulso se apaga. |
| 30,5 | Empieza el zoom. Las curvas se espacian y las lomas chicas se pierden, como al cambiar de escala un mapa. |
| 35 | Aparece el borde: era un mundo, con continentes, mares y costas. Nada se dobla; lo revela la distancia. |
| 38 | Detrás aparecen los vecinos y las bandas de luz que los unen. |
| 42 | Zoom máximo: el mundo entre los otros. La cámara viaja a uno vecino. |
| 47 | El mismo zoom al revés, hasta que el mundo vuelve a ser un mapa. |
| 55,5 | Queda el mapa visto desde arriba, igual que en el segundo 12. La pieza sigue desde ahí, sobre ese otro mundo. |

## Qué cambia respecto de Órbita

1. **El dibujo.** `land()` es un terreno: ondas en tres escalas, continentes, sierras y lomas. Por encima de cero es tierra y por debajo, mar. `field()` dibuja una curva de nivel cada cierta altura. Arriba de cada curva la luz cae despacio y abajo corta en seco, así que el mapa queda hecho de franjas degradadas, una dentro de otra.
2. **El color.** No hay espectro ni bordes de arcoíris. El color sale de la altura: azul en el mar, verde en la tierra, crema en las cimas y una línea de cobre en la costa. El sol, la estrella y los pulsos de los hilos también son de cobre.
3. **El relieve es el mapa.** `height()` levanta el mismo terreno que dibuja `field()`. Las franjas no son un adorno pintado sobre las lomas: son sus curvas de nivel.
4. **Escala de mapa.** Con el zoom las curvas se espacian y lo que desde esa distancia mide menos que un puñado de píxeles se apaga. De lejos quedan los continentes y de cerca aparecen las lomas. Por eso el mismo terreno sirve a una unidad de altura y con el mundo entero en pantalla.
5. **La intro.** En lugar de la chispa y el hilo, una marea que baja: el mapa aparece desde la cima hacia afuera.
6. **Sin polvo.** No hay motas. Queda un grano fino.

La cámara, los dos mundos, la red de esferas, los hilos que el rayo atraviesa y el cierre del ciclo son los de [Órbita](../orbita/). Los hilos usan `band()` con otra luz: un filo claro y, de un lado, franjas que se apagan como las del mapa.

## Parámetros

Van en la dirección, como `?nombre=valor` o después del número de formas, como en `#7&tono=140`.

| Parámetro | Qué cambia | Por defecto |
| --- | --- | --- |
| `tono` | Gira toda la paleta, en grados. | 0 |
| `sat` | Saturación. | 1 |
| `brasa` | Lleva los azules al rojo. | 0 |
| `ancho` | Separación entre curvas de nivel. | 1 |
| `onda` | Altura de las lomas chicas. | 1 |
| `vel` | Velocidad con que deriva el terreno. | 1 |
| `costa` | Brillo de la línea de la costa. | 1 |
| `ritmo` | Velocidad del guion. | 1 |
| `intro` | Con 0 el mapa ya está entero al empezar. | 1 |
