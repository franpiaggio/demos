# Bandurrias

[Ver el vuelo](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=5) · [El pueblo](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=5#t=16) · [El velero](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=5#t=34) · [A contraluz](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=5#t=47&pause)

[![Lago Lácar desde las rocas del mirador Bandurrias](portada.webp)](https://franpiaggio.github.io/visualizador/demos/bandurrias/)

Desde las rocas de Bandurrias se ve el sol bajo sobre el Lácar. La cámara se eleva sobre el bosque y gira hacia los techos de San Martín de los Andes. Desde ahí baja hasta la estela del velero de [Travesía](../travesia/) y lo acompaña a ras del agua.

## Controles

El plano dura 60 segundos y se repite. Tocá el cielo para pausar o seguir. Arrastrá para mirar alrededor y soltá para volver al recorrido. Tocá el lago para generar ondas, incluso con la cámara en pausa.

Con teclado, la barra espaciadora pausa y R vuelve al principio. Las flechas permiten avanzar o retroceder un segundo durante el vuelo y 1/30 de segundo en pausa. Con Mayús siempre se mueven un segundo. Fin lleva a la última vista del lago antes de que oscurezca.

## Cómo se hizo

[**valle.glsl**](valle.glsl) reconstruye el relieve a partir de una grilla de 96 × 96 alturas. Al abrir la demo, genera una textura en la GPU con el cielo, el terreno, la pendiente y la luz del sol.

[**bandurrias.glsl**](bandurrias.glsl) dibuja cada cuadro. La cámara interpola posición, orientación y distancia focal entre puntos del recorrido. Para los reflejos, el shader calcula la silueta de los cerros, las luces de la costa y las velas. Omite los detalles que las ondas desdibujan. Las casas y los árboles lejanos usan intersecciones simples.

[**index.html**](index.html) compila los dos fragment shaders con WebGL 2 y ajusta la resolución al rendimiento del dispositivo. La escena se genera sin fotografías, modelos ni texturas externas. La portada solo aparece en la galería y en esta guía.

Para correr la demo localmente, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Bandurrias](http://localhost:8000/bandurrias/).

## El lugar

El vuelo se abre en la zona del [Mirador Bandurrias](https://mapcarta.com/es/N2540152305), junto al [segundo mirador](https://mapcarta.com/es/N13532098401). La vista inicial apunta al oeste, hacia el lago y la cordillera, como describe la [guía de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=9). Las posiciones provienen de [© colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright) vía Mapcarta. El vuelo, el pueblo, el peñón, el bosque y las cumbres lejanas son una interpretación artística.

El relieve parte de [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), Terrarium, nivel 12. SRTM terrain data courtesy of the U.S. Geological Survey. [Atribución de los datos](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). La [guía de Lácar](../lacar/#el-perfil-de-los-cerros) explica cómo se preparó la grilla.

Los dos shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).
