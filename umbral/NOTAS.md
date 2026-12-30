# Umbral

[Ver en vivo](https://franpiaggio.github.io/demos/umbral/live/) · [Explorar escena por escena](https://franpiaggio.github.io/demos/umbral/shadertoy/) · [Ver el video con sonido](https://franpiaggio.github.io/demos/umbral/) · [Volver a Demos](../)

El primer plano es un arrecife. La cámara avanza entre organismos luminosos, atraviesa un templo y sale al espacio. En la escena final, la luz se curva alrededor de un agujero negro. Cada una tiene su propio programa en GLSL que calcula el color de cada píxel.

[<img src="shadertoy/previews/02-santuario.jpg" alt="Santuario" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#02-santuario) [<img src="shadertoy/previews/06-orbita.jpg" alt="Órbita" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#06-orbita) [<img src="shadertoy/previews/14-glaciar.jpg" alt="Glaciar" width="32%">](https://franpiaggio.github.io/demos/umbral/shadertoy/#14-glaciar)

## Elegí una versión

- **[En vivo](live/)** reproduce las 15 escenas con WebGL 2 en un bucle silencioso de 90 segundos nominales. Tocá para pausar y arrastrá para cambiar el encuadre o la forma. También funciona con la imagen en pausa.
- **[Galería para Shadertoy](shadertoy/)** permite animar una escena a la vez, leer el código y copiarlo. Cada archivo funciona por su cuenta y tiene su propia animación.
- **[Primera edición en video](https://franpiaggio.github.io/demos/umbral/)** conserva el montaje original de un minuto con sonido. Es anterior a la secuencia interactiva de 15 escenas. Tocá el botón de reproducción para empezar.

## Dónde tocar el código

Para cambiar una escena en la galería, editá su archivo `.glsl` en [`shadertoy/`](shadertoy/). Para cambiar el montaje interactivo, buscá el bloque correspondiente en [`live/index.html`](live/index.html). La [tabla de escenas](shadertoy/NOTAS.md#escenas) vincula cada archivo con su bloque. Son dos adaptaciones y los cambios se aplican por separado.

El [reproductor de video](index.html) usa la [lista HLS](umbral.m3u8), la [portada](poster.jpg) y los [segmentos de video](video/). Los medios de esta carpeta se usan solo para la primera edición.
