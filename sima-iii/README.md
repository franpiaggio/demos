# Sima III · Vorágine

[Abrir la demo](https://franpiaggio.github.io/visualizador/demos/sima-iii/) · [Ver el nudo](https://franpiaggio.github.io/visualizador/demos/sima-iii/#t=17.7&pause) · [Ver el shader](sima-iii.glsl)

[![Sima III · Vorágine](portada.webp)](https://franpiaggio.github.io/visualizador/demos/sima-iii/)

Una espiral de piedra y cobre se enrosca sobre sí misma. A medida que se cierra, cada vuelta revela otra espiral más chica.

Un plano secuencia de 36 segundos en bucle, sin sonido. Dos transformaciones logarítmicas dibujan las espirales a distintas escalas. Dentro de cada una, nueve pliegues modelan la superficie de la piedra. Una inversión del espacio curva los dos brazos alrededor de un segundo eje. Los filamentos de cobre recorren los pliegues durante toda la vuelta.

## Controles

- Tocá o hacé clic para pausar y seguir.
- Arrastrá para mirar alrededor. Al soltar, la cámara retoma el recorrido.
- Con las flechas izquierda y derecha saltás de a un segundo. En pausa avanzás o retrocedés un cuadro.
- Las flechas arriba y abajo saltan cinco segundos. R vuelve al inicio.

## Código

Abrí `index.html` en un navegador con WebGL 2. El archivo incluye todo lo necesario para reproducir la escena sin conexión. El visor ajusta la resolución durante el vuelo y suaviza los bordes en una segunda pasada opcional. Agregá `#raw` a la dirección para ver la salida directa del fragment shader.

Para probarlo en Shadertoy, pegá `sima-iii.glsl` en Image. Usa `iTime` e `iResolution`, sin canales externos.
