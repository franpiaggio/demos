# Travesía · Making of

[Ver desde el comienzo](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) · [Volver al barco](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=28) · [Corto original](../)

La pasada completa dura 28 segundos. La cámara vuelve al velero mientras el barco sigue su rumbo. Las capas se retiran hasta llegar al degradado de coordenadas. El recorrido dura 55 segundos.

| Tiempo | Qué se ve |
| --- | --- |
| [00:00](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) | El lago y el velero con bruma baja |
| [00:28](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=28) | Regreso de la cámara |
| [00:35](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=35) | Se retira la luz que dispersa la bruma |
| [00:38](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=38) | Se ven las normales de las olas y el reflejo liso |
| [00:40](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=40) | El plano de agua vuelve a ser una cuadrícula |
| [00:42](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=42) | Se retiran el cielo de atardecer, el bosque y los materiales |
| [00:44](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=44) | Desaparecen las velas, el aparejo y el casco |
| [00:48](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=48) | Curvas de nivel y relieve |
| [00:52](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/#t=52) | El degradado inicial, con rojo en el eje horizontal y verde en el vertical |

## Controles

- Los botones de abajo permiten activar o desactivar capas y tomar el control de la secuencia. **Full** restituye todas las capas y mantiene el recorrido del lago. **Auto** reinicia la pasada y la descomposición.
- Tocá el lago para generar ondas. Funcionan incluso en pausa. Tocá fuera del agua o usá la barra espaciadora para pausar y reanudar.
- Arrastrá horizontalmente para recorrer la secuencia. Las flechas laterales avanzan o retroceden un segundo, o 1/24 s en pausa. Con Mayús se desplazan un segundo también en pausa. **M** salta a la vuelta al barco y **R** vuelve al inicio.
- El ícono de pantalla completa aparece en los navegadores compatibles.

## Cómo se calculan las ondas

Al tocar, el shader usa la misma cámara para averiguar si el rayo llega al agua antes de tocar un objeto. Dos píxeles fuera de pantalla guardan las coordenadas del impacto y su escala. Hasta ocho impactos se pueden superponer. La pendiente de cada onda se suma a las del viento y la estela antes de calcular la dirección del reflejo. La escala del impacto depende de la distancia a la cámara para que siga siendo visible en una vista aérea.

## Render

Dos fragment shaders GLSL ES 3.00 se ejecutan mediante WebGL 2. El primer pase comparte [valle.glsl](../valle.glsl) con el corto. Calcula una textura RGBA8 con las alturas, la pendiente, las sombras y el cielo. El segundo, [making.glsl](making.glsl), la lee por iChannel0, con filtrado lineal y mipmaps. Calcula cada rayo, la cámara, los materiales y el momento en que aparece cada capa. El triángulo de pantalla solo cubre el lienzo. El [HTML](index.html) administra el reloj, los controles y el tamaño de dibujo.

Para correrlo localmente, ejecutá `python3 -m http.server 8000` en la raíz del repo y abrí [la demo](http://localhost:8000/travesia/making-of/). No requiere archivos de imagen ni modelos.

[Fuentes del relieve, créditos y licencias](../#fuentes)
