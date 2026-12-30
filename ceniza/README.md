# Anillo de ceniza

Un plano secuencia de 43 segundos en WebGL 2 y GLSL explora el salto de escala entre una calle y los anillos del planeta que la rodean.

[Ver desde el comienzo](https://franpiaggio.github.io/visualizador/demos/ceniza/) · [Órbita](https://franpiaggio.github.io/visualizador/demos/ceniza/#orbita) · [Final](https://franpiaggio.github.io/visualizador/demos/ceniza/#final)

## Controles

Arrastrá para mover la cámara. Tocá para pausar o seguir. Las flechas avanzan o retroceden un segundo y `R` vuelve al comienzo.

## Código

- [city.js](city.js) genera la geometría de las ciudades y el cinturón de asteroides.
- [shaders.js](shaders.js) calcula la trayectoria, las superficies, la luz y las partículas en la GPU.
- [main.js](main.js) conecta los controles con WebGL y ajusta la resolución según el tiempo que tarda cada cuadro.

Para correrlo en local, ejecutá `python3 -m http.server 8000` en esta carpeta y abrí [localhost:8000](http://localhost:8000/).

La escena se dibuja localmente. Si el navegador no logra mantener el render en tiempo real, carga la versión horizontal o vertical en video desde [la publicación original](https://franpiaggio.github.io/anillos/ceniza/). Ese respaldo requiere conexión.
