# Surco

[Ver el corto](https://franpiaggio.github.io/visualizador/demos/surco/) · [Ver el making of](https://franpiaggio.github.io/visualizador/demos/surco/?making-of) · [Abrir el GLSL](surco.glsl)

Un reflejo dorado recorre el fondo de un cañón. Cuando la cámara sube, una punta de diamante entra en cuadro y se ve dónde termina esa línea. El viaje empezó dentro del surco de un vinilo.

[![Fotograma de Surco](portada.webp)](https://franpiaggio.github.io/visualizador/demos/surco/)

## Del cañón a la bandeja

La imagen se calcula en una pasada de un único fragment shader GLSL ES 3.00. El visor WebGL 2 le pasa el tiempo y la resolución y dibuja un triángulo que cubre la pantalla. La cámara, las formas, los materiales y la luz están en el shader. La portada solo se usa en la galería.

- [El cañón](https://franpiaggio.github.io/visualizador/demos/surco/#surco) es el perfil en V de un surco visto desde adentro. La cámara sigue la curva del fondo. En el segundo 10,5 empieza a asomar el diamante. El encuadre mantiene esa entrada en vertical y en horizontal. Los reflejos fríos y cálidos del estudio ya se ven en las paredes desde el primer cuadro.
- [La púa](https://franpiaggio.github.io/visualizador/demos/surco/#pua) está en la escena desde el comienzo. La profundidad de cada rayo determina cuándo se ve por encima del relieve. El perfil del diamante tiene tres tramos curvos de sección elíptica. El shader calcula la refracción y hasta tres rebotes internos. El extremo del brazo se aplana sobre la unión con el diamante. Un segundo rayo busca el reflejo de la cápsula sobre el vinilo.
- [El disco](https://franpiaggio.github.io/visualizador/demos/surco/#vinilo) cambia de representación cuando el relieve se vuelve demasiado pequeño para distinguirlo. El cambio suaviza a la vez el color y la profundidad del surco para conservar el contacto con la púa. El filtro de las líneas de la espiral usa el ancho que ocupa un píxel sobre el disco. El brillo sigue la dirección de los surcos.
- [La bandeja](https://franpiaggio.github.io/visualizador/demos/surco/#plato) combina piezas torneadas, un brazo curvo, una base de madera y una etiqueta de tintas planas. La cámara se aleja durante unos 26 segundos. El giro se ve en cámara lenta y llega a unas 9 rpm en el plano general.

## Reproducir

El corto y su making of duran 56 segundos cada uno. También podés [empezar justo antes de la curva](https://franpiaggio.github.io/visualizador/demos/surco/#curva), tres segundos y medio antes de que asome la púa. Tocá para pausar o arrastrá en horizontal para ir a cualquier parte del plano. Con la barra espaciadora podés reanudarlo. Usá las flechas para moverte de a un segundo o de a un cuadro en pausa. Las teclas del 1 al 4 eligen los cuatro puntos del recorrido y R vuelve al inicio.

Para correrlo en local, ejecutá `python3 -m http.server 8000` desde la raíz del repositorio y abrí [Surco](http://localhost:8000/surco/). El visor requiere WebGL 2.

## Usar el shader por separado

Pegá [surco.glsl](surco.glsl) en el pase **Image** de Shadertoy. Solo usa `iResolution` e `iTime`. Dejá los cuatro canales vacíos.

| Opción | Valor por defecto | Qué cambia al poner 1 |
| --- | --- | --- |
| `STUDY` | 0 | Muestra el degradado, el relieve, las normales, la espiral y el despiece. |
| `CINEMA` | 0 | Muestrea la apertura y la exposición con entre dos y cuatro muestras por píxel. Puede tardar más que un cuadro en tiempo real. |

El archivo conserva la licencia MIT de las dos funciones reutilizadas para filtrar las franjas y calcular la reflectancia de Fresnel.
