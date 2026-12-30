---
name: strudel-visuals
description: Vincular eventos de Strudel con una escena 2D o 3D de Demos. Usar al modificar la reacción a una nota, sus ecos, el resaltado de código o la sincronización de la partitura.
---

# De la partitura al dibujo

Proyecto de [Francisco Piaggio](https://github.com/franpiaggio) · [Demos musicales](../../NOTAS.md#siete-formas-de-escuchar-la-misma-pieza)

## Seguir una nota

1. Abrir el `compo.strudel` de la demo elegida. En [Sonar](../../sonar/compo.strudel), el motivo de piano empieza con `e5 f#5 b4 e5`. Ubicar el comentario de capa que precede al patrón. `classify` lo usa para distinguir el motivo del arpegio y de los ecos.
2. Seguir [`sonar/main.js`](../../sonar/main.js) desde `mirror.onDraw` hasta `onHap`. Conservar la llamada al dibujado original del editor. Usar `context.locations` para relacionar cada evento con su tramo de código.
3. Distinguir una nota activa de un ataque nuevo. Para resaltar, consultar `isActive(time)`. Para disparar una onda una sola vez, comprobar `hasOnset()`, esperar a que llegue `whole.begin` y registrar el evento en `seen`. Mantener el filtro de eventos viejos al reevaluar.
4. Seguir el evento hasta la escena. En [`sonar/scene3d.js`](../../sonar/scene3d.js) cambia la luz de un pilar. En [`archipielago/map.js`](../../archipielago/map.js) cambia la altura del terreno. Ajustar la duración del gesto en el dibujo si la intención es conservar el sonido.

## Probar cambios

- Para modificar la partitura, editar `compo.strudel` y correr `python3 build.py` en esa carpeta. El script reemplaza `{{CODE}}` en `template.html`. Las siete demos tienen copias independientes.
- Para evaluar una idea al vuelo, abrir el editor con `Shift+C`. Guardar en la fuente cualquier cambio que deba sobrevivir a una recarga.
- Probar el primer ataque, una nota sostenida, una pausa y un reinicio. Revisar que el sonido empiece tras un gesto, que cada ataque dispare el efecto esperado y que los ecos coincidan con la partitura. Verificar que las otras capas conserven su comportamiento.
