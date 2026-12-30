# Tornasol

[Ver las piezas](https://franpiaggio.github.io/demos/tornasol/) · [Diez variantes](https://franpiaggio.github.io/demos/tornasol/variantes/) · [Volver al proyecto](../)

Demos con una misma estética: luz blanca que se abre en cintas de colores con bordes de arcoíris, sobre polvo y grano. Cada pieza es un solo `index.html` con un fragment shader en WebGL 2, sin texturas, y sonido generado en el navegador.

| Pieza | Qué mirar | Carpeta |
| --- | --- | --- |
| [Hilo](https://franpiaggio.github.io/demos/tornasol/hilo/) | Un hilo blanco se abre en colores, las cintas se separan, se trenzan y vuelven a ser una. Se puede tirar de la luz y pulsarla como una cuerda. 80 segundos. | [`hilo/`](hilo/) |
| [Estallido](https://franpiaggio.github.io/demos/tornasol/estallido/) | Corre sola. Un pulso se acelera mientras la imagen se pliega en espejo, en cuatro y en ocho gajos, se vuelve túnel y estalla. 62 segundos. | [`estallido/`](estallido/) |
| [Oleaje](https://franpiaggio.github.io/demos/tornasol/oleaje/) | Corre sola y es la más movida. Las cintas empiezan planas, la cámara se inclina y el plano se vuelve un mar con relieve. Vuelo rasante hacia el sol. 58 segundos. | [`oleaje/`](oleaje/) |
| [Escarcha](https://franpiaggio.github.io/demos/tornasol/escarcha/) | Corre sola. Empieza en el degradado de siempre, la escarcha lo congela en facetas que giran y destellan, las facetas crecen como columnas de cristal y al final todo se quiebra. El final empalma con el principio. 52 segundos. | [`escarcha/`](escarcha/) |
| [Órbita](https://franpiaggio.github.io/demos/tornasol/orbita/) | Corre sola. Es Oleaje que sigue de largo: el vuelo frena, la cámara sube y un zoom largo muestra que el mar era una esfera enorme, unida a otras por bandas de luz. El mismo zoom sobre una vecina vuelve a las cintas y cierra el ciclo. 55 segundos. | [`orbita/`](orbita/) |
| [Möbius](https://franpiaggio.github.io/demos/tornasol/moebius/) | El mar de luz se curva hasta formar una cinta de Möbius. Al abrirse por el medio queda un solo lazo de dos vueltas. La cámara atraviesa los pliegues y vuelve al mar. 64 segundos. | [`moebius/`](moebius/) |
| [Atlas](https://franpiaggio.github.io/demos/tornasol/atlas/) | Corre sola. El recorrido de Órbita con otro dibujo: en lugar de cintas, las curvas de nivel de un terreno, con el color según la altura. El mapa emerge desde su cima, se inclina y resulta ser un relieve, y el relieve, un mundo entre otros. 55 segundos. | [`atlas/`](atlas/) |
| [Nácar](https://franpiaggio.github.io/demos/tornasol/nacar/) | Una perla cae al agua. Sus ondas se pliegan en una flor de luz y del centro nace otra perla. Cada toque hace sonar una nota. Mantené el dedo sobre el capullo para abrirlo. 60 segundos. | [`nacar/`](nacar/) |
| [Láminas](https://franpiaggio.github.io/demos/tornasol/laminas/) | Cincuenta estudios de luz en shader 2D, en ocho familias, casi quietos y sin sonido. A pantalla completa, a los costados cambia la plantilla y los círculos le cambian el color. | [`laminas/`](laminas/) |
| [Celajes](https://franpiaggio.github.io/demos/tornasol/celajes/) | Veintidós cielos de aerógrafo, en cinco familias, casi quietos y sin sonido: nubes pintadas como volumen, bordes que se deshacen en puntos, grano de papel y brillantina. A los costados cambia la plantilla y los círculos le cambian el color, entre ocho. | [`celajes/`](celajes/) |
| [Tacto](https://franpiaggio.github.io/demos/tornasol/tacto/) | Las cincuenta láminas, para tocar, sin sonido. Cada familia responde al dedo a su manera: la luz lo sigue, el arco iris se abre, los puntos se encienden, la seda se estira y vuelve. Abajo, las flechas cambian la lámina y los círculos el color. | [`tacto/`](tacto/) |

En las piezas con guion, `?ritmo=1.5` lo acelera y un número en el hash, como `#7`, fija las formas. Láminas, Celajes y Tacto son la excepción: no tienen guion ni sonido, y su hash elige la lámina y el color. [Hilo a ritmo 1,5×](https://franpiaggio.github.io/demos/tornasol/hilo/?ritmo=1.5) dura 53 segundos.

## Variantes

[Recorrer las diez](https://franpiaggio.github.io/demos/tornasol/variantes/) · [Doce más, sin intro](https://franpiaggio.github.io/demos/tornasol/variantes/sin-intro/)

Cada pieza acepta parámetros en la dirección, como `?nombre=valor` o después del número de formas, como en `#7&tono=120&ancho=.6`. Sin parámetros se ve igual que siempre.

| Parámetro | Qué cambia | Por defecto |
| --- | --- | --- |
| `tono` | Gira toda la paleta, en grados. 180 da hielo, 120 da menta y naranja, -60 da rosa y turquesa. | 0 |
| `sat` | Saturación. 0 deja la pieza en plata. | 1 |
| `brasa` | Lleva los azules al rojo. Con 1 queda solo fuego. | 0 |
| `ancho` | Ancho de las cintas. | 1 |
| `onda` | Cuánto serpentean. | 1 |
| `vel` | Velocidad propia de las cintas. | 1 |
| `polvo` | Cantidad de polvo. | 1 |
| `ritmo` | Velocidad del guion. | 1 |
| `intro` | Con 0 saltea la chispa y el hilo: la pieza arranca con las cintas ya abiertas y el final empalma con el principio. En Nácar entra en las ondas del segundo 7. En Hilo, además, no hay guion: queda el degradado, que se puede tocar. | 1 |

[`variantes/`](variantes/) junta diez combinaciones y las recorre con dos botones: Neón y Plata sobre Hilo, Aurora, Brasa y Hielo sobre Estallido, Luna, Lava y Laguna sobre Oleaje, y Orquídea y Diamante sobre Escarcha. [`variantes/sin-intro/`](variantes/sin-intro/) suma otras doce que arrancan con las cintas ya abiertas: Coral, Ácido, Bruma y Hebras sobre Hilo, Pastel, Fucsia y Ceniza sobre Estallido, Jade, Zafiro y Ámbar sobre Oleaje, y Rubí y Glaciar sobre Escarcha.

Las dos páginas comparten [`variantes/visor.js`](variantes/visor.js). Para sumar una variante, agregá una línea a la lista `variants` de la página.

## La receta

Lo que comparten las piezas y conviene conservar en una nueva.

1. **La cinta es un campo.** `sheet()` devuelve un escalar. La cinta es la franja donde vale cerca de cero. Una onda larga la curva y la torsión cambia la pendiente: donde sube, la cinta se afina.
2. **El color sale del espectro.** `ribbon()` recorre doce longitudes de onda y cada una corta el campo en un nivel apenas distinto. En el centro se superponen y se ve el color de la lámpara. En los bordes quedan separadas y aparece el arcoíris. Con el espectro cerrado, la luz es blanca.
3. **Paleta.** Lámpara cálida en los tramos anchos, entre rojo y amarillo. Azul donde la cinta se retuerce. Lila en los destellos. Fondo casi negro con un tinte bordó en una esquina.
4. **Polvo y grano.** `dust()` reparte motas en tres planos y las ilumina lo que tengan cerca. El grano cambia 24 veces por segundo y también desplaza las muestras del espectro, así las doce bandas no se notan.
5. **Guion en el shader.** El tiempo del recorrido se convierte en pocos valores entre 0 y 1 con `smoothstep`. El reproductor repite esos tiempos solo para el sonido y los saltos con `←` y `→`.
6. **Sonido.** Voces de Web Audio en mi menor que siguen al guion: un bordón, un acorde cuando la luz se separa y notas pulsadas con eco.

La receta no ata la técnica. Hilo y Estallido dibujan en el plano. Oleaje pone las mismas cintas sobre un relieve y lo recorre con un rayo. Escarcha las mira a través de facetas de Voronoi y después las levanta en columnas. Nácar usa láminas curvas para los pétalos y calcula el reflejo sobre el agua con un segundo rayo.

## Sumar una pieza

1. Copiá la carpeta de la pieza más parecida y cambiale el nombre.
2. Cambiá el guion en el bloque `scene` y los mismos tiempos en el reproductor.
3. Generá `cover.jpg` de 1280 por 720 y escribí su `README.md`.
4. Sumala a la tabla de este archivo, a [`index.html`](index.html) y a la galería de la raíz.

Cada bloque `scene` usa la firma `mainImage`, así que se puede pegar en la pestaña **Image** de Shadertoy.
