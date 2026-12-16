# Lácar

[Ver la demo](https://franpiaggio.github.io/visualizador/demos/lacar/) · [Volver a la galería](https://franpiaggio.github.io/visualizador/demos/)

[![La bahía del Lácar al atardecer, con el muelle y el pueblo a la derecha](portada.webp)](https://franpiaggio.github.io/visualizador/demos/lacar/)

La cámara mira hacia el lago desde la ladera del Arrayán. Se acerca a las casas, vuelve sobre el muelle y sigue el agua hasta los cerros. La luz de última hora deja ver las nervaduras de los techos de chapa, los huecos en el bosque y la estela de una lancha.

La forma de la bahía, el frente del puerto y la orientación de las calles toman como referencia San Martín de los Andes. Las alturas de los cerros, las distancias, la ubicación de cada casa y la posición del sol se ajustaron para componer el plano.

## Dos fragment shaders

- [valle.glsl](valle.glsl) proyecta los perfiles de las montañas y recorre una grilla de lotes con un rayo por píxel. El rayo puede encontrarse con un árbol, un techo, las paredes de una casa o el suelo. El mismo pase dibuja la costanera, el muelle y los veleros. Se calcula al inicio con una resolución de hasta 3840 × 2160.
- [lacar.glsl](lacar.glsl) lee ese resultado en `iChannel0`. El canal alfa distingue cielo, agua y tierra. Diez ondas de distintas longitudes alteran la normal del agua. El ángulo de visión determina cuánto del paisaje se refleja. Las nubes, las aves, la lancha y los árboles del primer plano se animan en este pase.
- [index.html](index.html) ejecuta los dos pases en WebGL 2 y ajusta la resolución durante la reproducción. La portada solo se usa en la galería y en esta guía. La escena se genera sin archivos de imágenes, mapas, texturas ni modelos externos.

Los shaders conservan el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).

## Reproducción

El plano dura 32 segundos y se repite. Tocá o hacé clic para pausar y reanudar. Arrastrá en horizontal para recorrerlo. Con el teclado usá espacio, las flechas para avanzar o retroceder un segundo y R para volver al inicio. En pausa las flechas mueven un cuadro por vez.

Para correrlo en local, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Lácar](http://localhost:8000/lacar/).

## Referencias de la vista

- [Mirador Arrayán, Municipalidad de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=7) y [vista de la ciudad](https://sanmartindelosandes.gob.ar/wp-content/uploads/2025/09/foto-home-scaled.jpg).
- [Planos del concurso de la costanera del lago Lácar, páginas 24 y 25](https://concursocostaneralagolacar.canqn.org.ar/wp-content/uploads/2021/05/Bases-y-Condiciones_Concurso_Costanera_Lago_Lacar.pdf#page=24) y [plano del centro, página 2](https://www.alamosdelosandes.com.ar/assets/planos/alamosdelosandes-presentacion.pdf#page=2).
- [Patrimonio arquitectónico, repositorio de la Universidad Nacional del Comahue](https://rdi.uncoma.edu.ar/bitstream/handle/uncomaid/18691/patrimonio%20arquitect%C3%B3nico%20final%2010-08.pdf?isAllowed=y&sequence=1#page=40).
