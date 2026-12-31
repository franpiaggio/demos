# Dovela · Vértigo

Por el agujero de una esfera se ve otra, suspendida entre anillos de cobre. La cámara acelera para pasar por la abertura, se inclina y busca la siguiente. En doce segundos atraviesa cuatro esferas y da una vuelta sobre su propio eje.

## Controles

- Tocá la imagen o apretá espacio para pausar y seguir.
- Mantené presionado para frenar un momento.
- Arrastrá para mirar alrededor. Al soltar, la cámara vuelve sola.
- Las flechas izquierda y derecha retroceden o adelantan medio segundo.

Podés [verla a mitad de velocidad](https://franpiaggio.github.io/demos/fractales/?v=2&ritmo=0.5), [abrirla en pausa](https://franpiaggio.github.io/demos/fractales/?v=2&pausa#0.69) o [ver el video](https://franpiaggio.github.io/demos/fractales/?v=2&video). Con la reducción de movimiento activada, empieza en pausa. Si el navegador no tiene WebGL 2, carga el video y se puede pausar, aunque el encuadre queda fijo.

## Cómo cierra la vuelta

El radio de cada esfera es el de la anterior dividido por `exp(1.17)`. Cada abertura gira 0,91 radianes respecto de la anterior. A la cuarta esfera se repite el patrón, unas 108 veces más chico.

La función `path` sigue una espiral sobre un cono. La cámara apunta a un punto más adelante de la misma espiral. Al acercarse a una abertura se ensancha el campo de visión. Al salir se achica para encuadrar la próxima esfera.

La posición de la luz, los anillos y el encuadre giran con la espiral. Las distancias para la niebla y la oclusión se ajustan a la escala local. Así se puede volver al radio inicial sin cortar el plano.

## Código

Un triángulo a pantalla completa y un fragment shader en WebGL 2. La función `field` elige la capa por el logaritmo del radio y pliega la superficie en sectores. Cada capa tiene su propia torsión y su propia semilla. La función `shell` combina pliegues de caja e inversiones esféricas para construir el relieve. Los anillos se calculan por intersección con planos y quedan ocultos donde el rayo ya encontró una superficie. Todo se dibuja en una pasada, sin texturas.

[dovela.glsl](dovela.glsl) se puede pegar en la pestaña Image de Shadertoy. Usa `iResolution`, `iTime` e `iMouse`. Con `DEBUG_MODE` de 1 a 6 se ven profundidad, normales, capa, pasos de marcha, oclusión y luz directa. `AA 2` toma cuatro muestras por píxel.

El bloque `#dovela` de [index.html](index.html) incluye el mismo GLSL para poder abrirlo sin servidor. Si editás el shader, actualizá también ese bloque. La resolución se adapta al tiempo entre cuadros y sube al pausar.

La primera versión de Dovela tomaba de [Dive 005, de DYVR](https://www.instagram.com/reel/DhDjNI7hRLx/) la idea de una caída continua hacia un borde fractal.
