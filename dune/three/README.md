# Dune · Un fragment shader

[Ver en vivo](https://franpiaggio.github.io/visualizador/demos/dune/three/) · [Making of](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/) · [Abrir el GLSL](dune.frag) · [Versión original](../)

La cámara, las 14 naves, el carguero, el planeta, el gusano, las dunas y la ciudad se calculan en [dune.frag](dune.frag). Cada píxel lanza un rayo, busca la superficie visible y combina el material, la luz y la atmósfera. El perfil hueco del carguero se recorre por distancia. En el gusano, el shader calcula la posición sobre un arco elíptico y repite las placas a lo largo de ese arco.

[Three.js r180](vendor/LICENSE) hace una llamada de dibujo por fotograma. El [vertex shader](renderer.js) usa los tres valores de `gl_VertexID` para cubrir la pantalla. La escena usa un único fragment shader, sin mallas de objetos, imágenes, texturas, pases intermedios ni video de respaldo.

| Entrada del shader | Valor |
| --- | --- |
| `uResolution` | Ancho y alto del framebuffer en píxeles |
| `uTime` | Segundos desde el inicio del plano |
| `uLook` | Desplazamiento de la mirada. Usá `vec2(0.)` para la cámara original |

## Controles

Tocá para pausar o reanudar. Arrastrá para mirar alrededor. Las flechas saltan un segundo, las teclas 1 a 4 eligen una escena y R vuelve al inicio.

## En local

En la raíz del repo, ejecutá `python3 -m http.server 8000` y abrí [Dune](http://localhost:8000/dune/three/). Se necesita WebGL 2. La biblioteca se sirve desde la misma carpeta y el reproductor ajusta la resolución al rendimiento del equipo.
