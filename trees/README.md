# [Trees](https://franpiaggio.github.io/visualizador/trees/)

[![Tronco y copa dorada vistos desde abajo](cover.jpg)](https://franpiaggio.github.io/visualizador/trees/)

Seis vistas desde el pie de un árbol en flor. El encuadre de **Oro** sigue la primera imagen del [carrusel de @earthfever](https://www.instagram.com/p/Dg5Me66CLmu/), que acredita las imágenes a @mandalaexpert.

| Vista | Encuadre |
| --- | --- |
| [Oro](https://franpiaggio.github.io/visualizador/trees/?vista=oro) | La copa entera sobre el cielo azul. |
| [Bóveda](https://franpiaggio.github.io/visualizador/trees/?vista=boveda) | Las ramas se cruzan por encima de la cámara y salen del cuadro. |
| [Radial](https://franpiaggio.github.io/visualizador/trees/?vista=radial) | Tronco liso en primer plano y quince ramas que se abren desde la misma altura. |
| [Racimos](https://franpiaggio.github.io/visualizador/trees/?vista=racimos) | Flores agrupadas en las puntas de tallos largos. |
| [Contraluz](https://franpiaggio.github.io/visualizador/trees/?vista=contraluz) | El sol asoma entre las ramas a la derecha. |
| [Brote](https://franpiaggio.github.io/visualizador/trees/?vista=brote) | Hojas nuevas por delante de la floración. |

Tocá la pantalla para mostrar u ocultar los controles. Arrastrá para cambiar el ángulo, acercate con dos dedos o con la rueda y volvé al encuadre inicial con doble toque. El botón de capas permite aislar la madera o la floración.

Con teclado, usá las flechas o las teclas 1 a 6 para cambiar de vista. Espacio pausa o reanuda, R restablece la cámara, M cambia la capa, H oculta la interfaz y F alterna la pantalla completa cuando está disponible.

## Render

- [tree.js](tree.js) genera el árbol a partir de una semilla y puntos de control en perspectiva. Las bifurcaciones comparten sus extremos. Para estimar la sombra que recibe cada flor, se proyecta la copa en dirección a la luz al crear el árbol.
- [shaders.js](shaders.js) contiene los programas GLSL ES 3.00. El tronco se obtiene por intersección de rayos con una superficie cónica. Dos escalas de fracturas celulares y un campo de fibras dan relieve a la corteza. Las ramas, hojas y corolas se dibujan por instancias. El viento aumenta hacia los extremos. La última pasada ajusta foco, brillo y grano.
- [main.js](main.js) conecta WebGL 2 con el visor y ajusta la resolución durante el movimiento. La escena se calcula sin modelos, fotos ni texturas externas. La portada y las imágenes de respaldo se renderizaron con los mismos shaders. Si el navegador no ofrece WebGL 2, el visor abre los fotogramas fijos según la orientación de la pantalla y conserva el selector y el zoom.

Para correrlo en local, ejecutá `python3 -m http.server 8000` en la raíz del repositorio y abrí [localhost:8000/trees/](http://localhost:8000/trees/). Se puede fijar un fotograma con [vista, t en segundos y pausa](https://franpiaggio.github.io/visualizador/trees/?vista=oro&t=6&pausa=1).
