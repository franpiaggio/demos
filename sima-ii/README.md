# Sima II · Conjunción

[Abrir la demo](https://franpiaggio.github.io/visualizador/demos/sima-ii/) · [Detenerse en el cruce](https://franpiaggio.github.io/visualizador/demos/sima-ii/#t=18.85&pause) · [Ver el shader](sima-ii.glsl)

[![Sima II · Conjunción](portada.webp)](https://franpiaggio.github.io/visualizador/demos/sima-ii/)

Cinco lunas rodean el eclipse. Detrás, un cubo se desarma en ocho piezas y deja a la vista una serie de anillos.

Un plano secuencia de 40 segundos en bucle, sin sonido. La cámara cruza diez tramos de un corredor fractal. Los rayos se cruzan con las órbitas de las lunas, las caras de cada bloque y los bordes de cinco anillos inclinados. La distancia a la onda final determina cuándo se encienden las paredes.

## Controles

- Tocá o hacé clic para pausar y seguir.
- Arrastrá para mirar alrededor. Al soltar, la cámara retoma el recorrido.
- Con las flechas izquierda y derecha saltás de a un segundo. En pausa avanzás o retrocedés un cuadro.
- Las flechas arriba y abajo saltan cinco segundos. R vuelve al inicio.

## Código

Abrí `index.html` en un navegador con WebGL 2. El archivo incluye todo lo necesario para reproducir la escena sin conexión. El visor ajusta la resolución durante el vuelo y suaviza los bordes en una segunda pasada opcional. Agregá `#raw` a la dirección para ver la salida directa del fragment shader.

Para probarlo en Shadertoy, pegá `sima-ii.glsl` en Image. Usa `iTime` e `iResolution`, sin canales externos.
