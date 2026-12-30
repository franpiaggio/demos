[← Workflow](../WORKFLOW.md) · [Abrir la toma en el visor](https://franpiaggio.github.io/visualizador/demos/anillos/#calipso?t=3.5&k=3.5&pause&m) · [GLSL completo](../shaders/calipso.glsl)

# De una esfera a un gigante gaseoso

| 1 · Volumen | 2 · Bandas | 3 · Tormentas |
| --- | --- | --- |
| [![Esfera gris iluminada](img/1.jpg)](#1-volumen) | [![Franjas de color según la latitud](img/2.jpg)](#2-bandas) | [![Remolinos y filamentos](img/3.jpg)](#3-tormentas) |
| **4 · Anillos** | **5 · Atmósfera** | **6 · Escena completa** |
| [![Anillos y sombras cruzadas](img/4.jpg)](#4-anillos) | [![Luz en el borde del planeta](img/5.jpg)](#5-atmósfera) | [![Calipso con sus lunas y estrellas](img/6.jpg)](#6-escena-completa) |

Mirá la banda naranja en las etapas 2 y 3. Es la misma franja. Para formar el ojo de la tormenta cambiamos **dónde se evalúa el color**. La esfera, la luz y la cámara quedan quietas.

Las capturas salen de [Calipso](../shaders/calipso.glsl) a 1120 × 630, con ambos relojes en 3,5 segundos y los tres controles de cámara en cero. Los fragmentos de código aíslan cada cálculo. Para obtener el programa entero de una etapa, usá [el script](../examples/etapa.mjs).

## Probar una etapa

Desde la raíz del proyecto, con Node.js, Bash y Python 3, prepará una copia del visor. Corré cada comando en la misma terminal.

```bash
demo=$(mktemp -d)
cp -R index.html orbit.css orbit.js engines.js compile.mjs shaders stills "$demo/"

preparar_etapa() {
  node examples/etapa.mjs "$1" > "$demo/etapa.glsl" || return 1
  cp "$demo/etapa.glsl" "$demo/shaders/calipso.glsl"
}

preparar_etapa 2
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$demo"
```

Abrí [la toma pausada en WebGL 2](http://127.0.0.1:8000/?motor=webgl&stats=1#calipso?t=3.5&k=3.5&pause&m). Frená el servidor con Ctrl+C, ejecutá `preparar_etapa 3`, repetí la línea de Python y recargá la misma URL. También podés usar `preparar_etapa normal`, `preparar_etapa profundidad`, `preparar_etapa ruido`, `preparar_etapa albedo` o `preparar_etapa sombra`.

Para inspeccionar el cambio sin levantar el visor, probá `diff -u <(node examples/etapa.mjs 2) <(node examples/etapa.mjs 3)`. Si hay cambios, `diff` devuelve el código de salida 1. La etapa 6 devuelve el shader original. Las demás desactivan partes de ese archivo y conservan las funciones auxiliares.

## 1. Volumen

![La parte derecha de la esfera recibe luz y la izquierda queda en sombra](img/1.jpg)

Trabajá en unidades de radio planetario. La esfera está en el origen, el radio vale uno y el rayo `rd` está normalizado. La proyección del centro sobre el rayo da la distancia `d`. El punto más cercano al centro es `foot`.

```glsl
float d = -dot(ro, rd);
vec3 foot = ro + d*rd;
float b = length(foot);
float nearT = d - sqrt(max(0.0, 1.0 - b*b));
vec3 n = normalize(ro + nearT*rd);
float mu = dot(n, sun);
```

Para esta cámara exterior, la superficie está adelante si `b <= 1.0` y `nearT > 0.0`. El `max` protege la raíz en los píxeles que apenas rozan el borde. Si generalizás la cámara para entrar en la esfera, también necesitás la raíz positiva de salida.

El terminador, la curva que separa día y noche, pasa por `mu = 0`. Calipso suaviza la caída de luz con `pow(sat(mu + 0.035), 0.78)` y suma una contribución fría del lado oscuro. En esta etapa el material es gris. Si el terminador sale del lado equivocado, revisá el sentido de `sun` antes de tocar los colores.

## 2. Bandas

![Franjas rectas en el espacio del material que se curvan sobre la esfera](img/2.jpg)

Usá la normal para ubicar el material. En una esfera unitaria centrada en el origen coincide con la posición local. La longitud sale de `atan(n.x, n.z)` y la altura de `n.y`, que equivale al seno de la latitud. La misma diferencia de altura cubre más arco cerca de los polos.

```glsl
float y = n.y;
float cloud = 0.47 + 0.145*sin(21.0*y - 0.48)
                   + 0.100*sin(54.0*y + 0.60);
```

Esta base tiene dos ritmos. En `cloudTops`, cuatro muestras de ruido a frecuencias 28, 69, 174 y 407 rompen la repetición. Después, varios `smoothstep` asignan azules profundos, turquesas y crema según el valor de `cloud`. La banda ocre se centra por separado en `y = 0.18`.

**Prueba.** Pausá y cambiá la inclinación. Las franjas tienen que acompañar la curvatura de la esfera. Si siguen horizontales en pantalla, buscá dónde entraron las coordenadas de píxel en el material.

## 3. Tormentas

![Una tormenta grande enrolla la banda ocre y otras más chicas deforman el resto de la superficie](img/3.jpg)

### El ojo del remolino

En `whirl`, restá el centro y dividí por los dos radios para trabajar sobre un círculo. Girá más en el centro que en la periferia y recuperá la escala original.

```glsl
vec2 q = (p - center) / radius;
float angle = turn * exp(-0.78 * dot(q, q));
return center + radius * (rot(angle) * q);
```

El remolino principal está en `(0.06, 0.294)`, con radios `(0.27, 0.109)`. A dos radios queda cerca del 4,4 % del giro central. Un ángulo constante rotaría toda la región sin enrollar las bandas. Cambiar el signo de `turn` invierte el sentido.

### El detalle de las nubes

La función `fbm` acumula cinco octavas de ruido de valor. Cada vuelta rota las coordenadas, multiplica su frecuencia por aproximadamente 2,03 y conserva un 53 % de la amplitud anterior. Esta combinación da estructura en varias escalas. El siguiente paso, *domain warping*, usa esa estructura para desplazar otra muestra.

```glsl
float zone = fbm(p*vec2(7.0, 17.0) + wind*0.16);
vec2 q = p*vec2(21.0, 48.0) + 1.82*zone;
float flow = fbm(q + 0.23*wind);
float cirrus = fbm(q*3.5 + vec2(2.55, 3.75)*flow);
float y = p.y + 0.028*zone + 0.016*flow + 0.007*cirrus;
```

`zone` curva las estructuras grandes. `flow` arrastra los filamentos y `cirrus` rompe los bordes. El último renglón vuelve a alimentar las bandas de la etapa 2. Con el tiempo fijo, llevá los tres coeficientes finales a cero y reponelos de a uno. El remolino grande sigue ahí porque `whirl` ya transformó `p`.

Si las nubes parecen hervir, congelá `wind` y dejá correr el giro. Eso separa el movimiento del campo de ruido de la rotación de la tormenta. En una órbita completa, revisá también el salto de longitud de −π a π. Para cubrir los 360° podés muestrear ruido 3D sobre la normal y evitar esa costura.

## 4. Anillos

![El planeta corta la luz que llega al anillo a la izquierda y el anillo proyecta bandas sobre el sur](img/4.jpg)

Hay tres consultas distintas. Para saber **qué ve la cámara**, intersectá el plano ecuatorial con `tRing = -ro.y / rd.y`. Descartá rayos paralelos, impactos detrás del ojo y radios fuera de la corona. Compará `tRing` con la primera superficie opaca. Acá la cámara se mantiene por encima del plano.

Para saber **cuánta luz atraviesa el anillo**, `opticalDepth` combina franjas, huecos y polvo. La misma densidad se ve más opaca al mirar de rasante, porque aumenta el recorrido dentro de la capa.

```glsl
float tau = opticalDepth(r, w);
float opacity = 1.0 - exp(-tau*1.22/max(0.03, abs(rd.y)));
c = mix(c, band, opacity);
```

Para saber **qué queda en sombra**, repetí la consulta hacia la luz. Desde la superficie sur, el rayo solar cruza el plano en `n - n.y*sun/sun.y`. Evaluá la densidad en ese radio y atenuá el día con `exp(-2.85*tau)`. En el sentido inverso, medí la mínima distancia del rayo que sale del anillo hacia el Sol al centro del planeta. Por debajo de un radio, el planeta tapa el Sol. En la imagen se ve a la izquierda.

### Evitar el parpadeo

```glsl
float w = max(0.00035, 0.53*fwidth(r));
float keep = 1.0 - smoothstep(0.35, 1.8, w*freq);
```

Calculá `fwidth(r)` antes de entrar en la rama que dibuja el anillo. Estima cuánto varía el radio entre píxeles vecinos. El ancho `w` suaviza los límites de cada franja. Dentro de `radial`, `keep` atenúa la variación del polvo a medida que se vuelve demasiado fina. Aplicalo al ruido centrado en cero para conservar la densidad media.

**Prueba.** Compará `keep = 1.0` con el filtro activo mientras alejás la cámara despacio. Mirá el arco del fondo, donde se comprimen las franjas. Si sólo suavizás el contorno externo, el interior todavía puede centellear.

## 5. Atmósfera

![Un halo fino junto al borde y una caída azul más amplia del lado iluminado](img/5.jpg)

Calipso aproxima la dispersión atmosférica con dos señales. Dentro del disco usa el ángulo de visión. Alrededor de la silueta usa la distancia del rayo al borde, incluso cuando el rayo no toca la esfera.

```glsl
float limb = clamp(1.0 + dot(n, rd), 0.0, 1.0);
float h = abs(b - 1.0);
float thin = exp(-131.0*h);
float haze = exp(-17.0*h);
```

En el centro, la normal y el rayo apuntan en sentidos opuestos. Cerca del borde son casi perpendiculares. Elevar `limb` a 3,27 concentra el aporte en los últimos píxeles del disco. Para el halo exterior, `thin` cae al 37 % a unos 0,0076 radios y `haze` a unos 0,059. La orientación hacia el Sol modula ambos términos.

Si aparece un aro blanco uniforme, mirá primero el lado nocturno. Conservá algo de luz ambiente y reducí la contribución directa donde el borde se aleja del Sol. El modelo es artístico. Una integración volumétrica requeriría calcular densidad y transmisión a lo largo de la trayectoria del rayo.

## 6. Escena completa

![Render final con lunas a diferentes distancias y cielo estrellado](img/6.jpg)

El cielo se evalúa con la dirección del rayo. Cada luna se prueba contra la distancia visible `farT`. Para las franjas de opacidad superior a 0,43, Calipso trata el anillo como una superficie que oculta lunas. Es una simplificación que puede producir un salto si una luna atraviesa una franja semitransparente. Para ese caso, ordená los impactos por distancia y componé desde el fondo hacia la cámara.

El cielo, la superficie, el halo y los anillos se combinan antes de comprimir la luz. La última transformación es `pow(1.0 - exp(-max(c, 0.0)*1.43), vec3(0.473))`. Si las zonas claras pierden color, inspeccioná primero el albedo y después la exposición.

## Aislar un problema

Las siguientes vistas muestran un valor por vez, sin el mapeo de tono final. Los comandos usan la función `preparar_etapa` del comienzo.

| Vista | Qué mirar |
| --- | --- |
| ![Normal en RGB](img/normal.jpg) | **`preparar_etapa normal`** · Cada eje ocupa un canal RGB. Un salto en una esfera lisa apunta al cálculo del impacto o a la normal. |
| ![Profundidad relativa](img/profundidad.jpg) | **`preparar_etapa profundidad`** · El centro cercano se ve blanco. Si la gradación se invierte, comprobá qué raíz elegiste. |
| ![Primer campo de ruido](img/ruido.jpg) | **`preparar_etapa ruido`** · Muestra `zone` después de los remolinos. Si el ojo ya se corta acá, revisá las coordenadas de `whirl`. |
| ![Color sin iluminación](img/albedo.jpg) | **`preparar_etapa albedo`** · Si el ojo se ve acá pero desaparece en el render final, revisá la intensidad de la luz y la exposición. |
| ![Transmisión de luz solar](img/sombra.jpg) | **`preparar_etapa sombra`** · Blanco significa luz sin obstrucción. Los surcos del hemisferio sur tienen que coincidir con las franjas vistas desde el Sol. |

Para comparar versiones, guardá el mismo cuadro con **S** y repetí la prueba [con la cámara inclinada](https://franpiaggio.github.io/visualizador/demos/anillos/#calipso?t=3.5&k=3.5&pause&m&x=0.46&y=0.24&z=0.21). Con **Espacio** podés ver qué detalles se mantienen estables al animar el material.

Para revisar la variante en WebGPU, ejecutá `node "$demo/compile.mjs"` con Naga disponible después de cada cambio de etapa. Reiniciá el servidor y abrí [el visor con estadísticas](http://127.0.0.1:8000/?stats=1#calipso?t=3.5&k=3.5&pause&m). Confirmá el motor indicado antes de comparar. El visor puede pasar a WebGL 2 si WebGPU no está disponible.
