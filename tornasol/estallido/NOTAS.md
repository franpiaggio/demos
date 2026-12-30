# Estallido

[Abrir](https://franpiaggio.github.io/demos/tornasol/estallido/) · [Con las formas de la portada](https://franpiaggio.github.io/demos/tornasol/estallido/#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Estallido, cintas de luz plegadas en un túnel de ocho gajos" width="100%">](https://franpiaggio.github.io/demos/tornasol/estallido/#7)

La misma luz que [Hilo](../hilo/), con otro recorrido. Corre sola, sin gestos, y cada etapa empuja más que la anterior hasta un estallido. Dura 62 segundos y se repite. La pieza completa está en [`index.html`](index.html): un fragment shader en WebGL 2, una sola pasada, sin texturas. El sonido se genera en el navegador.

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
| 0 | Una chispa traza un hilo blanco. |
| 3 | Un pliegue recorre el hilo, lo tiñe y lo despliega en cinta. |
| 7 | De la cinta se despegan otras tres. |
| 14 | El espectro se abre más. Arranca un pulso: cada golpe sacude las cintas y suelta un anillo que enciende el polvo. |
| 22 | Primer pliegue: la imagen se dobla en espejo. |
| 28 | Segundo pliegue: cuatro gajos. |
| 34 | Tercer pliegue: ocho gajos. Todo gira cada vez más rápido. |
| 40 | Túnel: las cintas salen del centro y aceleran. |
| 50 | El pulso llega a más de dos golpes por segundo y la luz del fondo crece. |
| 56 | Estallido. Blanco, un anillo y el polvo despedido. Después, oscuridad y de nuevo la chispa. |

## Qué cambia respecto de Hilo

- **El espacio se pliega.** `crease()` es un pliegue en espejo cuya línea de doblez entra desde fuera de la pantalla. Tres seguidos dan dos, cuatro y ocho gajos. Bajo los pliegues las cintas giran y derivan, así el dibujo no se repite.
- **Túnel.** El ángulo pasa a ser el largo de la cinta y el logaritmo del radio, su altura. El desplazamiento se acelera, así que las cintas salen del centro cada vez más rápido.
- **Pulso.** `beat()` da la cantidad de golpes y el tiempo desde el último. Va de 0,6 a 2,4 golpes por segundo. El reproductor repite la misma cuenta en `beats` para tocar una nota por golpe: el arpegio trepa la escala y al final dobla la octava.
- **Sin gestos.** No hay `iMouse` ni pulsos del dedo. La pendiente del campo sale de la torsión y no de derivadas de pantalla, así los pliegues no dejan costuras.

El resto es igual: `sheet()` traza la hoja, `ribbon()` abre el espectro en doce longitudes de onda y `dust()` suma el polvo. Si cambiás un tiempo en el shader, cambialo también en el reproductor.

## Llevarlo a Shadertoy

El bloque `scene` de `index.html` usa la firma `mainImage` y solo necesita `iResolution` e `iTime`. Pegalo en la pestaña **Image**. Ahí `SEED` vale cero, el ritmo es 1 y no hay sonido.
