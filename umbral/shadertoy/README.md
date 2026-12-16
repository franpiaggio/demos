# Umbral para Shadertoy

[Abrir la galería interactiva](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/) · [Ver la secuencia en vivo](https://franpiaggio.github.io/visualizador/demos/umbral/) · [Volver a Umbral](../)

Cada escena es un **fragment shader independiente**. Usa `mainImage`, `iTime` e `iResolution` y se ejecuta en una sola pasada. No hace falta configurar canales, texturas ni buffers adicionales.

1. En la galería, tocá una miniatura para animarla. Volvé a tocarla o usá `Esc` para detenerla.
2. Elegí **Copiar GLSL**. También podés abrir **Ver código** y seleccionar todo el texto.
3. Abrí [un shader nuevo](https://www.shadertoy.com/new), reemplazá el contenido de **Image** y compilá. El enlace abre el editor vacío. El código se pega a mano.

Para experimentar, empezá por [Urdimbre](11-urdimbre.glsl). En `weave()`, bajá el coeficiente de `twist` en `y += 0.095*twist;` a `0.02`. Mirá cómo cambia la ondulación de los hilos sin tocar la velocidad.

## Escenas

El nombre lleva a la vista previa. La última columna abre el bloque equivalente del montaje en vivo.

| Vista previa | Qué dibuja | Código | En vivo |
| --- | --- | --- | --- |
| [01 · Arrecife](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#01-arrecife) | Una corriente atraviesa un arrecife de pólipos bioluminiscentes. | [GLSL](01-arrecife.glsl) | [`scene10`](../index.html#L1791) |
| [02 · Santuario](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#02-santuario) | Un mecanismo dorado se despliega entre las columnas de un templo. | [GLSL](02-santuario.glsl) | [`scene5`](../index.html#L885) |
| [03 · Umbral](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#03-umbral) | Una secuencia de compuertas orbitales enmarca un planeta a contraluz. | [GLSL](03-umbral.glsl) | [`scene12`](../index.html#L2081) |
| [04 · Cuarzo](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#04-cuarzo) | Una drusa de cuarzo crece en espiral y refracta la luz de una estrella. | [GLSL](04-cuarzo.glsl) | [`scene8`](../index.html#L1367) |
| [05 · Austral](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#05-austral) | Una aurora se refleja en el agua durante un eclipse. | [GLSL](05-austral.glsl) | [`scene9`](../index.html#L1547) |
| [06 · Órbita](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#06-orbita) | Una luna acompaña a un gigante gaseoso con anillos y tormentas en espiral. | [GLSL](06-orbita.glsl) | [`scene14`](../index.html#L2435) |
| [07 · Ignición](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#07-ignicion) | Una supernova ilumina el polvo a su alrededor y deja una nube de filamentos. | [GLSL](07-ignicion.glsl) | [`scene7`](../index.html#L1225) |
| [08 · Magma](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#08-magma) | Un recorrido entre paredes de roca fundida y chispas en suspensión. | [GLSL](08-magma.glsl) | [`scene6`](../index.html#L1113) |
| [09 · Nácar](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#09-nacar) | Una estructura iridiscente se pliega sobre sí misma. | [GLSL](09-nacar.glsl) | [`scene1`](../index.html#L189) |
| [10 · Pelágica](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#10-pelagica) | Medusas y plancton flotan entre rayos de luz bajo el agua. | [GLSL](10-pelagica.glsl) | [`scene2`](../index.html#L322) |
| [11 · Urdimbre](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#11-urdimbre) | Dos capas de hilos luminosos se cruzan y forman ondas de color. | [GLSL](11-urdimbre.glsl) | [`scene3`](../index.html#L465) |
| [12 · Ferro](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#12-ferro) | Un campo magnético levanta crestas y gotas de ferrofluido. | [GLSL](12-ferro.glsl) | [`scene11`](../index.html#L1936) |
| [13 · Megalópolis](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#13-megalopolis) | Un vuelo entre rascacielos, puentes y vías de tránsito a distintas alturas. | [GLSL](13-megalopolis.glsl) | [`scene4`](../index.html#L559) |
| [14 · Glaciar](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#14-glaciar) | Un río subterráneo refleja la luz que atraviesa una cueva de hielo. | [GLSL](14-glaciar.glsl) | [`scene13`](../index.html#L2295) |
| [15 · Horizonte](https://franpiaggio.github.io/visualizador/demos/umbral/shadertoy/#15-horizonte) | La luz del disco de acreción se curva alrededor de un agujero negro. | [GLSL](15-horizonte.glsl) | [`scene0`](../index.html#L19) |

## Cómo funciona la galería

[`index.html`](index.html) organiza las fichas y [`gallery.js`](gallery.js) lee el archivo `.glsl` de cada una. El mismo texto alimenta la animación, el visor de código y el portapapeles. Los [JPEG](previews/) son miniaturas estáticas. Solo la escena seleccionada usa el lienzo WebGL 2.

El montaje en vivo agrega gestos, encuadre vertical, mezcla de escenas, brillo y grano. En estas versiones independientes, la animación puede continuar más allá del corte de seis segundos.

Para probar cambios, serví el proyecto [por HTTP](../#probar-en-local) y recargá la galería. El navegador necesita HTTP para leer los archivos GLSL.
