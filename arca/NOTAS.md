# Arca

[Abrir](https://franpiaggio.github.io/visualizador/arca/) · [La fachada](https://franpiaggio.github.io/visualizador/arca/#23) · [El interior](https://franpiaggio.github.io/visualizador/arca/#42) · [Las galerías](https://franpiaggio.github.io/visualizador/arca/#49) · [Los pórticos](https://franpiaggio.github.io/visualizador/arca/#68) · [La salida](https://franpiaggio.github.io/visualizador/arca/#88) · [Hormigón](../hormigon/)

[<img src="cover.jpg" alt="Una pasarela sobre las nubes conduce a la abertura iluminada de una mole de hormigón entre dos filas de torres" width="100%">](https://franpiaggio.github.io/visualizador/arca/)

La cámara avanza en línea recta sobre una pasarela que atraviesa las nubes. A 2,3 kilómetros se ve una rendija de luz entre dos filas de torres. Al acercarse aparecen las terrazas, las ventanas y los contrafuertes de una fachada de ochocientos metros.

Adentro cuesta encontrar el piso. Las galerías siguen hacia arriba y hacia abajo, con puentes que cruzan el vacío cada tres niveles. Al fondo, once marcos de hormigón giran hasta quedar en línea. Por el último se ve la misma rendija.

La toma dura **90 segundos**. Todo corre en [un HTML](index.html) con WebGL 2 y Web Audio. Arranca en silencio.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara retoma el encuadre. |
| Toque o `M` | Activar o apagar el sonido durante la toma. |
| Mantener apretado y soltar o `Espacio` | Pausar o reanudar. Un toque corto también reanuda. |
| `←` y `→` | Saltar entre las nueve partes del recorrido. |
| [`#49`](https://franpiaggio.github.io/visualizador/arca/#49) | Ir al marcador 49, en la sala de galerías. |
| [`?ritmo=1.5`](https://franpiaggio.github.io/visualizador/arca/?ritmo=1.5) | Acelerar la toma. Admite valores entre 0.25 y 3. |

Con movimiento reducido, un toque pone en marcha la cámara.

## Cómo está hecha

- La cámara mantiene la focal, la altura y la orientación durante toda la toma. La pasarela corre 45 metros por debajo del eje de la entrada. Las luces están separadas por 28 metros.
- `railZ` interpola la posición sobre un único eje con curvas cúbicas de Hermite. La cámara desacelera al llegar a la compuerta y recupera velocidad al salir. Arrastrar solo cambia hacia dónde se mira.
- El reloj de la cámara avanza 1,2 unidades por segundo para recorrer las 108 unidades del guion en 90 segundos. Los enlaces con `#` mantienen los marcadores originales. La apertura de las hojas, los giros y el sonido usan el mismo reloj.
- En `hull`, el bloque se ahueca en seis escalones. Dos hojas de hormigón se separan al llegar a la rendija. La pasarela se calcula por intersección directa para conservar el perfil del puente a distancia.
- `archive` repite pilares y losas cada 88 metros de altura y cada 112 metros en planta. El shader evalúa la celda que atraviesa cada rayo. La niebla va tapando las que quedan lejos. La profundidad del interior excede el ancho del edificio.
- `beam` calcula cuánto recorre cada rayo dentro de los haces oblicuos. El polvo, las vetas, las juntas del encofrado y las manchas de agua se generan en el shader.
- En `rotor`, el ángulo relativo de los once pórticos pasa por cero y se invierte. El mismo mecanismo se repite cada 528 metros en vertical. La cámara sigue por el eje hasta salir al aire libre.
- La cámara recorre un período de 5.400 metros sobre el eje Z. El último punto repite la orientación, la focal y la velocidad del primero. El antialias temporal compensa ese desplazamiento cuando cruza el fin de la toma.
- El sonido se arma con aire filtrado, resonancias de metal, golpes de la compuerta y reverberación. Se puede apagar sin interrumpir el recorrido.

Para probar la escena en Shadertoy, copiá el contenido de `<script id="scene">` en **Image** y dejá vacíos los canales. Para igualar el ritmo de la versión web, usá `T=mod(iTime*1.2,CYCLE)` en `mainImage`. La versión web suma antialias temporal, difusión de luces, grano, interacción y sonido.
