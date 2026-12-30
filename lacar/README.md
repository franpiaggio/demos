# Lácar

[Ver la demo](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4) · [Hostería](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4#t=7.5) · [Velero](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4#t=12.5) · [Bahía](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4#t=21) · [Galería](https://franpiaggio.github.io/visualizador/demos/)

[![El perfil de los cerros al atardecer, entre los techos de la costanera](portada.webp)](https://franpiaggio.github.io/visualizador/demos/lacar/?v=4)

Un vuelo de 24 segundos sobre San Martín de los Andes al atardecer. La cámara baja entre los techos, pasa frente a una hostería de madera y sale al lago. Desde la proa de un velero se alcanza a ver el muelle, y al tomar altura aparece la curva de la bahía.

La costa, la forma del muelle y la arquitectura se inspiran en mapas y fotos de San Martín de los Andes. El perfil de los cerros se basa en datos de elevación. Las calles, las casas y la vegetación son una interpretación libre. El visor genera toda la escena con dos fragment shaders en WebGL 2. La imagen de portada se usa en la galería y en esta guía.

## Explorar

Tocá o hacé clic para pausar. Arrastrá en cualquier dirección para mover la cámara alrededor del punto de interés, incluso en pausa. Cuando soltás, la cámara vuelve al recorrido. Probalo frente a los balcones o cuando el velero pasa por debajo de la cámara.

La barra espaciadora pausa y R vuelve al inicio. Las flechas izquierda y derecha avanzan o retroceden un segundo durante el vuelo y 1/30 de segundo en pausa. Con Mayús y las flechas podés saltar un segundo en pausa.

## El perfil de los cerros

El relieve parte de una grilla de 96 × 96 alturas, con mayor densidad de muestras alrededor de la bahía. Para armarla tomé datos de elevación SRTM cerca de la costanera (40,1632° S, 71,35725° O), roté los ejes 23° para alinearlos con el valle y ajusté el nivel del agua. Suavicé la transición entre la orilla modelada y el terreno medido. La escala y la orientación son aproximadas.

El primer shader lee tres alturas de 10 bits por entero y aplica interpolación bicúbica. La pendiente y la luz determinan dónde aparecen bosque, claros y roca. Las copas, los afloramientos y la bruma se calculan en coordenadas del mundo. El visor no necesita descargar mapas ni fotos.

Para verificar el perfil comparé el ángulo de elevación del horizonte del terreno con la grilla original de referencia en 720 direcciones desde el comienzo del vuelo. La diferencia absoluta media fue de 0,11°. Esa medición describe cuánto conserva el shader del perfil de entrada. Las casas y los árboles del pueblo quedan fuera de la comparación.

## Cómo funciona

[**valle.glsl**](valle.glsl) reconstruye las laderas, la luz sobre las laderas, el cielo y un mapa de sombras de la ciudad. Estos datos quedan en una textura generada en la GPU al abrir la demo.

[**lacar.glsl**](lacar.glsl) lanza un rayo por píxel desde la posición actual de la cámara. Recorre las manzanas en orden de distancia y busca la intersección más cercana con los árboles, las casas y sus detalles. En la costa comprueba también los bancos, los faroles, las piedras, el muelle y los barcos. Cuando el rayo llega al agua, la pendiente de las olas desvía un segundo rayo hacia la misma escena para calcular el reflejo. Los interiores iluminados se simulan en los vidrios.

[**index.html**](index.html) conecta los dos pases y gestiona los controles. Ajusta la resolución durante el vuelo y la aumenta al pausar. Para correrlo localmente, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Lácar](http://localhost:8000/lacar/).

Los dos archivos GLSL incluyen el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).

## Referencias del paisaje

- [Mapzen Terrain Tiles en AWS Open Data](https://registry.opendata.aws/terrain-tiles/), consultado el 16 de diciembre de 2026. Terrarium, nivel 12. [Fuentes de datos](https://github.com/tilezen/joerd/blob/master/docs/data-sources.md) y [atribución](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). SRTM terrain data courtesy of the U.S. Geological Survey.
- [Vista de la bahía desde la ladera](https://www.civitatis.com/f/argentina/villa-la-angostura/galeria/vista-area-de-san-martin-andes.jpg) y [cerros a contraluz desde el lago](https://www.interpatagonia.com/plantillas/grandes/33628-14Gr.jpg).
- [Mirador Arrayán, Municipalidad de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=7) y [vista de la ciudad](https://sanmartindelosandes.gob.ar/wp-content/uploads/2025/09/foto-home-scaled.jpg).
- [Planos del concurso de la costanera del lago Lácar, páginas 24 y 25](https://concursocostaneralagolacar.canqn.org.ar/wp-content/uploads/2021/05/Bases-y-Condiciones_Concurso_Costanera_Lago_Lacar.pdf#page=24) y [plano del centro, página 2](https://www.alamosdelosandes.com.ar/assets/planos/alamosdelosandes-presentacion.pdf#page=2).
- [Patrimonio arquitectónico, repositorio de la Universidad Nacional del Comahue](https://rdi.uncoma.edu.ar/bitstream/handle/uncomaid/18691/patrimonio%20arquitect%C3%B3nico%20final%2010-08.pdf?isAllowed=y&sequence=1#page=40).
