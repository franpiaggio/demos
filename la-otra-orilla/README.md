# La otra orilla

[Ver desde el principio](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/) · [La caída](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/#t=9) · [El reflejo](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/#t=17) · [La otra orilla](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/#t=31.72&pause)

[![Una onda de luz rodea un velero en el Lácar](portada.webp)](https://franpiaggio.github.io/visualizador/demos/la-otra-orilla/)

El mismo velero de [Travesía](../travesia/) cruza el lago Lácar al atardecer. Una estrella cae cerca de la proa. Por unos segundos el lago refleja un cielo distinto del que tiene encima.

## Recorrer el plano

El corto dura 42 segundos y se repite. Tocá el agua para crear ondas, o el cielo para pausar y reanudar. Arrastrá para mirar alrededor. Cuando soltás, la cámara vuelve al recorrido. Podés mover el agua incluso en pausa.

Con teclado, la barra espaciadora pausa y R vuelve al principio. Las flechas avanzan o retroceden un segundo durante la reproducción, y 1/30 de segundo en pausa. Con Mayús siempre avanzan o retroceden un segundo.

## Cómo se hizo

[**valle.glsl**](valle.glsl) reconstruye la altura de los cerros a partir de 9.216 muestras, calcula sombras y genera el cielo del atardecer. El navegador guarda esos cálculos en una textura al abrir la demo.

[**orilla.glsl**](orilla.glsl) calcula el plano en cada cuadro. Cuando la estrella toca el lago, el agua sale despedida en arcos y una onda se propaga desde el impacto. La distancia al centro de esa onda determina qué cielo refleja cada punto. Al cruzar el velero, cambia la luz sobre las velas y se enciende la espuma detrás de la popa.

Mientras la cámara sigue el reflejo, la noche alcanza las montañas. Al levantar la vista, el mismo planeta se ve sobre los cerros. Los rayos se cruzan con una esfera y con el plano inclinado de los anillos. Cada uno puede proyectar sombra sobre el otro.

[**index.html**](index.html) prepara WebGL 2, compila los dos fragment shaders y maneja tiempo, cámara y gestos. Al tocar la pantalla, el shader calcula dónde cae el toque en el lago. Se pueden superponer hasta ocho ondas. La portada se usa únicamente en la galería y en este documento.

Para ejecutar la demo localmente, corré `python3 -m http.server 8000` desde la raíz del repositorio y abrí [La otra orilla](http://localhost:8000/la-otra-orilla/).

## Fuentes

El perfil de los cerros usa [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), Terrarium, nivel 12, consultado el 16 de diciembre de 2026. SRTM terrain data courtesy of the U.S. Geological Survey. [Atribución de los datos](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). La escala de la ciudad, los edificios, el bosque y la luz son una interpretación del lugar. La [guía de Lácar](../lacar/#el-perfil-de-los-cerros) explica cómo se preparó la grilla.

Los dos shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).
