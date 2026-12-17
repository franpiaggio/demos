# Travesía · Making of

[Pasada completa y making of](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) · [Ir al degradado](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=28) · [Corto original](../)

La primera pasada dura 28 segundos. Usa una variante con bruma baja que depende de la altura a lo largo de cada rayo. Después, el shader reconstruye el paisaje desde cero. Es una secuencia de capas en tiempo real y se repite a los 60,5 segundos.

| Tiempo | Qué se ve |
| --- | --- |
| [00:00](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) | El velero y la bahía al atardecer |
| [00:28](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=28) | El rojo indica la coordenada horizontal y el verde la vertical |
| [00:30](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=30) | El plano del agua en perspectiva y las curvas de nivel |
| [00:33](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=33) | Luz sobre el terreno sin vegetación |
| [00:34](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=34) | Casco, aparejo y velas |
| [00:37](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=37) | Materiales, bosque y nubes |
| [00:40](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=40) | El espejo del lago, las normales de las olas y los reflejos |
| [00:43](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=43) | Bruma, destellos y estela |
| [00:51](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=51) | La ciudad se ilumina y aparece la bruma del valle |

Tocá para pausar o reanudar. Arrastrá en horizontal para recorrer la secuencia y detenerte en un detalle. Con teclado, M salta al degradado y R vuelve al inicio. Espacio pausa. Las flechas laterales avanzan o retroceden un segundo, o un fotograma de 1/24 s en pausa. Mayús con flecha mueve un segundo en pausa.

## Render

Dos fragment shaders GLSL ES 3.00 se ejecutan mediante WebGL 2. El primer pase comparte [valle.glsl](../valle.glsl) con el corto. Calcula una textura RGBA8 con las alturas, la pendiente, las sombras y el cielo. El segundo, [making.glsl](making.glsl), la lee por iChannel0, con filtrado lineal y mipmaps. Calcula cada rayo, la cámara, los materiales y el momento en que aparece cada capa. El triángulo de pantalla solo cubre el lienzo. El [HTML](index.html) administra el reloj, los controles y el tamaño de dibujo.

Para correrlo localmente, ejecutá `python3 -m http.server 8000` en la raíz del repo y abrí [la demo](http://localhost:8000/travesia/making-of/). No requiere archivos de imagen ni modelos.

[Fuentes del relieve, créditos y licencias](../#fuentes)
