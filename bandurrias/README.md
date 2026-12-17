# Bandurrias

[Ver el vuelo](https://franpiaggio.github.io/visualizador/demos/bandurrias/) · [Otoño](https://franpiaggio.github.io/visualizador/demos/bandurrias/#t=16) · [Nevada](https://franpiaggio.github.io/visualizador/demos/bandurrias/#t=32) · [Primavera](https://franpiaggio.github.io/visualizador/demos/bandurrias/#t=44) · [La bahía](https://franpiaggio.github.io/visualizador/demos/bandurrias/#t=46.6) · [Desde la roca](https://franpiaggio.github.io/visualizador/demos/bandurrias/#t=66.12&pause)

[![Hojas sobre las rocas del mirador, con el Lácar al fondo](portada.webp)](https://franpiaggio.github.io/visualizador/demos/bandurrias/)

A fines del verano, una hoja cruza frente al velero de [Travesía](../travesia/). La cámara sigue su vuelo a ras del Lácar. El bosque se tiñe de cobre y la nieve cubre las copas durante el ascenso. En primavera vuelan hojas tiernas, todavía plegadas sobre la nervadura central. El viento gira y por unos segundos se ven los techos de San Martín de los Andes junto a la bahía. Al pasar la roca, el viento se lleva las hojas y deja el lago a la vista.

## Controles

El plano dura 80 segundos y se repite. Tocá el cielo para pausar o seguir. Arrastrá para mirar alrededor y soltá para volver al recorrido. Tocá el lago para generar ondas, incluso con la cámara en pausa.

Con teclado, la barra espaciadora pausa y R vuelve al principio. Las flechas permiten avanzar o retroceder un segundo durante el vuelo y 1/30 de segundo en pausa. Con Mayús siempre se mueven un segundo. Fin lleva a la última vista del lago antes de que oscurezca.

## Cómo se hizo

[**valle.glsl**](valle.glsl) reconstruye el relieve a partir de una grilla de 96 × 96 alturas. Al abrir la demo, genera una textura en la GPU con el cielo, el terreno, la pendiente y la luz del sol.

[**bandurrias.glsl**](bandurrias.glsl) dibuja cada cuadro. La cámara interpola posición, orientación y distancia focal entre puntos del recorrido. Cada hoja tiene una superficie curva, un borde dentado y nervaduras que dejan pasar la luz. El viento hace girar cada una a un ritmo distinto. Los mismos árboles cambian de color, acumulan nieve y recuperan el verde.

[**index.html**](index.html) compila los dos fragment shaders con WebGL 2 y ajusta la resolución al rendimiento del dispositivo. La escena se genera sin fotografías, modelos ni texturas externas. La portada solo aparece en la galería y en esta guía.

Para correr la demo localmente, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Bandurrias](http://localhost:8000/bandurrias/).

## El lugar

La cámara pasa por las coordenadas del [Mirador Bandurrias](https://mapcarta.com/es/N2540152305) y gira hacia un [segundo mirador](https://mapcarta.com/es/N13532098401) unos 200 m al noroeste. La toma final mira hacia el oeste, hacia el lago y la cordillera, como describe la [guía de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=9). Las posiciones provienen de [© colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright) vía Mapcarta. El vuelo, el pueblo, el peñón, el bosque y las cumbres lejanas son una interpretación artística.

El relieve parte de [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), Terrarium, nivel 12. SRTM terrain data courtesy of the U.S. Geological Survey. [Atribución de los datos](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). La [guía de Lácar](../lacar/#el-perfil-de-los-cerros) explica cómo se preparó la grilla.

Los dos shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).
