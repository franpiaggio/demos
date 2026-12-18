# Demos gráficas

Hacemos demos gráficas que corren en el navegador. Cada una parte de una pregunta visual. ¿Cómo se muestra el peso de una ballena? ¿Cuánto paisaje entra en cuatro kilobytes? ¿En qué momento una esfera empieza a parecer un planeta?

Probamos esas ideas con código, luz y movimiento. Algunas terminan en cortos. Otras quedan abiertas para mover la cámara, separar capas o probar un shader por vez.

[**Abrir la galería**](https://franpiaggio.github.io/visualizador/demos/) · [**Ver Dune**](https://franpiaggio.github.io/visualizador/demos/dune/) · [**Explorar los 15 shaders de Umbral**](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/)

[![Dune · La flota cruza el desierto](dune/portada.webp)](https://franpiaggio.github.io/visualizador/demos/dune/)

Cada carpeta contiene una demo, su punto de entrada en `index.html` y una guía con controles y detalles de implementación. El nombre abre la demo y la última columna lleva al código.

## Cortos

| Demo | Exploración | Código |
| --- | --- | --- |
| [Sima III · Vorágine](https://franpiaggio.github.io/visualizador/demos/sima-iii/) | Una espiral de piedra y cobre se anuda sobre sí misma. Cada vuelta revela otra espiral más chica. | [`sima-iii/`](sima-iii/) |
| [Sima II · Conjunción](https://franpiaggio.github.io/visualizador/demos/sima-ii/) | Cinco lunas rodean un eclipse. Al otro lado, un cubo se abre en ocho piezas. | [`sima-ii/`](sima-ii/) |
| [Sima](https://franpiaggio.github.io/visualizador/demos/sima/) | Un eclipse se parte en dos en un abismo de piedra negra y cobre. | [`sima/`](sima/) |
| [Villa La Angostura](https://franpiaggio.github.io/visualizador/demos/angostura/) | Vuelo desde el mirador de Quetrihué sobre las dos bahías hasta un velero en el Nahuel Huapi. | [`angostura/`](angostura/) |
| [Bandurrias](https://franpiaggio.github.io/visualizador/demos/bandurrias/) | Vuelo al atardecer desde el mirador hasta un velero en el Lácar. | [`bandurrias/`](bandurrias/) |
| [La otra orilla](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/) | Una estrella cae en el Lácar y el agua empieza a reflejar otro cielo. | [`la-otra-orilla/`](la-otra-orilla/) |
| [Travesía](https://franpiaggio.github.io/visualizador/demos/travesia/) | Un velero cruza el Lácar al atardecer. La cámara lo acompaña desde el agua hasta que aparece la bahía. | [`travesia/`](travesia/) |
| [Travesía · Making of](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) | La cámara vuelve al velero y el paisaje se desarma por capas hasta llegar al degradado. | [`making-of/`](travesia/making-of/) |
| [Lácar](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4) | Un vuelo al atardecer sobre los techos, la costanera y el muelle de San Martín de los Andes. | [`lacar/`](lacar/) |
| [Surco](https://franpiaggio.github.io/visualizador/demos/surco/) | El cañón por el que vuela la cámara resulta ser el surco de un vinilo. | [`surco/`](surco/) |
| [Dune](https://franpiaggio.github.io/visualizador/demos/dune/) | ¿Qué hace que una nave parezca enorme en medio del espacio vacío? | [`dune/`](dune/) |
| [Pleamar](https://franpiaggio.github.io/visualizador/demos/pleamar/) | El peso de una ballena se siente en el agua antes y después del salto. | [`pleamar/`](pleamar/) |
| [Cirro](https://franpiaggio.github.io/visualizador/demos/cirro/) | Dos rutas de vuelo, un paisaje de montaña y una banda sonora en 4.063 bytes. | [`cirro/`](cirro/) |
| [Anillo de ceniza](https://franpiaggio.github.io/visualizador/demos/ceniza/) | Un plano continuo une la escala de una calle con la de un sistema planetario. | [`ceniza/`](ceniza/) |
| [Falla](https://franpiaggio.github.io/visualizador/demos/falla/) | Una grieta se vuelve un túnel de fibras y después un paisaje orbital. | [`falla/`](falla/) |
| [Ápeiron](https://franpiaggio.github.io/visualizador/demos/apeiron/) | Una misma forma construye un templo de oro a distintas escalas. | [`apeiron/`](apeiron/) |
| [Boreal](https://franpiaggio.github.io/visualizador/demos/boreal/) | El reflejo de un lago conecta cinco escenas en un recorrido circular. | [`boreal/`](boreal/) |
| [Marea](https://franpiaggio.github.io/visualizador/demos/marea/) | Los brazos de dos galaxias espirales se estiran hasta confundirse. | [`marea/`](marea/) |
| [Hipernova](https://franpiaggio.github.io/visualizador/demos/hipernova/) | El brillo de un choque estelar se transforma en cristales, un iris y un planeta. | [`hipernova/`](hipernova/) |
| [Supernova](https://franpiaggio.github.io/visualizador/demos/supernova/) | Una explosión estelar que también se puede desarmar en seis capas. | [`supernova/`](supernova/) |

## Experimentos interactivos

| Demo | Exploración | Código |
| --- | --- | --- |
| [Umbral](https://franpiaggio.github.io/visualizador/demos/umbral/) | Quince shaders con transiciones, controles y una galería para leer el GLSL. | [`umbral/`](umbral/) |
| [Anillos](https://franpiaggio.github.io/visualizador/demos/anillos/) | La luz y la inclinación de los anillos cambian el tamaño aparente de un planeta. | [`anillos/`](anillos/) |
| [Calipso](https://franpiaggio.github.io/visualizador/demos/calipso/) | Un divisor permite comparar cada etapa del material de un gigante gaseoso. | [`calipso/`](calipso/) |
| [Órbita](https://franpiaggio.github.io/visualizador/demos/orbita/) | Fusioná estrellas y curvá la luz con gestos sobre el lienzo. | [`orbita/`](orbita/) |

## Correr en local

Necesitás un navegador con WebGL 2. Para trabajar con todas las carpetas desde un mismo servidor, ejecutá lo siguiente.

```sh
git clone https://github.com/franpiaggio/demos.git
cd demos
python3 -m http.server 8000
```

Abrí [la galería local](http://localhost:8000/) o entrá directo en [Dune](http://localhost:8000/dune/). No hace falta compilar para ver las demos.

## Para leer el código

- [Bandurrias](bandurrias/) parte del mirador, gira hacia San Martín y baja hasta la estela de un velero.
- [La otra orilla](la-otra-orilla/) usa la distancia al impacto de una estrella para cambiar la luz del velero, el reflejo del cielo y la estela.
- [Travesía](travesia/) sigue un velero durante 28 segundos. El viento curva la tela y la proa abre una estela que corta el reflejo del sol.
- [Lácar](lacar/) combina el relieve de San Martín de los Andes con trazado de rayos en GLSL. Al arrastrar podés rodear la hostería o mirar la cubierta del velero.
- [Surco](surco/) calcula el paisaje, el vinilo, la púa y la cámara en un solo fragment shader. El [making of](https://franpiaggio.github.io/visualizador/demos/surco/?making-of) permite ver el relieve y las piezas por separado.
- [Dune](dune/) genera la geometría de la flota y anima la cámara con JavaScript. Los shaders calculan los materiales y la luz.
- [Supernova](supernova/) permite comparar la imagen final con cada paso del render.
- [Cirro](cirro/src/) incluye el shader, la música y el reproductor antes de la compresión.
- [Anillos](anillos/WORKFLOW.md) documenta el paso de una esfera a un planeta con atmósfera. El visor usa WebGPU o WebGL 2 según el dispositivo. [Calipso](calipso/) permite inspeccionar ese proceso.

Las portadas son fotogramas de las propias demos. Algunas piezas incluyen video de respaldo para equipos que no sostienen la animación en tiempo real. Los respaldos de Umbral y Anillo de ceniza requieren conexión.
