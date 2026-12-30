# Oleaje

[Abrir](https://franpiaggio.github.io/demos/tornasol/oleaje/) · [Con las formas de la portada](https://franpiaggio.github.io/demos/tornasol/oleaje/#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Oleaje, olas de luz naranja y lila bajo un sol en el horizonte" width="100%">](https://franpiaggio.github.io/demos/tornasol/oleaje/#7)

Las mismas cintas que [Hilo](../hilo/), con otra técnica en la segunda mitad. Empiezan planas, vistas desde arriba. A los 12 segundos la cámara se inclina, el plano se vuelve un mar con relieve y el vuelo acelera hacia el sol. Corre sola, sin gestos. Dura 58 segundos y se repite. La pieza completa está en [`index.html`](index.html): un fragment shader en WebGL 2, una sola pasada, sin texturas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Tocar | El primer toque activa el sonido. Los siguientes lo apagan o lo prenden. El navegador no deja sonar sin un gesto. |
| `Espacio` | Pausar o reanudar. |
| `←` y `→` | Saltar a la etapa anterior o a la siguiente. |
| `M` | Silenciar. |

Cada carga elige las formas al azar entre mil. Para repetir unas, agregá su número al final de la dirección, como en `#7`. Para cambiar el ritmo del guion, agregá `?ritmo=` antes del número, como en `?ritmo=1.5`.

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Una chispa traza un hilo blanco en menos de dos segundos. |
| 1,5 | Un pliegue lo tiñe y lo despliega en cinta. |
| 3,5 | Se despegan otras tres cintas. Arranca un pulso que late en el brillo, sin mover nada. Las cintas se mueven el doble de rápido que en Hilo. |
| 12 | La cámara se inclina y gira hasta quedar de frente al sol. Las calles de cintas corren hacia él hasta donde alcanza la vista. |
| 17 | El suelo se levanta en olas. La cámara baja, planea a lo largo de las calles y las va cruzando en diagonal. |
| 27 | Un tramo de luz fría. |
| 40 | Carrera: el vuelo ya va a más de dos unidades por segundo y sigue acelerando. |
| 50 | La cámara sube hacia el sol, que crece hasta taparlo todo. |
| 56 | Blanco, oscuridad, polvo y de nuevo la chispa. |

## Cómo pasa de plano a relieve

No hay corte ni fundido. Desde el primer cuadro hay una cámara en perspectiva a una unidad de altura que mira derecho hacia abajo, así que la pantalla coincide con el suelo y la imagen es la de siempre. La transición es solo mover esa cámara.

1. **Calles.** `field()` repite las cuatro cintas en calles paralelas, cada una con otra fase. En el plano se ve una sola. Al inclinar la cámara aparecen las demás.
2. **Relieve.** `height()` levanta una loma bajo la cinta principal de cada calle. Usa las mismas `curve()` y `torsion()` que el dibujo, así la ola queda justo debajo de la luz.
3. **Rayo.** `mainImage` avanza el rayo contra el relieve hasta 72 pasos, con pasos más largos a medida que se aleja, y afina el contacto con cinco bisecciones. Si no toca ninguna ola, usa el plano. El rayo llega hasta el horizonte. Entre 7 y 10,5 unidades de la cámara, ya dentro de la bruma, `height()` aplana las olas de a poco. Así ninguna aparece de golpe al avanzar: crecen mientras se acercan.
4. **Agua.** La normal sale de `height()`. El suelo refleja el cielo y el sol con Fresnel y suma un velo tornasolado en los bordes. La distancia se funde con el horizonte.
5. **Cámara.** `path()` da la posición: avanza a lo largo de las calles, cada vez más rápido, y las cruza en diagonal con un vaivén lento. `heading()` saca el rumbo de ese recorrido y la cámara se ladea en las curvas. La altura sigue a `swell()`, una versión ensanchada y continua del relieve: sube de a poco al cruzar una ola y baja en el valle, siempre por encima de la cresta. Entre los segundos 24 y 34 deja de seguirla, y en la carrera final vuela a altura pareja. Todas las transiciones usan `ease()`, que arranca y frena sin quiebres.

El lado rojo del espectro cae del lado de la cámara. Sin eso, la cara visible de cada ola sería siempre la azul.

`beat()` da el pulso, de 1,2 a 2,8 golpes por segundo. El reproductor repite la cuenta en `beats` para tocar una nota por golpe. Si cambiás un tiempo en el shader, cambialo también en el reproductor.

## Llevarlo a Shadertoy

El bloque `scene` de `index.html` usa la firma `mainImage` y solo necesita `iResolution` e `iTime`. Pegalo en la pestaña **Image**. Ahí `SEED` vale cero, el ritmo es 1 y no hay sonido.

Es la pieza más pesada de la carpeta. Si el equipo no llega a 40 cuadros por segundo, `frame()` baja la resolución interna.
