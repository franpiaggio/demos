# [Trees](https://franpiaggio.github.io/visualizador/trees/)

[![Tronco y copa dorada vistos desde abajo](cover.jpg)](https://franpiaggio.github.io/visualizador/trees/)

**[Iniciar la demo](https://franpiaggio.github.io/visualizador/trees/?demo=1)** · [Lapacho rosa](https://franpiaggio.github.io/visualizador/trees/?vista=boveda&color=rosa&demo=1) · [Jacarandá](https://franpiaggio.github.io/visualizador/trees/?vista=radial&color=lila&demo=1)

Seis vistas desde el pie de un árbol en flor. El encuadre de **Oro** sigue la primera imagen del [carrusel de @earthfever](https://www.instagram.com/p/Dg5Me66CLmu/), que acredita las imágenes a @mandalaexpert.

| Vista | Encuadre |
| --- | --- |
| [Oro](https://franpiaggio.github.io/visualizador/trees/?vista=oro) | La copa entera sobre el cielo azul. |
| [Bóveda](https://franpiaggio.github.io/visualizador/trees/?vista=boveda) | Las ramas se cruzan por encima de la cámara y salen del cuadro. |
| [Radial](https://franpiaggio.github.io/visualizador/trees/?vista=radial) | Tronco liso en primer plano y quince ramas que se abren desde la misma altura. |
| [Racimos](https://franpiaggio.github.io/visualizador/trees/?vista=racimos) | Flores agrupadas en las puntas de tallos largos. |
| [Contraluz](https://franpiaggio.github.io/visualizador/trees/?vista=contraluz) | El sol asoma entre las ramas a la derecha. |
| [Brote](https://franpiaggio.github.io/visualizador/trees/?vista=brote) | Hojas nuevas por delante de la floración. |

## Controles

Tocá una vez para iniciar el recorrido. La cámara da una vuelta en 28 segundos, sube hacia la primera bifurcación y baja por la otra cara del tronco. Otro toque pausa la escena. Con doble toque volvés al pie del árbol.

- El círculo de color cambia la floración entre oro, lapacho rosa, jacarandá, cobre, verde y marfil. La elección se mantiene al cambiar de vista.
- Arrastrá para corregir el encuadre y usá dos dedos o la rueda para acercarte.
- Con las flechas o las teclas 1 a 6 cambiás de vista. Espacio inicia o pausa, R vuelve al inicio, C cambia de paleta, M alterna madera, flores y árbol completo, H oculta la interfaz y F activa la pantalla completa cuando está disponible.

## Render

[tree.js](tree.js) genera cada árbol a partir de una semilla. Las bifurcaciones comparten sus extremos y las hojas nacen de los mismos brotes que las flores. Al crear la copa se proyectan las flores en dirección al sol para estimar cuánta luz recibe cada una. La cámara se mueve en 3D y ajusta la distancia focal y el punto de fuga para conservar la unión de las ramas dentro del cuadro.

[shaders.js](shaders.js) contiene los programas GLSL ES 3.00. El tronco se calcula por intersección de rayos con una superficie cónica. Dos escalas de fracturas celulares y un campo de fibras dan relieve a la corteza. Las ramas, hojas y corolas se dibujan por instancias. La posición de cada rama en reposo determina cuándo le llega la ráfaga. Cada hoja tiene cuatro segmentos que le permiten flexionarse y torcerse desde su base. La última pasada ajusta foco, brillo y grano.

[main.js](main.js) ajusta la resolución durante el movimiento. WebGL 2 genera la escena sin modelos, fotos ni texturas externas. Si el navegador carece de WebGL 2, [backup.js](backup.js) muestra una imagen de cada vista y reproduce la órbita de Oro al tocar la pantalla. En este modo las paletas se aplican sobre el render y el control de capas queda oculto. El video se descarga solo al iniciar el recorrido en ese modo.

Para correrlo en local, ejecutá `python3 -m http.server 8000` en la raíz del repositorio y abrí [localhost:8000/trees/](http://localhost:8000/trees/). Para inspeccionar un ángulo en WebGL 2, fijá [vista, color, tiempo en segundos y pausa](https://franpiaggio.github.io/visualizador/trees/?vista=racimos&color=rojo&t=14&pausa=1).
