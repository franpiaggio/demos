# Umbral

[Ver en vivo](https://franpiaggio.github.io/visualizador/demos/umbral/) · [Explorar escena por escena](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/) · [Volver a Demos](../)

Quince shaders conectan un arrecife luminoso con un agujero negro. En cada escena el mismo gesto modifica algo distinto, desde el encuadre hasta el mecanismo de un templo.

[<img src="shadertoy/previews/02-santuario.jpg" alt="Santuario" width="32%">](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#02-santuario) [<img src="shadertoy/previews/06-orbita.jpg" alt="Órbita" width="32%">](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#06-orbita) [<img src="shadertoy/previews/14-glaciar.jpg" alt="Glaciar" width="32%">](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#14-glaciar)

## Elegí una versión

- **[En vivo](index.html)** reproduce las 15 escenas con WebGL 2 en un bucle silencioso de 90 segundos nominales. Tocá para pausar y arrastrá para cambiar el encuadre o la forma. También funciona con la imagen en pausa.
- **[Galería para Shadertoy](shadertoy/)** permite animar una escena a la vez, leer el código y copiarlo. Cada archivo funciona por su cuenta y tiene su propia animación.
- **[Primera edición en video](https://franpiaggio.github.io/visualizador/umbral/)** conserva el montaje original de un minuto con sonido. Es anterior a la secuencia interactiva de 15 escenas. Tocá el botón de reproducción para empezar.

## Dónde tocar el código

Para cambiar una escena en la galería, editá su archivo `.glsl` en [`shadertoy/`](shadertoy/). Para cambiar el montaje interactivo, buscá el bloque correspondiente en [`index.html`](index.html). La [tabla de escenas](shadertoy/#escenas) vincula cada archivo con su bloque. Son dos adaptaciones y los cambios se aplican por separado.

## Controles

La pieza completa está en [`index.html`](index.html). El navegador dibuja la secuencia en WebGL 2 sin descargar videos, texturas ni audio. Si WebGL 2 falla, el botón de reproducción lleva a la primera edición en video.

| Gesto o tecla | Acción |
| --- | --- |
| Toque, clic o `Espacio` | Pausar o reanudar. |
| Arrastrar y soltar | Explorar la escena y volver suavemente a su posición inicial. También funciona en pausa. |
| `←` y `→` | Recorrer las 15 escenas en ambos sentidos. |
| `1` a `9` y `0` | Saltar a las escenas 1 a 9 y a la décima, respectivamente. |

Probá pausar **Arrecife** con `Espacio`, mover el encuadre y seguir con `→` hasta **Santuario**. Ahí el gesto cambia el mecanismo del centro.

## Cómo se construye un cuadro

1. **Elegir la toma.** `paint()` consulta `order` cada seis segundos. Los identificadores siguen el orden de desarrollo. Arrecife abre con `scene10` y Horizonte cierra con `scene0`.
2. **Dibujar la escena.** `prepare()` compila el bloque GLSL con un encabezado y un punto de entrada comunes. `render()` pasa el tiempo local, la resolución y el gesto, y ajusta el encuadre vertical. Un shader de vértices genera el triángulo que cubre la pantalla.
3. **Mezclar dos tomas.** Cerca del corte, el reproductor dibuja ambas imágenes en texturas separadas. `down` aísla las luces y `finish` combina las tomas, difunde los reflejos y agrega grano.
4. **Ajustar el costo.** `frame()` mide el intervalo entre cuadros, ajusta la resolución interna y adelanta la compilación de la escena siguiente. En equipos lentos el recorrido puede durar más de 90 segundos.

Para reordenar la secuencia, modificá `order`. Los ajustes de brillo, difusión, lente y carga se indexan por el número de `scene`. Conservá esos índices al mover una toma.

## Probar en local

Ejecutá `python3 -m http.server 8000` en esta carpeta. Abrí [la secuencia](http://localhost:8000/) o [la galería](http://localhost:8000/shadertoy/). La primera edición en video está alojada por separado y requiere conexión.
