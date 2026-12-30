# Dune

[Ver el corto](https://franpiaggio.github.io/visualizador/demos/dune/) · [Versión con un fragment shader y Three.js](https://franpiaggio.github.io/visualizador/demos/dune/three/) · [Código GLSL](three/dune.frag)

¿Qué hace que una nave parezca enorme en medio del espacio vacío? Primero se ven unos puntos que salen de una abertura en sombra. Al seguirlos, la cámara revela que eran transportes enteros. Unos segundos después, ya en el desierto, algo muchísimo más grande asoma detrás de ellos.

[![La flota sobre las dunas](portada.webp)](https://franpiaggio.github.io/visualizador/demos/dune/#desierto)

## Recorrer el plano

Tocá o presioná la barra espaciadora para pausar. Arrastrá sobre la imagen para mirar alrededor. Las flechas mueven un segundo y **R** vuelve al principio.

| Tecla | Tramo |
| --- | --- |
| 1 | [Salida del carguero](https://franpiaggio.github.io/visualizador/demos/dune/#salida) |
| 2 | [Órbita](https://franpiaggio.github.io/visualizador/demos/dune/#orbita) |
| 3 | [Descenso](https://franpiaggio.github.io/visualizador/demos/dune/#descenso) |
| 4 | [Desierto](https://franpiaggio.github.io/visualizador/demos/dune/#desierto) |

## Dentro de la escena

En [index.html](index.html), `model()` genera el casco, las naves y el terreno. Cada fila de `stations` define la distancia longitudinal, el radio y la exposición a la luz. La función `section()` inclina el borde de entrada, redondea la sección y afina la popa.

`matrices()` calcula las posiciones de la cámara y la flota. El material `carrier()` dibuja las irregularidades del metal y las galerías iluminadas. Al final se combinan las luces de la escena a seis resoluciones.

Si el navegador pierde el contexto gráfico o la GPU no sostiene la animación, se reproduce una copia local en video. La cámara libre corresponde a la versión en tiempo real.
