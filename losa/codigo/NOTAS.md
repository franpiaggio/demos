# dune.glsl

[Abrir](https://franpiaggio.github.io/demos/losa/codigo/) · [Desde abajo de la losa](https://franpiaggio.github.io/demos/losa/codigo/#0) · [El shader](dune.glsl) · [Losa, la pieza original](../NOTAS.md) · [Volver al proyecto](../../)

[<img src="cover.jpg" alt="El desierto de pilares con los colores de las normales, la tormenta al fondo y el código del shader en la esquina" width="100%">](https://franpiaggio.github.io/demos/losa/codigo/)

Losa con su propio código en pantalla. Abajo a la derecha sube el fragmento que dibuja lo que se está viendo, con algunos valores en vivo. Arranca saliendo al desierto, con la tormenta al fondo. A los tres segundos la imagen se abre por capas, y después se vuelve a armar.

El shader es el de [Losa](../) y da la misma imagen. Está copiado en [`dune.glsl`](dune.glsl). `iTime` es el segundo del guion. Lo que se ve en pantalla son extractos: los mismos nombres y números, con menos casos.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. |
| `C` | Sacar o poner el código y las capas. |
| `←` y `→` | Saltar entre las doce partes. |
| `#34` en la dirección | Empezar en ese segundo del guion. |
| `?codigo=0` | Abrir sin el código. |

## Las capas

| Segundo del guion | Capa | Qué muestra |
| --- | --- | --- |
| 34 | normals | Hacia dónde mira cada superficie. |
| 36 | steps | Cuántos pasos dio cada rayo. Lo más claro costó más. Aparte se ve la escena cortada de costado y un rayo que avanza. |
| 38,2 | distance | Líneas a igual distancia de los pilares y de los huecos, y el relieve del muro de polvo. |
| 39,6 | occlusion | Cuánto aire hay alrededor de cada punto. |
| 40,9 | albedo | El material sin luz. |
| 42,2 | light | La luz sin material. |
| 43,6 | air | El cielo, la bruma y la tormenta, sin las superficies. |
| 45 | | Todo junto: la imagen terminada. |

La página empieza en el segundo 31,4 del guion. Lo de abajo de la losa viene después, cuando la vuelta sigue. Las capas pasan más lento que en Losa y el resto, un poco más rápido. La vuelta dura un poco menos de dos minutos.

## Cómo está hecho

1. **Las capas.** Es el shader de la escena con unas anotaciones que se agregan al armarlo: cada función deja guardado lo que calculó. La normal, el material, la luz y los pasos salen de la misma pasada que la imagen terminada, así que mostrarlos no cuesta más. Qué capa le toca a cada píxel depende de a qué distancia pegó su rayo.
2. **La línea del barrido.** Se dibuja al final, donde la distancia guardada en cada píxel cruza la del barrido. Por eso también recorre las siluetas.
3. **El corte.** Es `map()` sobre un plano vertical que pasa por la cámara. El radio de cada círculo es la distancia que devuelve en ese paso.
4. **El texto.** Es texto común de la página. En cada cuadro solo se mueve y cambia de opacidad, así el navegador no tiene que volver a acomodar nada.
5. **El arranque.** La primera imagen viene guardada en la página, así que se ve enseguida mientras se compila. La imagen terminada y las capas salen del mismo programa: hay uno solo pesado para compilar. Antes de mostrar la escena se dibujan unos cuadros a oscuras. El primero usa todos los programas, para que la placa los termine de preparar. Después se mide cuánto tarda y con eso se elige la resolución. Recién ahí arrancan juntos la cámara y el código.
6. **Sin tirones.** La resolución no busca el máximo. Tiene un tope, porque con más muestras la imagen ya no mejora, y baja solo si se pierden cuadros. `PESO` dice de antemano qué momentos cuestan más.
7. **La tormenta.** `over()` es lo único de la escena que cambió respecto de Losa: antes de buscar el muro de polvo mira si el rayo puede tocarlo. La imagen es la misma. En un M2 Pro, con 1,24 millones de muestras, el desierto del comienzo pasó de 5,3 a 3,2 milisegundos por cuadro.

## Llevarlo a otra pieza

Las piezas de Hormigón comparten las funciones base (`map`, `march`, `normalAt`, `occ`, `shade`, `trace`, `camera`, `grade`) y la tabla de la cámara. En [`index.html`](index.html) hay que copiar los estilos, el `<aside>`, los programas de las capas y el bloque `codigo`, y escribir dos cosas nuevas:

- **El bloque `guion`:** qué capas pasan, en qué segundo y qué fragmentos se muestran.
- **El bloque `capas`:** cómo se muestra cada resultado intermedio, y en qué línea de esa escena se guarda.
