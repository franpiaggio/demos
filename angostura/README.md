# Quetrihué · Villa La Angostura

[Ver el vuelo](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3) · [Las dos bahías](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=14.5&pause) · [Abrir las capas](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=17&pause&debug) · [Seguir al velero](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=32)

[![Vista aérea del istmo de Quetrihué entre Bahía Brava y Bahía Mansa](portada.webp)](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3)

En [Bandurrias](../bandurrias/) el vuelo se orientaba por los techos de San Martín de los Andes. Acá la referencia es la estrecha franja de bosque que le dio nombre a Villa La Angostura. El giro deja ver las dos orillas del mismo lago sin entrar al centro.

## Un minuto sobre el Nahuel Huapi

| Tiempo | Qué se ve |
| --- | --- |
| [0–9 s](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=0) | El mirador Bahía Mansa, las rocas y el bosque de la península de Quetrihué. |
| [9–21 s](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=9) | La cámara gana altura. El muelle largo de Bahía Brava queda a la izquierda. El muelle Modesta Victoria entra por la derecha, sobre Bahía Mansa. La isla Fray Menéndez aparece detrás. |
| [21–32 s](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=21) | El giro hacia el este deja entrever El Messidor, entre los árboles de la ladera. La cámara baja sobre los amarres. |
| [32–60 s](https://franpiaggio.github.io/visualizador/demos/angostura/?v=3#t=32) | El velero sale hacia el sudeste. La cámara alcanza su estela, baja a menos de dos metros del agua y lo acompaña de costado. |

![Mapa con la trayectoria de la cámara en rojo y el rumbo del velero en amarillo](recorrido.webp)

El [trazado en GeoJSON](vuelo.geojson) guarda la posición cada medio segundo. La cámara recorre unos 738 m en planta y alcanza unos 298 m sobre el lago. El turquesa marca las zonas de menor profundidad estimada. El vuelo y la navegación son ficticios.

## Para explorar

- Tocá el agua para hacer ondas. Tocá el cielo para pausar o seguir. Arrastrá para mirar alrededor.
- El botón de abajo a la derecha o la tecla **D** abren las 20 capas y la barra de tiempo. **Base** deja el degradado y **Full** recupera la escena completa.
- Con las flechas podés avanzar o retroceder. **R** reinicia el vuelo. **Esc** cierra las capas.

## Cómo se dibuja

[La página](index.html) usa WebGL 2. [El primer fragment shader](nahuel.glsl) genera al iniciar un atlas con elevación, iluminación, copas de árboles y cielo. [El segundo](quetrihue.glsl) calcula el vuelo, la visibilidad del terreno, los muelles, las aves, las velas, las olas y la luz de cada píxel. Una pasada final opcional suaviza los bordes. El navegador ajusta la resolución al tiempo por cuadro.

Los datos geográficos están empaquetados en los shaders. La portada y el mapa ilustran esta guía. La escena se genera sin fotos, modelos ni texturas externas. Para probarla localmente, ejecutá `python3 -m http.server 8000` en la raíz del repositorio y abrí [localhost:8000/angostura/](http://localhost:8000/angostura/).

## La orilla

El shader interpola las alturas de la costa a ambos lados del nivel del lago. La misma grava continúa bajo el agua. A medida que aumenta el recorrido de la luz en el agua, el fondo pierde contraste y domina el color del lago. El reflejo de las laderas se mezcla con el del cielo según cuánto ocupa cada uno en la superficie ondulada.

La forma de la costa viene de OpenStreetMap. La profundidad se estima a partir de la distancia a la orilla y la pendiente del terreno. La escena carece de mediciones batimétricas. La transmisión de la luz adapta [Beer-Lambert de Shader Skills](https://github.com/gokayfem/shader-skills/blob/main/skills/shader-art-coding/glsl/water.glsl).

## El bosque

Cerca del mirador cada rayo puede encontrar ramas aunque el tronco esté en la parcela de al lado. Para ahorrar cálculos, el shader limita la búsqueda según la pendiente del mirador y la altura máxima de las copas. Las coníferas tienen ramas radiales con puntas finas. En los árboles de hoja ancha se superponen grupos de hojas de distintos tamaños y quedan claros entre ellos.

El bosque de la ladera se calcula al iniciar. Comparte las posiciones y las semillas de los árboles cercanos. Con la distancia se atenúan los detalles de menos de un píxel y el relieve de copas toma el lugar de las ramas individuales.

Las referencias de [GLSL Studies](https://github.com/gokayfem/glsl-studies) fueron [Cloudline Forest](https://github.com/gokayfem/glsl-studies/blob/main/showcases/examples/example-cloudline-forest.glsl) para la transición de detalle, [Spruce Fan](https://github.com/gokayfem/glsl-studies/blob/main/terrain/lib/38_spruce_fan_impostors.glsl) para la distribución de ramas y brotes, y [Backlit Tree Stand](https://github.com/gokayfem/glsl-studies/blob/main/terrain/lib/32_backlit_tree_stand.glsl) para la luz que pasa entre las hojas. La escena mantiene los árboles en GLSL.

## De los mapas al shader

- **Mirador.** El [sendero municipal](https://www.villalaangosturaturismo.gob.ar/senderos/istmo-quetrihue), su [trazado KML](https://www.villalaangosturaturismo.gob.ar/api/documents/file/Miradores%20de%20Quetrihu%C3%A9-3.kml) y la [guía de Parques Nacionales](https://www.argentina.gob.ar/parquesnacionales/regionpatagonia/parque-nacional-los-arrayanes/actividades) orientaron la elección del punto de partida. El [segundo mirador](https://www.openstreetmap.org/node/3351369484) fija el origen local en 40,788184° S, 71,6573168° O. El eje X apunta al este y Z al norte.
- **Costa.** El [contorno del Nahuel Huapi y sus islas](https://www.openstreetmap.org/relation/49305) se convirtió en dos campos de distancia. Cerca del istmo la separación entre muestras es de 20 m. Se conservaron el quiebre del [muelle de Brava](https://www.openstreetmap.org/way/939127754), el extremo ensanchado del [Modesta Victoria](https://www.openstreetmap.org/way/257286318) y la orientación de [El Messidor](https://www.openstreetmap.org/way/406344703).
- **Relieve.** A partir de [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) en formato Terrarium, niveles 12 y 10, se tomó 769 m como referencia local del agua. El terreno se remuestreó en una grilla de 120 × 120, más densa cerca del mirador. Dos perfiles de 1.024 direcciones guardan las cumbres lejanas. Se filtraron picos aislados y se agregó detalle procedural por debajo de la resolución del modelo.

La luz, las especies de árboles, los techos, las embarcaciones y el aspecto de las playas son interpretaciones. Las alturas y las distancias son aproximadas.

Datos de costa, caminos y construcciones derivados de © [colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright), bajo [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Relieve procesado a partir de Mapzen Terrain Tiles. SRTM and GMTED2010 data courtesy of the U.S. Geological Survey. ETOPO1, NOAA National Geophysical Data Center. [Créditos de elevación](https://github.com/tilezen/joerd/blob/master/docs/attribution.md).

Los shaders conservan los créditos y las licencias MIT de las técnicas adaptadas de GLSL Studies y shader-skills.
