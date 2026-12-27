# Arca

[Abrir](https://franpiaggio.github.io/visualizador/arca/) · [Esfera armilar](https://franpiaggio.github.io/visualizador/arca/?edificio=1#46) · [Pirámides](https://franpiaggio.github.io/visualizador/arca/?edificio=2#46) · [Losas](https://franpiaggio.github.io/visualizador/arca/?edificio=3#46) · [Hormigón](../hormigon/)

[<img src="cover.jpg" alt="Una esfera de aros dorados suspendida entre galerías de hormigón, frente a once pórticos circulares" width="100%">](https://franpiaggio.github.io/visualizador/arca/)

A 2,3 kilómetros de la entrada se ve una rendija entre dos torres. La cámara sigue el puente en línea recta y cruza la compuerta a los diez segundos. Adentro, el recorrido cambia con cada edificio.

| Edificio | Recorrido |
| --- | --- |
| [I · Círculo](https://franpiaggio.github.io/visualizador/arca/?edificio=1) | La cámara vira a la derecha para rodear una esfera armilar y vuelve al eje entre arcos. Al fondo giran once coronas de hormigón. |
| [II · Triángulo](https://franpiaggio.github.io/visualizador/arca/?edificio=2) | Baja hacia la izquierda junto a dos pirámides que giran en sentidos opuestos. Los pórticos triangulares se alinean y dejan ver el tercer edificio. |
| [III · Cuadrado](https://franpiaggio.github.io/visualizador/arca/?edificio=3) | Sube por encima de once losas suspendidas. Al atravesar los últimos marcos vuelve a aparecer el círculo del primer edificio. |

Cada tramo dura **46 segundos**. La vuelta completa dura **2 min 18 s**. Todo corre en [un HTML](index.html) con WebGL 2 y Web Audio. Arranca en silencio.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara retoma el encuadre. |
| Toque o `M` | Activar o apagar el sonido durante la toma. |
| Mantener apretado y soltar o `Espacio` | Pausar o reanudar. Un toque corto también reanuda. |
| `←` y `→` | Saltar entre las nueve partes de cada edificio. Al pasar el último marcador se entra en el siguiente edificio. |
| [`#49`](https://franpiaggio.github.io/visualizador/arca/#49) | Ir al marcador 49, en la sala de galerías. |
| [`?ritmo=1.5`](https://franpiaggio.github.io/visualizador/arca/?ritmo=1.5) | Acelerar la toma. Admite valores entre 0.25 y 3. |

Con movimiento reducido, un toque pone en marcha la cámara.

## Cómo está hecha

- `railZ` interpola la posición longitudinal con curvas cúbicas de Hermite. Dentro de la galería, `camera` mueve la cámara en dos ejes más y dirige la mirada hacia la figura. Cada desvío termina antes de cruzar los pórticos.
- `cueAt` traduce los segundos a las 108 unidades del guion de cada edificio. El ritmo central sube de 1,2 a 2,04 unidades por segundo. La cámara, las compuertas y el sonido siguen el mismo reloj. `timeAt` hace la conversión inversa para los marcadores.
- `hull` talla la entrada en seis escalones. El perfil exterior varía entre un tambor con nervios radiales, un frontón triangular y un bloque con torres laterales.
- `mechanism` construye la esfera, las pirámides y las losas con funciones de distancia. Las figuras se repiten cada 264 metros en vertical. `rotor` reutiliza la sección de la fachada en los once pórticos de salida.
- `archive` repite pilares y losas cada 88 metros de altura y cada 112 metros en planta. El shader evalúa la celda que atraviesa cada rayo. La niebla va tapando las que quedan lejos. La profundidad del interior excede el ancho del edificio.
- `beam` calcula cuánto recorre cada rayo dentro de los haces oblicuos. El polvo, las vetas, las juntas del encofrado y las manchas de agua se generan en el shader.
- Cada edificio ocupa 5.400 metros sobre el eje Z. Los rayos que atraviesan la salida ya ven la siguiente fachada. El antialias temporal compensa el desplazamiento entre edificios y al volver al inicio.
- El sonido se arma con aire filtrado, resonancias de metal, golpes de la compuerta y reverberación. Se puede apagar sin interrumpir el recorrido.

Para probar la escena en Shadertoy, copiá el contenido de `<script id="scene">` en **Image** y dejá vacíos los canales. La versión web suma antialias temporal, difusión de luces, grano, interacción y sonido.

El reproductor web avanza por las 324 marcas del guion en 138 segundos. Para igualar ese ritmo en Shadertoy, agregá la siguiente función antes de `mainImage`. Dentro de `mainImage`, declará `float tourTime = tour(iTime);` al principio y usá `tourTime` en lugar de `iTime` en las llamadas a `mod`, `visit` y `camera`.

```glsl
float tour(float seconds){
 float s=mod(seconds,46.);
 float offset=108.*floor(mod(seconds,138.)/46.);
 float cue;
 if(s<6.4)cue=4.2*s;
 else if(s<12.)cue=42.-1.2*(12.-s)-(1.5/5.6)*sq(12.-s);
 else if(s<18.)cue=42.+1.2*(s-12.)+.07*sq(s-12.);
 else if(s<32.)cue=51.72+2.04*(s-18.);
 else if(s<38.)cue=90.-1.2*(38.-s)-.07*sq(38.-s);
 else cue=90.+1.2*(s-38.)+(1.5/5.6)*sq(max(0.,s-40.4));
 return offset+cue;
}
```
