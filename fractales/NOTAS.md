# Dovela · Mandelbulb

Desde arriba se distingue la corona entera. En una de las crestas de afuera, una roseta diminuta repite la misma forma. La cámara tarda ocho segundos en llegar hasta ahí y otros ocho en volver por un ángulo distinto.

## Controles

- Tocá la imagen o apretá espacio para pausar y seguir.
- Mantené presionado para detener la toma un momento.
- Arrastrá para orbitar, incluso en pausa. Al soltar, la cámara vuelve sola.
- Las flechas izquierda y derecha recorren la animación de a medio segundo.

Podés [ver el recorrido a mitad de velocidad](https://franpiaggio.github.io/demos/fractales/?v=3&ritmo=0.5), [explorar la roseta en pausa](https://franpiaggio.github.io/demos/fractales/?v=3&pausa#8) o [ver el video](https://franpiaggio.github.io/demos/fractales/?v=3&video). Si activaste la reducción de movimiento, empieza en pausa.

## Geometría

Para cada punto `c` del espacio, el shader itera la [potencia esférica de White y Nylander](https://mathworld.wolfram.com/Mandelbulb.html). En cada paso eleva el radio a la octava potencia, multiplica los dos ángulos por ocho y vuelve a sumar `c`. La función `eight` aplica tres veces la fórmula del ángulo doble.

El trazado usa un estimador de distancia y hasta 13 iteraciones por muestra. Cerca del eje polar, un cambio muy chico de posición puede cambiar mucho el azimut. Ahí se acortan los pasos del rayo. El radio mínimo de la órbita da el color del mineral. La luz rasante y la oclusión a tres escalas separan las crestas del fondo.

## Cámara

El fractal está quieto. La cámara rota sobre su eje mientras se acerca a la roseta en `(-0.796655, 0.044745, 0.594)`. La distancia cambia de forma exponencial. El ángulo y el campo de visión varían con el tiempo, así que el regreso muestra la cara opuesta del relieve. La posición, la orientación y la velocidad coinciden en los dos extremos del ciclo.

## Código

Un triángulo a pantalla completa y un fragment shader en WebGL 2, en una sola pasada y sin texturas. [dovela.glsl](dovela.glsl) se puede pegar en la pestaña Image de Shadertoy. Usa `iResolution`, `iTime` e `iMouse`. Con `DEBUG_MODE` de 1 a 6 se ven profundidad, normales, radio mínimo, pasos de marcha, oclusión y luz directa. `AA 2` toma cuatro muestras por píxel.

El bloque `#dovela` de [index.html](index.html) incluye el mismo GLSL para poder abrirlo sin servidor. Si editás el shader, actualizá también ese bloque. La resolución se adapta al tiempo entre cuadros y sube al pausar. Si WebGL 2 no está disponible, se reproduce un render de la misma toma con encuadre fijo.
