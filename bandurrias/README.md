# Bandurrias

[Ver el vuelo](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2) · [Abrir capas](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2#t=10.2&pause&debug) · [El bosque](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2#t=10.2&pause) · [El pueblo](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2#t=16) · [El velero](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2#t=34) · [A contraluz](https://franpiaggio.github.io/visualizador/demos/bandurrias/?v=7.2#t=47&pause)

[![Lago Lácar desde las rocas del mirador Bandurrias](portada.webp)](https://franpiaggio.github.io/visualizador/demos/bandurrias/)

Desde las rocas de Bandurrias se ve el sol bajo sobre el Lácar. La cámara se eleva sobre el bosque y gira hacia los techos de San Martín de los Andes. Desde ahí baja hasta la estela del velero de [Travesía](../travesia/) y lo acompaña a ras del agua.

## Controles

El plano dura 60 segundos y se repite. Tocá el cielo para pausar o seguir. Arrastrá para mirar alrededor y soltá para volver al recorrido. Tocá el lago para generar ondas, incluso con la cámara en pausa.

Tocá el ícono de capas abajo a la derecha o presioná **D**. Podés pausar el vuelo y arrastrar la barra de tiempo para comparar las capas en el mismo cuadro. **Base** deja el degradado y **Full** recupera la escena completa. Si apagás el lago y lo volvés a prender, se recupera tu selección de oleaje, reflejos y estela. Al cerrar el panel con la cruz o **Esc**, un punto junto al ícono indica si quedan capas apagadas.

Con teclado, la barra espaciadora pausa y R vuelve al principio. Las flechas permiten avanzar o retroceder un segundo durante el vuelo y 1/30 de segundo en pausa. Con Mayús siempre se mueven un segundo. Fin lleva a la última vista del lago antes de que oscurezca.

## Cómo se hizo

[**valle.glsl**](valle.glsl) reconstruye el relieve a partir de una grilla de 96 × 96 alturas. Al abrir la demo, genera una textura en la GPU con el cielo, el terreno, la pendiente, la luz del sol y las copas de los árboles. El bosque ocupa el cuadrante que quedaba libre en esa textura.

[**bandurrias.glsl**](bandurrias.glsl) dibuja cada cuadro. La cámara interpola posición, orientación y distancia focal entre puntos del recorrido. Para los reflejos, el shader calcula la silueta de los cerros, las luces de la costa y las velas. Omite los detalles que las ondas desdibujan. La costa combina techos a dos aguas con copas de distintas alturas.

[**index.html**](index.html) compila los shaders con WebGL 2 y ajusta la resolución al rendimiento del dispositivo. Incluye un último pase de suavizado que filtra los bordes de alto contraste. Se puede desactivar en el panel de capas. La escena se genera sin fotografías, modelos ni texturas externas. La portada solo aparece en la galería y en esta guía.

### Cómo cambia el bosque con la distancia

Junto al mirador el shader calcula el tronco, las ramas y los grupos de hojas de cada árbol. También revisa las celdas vecinas para dibujar las ramas que cruzan los límites de la grilla. Para la ladera usa las mismas semillas y posiciones de la grilla para generar un relieve de copas. Los canales de esa textura guardan la altura sobre el suelo, la orientación hacia el sol, la exposición de la copa y la variación de color.

Las dos representaciones se superponen. El relieve empieza a ganar volumen a 60 m, mientras que los árboles cercanos se retiran a distancias ligeramente distintas. Así se evita una línea recta que avance con la cámara. En el fondo, las copas se funden con el color de la ladera y la bruma hasta aproximadamente 2,5 km.

En el mirador, el shader ajusta el punto donde cada rayo toca la roca y filtra las vetas más finas que un píxel. Para calcular la altura del suelo, interpola cuatro muestras en coma flotante. Así evita los escalones que aparecen cuando la GPU redondea cada canal por separado.

Para reducir el parpadeo durante el vuelo, el shader toma muestras en planos fijos sobre las laderas. A medida que las ramas se vuelven más chicas que un píxel, atenúa el contraste de sus detalles.

Para correr la demo localmente, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Bandurrias](http://localhost:8000/bandurrias/).

## El lugar

El vuelo se abre en la zona del [Mirador Bandurrias](https://mapcarta.com/es/N2540152305), junto al [segundo mirador](https://mapcarta.com/es/N13532098401). La vista inicial apunta al oeste, hacia el lago y la cordillera, como describe la [guía de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=9). Las posiciones provienen de [© colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright) vía Mapcarta. El vuelo, el pueblo, el peñón, el bosque y las cumbres lejanas son una interpretación artística.

El relieve parte de [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), Terrarium, nivel 12. SRTM terrain data courtesy of the U.S. Geological Survey. [Atribución de los datos](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). La [guía de Lácar](../lacar/#el-perfil-de-los-cerros) explica cómo se preparó la grilla.

Los dos shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).
