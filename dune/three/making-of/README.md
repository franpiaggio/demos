# Dune · Making of

[Ver desde el inicio](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/) · [Ver el corto](https://franpiaggio.github.io/visualizador/demos/dune/three/) · [Leer el shader](making.frag)

El plano abre con el carguero en órbita. Un barrido desde el sol revela las normales de las superficies. A los cuatro segundos solo queda el [degradado RGB](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#uv).

El degradado usa el eje horizontal para el rojo y el vertical para el verde. El azul varía con el tiempo. Cuando aparece la esfera, los mismos tres canales pasan a representar la orientación de su superficie.

El perfil del carguero se alarga y se ahueca. Dentro del transporte, cada color representa la distancia que recorre el rayo al atravesar un elipsoide. En el desierto, las líneas unen puntos a la misma altura. Un último barrido hace crecer las placas sobre el cuerpo del gusano.

El reproductor usa el mismo [renderer de Three.js](../renderer.js) que el corto. Cada cuadro se calcula en una pasada, sin texturas ni video.

Tocá para pausar. Arrastrá horizontalmente para recorrer el plano. En pausa, las flechas avanzan o retroceden de a un fotograma. Con Shift saltan un segundo. Con R volvés al plano inicial del carguero. Las teclas del 1 al 8 eligen una etapa.

| Tecla | Etapa |
| --- | --- |
| 1 | [Degradado](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#uv) |
| 2 | [Planeta](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#planeta) |
| 3 | [Carguero](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#carguero) |
| 4 | [Flota](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#flota) |
| 5 | [Descenso](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#descenso) |
| 6 | [Dunas](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#dunas) |
| 7 | [Gusano](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#gusano) |
| 8 | [Ciudad](https://franpiaggio.github.io/visualizador/demos/dune/three/making-of/#ciudad) |
