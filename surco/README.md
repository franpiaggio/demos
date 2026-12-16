# Surco

[Ver el corto](https://franpiaggio.github.io/visualizador/demos/surco/) · [Ver el making of](https://franpiaggio.github.io/visualizador/demos/surco/?making-of) · [Abrir el GLSL](surco.glsl)

La cámara avanza entre dos paredes de roca. Cuando sube, las montañas se repiten hasta el horizonte y una punta de diamante entra en cuadro. La última vuelta del disco revela una pequeña versión del paisaje en la etiqueta.

[![Fotograma de Surco](portada.webp)](https://franpiaggio.github.io/visualizador/demos/surco/)

## Del cañón a la bandeja

La imagen se calcula en una pasada de un único fragment shader GLSL ES 3.00. El visor WebGL 2 le pasa el tiempo y la resolución y dibuja un triángulo que cubre la pantalla. La cámara, las formas, los materiales y la luz están en el shader. La portada solo se usa en la galería.

- [El cañón](https://franpiaggio.github.io/visualizador/demos/surco/#surco) nace de un perfil en V. El shader exagera su profundidad, añade erosión y recorre la superficie con un rayo por píxel. La distancia hasta la intersección determina la bruma.
- [La púa](https://franpiaggio.github.io/visualizador/demos/surco/#pua) marca el cambio a milímetros. El diamante se corta con planos y se calcula la refracción y hasta tres rebotes internos. Un segundo rayo busca el reflejo de la cápsula sobre el vinilo.
- [El disco](https://franpiaggio.github.io/visualizador/demos/surco/#vinilo) cambia de representación cuando el relieve se vuelve demasiado pequeño para distinguirlo. El filtro de las líneas de la espiral usa el ancho que ocupa un píxel sobre el disco. El brillo sigue la dirección de los surcos.
- [La bandeja](https://franpiaggio.github.io/visualizador/demos/surco/#plato) combina piezas torneadas, un brazo curvo, una base de madera y una etiqueta de tintas planas. El disco acelera hasta 33⅓ rpm. La primera parte del plano juega con la escala y el tiempo.

## Reproducir

El corto y su making of duran 24 segundos. Tocá para pausar o arrastrá en horizontal para ir a cualquier parte del plano. Con la barra espaciadora podés reanudarlo. Usá las flechas para moverte de a un segundo o de a un cuadro en pausa. Las teclas del 1 al 4 eligen los cuatro puntos del recorrido y R vuelve al inicio.

Para correrlo en local, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Surco](http://localhost:8000/surco/). El visor requiere WebGL 2.

## Usar el shader por separado

Pegá [surco.glsl](surco.glsl) en el pase **Image** de Shadertoy. Solo usa `iResolution` e `iTime`. Dejá los cuatro canales vacíos.

| Opción | Valor por defecto | Qué cambia al poner 1 |
| --- | --- | --- |
| `STUDY` | 0 | Muestra el degradado, el relieve, las normales, la espiral y el despiece. |
| `CINEMA` | 0 | Muestrea la apertura y la exposición con entre dos y ocho muestras por píxel. Puede tardar más que un cuadro en tiempo real. |

El archivo conserva la licencia MIT de las dos funciones reutilizadas para filtrar las franjas y calcular la reflectancia de Fresnel.
