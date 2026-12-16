# Cirro

[Ver la demo](https://franpiaggio.github.io/visualizador/demos/cirro/) · [Descargar el HTML](https://raw.githubusercontent.com/franpiaggio/demos/main/cirro/index.html)

Cirro explora cuánto paisaje, movimiento y música caben en los 4096 bytes de una intro de la demoscene. Dos golondrinas cruzan un mar de nubes. Al llegar al valle, una sube por la ladera nevada y la otra desciende hacia el lago. Cada vez que empieza el vuelo, la cámara elige una de las dos al azar.

Los 48 segundos de imagen y música entran en un único HTML de **4.063 bytes**. El total incluye el código que descomprime la escena.

## Controles

Abrí [index.html](index.html) en un navegador con WebGL 2, Web Audio y soporte para `DecompressionStream('deflate-raw')`. Funciona sin conexión. Si arranca en silencio, tocá una vez para sumar la música en el instante del vuelo que estés viendo. Tocá el último cuadro para volver a empezar.

## Cómo está hecha

- [Paisaje y aves](src/valley.frag). Un shader GLSL recorre el relieve del valle, calcula los reflejos en el agua y atraviesa un volumen fijo de nubes. Las alas giran desde el hombro y la muñeca, con un leve desfase entre ambas articulaciones.
- [Música](src/chords.js). Siete acordes se superponen en un búfer estéreo generado al abrir la página.
- [Reproductor](src/player.js.in). Elige la ruta una vez por vuelo, mide el tiempo de cada cuadro y adapta la resolución a la velocidad de la GPU.
- [Compilación](build.py) y [compresión](pack.py). Se integran el shader y la partitura en el reproductor, se comprimen con Zopfli y se agrega un descompresor al HTML.

## Reproducir la compilación

Necesitás Python 3 y Node.js 22 o posterior. Activá un entorno virtual de Python y ejecutá estos comandos desde la carpeta `cirro`.

```sh
python3 -m pip install zopfli
python3 build.py
node test.cjs
```

La compilación falla si el resultado supera los 4.096 bytes. Las pruebas verifican el desempaquetado, la partitura estéreo, las dos rutas, la resolución adaptativa y la repetición.

El HTML contiene datos comprimidos y caracteres de control. Conservá los bytes originales al descargarlo. Para modificar la demo, editá los archivos de `src/` y volvé a compilar.
