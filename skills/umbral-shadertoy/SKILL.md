---
name: umbral-shadertoy
description: Adaptar, comparar o modificar escenas de Umbral entre el montaje WebGL 2 de Demos y los fragment shaders independientes de la galería para Shadertoy.
---

# De una toma de Umbral a un shader independiente

Proyecto de [Francisco Piaggio](https://github.com/franpiaggio) · [Índice de escenas](../../umbral/shadertoy/NOTAS.md#escenas)

## Encontrar el programa correcto

1. Identificar la escena por su nombre y consultar el índice. El número de ficha sigue el recorrido. El número de `scene` es interno. Por ejemplo, Horizonte es la ficha 15 y el bloque `scene0`.
2. Usar [`umbral/live/index.html`](../../umbral/live/index.html) para trabajar con gestos, montaje, brillo o encuadre. Para la galería y el editor de Shadertoy, usar el `.glsl` de [`umbral/shadertoy/`](../../umbral/shadertoy/).
3. Buscar `mainImage` y seguir las funciones que controlan el efecto pedido. En [Horizonte](../../umbral/shadertoy/15-horizonte.glsl), `cameraTime()` controla el recorrido y `orbit()` calcula la curvatura de los rayos. Para ralentizar la cámara sin deformar la imagen, cambiar el reloj de cámara y conservar el integrador.

## Adaptar una toma

- Conservar la firma `mainImage(out vec4 fragColor, in vec2 fragCoord)`. El entorno aporta `iResolution` e `iTime`. Dejar el encabezado GLSL y `main()` en el reproductor.
- Revisar cada uso de `iGesture`. Para una toma autónoma, fijar la posición de reposo o animar el gesto. Evitar depender de controles exclusivos del montaje.
- Comprobar qué ocurre después del sexto segundo. Para un recorrido acotado, usar la ida y vuelta de Horizonte. Para un avance continuo, comparar con `motionTime()` de [Arrecife](../../umbral/shadertoy/01-arrecife.glsl).
- Al comparar color o contraste, tener en cuenta que `down` y `finish` solo se aplican al montaje. Mantener la galería en una pasada, sin canales externos.

## Comprobar el resultado

Servir la raíz por HTTP. Animar la ficha, dejarla pasar por el final de la toma, detenerla y abrir otra. Comparar el código visible con el archivo modificado. Si se tocó el montaje, revisar el corte anterior y el siguiente, el arrastre en pausa y el encuadre vertical. Indicar qué versiones se probaron.
