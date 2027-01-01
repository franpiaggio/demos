# Dovela · Zoom infinito

Una cresta cruza el cuadro en diagonal. Sobre el borde asoma una roseta diminuta. A medida que la cámara avanza, la roseta se convierte en otra pared de pliegues y aparece una nueva cresta.

## Controles

- Tocá la imagen o apretá espacio para pausar y seguir.
- Mantené presionado para detener la toma un momento.
- Arrastrá para orbitar, incluso en pausa. Al soltar, la cámara vuelve sola.
- Las flechas izquierda y derecha recorren la animación de a medio segundo.

Podés [ver el recorrido a mitad de velocidad](https://franpiaggio.github.io/demos/fractales/?v=4&ritmo=0.5), [explorar la cresta en pausa](https://franpiaggio.github.io/demos/fractales/?v=4&pausa#0) o [ver el video](https://franpiaggio.github.io/demos/fractales/?v=4&video). Si activaste la reducción de movimiento, empieza en pausa.

## Geometría

Para cada punto `c` del espacio, el shader itera la [potencia esférica de White y Nylander](https://mathworld.wolfram.com/Mandelbulb.html). En cada paso eleva el radio a la octava potencia, multiplica los dos ángulos por ocho y vuelve a sumar `c`. La función `eight` aplica tres veces la fórmula del ángulo doble.

El trazado usa un estimador de distancia y hasta 13 iteraciones por muestra. Cerca del eje polar, un cambio muy chico de posición puede cambiar mucho el azimut. Ahí se acortan los pasos del rayo. El radio mínimo de la órbita da el color del mineral. La luz rasante y la oclusión a tres escalas separan las crestas del fondo.

## Zoom

La cámara apunta un poco al costado del punto de fuga. La distancia a ese punto se reduce a la mitad cada 1,6 segundos. El giro y el desplazamiento lateral permiten ver cómo las crestas de adelante tapan y descubren las del fondo.

Para sostener el viaje, el shader encastra copias del Mandelbulb de potencia 8 en dos rincones distintos. Alterna entre el hombro y la corona. Cada copia mide 1/32 de la anterior. La función `map` elige la escala que corresponde a cada punto del rayo y compara las distancias de los dos niveles vecinos antes de calcular la iluminación.

En 16 segundos el aumento llega a 1024×. Al pasar dos niveles, vuelven a coincidir la geometría, la orientación y la luz. El shader aprovecha esa coincidencia para trabajar siempre con números de tamaño similar. El avance sigue a la misma velocidad en el empalme.

## Código

Un triángulo a pantalla completa y un fragment shader en WebGL 2, en una sola pasada y sin texturas. [dovela.glsl](dovela.glsl) se puede pegar en la pestaña Image de Shadertoy. Usa `iResolution`, `iTime` e `iMouse`. Con `DEBUG_MODE` de 1 a 6 se ven profundidad, normales, radio mínimo, pasos de marcha, oclusión y luz directa. `AA 2` toma cuatro muestras por píxel.

El bloque `#dovela` de [index.html](index.html) incluye el mismo GLSL para poder abrirlo sin servidor. Si editás el shader, actualizá también ese bloque. La resolución se adapta al tiempo entre cuadros y sube al pausar. Si WebGL 2 no está disponible, se reproduce un video del recorrido automático. En ese modo se puede pausar, pero la cámara queda en el ángulo grabado.
