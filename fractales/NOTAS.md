# Dovela

Desde lejos parece una pared de piedra. Al acercarse, los bordes de un arco se abren en otra hilera de arcos. La cámara sigue la arista donde las dos paredes se encuentran.

## Controles

- Tocá la imagen o apretá espacio para pausar y seguir.
- Mantené presionado para detener la caída un momento.
- Arrastrá para mirar alrededor. Al soltar, la cámara vuelve sola.
- Las flechas izquierda y derecha retroceden o adelantan medio segundo.

También podés [verla más lenta](https://franpiaggio.github.io/demos/fractales/?ritmo=0.5), [abrirla en pausa](https://franpiaggio.github.io/demos/fractales/?pausa#4.5) o [ver el video](https://franpiaggio.github.io/demos/fractales/?video). Si activaste la reducción de movimiento, empieza en pausa.

## Cómo cierra la vuelta

La arista pasa por un punto fijo del fractal. Cerca de ese punto, cada iteración invierte dos ejes y multiplica las distancias por 2,53. A la segunda iteración se recupera la orientación original, con una escala de 6,4009.

Cada ocho segundos la distancia de la cámara se divide por ese mismo factor. Al volver a la escala inicial, dos pliegues ocupan el lugar de los anteriores. El radio de las muestras de luz y el espesor de la niebla también se miden en relación con la cámara.

## Código

Un triángulo a pantalla completa y un fragment shader en WebGL 2. La geometría sale de pliegues planos e inversiones esféricas. El relieve usa una normal estimada con cuatro muestras y la iluminación aproxima la oclusión a varias distancias. El shader no lee texturas ni usa pases previos.

[dovela.glsl](dovela.glsl) se puede pegar en la pestaña Image de Shadertoy. Usa `iResolution`, `iTime` e `iMouse`. Con `DEBUG_MODE` de 1 a 6 se ven profundidad, normales, pared, pasos de marcha, oclusión y luz directa. `AA 2` toma cuatro muestras por píxel.

El reproductor lleva el mismo GLSL dentro del bloque `#dovela` de [index.html](index.html) para poder abrirlo sin servidor. Si editás el shader, actualizá ese bloque. La resolución se adapta al tiempo entre cuadros y sube al pausar. La portada y el video de respaldo se renderizaron con el shader.

La idea de caer hacia un borde que se aleja a cada paso viene de [Dive 005, de DYVR](https://www.instagram.com/reel/DhDjNI7hRLx/).
