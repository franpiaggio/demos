# Umbral en vivo

[Reproducir](https://franpiaggio.github.io/demos/umbral/live/) · [Ver las 15 escenas](../shadertoy/NOTAS.md#escenas) · [Volver a Umbral](../)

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
