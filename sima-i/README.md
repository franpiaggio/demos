# Sima

[Abrir la demo](https://franpiaggio.github.io/visualizador/demos/sima/) · [Detenerse en el cruce](https://franpiaggio.github.io/visualizador/demos/sima/#t=17.5&pause) · [Ver el shader](sima.glsl)

[![Sima](portada.webp)](https://franpiaggio.github.io/visualizador/demos/sima/)

La grieta que divide un eclipse se abre lo justo para que pase la cámara.

Un plano secuencia de 36 segundos en bucle, sin sonido. Las paredes surgen de siete pliegues sucesivos en el espacio. La distancia a los planos de cada pliegue determina dónde asoman las vetas de cobre. Al acercarse al eclipse, el rayo intersecta por separado la superficie de cada hemisferio y su cara interior.

## Controles

- Tocá o hacé clic para pausar y seguir.
- Arrastrá para mirar alrededor. Al soltar, la cámara retoma el recorrido.
- Con las flechas izquierda y derecha saltás de a un segundo. En pausa avanzás o retrocedés un cuadro.
- Las flechas arriba y abajo saltan cinco segundos. R vuelve al inicio.

## Código

Abrí `index.html` en un navegador con WebGL 2. El archivo incluye todo lo necesario para reproducir la escena sin conexión. El visor ajusta la resolución durante el vuelo y suaviza los bordes en una segunda pasada opcional. Agregá `#raw` a la dirección para ver la salida directa del fragment shader.

Para probarlo en Shadertoy, pegá `sima.glsl` en Image. Usa `iTime` e `iResolution`, sin canales externos.
