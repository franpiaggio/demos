# Calipso · Comparador de capas

[Abrir el comparador](https://franpiaggio.github.io/visualizador/demos/calipso/) · [Ver el paso a paso](../anillos/docs/calipso.md)

Este comparador separa la imagen de un gigante gaseoso en seis etapas para ver qué aporta cada capa de luz, color y movimiento.

## Controles

Elegí **Bandas** y arrastrá el divisor. A la izquierda se ven las franjas que definen el color de la superficie. A la derecha está el planeta terminado. Pasá a **Tormentas** para ver cómo se enrollan esas franjas antes de sumar los anillos y el halo.

Con WebGPU podés arrastrar el planeta para girarlo, usar la rueda para acercarte y hacer doble clic para centrar. El botón de reproducción anima las nubes. La escena arranca en pausa para que puedas comparar un instante exacto. Si el dispositivo no puede iniciar WebGPU, el comparador indica «Capturas» y muestra las imágenes de la guía. En ese modo podés mover el divisor y cambiar de etapa.

## Qué hace vgpu

Los seis shaders WGSL calculan el planeta. En [render.mjs](render.mjs), vgpu prepara los efectos y dos texturas en la GPU. Una recibe la etapa elegida y la otra recibe el resultado final. Las dos usan la misma cámara, resolución y hora de la escena.

Un tercer pase ejecuta [compare.wgsl](compare.wgsl). Para cada píxel, compara su posición horizontal con la del divisor y lee el color de la textura correspondiente. Si la escena está en pausa y sólo se mueve la línea, el código reutiliza las dos texturas y ejecuta únicamente ese tercer pase.

Con la animación activa se vuelven a calcular ambas vistas. Este modo de comparación hace más trabajo que dibujar solamente el planeta final.

## Ejecutar y editar

Desde la raíz del repositorio, ejecutá `python3 -m http.server 8000 --bind 127.0.0.1` y abrí [la página local](http://127.0.0.1:8000/calipso/). El HTML ya incluye vgpu y los shaders. Las capturas de respaldo se leen desde `stills/`.

Para editar la interfaz usá [page.html](page.html) y [app.mjs](app.mjs). Con Node.js 22 o superior, reconstruí la página desde esta carpeta con `npm ci` y `npm run build`.

Para regenerar los seis WGSL desde [la carpeta de Anillos](../anillos/), con Naga en el PATH, usá Bash y una copia temporal del compilador.

```bash
tmp=$(mktemp -d)
mkdir "$tmp/shaders"
cp compile.mjs "$tmp/"
for i in {1..6}; do
  node examples/etapa.mjs "$i" > "$tmp/shaders/$i.glsl" || break
done
node "$tmp/compile.mjs" && cp "$tmp"/shaders/{1..6}.wgsl ../calipso/shaders/
```

Después, volvé a ejecutar `npm run build` desde `calipso/`.
