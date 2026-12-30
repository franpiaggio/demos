# Mole

[Abrir](https://franpiaggio.github.io/demos/mole/) · [En el muro](https://franpiaggio.github.io/demos/mole/#28) · [En el pozo](https://franpiaggio.github.io/demos/mole/#62) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Mole, cuchillas de hormigón en arco sobre agua negra y un ojo de luz al fondo" width="100%">](https://franpiaggio.github.io/demos/mole/)

Una toma continua por un memorial de hormigón que no existe. Las cuchillas miden 400 metros y el muro no se termina de ver. Una persona parada al lado de un farol da la medida. La referencia son los memoriales yugoslavos de los sesenta y setenta: aletas radiales, facetas, muros partidos. Ninguna forma copia un monumento real.

Dura 84 segundos y corre sola, en bucle. El mundo se repite cada 1340 metros, así que el final es el principio y no hay corte. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las siete partes. |
| `#28` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Costillar de cuchillas sobre agua negra. Al fondo, algo que parece un sol. |
| 13 | La cámara entra en el haz de luz. El sol resulta ser un agujero en un muro. |
| 24 | El muro se parte en dos mitades, de arriba abajo. |
| 38 | Pasaje entre las dos mitades, a ocho metros del hormigón. |
| 43 | Nave de columnas con ménsulas que se abren en bóveda. Un haz por cada óculo. |
| 58 | Pozo de galerías de 430 metros. Adentro cuelga una estrella de cinco cuchillas desparejas. |
| 75 | Salida por un corte triangular, otra vez al costillar. |

## Cómo está hecho

1. **Volúmenes.** Todo son distancias a planos, sin mallas. `map()` divide el mundo en cinco tramos a lo largo del recorrido y calcula sólo los que están cerca. `plate()` rebaja los cantos de cada placa y de ahí salen las facetas.
2. **Haces sin ruido.** Cada haz es un cilindro oblicuo. Proyectado en el plano de su agujero, el rayo es una recta que corta un círculo, así que `tube()` da el tramo iluminado exacto. La sombra de la estrella dentro del haz se resta de la misma forma, con cinco franjas.
3. **Hormigón.** `concrete()` arma paños de 6 por 3 metros, juntas, tablas de encofrado, agujeros de los tensores y años de agua chorreando. Cada detalle desaparece cuando ocupa menos de un píxel.
4. **Antialias temporal y aumento.** La escena se calcula con menos píxeles que la pantalla, corridos un poco distinto en cada cuadro. La segunda pasada busca dónde estaba cada punto en el cuadro anterior y suma la muestra nueva en su lugar exacto, en una imagen del tamaño de la pantalla. En los reflejos usa la distancia del rayo completo, para que el agua tampoco tiemble.
5. **Cámara.** Una spline cúbica periódica con trece claves. El programa del antialias lee el mismo bloque, marcado como `<camara>`.
6. **Sonido.** Bordón en mi, viento, golpes lejanos y una reverberación de nueve segundos. El acorde grave crece cuando se abre el muro.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`), la luz proyectada por un óculo (`volumes/03`) y la reproyección con distancia virtual en reflejos (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
