# Demos

Demos de arte generativo, música y gráficos en tiempo real de [Francisco Piaggio](https://github.com/franpiaggio). En **Cirro**, dos golondrinas cruzan la cordillera en 4.063 bytes, música incluida. En **Umbral**, el navegador dibuja cada píxel a partir de fórmulas en GLSL. En las **piezas musicales**, una misma partitura de Strudel toma siete formas distintas.

**[Abrir todas las demos](https://franpiaggio.github.io/demos/)** · [Ver Umbral en vivo](https://franpiaggio.github.io/demos/umbral/live/) · [Probar los 15 shaders](https://franpiaggio.github.io/demos/umbral/shadertoy/)

[<img src="umbral/shadertoy/previews/01-arrecife.jpg" alt="Arrecife, pólipos bioluminiscentes" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#01-arrecife) [<img src="umbral/shadertoy/previews/05-austral.jpg" alt="Austral, aurora y eclipse" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#05-austral) [<img src="umbral/shadertoy/previews/15-horizonte.jpg" alt="Horizonte, disco de acreción" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#15-horizonte)

## Anillos

[Explorar los once mundos](https://franpiaggio.github.io/demos/anillos/) · [Recorrido sin controles](https://franpiaggio.github.io/demos/anillos/?cine=1) · [Shaders y controles](anillos/)

En Géminis, pausá la animación y arrastrá para ver cómo se cruzan los anillos de los dos planetas. Podés compartir el encuadre con el botón de enlace. Cada escena corre en WebGPU o WebGL 2.

## Cirro

[Ver la intro](https://franpiaggio.github.io/demos/cirro/) · [Código fuente y compilación](cirro/)

Un plano de 48 segundos, dos recorridos posibles. La cámara puede seguir a una golondrina sobre la montaña o bajar con la otra hasta el lago. El paisaje y la música se generan en el navegador. Si el vuelo arranca en silencio, tocá la pantalla.

## Fanal

[Ver la pieza](https://franpiaggio.github.io/demos/fanal/) · [Guía y código](fanal/)

Un faro de setecientos metros en medio de una tormenta. La cámara pasa al lado de un barco, sube por la torre y entra en la lámpara. Adentro del vidrio hay otro mar con otro faro igual, y ahí vuelve a empezar. 56 segundos, sin sonido.

## Velador

[Ver la pieza](https://franpiaggio.github.io/demos/velador/) · [Debug](https://franpiaggio.github.io/demos/velador/debug/) · [Guía y código](velador/)

La luna llena sobre un edificio, de noche. La cámara sube por los balcones, entra en una pieza y ahí se entiende de dónde viene esa luz. 44 segundos, sin sonido. Está hecha con mallas y luz calculada de antemano, y la primera vez baja unos 17 MB.

## Perpetuo

[Ver la pieza](https://franpiaggio.github.io/demos/perpetuo/) · [Guía y código](perpetuo/)

Una torre de hormigón al amanecer, con la puerta y las ventanas encendidas. La cámara la sube, y en la terraza hay una partida de ajedrez a medio jugar. En ese tablero está parada la misma torre, y ahí vuelve a empezar. Cada vuelta es una jugada más de un jaque perpetuo. 34 segundos, sin sonido. El motor y el cálculo de la luz están escritos en Blood.

## Fractales

[Ver Dovela · Zoom infinito](https://franpiaggio.github.io/demos/fractals/?v=4) · [Shader para Shadertoy](fractals/dovela.glsl) · [Controles y notas](fractals/NOTAS.md)

La cámara arranca al costado de una cresta del Mandelbulb y avanza entre sus pliegues. Cada ocho segundos, el relieve que asomaba al fondo ocupa el primer plano. Tocá para pausar y arrastrá para cambiar el ángulo.

## Umbral

El recorrido empieza entre pólipos bioluminiscentes y termina al borde de un agujero negro. Cada escena dura seis segundos. Para mirar una de cerca, pausá con un toque y arrastrá sobre la imagen.

| Para | Abrí | Qué hay en la carpeta |
| --- | --- | --- |
| Recorrer las 15 escenas | [En vivo](https://franpiaggio.github.io/demos/umbral/live/) | [`umbral/live/`](umbral/live/) · WebGL 2, interacción y montaje en un HTML sin audio. |
| Probar o modificar una escena | [Galería](https://franpiaggio.github.io/demos/umbral/shadertoy/) | [`umbral/shadertoy/`](umbral/shadertoy/) · Un archivo GLSL por escena, listo para pegar en **Image**. |
| Ver la primera edición con sonido | [Video](https://franpiaggio.github.io/demos/umbral/) | [`umbral/`](umbral/) · Montaje anterior de un minuto y reproductor de video. |

## Tornasol

[Ver las piezas](https://franpiaggio.github.io/demos/tornasol/) · [Diez variantes](https://franpiaggio.github.io/demos/tornasol/variantes/) · [Receta y código](tornasol/)

Luz blanca que se abre en cintas de colores con bordes de arcoíris, sobre polvo y grano. Cada pieza es un fragment shader con su propio recorrido y su sonido, salvo Láminas, Celajes y Tacto, que no tienen ninguno de los dos.

| Pieza | Qué mirar | Guía y código |
| --- | --- | --- |
| [Hilo](https://franpiaggio.github.io/demos/tornasol/hilo/) | Un hilo se abre en colores y vuelve a trenzarse. Mantené y arrastrá para tirar de la luz: al soltar vibra como una cuerda. | [`tornasol/hilo/`](tornasol/hilo/) |
| [Estallido](https://franpiaggio.github.io/demos/tornasol/estallido/) | Corre sola. La imagen se pliega en espejo, después en ocho gajos, se vuelve túnel y estalla. | [`tornasol/estallido/`](tornasol/estallido/) |
| [Oleaje](https://franpiaggio.github.io/demos/tornasol/oleaje/) | Corre sola. Las cintas empiezan planas, la cámara se inclina y el plano se vuelve un mar con relieve. Vuelo rasante hacia el sol. | [`tornasol/oleaje/`](tornasol/oleaje/) |
| [Escarcha](https://franpiaggio.github.io/demos/tornasol/escarcha/) | Corre sola. El degradado se congela en un cristal de facetas que giran y destellan, y después se quiebra. | [`tornasol/escarcha/`](tornasol/escarcha/) |
| [Órbita](https://franpiaggio.github.io/demos/tornasol/orbita/) | Corre sola. Oleaje sigue de largo: la cámara sube, el mar resulta ser una esfera unida a otras por bandas de luz, y el mismo zoom sobre una vecina cierra el ciclo. | [`tornasol/orbita/`](tornasol/orbita/) |
| [Möbius](https://franpiaggio.github.io/demos/tornasol/moebius/) | El mar de luz se curva hasta formar una cinta de Möbius. Al abrirse por el medio queda un solo lazo de dos vueltas. La cámara atraviesa los pliegues y vuelve al mar. | [`tornasol/moebius/`](tornasol/moebius/) |
| [Atlas](https://franpiaggio.github.io/demos/tornasol/atlas/) | Corre sola. El recorrido de Órbita con otro dibujo: curvas de nivel en lugar de cintas, con el color según la altura. El mapa se inclina, resulta ser un relieve y después un mundo entre otros. | [`tornasol/atlas/`](tornasol/atlas/) |
| [Nácar](https://franpiaggio.github.io/demos/tornasol/nacar/) | Una perla cae al agua. Sus ondas se pliegan en una flor de luz y del centro nace otra perla. Cada toque hace sonar una nota. Mantené el dedo sobre el capullo para abrirlo. 60 segundos. | [`tornasol/nacar/`](tornasol/nacar/) |
| [Láminas](https://franpiaggio.github.io/demos/tornasol/laminas/) | Cincuenta estudios de luz en 2D, casi quietos y sin sonido, en ocho familias. A los costados cambia la plantilla y los círculos le cambian el color. | [`tornasol/laminas/`](tornasol/laminas/) |
| [Celajes](https://franpiaggio.github.io/demos/tornasol/celajes/) | Veintidós cielos de aerógrafo, casi quietos y sin sonido, en cinco familias: nubes pintadas como volumen, velos de arco iris, lluvia de luz, ondas sobre la noche y resplandores. Cada uno puede llevar cualquiera de ocho colores. | [`tornasol/celajes/`](tornasol/celajes/) |
| [Tacto](https://franpiaggio.github.io/demos/tornasol/tacto/) | Las cincuenta láminas, para tocar. En cada una de las ocho familias el dedo hace algo distinto: la luz lo sigue, los puntos se encienden, la seda se estira. Al soltar, todo vuelve a su lugar. Sin sonido. | [`tornasol/tacto/`](tornasol/tacto/) |

## Hormigón

Brutalismo a una escala imposible, con los memoriales yugoslavos como referencia. Todo se calcula en un fragment shader, sin modelos ni texturas.

[<img src="mole/cover.jpg" alt="Mole, cuchillas de hormigón en arco sobre agua negra y un ojo de luz al fondo" width="49%">](https://franpiaggio.github.io/demos/mole/) [<img src="corona/cover.jpg" alt="Corona, veinte cuchillas de hormigón unidas por un anillo sobre un mar de nubes, con la luna y su halo detrás" width="49%">](https://franpiaggio.github.io/demos/corona/)

| Pieza | Qué mirar | Guía y código |
| --- | --- | --- |
| [Mole](https://franpiaggio.github.io/demos/mole/) | Una toma continua de 84 segundos. Lo que parece un sol es un agujero en un muro, y el muro se parte en dos. Adentro hay una nave de bóvedas y una estrella colgada en un pozo. Arrastrá para mirar alrededor. | [`mole/`](mole/) |
| [Corona](https://franpiaggio.github.io/demos/corona/) | Empieza en una tormenta de nieve, frente a una puerta encendida. Desde el piso las torres parecen sueltas. Al salir de las nubes, en el segundo 28, se ve que son una sola pieza. Después la cámara cae por el centro y vuelve a la puerta. | [`corona/`](corona/) |
| [Presa](https://franpiaggio.github.io/demos/presa/) | Un lago negro con un campanario hundido. En el segundo 18 la cámara pasa la calzada y aparece lo que hay detrás: un muro de 900 metros con cascadas y una puerta. Entra por ahí y vuelve al lago por un pozo. Tocá para activar el sonido. | [`presa/`](presa/) |
| [Vigilia](https://franpiaggio.github.io/demos/vigilia/) | Casi 25.000 personas esperan un eclipse bajo tres anillos de hormigón entre la bruma. En el segundo 26 se encienden los faroles y en el 66 vuelve la luz. Después la cámara se mete en el hueco y sale a mirar los haces de costado. Tocá para activar el sonido. | [`vigilia/`](vigilia/) |
| [Vela](https://franpiaggio.github.io/demos/vela/) | La misma estructura sin la multitud: una sola persona, siempre a lo lejos, sobre cemento mojado. En el segundo 26 enciende el único farol y en el 97 se la ve desde arriba. Tocá para activar el sonido. | [`vela/`](vela/) |
| [Losa](https://franpiaggio.github.io/demos/losa/) | Un techo de hormigón sin fin, a 400 metros de altura, con huecos por donde caen el sol y la arena. Una sola persona sube la duna. En el segundo 33 la cámara sale a otro desierto y en el 47 llega la sombra de una tormenta. La luz vuelve desde el 68, hueco por hueco. Tocá para activar el sonido. | [`losa/`](losa/) |
| [dune.glsl](https://franpiaggio.github.io/demos/losa/codigo/) | Losa con su propio código en pantalla. Abajo a la derecha sube el fragmento que dibuja lo que se ve. Arranca en el desierto, y a los tres segundos la imagen se abre por capas: normales, pasos, distancia, oclusión, material, luz y aire. Tocá para activar el sonido. | [`losa/codigo/`](losa/codigo/) |
| [Zigurat](https://franpiaggio.github.io/demos/zigurat/) | Dos zigurats de más de un kilómetro, uno parado y otro invertido encima. En el segundo 24 la luz que pasa por la ranura llega a una sola persona. En el 67 la cámara entra en la sala de columnas y en el 95 la luna barre un pozo escalonado. Tocá para activar el sonido. | [`zigurat/`](zigurat/) |
| [Cenit](https://franpiaggio.github.io/demos/cenit/) | Una esfera de hormigón enterrada en el desierto, con agujeros que hacen de estrellas. En el segundo 38 la cámara baja al tajo, en el 58 entra el primer rayo y en el 88 una columna de luz cae sobre una sola persona. Después sube por ella y sale por el óculo. Tocá para activar el sonido. | [`cenit/`](cenit/) |
| [Babel](https://franpiaggio.github.io/demos/babel/) | Una torre redonda y hueca, sin base y sin punta, entre dos mares de nubes. En el segundo 47 el sol se tapa y sale luz por la cara en sombra. En el 65 se ve a una sola persona en un puente, justo delante del sol, y en el 97 la cámara cruza las nubes y vuelve a la misma escalinata. Tocá para activar el sonido. | [`babel/`](babel/) |
| [Efigie](https://franpiaggio.github.io/demos/efigie/) | La estatua de un tirano, de novecientos metros, sentada en un trono de hormigón sobre una ciudad de arena. En el segundo 42 se ve la mano con la esfera y el águila, en el 52 la cara y en el 96 el pozo de la mole que tiene atrás. En el 136 el sol queda entre las alas del águila, con una sola persona parada en la punta de una. Tocá para activar el sonido. | [`efigie/`](efigie/) |
| [Arca](https://franpiaggio.github.io/demos/arca/) | Tres edificios sobre las nubes. En el primero la cámara rodea una esfera armilar. En el segundo pasa entre la galería y dos pirámides suspendidas. En el tercero sube por encima de una columna de losas giratorias. Cada salida encuadra la fachada siguiente. Después de los tres edificios (2 min 18 s) se abre el [making of](https://franpiaggio.github.io/demos/arca/?making=1) de 54 segundos con ocho capas interactivas. | [`arca/`](arca/) |
| [Sima](https://franpiaggio.github.io/demos/sima/) | Un pozo de hormigón sin fondo: cada nivel es el de arriba, girado y más chico. La cámara cae por el medio. En el segundo 16 frena frente a un ojo de anillos, con una sola persona en el puente, en el 29 pasa el sol y en el 55 se ven de cerca los huecos que se repiten adentro de los huecos. A los 74 segundos estás seis vueltas más abajo y todo es igual. Tocá para activar el sonido. | [`sima/`](sima/) |
| [Geoda](https://franpiaggio.github.io/demos/geoda/) | Una cueva que se ordena a medida que la cámara entra. En el segundo 6 hay un rayo de sol, en el 15 la roca se parte en cubos con huecos y en el 24 se abre una cámara fractal de 162 metros. Desde el 28 la cámara cae por huecos cada vez más chicos, más rápido en cada vuelta, y no llega al fondo. Tocá para activar el sonido. | [`geoda/`](geoda/) |

## Cortos

[Ver los cortos](https://franpiaggio.github.io/demos/cortos/) · [Qué explora cada uno](cortos/NOTAS.md)

Un gusano en las dunas, una ballena que salta, un velero en el Lácar. Duran entre 18 segundos y un minuto y corren solos en el navegador. Calipso y Órbita se tocan.

## Siete formas de escuchar la misma pieza

La [composición en Strudel](sonar/compo.strudel) tiene diez capas y corre a 38 ciclos por minuto en mi menor. Seguí el motivo de piano en dos demos. En Sonar la melodía recorre un anillo de piedras. En Archipiélago esas mismas notas levantan islas.

Tocá el fondo para empezar. **Espacio** inicia o detiene la música, **Shift+C** abre el editor y **Shift+F** activa la pantalla completa.

| Demo | Qué mirar | Guía y código |
| --- | --- | --- |
| [Sonar](https://franpiaggio.github.io/demos/sonar/) | Siete monolitos, uno por nota de la escala. Podés tocar los pilares. | [`sonar/`](sonar/) |
| [Sonar v2](https://franpiaggio.github.io/demos/sonar-v2/) | Los subgraves mueven a la ballena y los ecos encienden el faro. | [`sonar-v2/`](sonar-v2/) |
| [Sonar v3](https://franpiaggio.github.io/demos/sonar-v3/) | Una yubarta cruza el anillo desde el primer cuadro. La cola sigue al cuerpo con un pequeño retraso. | [`sonar-v3/`](sonar-v3/) |
| [Archipiélago](https://franpiaggio.github.io/demos/archipielago/) | Las líneas de código siguen las curvas de nivel de un mapa en Canvas 2D. | [`archipielago/`](archipielago/) |
| [Bosque](https://franpiaggio.github.io/demos/bosque/) | El código está escrito con flores. Se abren al sonar cada nota. | [`bosque/`](bosque/) |
| [Bosque maqueta](https://franpiaggio.github.io/demos/bosque-maqueta/) | Campanillas, hongos y tambores dan vida a la partitura junto a las vías del tren. | [`bosque-maqueta/`](bosque-maqueta/) |
| [Caja de música](https://franpiaggio.github.io/demos/caja-de-musica/) | Cada capa mueve un cilindro. La posición de cada púa determina la nota y cuándo suena. | [`caja-de-musica/`](caja-de-musica/) |

## Probar en local

Desde la raíz del repositorio, levantá un servidor estático y abrí [localhost:47219](http://localhost:47219/).

```sh
python3 -m http.server 47219 --bind 127.0.0.1
```

Las páginas ya están generadas. Las demos musicales necesitan internet para cargar [Strudel](https://strudel.cc/) y las muestras de audio. Las seis escenas musicales en 3D usan [Ink Studio](https://github.com/siliconjungle/shapeshift-labs-ink-studio) y WebGL 2. Archipiélago funciona con Canvas 2D.

Para cambiar la música de una demo, editá su `compo.strudel` y ejecutá `python3 build.py` dentro de esa carpeta. El script inserta la partitura en `template.html` y regenera `index.html`.

Para trabajar con el código, las [skills y guías de creación](skills/) muestran cómo adaptar un shader a Shadertoy y cómo conectar una nota de Strudel con un gesto visual.
