# Di-Octo

[<img src="cover.jpg" alt="Treinta y seis brazos curvos de acero se pliegan en el patio de una torre de hormigón" width="100%">](https://franpiaggio.github.io/visualizador/di-octo/)

[Recorrido](https://franpiaggio.github.io/visualizador/di-octo/) · [Vista oblicua en pausa](https://franpiaggio.github.io/visualizador/di-octo/?vista=foto&pausa=1) · [Frente](https://franpiaggio.github.io/visualizador/di-octo/?vista=frente) · [Perfil](https://franpiaggio.github.io/visualizador/di-octo/?vista=perfil) · [Capas y GLSL](https://franpiaggio.github.io/visualizador/di-octo/?making=1)

Estudio independiente de **Di-Octo** (2015), obra cinética de **Anthony Howe**. La versión de Hormigón amplía la escultura hasta la escala de un edificio. El patio, la pasarela y las figuras son parte de esta puesta en escena.

## Mirar el giro

De frente, las puntas de acero casi se tocan en el centro. Un cuarto de vuelta después, el centro se abre. Desde el perfil se ve cómo una rama sale hacia el espectador mientras su opuesta se aleja. Las dos pertenecen al mismo eje.

Tocá la pantalla o mové el mouse para ver la barra. Arrastrá para orbitar y usá dos dedos o la rueda para cambiar el zoom. Elegí **Recorrido** para volver a la cámara automática. El parlante habilita el sonido de viento generado en el navegador. El botón de código muestra las capas y desplaza fragmentos del GLSL que está dibujando la imagen.

| Tecla | Acción |
| --- | --- |
| Espacio | Pausar o reanudar |
| 1 a 4 | Recorrido, foto, frente y perfil |
| Flechas izquierda y derecha | Retroceder o avanzar un cuarto de segundo |
| M | Mostrar u ocultar las capas |

## Reconstrucción

El radio del aro vale una unidad. Hay 18 ejes tangentes cada 20°, dos brazos separados por 180° por eje y 16 copas por brazo. Los 18 pivotes reciben la misma fase. Al cabo de media vuelta los brazos opuestos intercambian posiciones y se repite la silueta.

El fleje es un arco de 2,18 radianes con radio 0,499. Su ancho, el paso y los radios de las copas disminuyen hacia la punta. Los casquetes se unen por el borde exterior. Cada rama conserva su forma durante toda la vuelta. La escala, la curva, las posiciones, la inclinación de las copas, el pedestal y los herrajes se estimaron a partir de imágenes. El resultado es un estudio visual, sin planos de taller ni simulación de cargas o de rodamientos.

La comparación de las puntas entre los segundos 35 y 39 de la filmación larga dio cerca de 0,48 rad/s en ese tramo. En la toma frontal del video corto se observa que la velocidad disminuye con la brisa. El recorrido usa una curva periódica de velocidad con cuatro vueltas en 40 segundos. Cada repetición vuelve al mismo punto de cámara y del mecanismo. La orientación del viento y el brillo del metal se interpretan para este patio.

## Implementación

Un único HTML contiene los programas GLSL y el visor WebGL 2. El vertex shader construye la escultura con superficies paramétricas e instancias. El fragment shader calcula el metal, las sombras y los reflejos aproximados. Otro programa genera la arquitectura por intersecciones de rayos con planos, prismas y cilindros. Una pasada final compone el resplandor y el color. Se generan los buffers de imagen y profundidad en tiempo real. No se descargan modelos, texturas, librerías ni audio.

Para verificar las separaciones, ejecutá `python3 comprobar.py` en esta carpeta. Usa la biblioteca estándar de Python y lee los parámetros de `index.html`. Calcula cotas geométricas para el giro completo entre copas, entre flejes vecinos y frente al pedestal y los tramos interiores del aro. Las uniones locales, los rodamientos y las soldaduras quedan fuera de la prueba.

## Referencias

- [Anthony Howe, Di-Octo, 2015](https://www.youtube.com/watch?v=UvgyHLAxgDc). La descripción del artista da 7,8 m de altura, 3 m de ancho y 1,4 m de profundidad para la pieza original de acero inoxidable.
- [Galería de Howe](https://www.howeart.net/diocto-and-sculptor-2015) y [filmación larga, desde el segundo 35](https://www.youtube.com/watch?v=YPkw0bDygVA&t=35s). Perfil, sentido y velocidad de giro.
- [Secuencia frontal publicada por Colossal](https://www.thisiscolossal.com/2016/01/hypnotic-new-kinetic-sculptures-by-anthony-howe/). Se usaron sus fotogramas para contrastar las posiciones. El ritmo de la animación publicada difiere de la filmación.
- [Show Canada](https://show-canada.com/project/di-octo-kinetic-sculpture/) y [DL Heritage](https://dlheritage.com/en/project/di-octo-ii/). El fabricante y el equipo de conservación documentan la segunda versión de Montreal, de 2017. Sirvieron para contrastar el recuento de 36 ramas con 16 copas y estudiar los detalles de montaje y el movimiento simultáneo.
- [Entrevista con Anthony Howe, The Confluence Archive](https://cnam.com/confluencearchive/anthony-howe-full-interview/). Al minuto 39:29 el artista describe cómo enlaza los rodamientos en sus esculturas.
