# Expreso del bosque

[Ver la maqueta](https://franpiaggio.github.io/demos/bosque-expreso/) · [Partitura](compo.strudel) · [Bosque maqueta original](../bosque-maqueta/)

La locomotora 38 cruza un viaducto, pasa por la estación El Bosque y vuelve a aparecer entre los árboles al amanecer. Cada vuelta dura 32 ciclos de Strudel, unos 50,5 segundos. El piano toca las flores de la orilla izquierda y el arpegio enciende los hongos de la derecha.

Usá el botón de reproducción o tocá el fondo para arrancar. Podés tocar una nota sola con la música detenida.

| Control | Acción |
| --- | --- |
| Arrastrar | Girar la cámara y dejarla en ese lugar |
| Pellizcar o usar la rueda | Acercar o alejar |
| Cámara o V | Alternar recorrido, viaducto, orilla y estación. Después de mover la cámara a mano, vuelve al recorrido |
| Espacio | Iniciar o detener |
| Mayús + C | Abrir el editor de Strudel. Control + Enter evalúa los cambios |
| Mayús + F | Pantalla completa si el navegador lo permite |
| Mayús + H | Ocultar o mostrar los controles |

## Música

[compo.strudel](compo.strudel) es una copia idéntica de la pieza de [Bosque maqueta](../bosque-maqueta/compo.strudel). Se mantienen Strudel 1.3.0, los 38 ciclos por minuto, las diez capas y el [ambiente de agua, aves y hojas](../bosque-maqueta/audio/ambiente.m4a). Las dos versiones leen el mismo archivo de ambiente.

[score.js](score.js) conserva la clasificación por comentario de capa y las posiciones que entrega Strudel en cada evento. El jardín asocia cada una de las 164 notas escritas a un objeto. Cuando editás la partitura, el jardín vuelve a leer las posiciones. Los ecos vuelven a iluminar cada objeto con menor intensidad.

Los subgraves empujan el vapor, los ecos dibujan ondas en el río, las chispas levantan una bandada y las dos capas de ruido mueven hojas y polen. El tiempo musical dirige el desplazamiento por la vía y la transición entre tarde y noche.

## Desarrollo

Desde la raíz del repositorio, ejecutá `python3 -m http.server 47219 --bind 127.0.0.1` y abrí [localhost:47219/bosque-expreso/](http://localhost:47219/bosque-expreso/). Requiere WebGL 2 y conexión para Strudel y las muestras. Si cambiás la composición o la plantilla, regenerá la página con `python3 bosque-expreso/build.py`.

- [railway.js](railway.js), [train.js](train.js) y [station.js](station.js) construyen la vía, la locomotora con sus bielas, los coches y el andén.
- [land.js](land.js), [water.js](water.js), [garden.js](garden.js) y [air.js](air.js) generan el paisaje y animan los objetos.
- [camera.js](camera.js) y [optics.js](optics.js) definen el recorrido, la luz y el desenfoque de miniatura.

La escena se genera en el navegador con [Three.js r170](https://github.com/mrdoob/three.js/tree/r170), incluido con su [licencia MIT](vendor/LICENSE-three.txt).
