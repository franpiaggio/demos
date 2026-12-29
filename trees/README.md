# [Trees](https://franpiaggio.github.io/visualizador/trees/escenas/)

**[Cuenca](https://franpiaggio.github.io/visualizador/trees/cuenca/)** · Desde las ramas de un lapacho hasta la confluencia de tres ríos. Una toma continua de 44 segundos. [Código y controles](cuenca/)

## [Radial](https://franpiaggio.github.io/visualizador/trees/)

[![Lapacho rosado visto desde abajo, con ramas radiales](cover.jpg?v=5)](https://franpiaggio.github.io/visualizador/trees/)

**[Iniciar la demo](https://franpiaggio.github.io/visualizador/trees/?demo=1)** · [Lapacho rosa](https://franpiaggio.github.io/visualizador/trees/?vista=boveda&color=rosa&demo=1) · [Jacarandá](https://franpiaggio.github.io/visualizador/trees/?vista=radial&color=lila&demo=1) · [Brisa, primer plano con cámara fija (11 s)](https://franpiaggio.github.io/visualizador/trees/Trees-Brisa.mp4)

La demo abre en **Radial** con el color **Lapacho rosa**. Hay seis vistas desde el pie del árbol. El encuadre de **Oro** sigue la primera imagen del [carrusel de @earthfever](https://www.instagram.com/p/Dg5Me66CLmu/), que acredita las imágenes a @mandalaexpert.

| Vista | Encuadre |
| --- | --- |
| [Oro](https://franpiaggio.github.io/visualizador/trees/?vista=oro&color=oro) | La copa entera sobre el cielo azul. |
| [Bóveda](https://franpiaggio.github.io/visualizador/trees/?vista=boveda) | Las ramas se cruzan por encima de la cámara y salen del cuadro. |
| [Radial](https://franpiaggio.github.io/visualizador/trees/?vista=radial) | Tronco liso en primer plano y quince ramas que se abren desde la misma altura. |
| [Racimos](https://franpiaggio.github.io/visualizador/trees/?vista=racimos) | Flores agrupadas en las puntas de tallos largos. |
| [Contraluz](https://franpiaggio.github.io/visualizador/trees/?vista=contraluz) | El sol asoma entre las ramas a la derecha. |
| [Brote](https://franpiaggio.github.io/visualizador/trees/?vista=brote) | Hojas nuevas por delante de la floración. |

## Controles

La escena arranca sin texto ni controles visibles. Tocá una vez para iniciar el recorrido y mostrar los íconos, o mové el mouse para verlos. La cámara da una vuelta en 28 segundos, sube hacia la primera bifurcación y baja por la otra cara del tronco. Otro toque pausa la escena. Con doble toque volvés al pie del árbol.

- El círculo de color cambia la floración entre oro, lapacho rosa, jacarandá, cobre, verde y marfil. La elección se mantiene al cambiar de vista.
- Arrastrá para corregir el encuadre y usá dos dedos o la rueda para acercarte.
- Con las flechas o las teclas 1 a 6 cambiás de vista. Espacio inicia o pausa, R vuelve al inicio, C cambia de paleta, M alterna madera, flores y árbol completo, H oculta la interfaz y F activa la pantalla completa cuando está disponible.

## Render

[tree.js](tree.js) genera cada árbol a partir de una semilla. Las bifurcaciones comparten sus extremos y las hojas nacen de los mismos brotes que las flores. Al crear la copa se proyectan las flores en dirección al sol para estimar cuánta luz recibe cada una. La cámara se mueve en 3D y ajusta la distancia focal y el punto de fuga para conservar la unión de las ramas dentro del cuadro.

[wind.js](wind.js) calcula la respuesta de la madera a una serie de ráfagas con distintas direcciones y duraciones. Cada rama hereda el giro de la anterior. El grosor de la rama y la longitud que sostiene determinan cuánto cede. Las flores y hojas de un brote comparten el movimiento de su tallo. La CPU calcula las articulaciones y WebGL 2 lee su posición y orientación desde una textura de datos generada en memoria.

[shaders.js](shaders.js) contiene los programas GLSL ES 3.00. El tronco se calcula por intersección de rayos con una superficie cónica. Dos escalas de fracturas celulares y un campo de fibras dan relieve a la corteza. Las ramas, hojas y corolas se dibujan por instancias. La nervadura central de cada hoja se dobla en cuatro tramos de longitud constante. Las dos mitades pueden plegarse con el viento. Las flores se ordenan por profundidad y pierden detalle gradualmente cuando ocupan pocos píxeles para evitar el parpadeo. La última pasada ajusta foco, brillo y grano.

[main.js](main.js) ajusta la resolución durante el movimiento. WebGL 2 genera la escena sin modelos, fotos ni texturas externas. Si el navegador carece de WebGL 2, [backup.js](backup.js) muestra una imagen de cada vista y reproduce la órbita de Radial en la vista inicial y la de Oro en las demás vistas al tocar la pantalla. En este modo las paletas se aplican sobre el render y el control de capas queda oculto. El video se descarga solo al iniciar el recorrido en ese modo.

Para correrlo en local, ejecutá `python3 -m http.server 8000` en la raíz del repositorio y abrí [localhost:8000/trees/](http://localhost:8000/trees/). Para inspeccionar un ángulo en WebGL 2, fijá [vista, color, tiempo en segundos y pausa](https://franpiaggio.github.io/visualizador/trees/?vista=racimos&color=rojo&t=14&pausa=1).

Para comprobar las uniones, la longitud de cada rama y el cierre del ciclo en las seis vistas, ejecutá `node --test trees/wind.test.mjs` desde la raíz con Node 22.7 o posterior.
