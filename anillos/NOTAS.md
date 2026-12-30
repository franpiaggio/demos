# Anillos

[Explorar los once mundos](https://franpiaggio.github.io/demos/anillos/) · [Recorrido sin controles](https://franpiaggio.github.io/demos/anillos/?cine=1) · [Ver motor y FPS](https://franpiaggio.github.io/demos/anillos/?stats=1)

[![Géminis](stills/cover.jpg)](https://franpiaggio.github.io/demos/anillos/#geminis)

El recorrido cambia de mundo cada nueve segundos. Para ver el efecto de la cámara, pausá en Géminis y arrastrá de un lado al otro. Fijate cómo el anillo del planeta más cercano pasa por delante del otro.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Tomar la cámara y quedarse en la escena |
| Pellizcar, rueda, + o − | Cambiar el zoom |
| Doble toque, doble clic o R | Centrar la cámara y recuperar el movimiento de la toma |
| Miniaturas o flechas izquierda y derecha | Elegir un mundo |
| Espacio | Pausar o reanudar la animación. La cámara sigue disponible |
| T | Activar o desactivar el recorrido automático |
| F | Pantalla completa si el navegador la admite |
| Toque en el fondo | Mostrar u ocultar los controles |
| H | Alternar entre controles automáticos y ocultos |
| I | Mostrar el motor, la resolución del dibujo y los FPS |
| C | Copiar el enlace con la cámara, el tiempo y el estado de pausa |
| S | Guardar el fotograma en PNG sin interfaz |

## Escenas

| Mundo | Vista |
| --- | --- |
| [Géminis](https://franpiaggio.github.io/demos/anillos/#geminis) | Dos gigantes con anillos en planos distintos |
| [Calipso](https://franpiaggio.github.io/demos/anillos/#calipso) | Una tormenta turquesa entre dos lunas |
| [Umbra](https://franpiaggio.github.io/demos/anillos/#umbra) | Ciudades nocturnas y estaciones en órbita |
| [Talasa](https://franpiaggio.github.io/demos/anillos/#talasa) | Océanos y ciclones |
| [Ocaso](https://franpiaggio.github.io/demos/anillos/#ocaso) | El sol sobre el borde de la atmósfera |
| [Fractura](https://franpiaggio.github.io/demos/anillos/#fractura) | Grietas luminosas y chorros de hielo |
| [Ígnea](https://franpiaggio.github.io/demos/anillos/#ignea) | Una corteza atravesada por lava |
| [Siroco](https://franpiaggio.github.io/demos/anillos/#siroco) | Vuelo bajo sobre una tormenta de polvo |
| [Boreal](https://franpiaggio.github.io/demos/anillos/#boreal) | Aurora polar desde arriba |
| [Selene](https://franpiaggio.github.io/demos/anillos/#selene) | Un gigante verde desde la superficie de su luna |
| [Mirador](https://franpiaggio.github.io/demos/anillos/#mirador) | Atardecer y reflejos en un lago de montaña |

## Cómo se dibuja

Cada mundo tiene su propio fragment shader. El visor usa WGSL en WebGPU y GLSL ES en WebGL 2. Los anillos, las nubes, las estrellas y el relieve se calculan en el shader sin modelos, fotografías ni texturas de entrada. Las imágenes de `stills/` son capturas para las miniaturas, la portada, la carga inicial y la galería que aparece si no hay ningún motor disponible.

Los dos motores reciben ocho valores de 32 bits por cuadro. El primer vector contiene el ancho, el alto de referencia, el tiempo de la escena y la compensación vertical. El segundo lleva el giro, la inclinación, el zoom logarítmico y el tiempo de la trayectoria de cámara. Al arrastrar se detiene el reloj de la trayectoria. El resto de la escena sigue animado hasta que se pausa.

Cada toma limita el movimiento según su composición. Mirador desplaza las capas del paisaje a distintas velocidades para crear paralaje. La resolución se adapta al tamaño de la pantalla y al rendimiento.

La [guía para construir escenas](WORKFLOW.md) y el paso a paso [de una esfera a un gigante gaseoso](docs/calipso.md) explican el método. [Calipso](../calipso/) permite comparar esas etapas en vivo.

## Desarrollo

Para probar en local, serví el directorio por HTTP en localhost. Los archivos WGSL están incluidos. Con `?motor=webgl&stats=1` se puede probar el motor alternativo.

Después de editar los GLSL, ejecutá `node compile.mjs` con Naga en el PATH. Para reproducir esta versión se usó `naga-wasi-cli@0.1.0`. También se puede indicar la ruta al ejecutable con la variable de entorno `NAGA`.
