# Travesía

[Ver el corto](https://franpiaggio.github.io/visualizador/demos/travesia/) · [Making of](https://franpiaggio.github.io/visualizador/demos/travesia/making-of/) · [Cruce del sol](https://franpiaggio.github.io/visualizador/demos/travesia/#t=6.5) · [La estela](https://franpiaggio.github.io/visualizador/demos/travesia/#t=13) · [La bahía](https://franpiaggio.github.io/visualizador/demos/travesia/#t=22) · [Galería](https://franpiaggio.github.io/visualizador/demos/)

[![Un velero a contraluz en el Lácar](portada.webp)](https://franpiaggio.github.io/visualizador/demos/travesia/)

Un plano secuencia de 28 segundos en el lago Lácar. A un metro y medio del agua, la cámara sigue un velero que se cruza con el sol. El punto de vista pasa por detrás de la popa, sube y se aleja. Recién entonces aparecen las luces de San Martín de los Andes.

Esta es una segunda mirada al paisaje de [Lácar](../lacar/?v=4). Tiene su propio recorrido, iluminación y código. Las dos demos se pueden ejecutar por separado.

## Explorar la toma

Tocá el lago para generar ondas. Tocá el cielo, la costa o el velero para pausar o reanudar. Las ondas siguen avanzando con la cámara detenida. Arrastrá para cambiar el punto de vista, incluso en pausa. Al soltar, la cámara vuelve al recorrido. Con teclado, la barra espaciadora pausa y R vuelve al inicio. Las flechas izquierda y derecha desplazan el tiempo de a un segundo en reproducción y de a 1/30 de segundo en pausa. Mayús y las flechas dan saltos de un segundo en ambos casos.

En el navegador, el encuadre se adapta al tamaño de la ventana. El video usa una relación de aspecto de 2,35 a 1.

## Cómo se hizo

[**valle.glsl**](valle.glsl) reconstruye el relieve a partir de 9.216 alturas integradas en el código. Al abrir la demo, este fragment shader calcula la pendiente, las sombras de las laderas y la ciudad, y un cielo con nubes iluminadas por el sol bajo.

[**lacar.glsl**](lacar.glsl) lanza un rayo por píxel. La mayor y el foque son dos superficies curvas con costuras y refuerzos. La posición del sol respecto de la tela determina cuánto se iluminan a contraluz. Las cuatro gaviotas tienen alas articuladas y alternan el aleteo con el planeo.

El casco, la espuma y las ondas de proa y popa comparten el mismo sistema de coordenadas. La pendiente del agua desvía un segundo rayo que vuelve a recorrer la escena para calcular los reflejos. El movimiento del barco y la estela son aproximaciones visuales.

[**index.html**](index.html) enlaza los dos pases con WebGL 2 y maneja el tiempo y la cámara. La portada solo aparece en la galería y en esta guía. Para correr la demo en tu máquina, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Travesía](http://localhost:8000/travesia/).

## Fuentes

El perfil de los cerros usa [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), Terrarium, nivel 12, consultado el 16 de diciembre de 2026. SRTM terrain data courtesy of the U.S. Geological Survey. [Atribución de los datos](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). La escala de la ciudad, los edificios, el bosque y la luz son una interpretación del lugar. La [guía de Lácar](../lacar/#el-perfil-de-los-cerros) explica cómo se preparó la grilla.

Los dos shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).
