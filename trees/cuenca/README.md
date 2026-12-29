# Cuenca

La cámara sube desde el pie de un lapacho, atraviesa las flores y se asoma al río. Al alcanzar los 505 metros, la red de afluentes repite el dibujo de las ramas. Al caer la noche, la luz recorre los cauces hacia la unión de tres ríos. Del agua emerge otro lapacho que echa raíces y florece. La cuenca es imaginaria.

Son 44 segundos en una sola toma. Un toque pausa o reanuda. Arrastrá en horizontal para recorrer el tiempo y tocá dos veces para volver al tronco. Al terminar queda el reflejo del segundo lapacho. Un toque vuelve a arrancar.

## Escena

- [film.js](film.js) calcula la trayectoria de la cámara con una interpolación cúbica y proyecta cada rama en perspectiva.
- [arbol.js](arbol.js) construye el primer lapacho con bifurcaciones a distintas alturas, dos guías y racimos de flores que se dan sombra entre sí. Comparte con Radial la simulación del viento.
- [river.js](river.js) define los cauces a partir de puntos de control. Al iniciar, calcula una textura con la distancia a la orilla, la vegetación y las sombras de las copas.
- [delta.js](delta.js) usa esa textura para dibujar el agua, las playas y el bosque. [grove.js](grove.js) calcula la superficie curva de cada copa en el búfer de profundidad y filtra el detalle según su tamaño en pantalla.
- [close.js](close.js) calcula la intersección de cada rayo con las ramas gruesas y usa la misma textura de corteza hasta la primera horqueta. Filtra las ramitas finas según su tamaño en pantalla.
- [night.js](night.js) calcula el avance de la luz en los cursos de agua y las estrellas en el cielo.
- [sap.js](sap.js) genera el segundo árbol. En cada bifurcación, la rama hija hereda la posición y el instante en que llega la savia.
- [rebirth.js](rebirth.js) proyecta la madera, las flores y su reflejo desde la misma cámara.
- [ranges.js](ranges.js) superpone cuatro perfiles de sierra con luz y bruma.
- [air.js](air.js) calcula la caída de los pétalos, el enfoque y la distorsión del reflejo en el agua.

La escena se dibuja en WebGL 2. Si el navegador no lo admite, [play.js](play.js) reproduce un render de la misma toma en la orientación de la pantalla.

Para inspeccionar un instante usá `?t=24&pausa=1`. El parámetro `?video=1` activa la reproducción de respaldo.
