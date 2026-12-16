# Lácar

[Ver la demo](https://franpiaggio.github.io/visualizador/demos/lacar/?v=2) · [Velero](https://franpiaggio.github.io/visualizador/demos/lacar/?v=2#t=10) · [Aurora](https://franpiaggio.github.io/visualizador/demos/lacar/?v=2#t=20) · [Galería](https://franpiaggio.github.io/visualizador/demos/)

[![La Vía Láctea sobre la bahía del Lácar](portada.webp)](https://franpiaggio.github.io/visualizador/demos/lacar/?v=2)

Un vuelo de 28 segundos sobre el lago. La cámara pasa entre cipreses, baja hasta dos metros sobre el agua y se acerca a un velero fondeado. Cuando vuelve a tomar altura aparece una aurora sobre las cumbres.

La curva de la costa, el muelle y las fachadas de madera toman referencias de San Martín de los Andes. La silueta de la cordillera, la posición de las casas y el cielo son una interpretación libre. Todas las imágenes de la escena se generan en GLSL. La portada se usa en la galería y en esta guía.

## Cómo se dibuja

[**valle.glsl**](valle.glsl) construye un atlas en la GPU, una sola vez por sesión. La parte superior contiene la cordillera, el cielo y las siluetas de los bosques. Un rayo busca la primera intersección con el relieve a cada altura y azimut. La inclinación de cada ladera determina cuánta nieve acumula. Un segundo recorrido comprueba si otra cumbre le tapa la luz. El resto del atlas contiene los barrios de la costa, los perfiles de seis cipreses y dos variantes del velero. La resolución máxima del atlas es de 4096 × 3072.

[**lacar.glsl**](lacar.glsl) calcula un rayo desde la cámara en movimiento por cada píxel de pantalla. Los cipreses y los veleros se proyectan sobre planos situados en el espacio. Las dos secciones del muelle, la orilla, el agua y el fondo están a distancias distintas. Las olas modifican la dirección del reflejo y la intensidad de la luz según el ángulo de la mirada. El mismo pase anima la niebla, el balanceo de los barcos, los meteoros y la aurora.

[**index.html**](index.html) conecta los dos fragment shaders mediante WebGL 2. Solo necesita el navegador y el código de esta carpeta. El visor ajusta la resolución durante la reproducción y la aumenta al pausar. Los shaders incluyen el aviso MIT de las funciones y técnicas adaptadas de [shader-skills](https://github.com/gokayfem/shader-skills).

## Controles

Tocá o hacé clic para pausar y reanudar. Arrastrá en horizontal para recorrer el plano. La barra espaciadora pausa, R vuelve al inicio y las flechas avanzan o retroceden de a un segundo. En pausa, cada toque de flecha mueve 1/30 de segundo.

Para correrlo localmente, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Lácar](http://localhost:8000/lacar/).

## Referencias del paisaje

- [Mirador Arrayán, Municipalidad de San Martín de los Andes](https://sanmartindelosandes.gob.ar/ver-circuito/?id=7) y [vista de la ciudad](https://sanmartindelosandes.gob.ar/wp-content/uploads/2025/09/foto-home-scaled.jpg).
- [Planos del concurso de la costanera del lago Lácar, páginas 24 y 25](https://concursocostaneralagolacar.canqn.org.ar/wp-content/uploads/2021/05/Bases-y-Condiciones_Concurso_Costanera_Lago_Lacar.pdf#page=24) y [plano del centro, página 2](https://www.alamosdelosandes.com.ar/assets/planos/alamosdelosandes-presentacion.pdf#page=2).
- [Patrimonio arquitectónico, repositorio de la Universidad Nacional del Comahue](https://rdi.uncoma.edu.ar/bitstream/handle/uncomaid/18691/patrimonio%20arquitect%C3%B3nico%20final%2010-08.pdf?isAllowed=y&sequence=1#page=40).
