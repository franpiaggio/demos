# Construir escenas con fragment shaders

Una guía técnica para escenas procedurales que conserven su forma cuando cambian el tiempo, la resolución y la cámara. El [ejemplo mínimo](examples/minimal.glsl) dibuja una esfera y un anillo con el mismo contrato de entrada que usa el visor.

Para ver cómo se construye el material, seguí [De una esfera a un gigante gaseoso](docs/calipso.md). Son seis capturas del mismo encuadre, con el GLSL de cada etapa y cinco vistas para depurar la escena.

## 1. Composición y contrato

Antes del código, definí el primer cuadro, la silueta dominante, la dirección de la luz, los colores principales y el movimiento de cámara. Elegí un formato horizontal y uno vertical. La primera versión debe leerse con colores planos. Si el sujeto sólo se entiende al moverse, corregí el encuadre.

El fragment shader recibe resolución, tiempo y parámetros de cámara, y produce un color por píxel. Mantené separados los valores de composición, material e iluminación. Eso permite cambiar la cámara sin alterar las bandas de un planeta.

## 2. Cámara e intersecciones

Construí un rayo normalizado por píxel. Usá `ro` como origen, `forward` hacia la escena y vectores perpendiculares `right` y `up`. Una distancia focal mayor estrecha el campo de visión.

```glsl
vec2 uv = (fragCoord - 0.5*resolution)/resolution.y;
vec3 rd = normalize(focal*forward + uv.x*right + uv.y*up);
vec3 point = ro + t*rd;
```

Calculá los impactos de cada objeto y conservá el menor `t > 0`. Para una esfera de centro `c` y radio `r`, definí `oc = ro-c`, `b = dot(oc,rd)` y `d = b*b-dot(oc,oc)+r*r`. Cuando `d >= 0`, probá `-b-sqrt(d)` y `-b+sqrt(d)`. La segunda raíz cubre una cámara dentro de la esfera. Su normal en el impacto es `normalize(point-c)`.

Para un plano de normal `n` que pasa por `c`, calculá `t = dot(c-ro,n)/dot(rd,n)`. Descartá denominadores próximos a cero y distancias negativas. Un anillo es la región de ese plano entre dos radios. Si `tAnillo < tEsfera`, se ve delante del planeta; si es mayor, queda detrás. Esta comparación sostiene la profundidad cuando se mueve la cámara.

Depurá con un color plano por objeto y, si hace falta, visualizá `t` como gris. Probá rayos paralelos, esferas sin impacto, cámara dentro del objeto y superficies casi coincidentes.

## 3. Material procedural

La intersección determina el punto visible. El material usa coordenadas locales de ese punto para que el dibujo siga adherido al objeto. Una esfera puede usar latitud y longitud para sus bandas. Un anillo usa radio y ángulo para franjas y huecos.

Asigná una tarea a cada escala. La frecuencia baja define la forma grande, la media crea remolinos o grietas y la alta aporta grano. El ruido fractal suma octavas con frecuencia creciente y amplitud decreciente. Para torcer una banda, desplazá sus coordenadas con ruido de baja frecuencia antes de evaluar la banda. Limitá ese desplazamiento para que la silueta y la estructura principal sigan siendo legibles.

Probá el material sin luces de efecto. Si sólo se sostiene gracias a un resplandor fuerte, revisá las escalas y el contraste.

En [Bandas y tormentas](docs/calipso.md#3-tormentas) podés comparar el mismo material antes y después de deformar sus coordenadas.

## 4. Luz, sombra y transparencia

Una base de iluminación es `max(dot(normal,sun),0.0)`, con `sun` normalizado y una componente ambiente tenue. El borde atmosférico depende del ángulo entre la vista y la normal. Para una sombra, comprobá si otro objeto interrumpe el rayo desde el punto hacia la luz.

Una capa transparente necesita color, opacidad y distancia. Si está delante, componé `mix(colorDetras,colorCapa,alpha)`. Si está detrás de una superficie opaca, no debe taparla. Ordená varias capas transparentes de atrás hacia adelante. Trabajá con valores de luz sin comprimir durante la composición y aplicá exposición y mapeo de tono una vez al final.

## 5. Detalle estable en pantalla

Los anillos finos, las estrellas y las líneas oblicuas pueden ocupar menos de un píxel y parpadear. Para un borde definido por `v`, estimá su ancho con `fwidth(v)` y suavizá con `smoothstep(edge-width,edge+width,v)`. El antialiasing del borde no arregla un material con frecuencia excesiva. Reducí las octavas de ruido cuando su longitud de onda proyectada ya no ocupa varios píxeles.

Inspeccioná un cuadro quieto, después la misma toma en movimiento y, por último, un zoom lejano. Una imagen fija rara vez revela el aliasing temporal.

## 6. Tiempo e interacción

Separá el tiempo del material del tiempo de la trayectoria de cámara. Arrastrar puede detener la trayectoria mientras las nubes siguen animadas. Pausar congela la animación, pero cualquier cambio de cámara debe volver a dibujar el cuadro. Suavizá los cambios de giro y zoom, y limitá la cámara para que no atraviese geometría ni pierda el sujeto.

Calculá la animación a partir del tiempo transcurrido, sin depender del número de fotogramas. Poder reproducir un instante y una pose exactos permite comparar renders y compartir un encuadre.

## 7. Medición y revisión

Guardá un cuadro de referencia y compará siempre el mismo tiempo y posición de cámara después de cada cambio. Revisá apertura, mitad de toma, zoom, cámara desplazada y pantalla vertical. En cada caso verificá oclusión, escala del material, estabilidad de detalles y contraste.

Antes de optimizar, medí el tiempo de fotograma en el dispositivo objetivo. Las octavas de ruido, las intersecciones repetidas y los bucles de ray marching suelen concentrar el costo. Descartá pronto rayos que no puedan alcanzar un objeto y evitá detalle invisible a la resolución actual. Si dos motores dan resultados distintos, revisá coordenadas, valores enviados al shader, precisión y mapeo de color antes de modificar la estética.

## Probar el ejemplo en este visor

El [ejemplo mínimo](examples/minimal.glsl) permite probar las intersecciones y mover la cámara. Desde la raíz del proyecto, creá una copia temporal del visor en una terminal Bash.

```bash
demo=$(mktemp -d)
cp -R index.html orbit.css orbit.js engines.js compile.mjs shaders stills "$demo/"
cp examples/minimal.glsl "$demo/shaders/calipso.glsl"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$demo"
```

Abrí [la escena en WebGL 2](http://127.0.0.1:8000/?motor=webgl&stats=1#calipso?t=3.5&k=3.5&pause&m). Arrastrá con la animación pausada y después apretá espacio. La cámara queda en la posición elegida mientras cambian las bandas.

Para probar WebGPU, frená el servidor con Ctrl+C. Con Naga en el PATH, ejecutá `node "$demo/compile.mjs"`, repetí el comando del servidor y abrí [la misma toma con selección automática](http://127.0.0.1:8000/?stats=1#calipso?t=3.5&k=3.5&pause&m). Verificá que el indicador diga WebGPU. Ambos archivos modificados quedan en la copia temporal.
