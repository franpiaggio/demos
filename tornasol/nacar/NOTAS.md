# Nácar

[Abrir la pieza](https://franpiaggio.github.io/demos/tornasol/nacar/#7) · [Tocar el capullo](https://franpiaggio.github.io/demos/tornasol/nacar/?desde=22#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Pétalos iridiscentes alrededor de un centro de polen dorado" width="100%">](https://franpiaggio.github.io/demos/tornasol/nacar/#7)

Una perla cae al agua. La onda se abre en colores y, al volver, forma diez pliegues. De cada pliegue sale un pétalo. La flor se abre en tres tiempos, suelta el polen y deja otra perla suspendida sobre el agua. La cámara la sigue hasta el lugar donde empezó la caída.

## Cómo tocar

- **Tocá el agua** para hacer ondas en el reflejo y tocar una nota de cristal. El primer toque activa el sonido.
- **Mantené el dedo sobre el capullo** para separar los pétalos de ese lado. Arrastrá hacia los costados para girar la vista. Al soltar, la flor vuelve a su recorrido.
- **Deslizá hacia arriba o hacia abajo** para recorrer ocho notas del acorde. La posición horizontal mueve el sonido entre los dos canales.
- **Tocá el parlante** para silenciar o volver a escuchar. En el teclado, **M** hace lo mismo, **Espacio** pausa y **←** y **→** saltan de escena.

El recorrido dura un minuto y se repite solo. Si tenés activada la opción de reducir movimiento, arranca en pausa sobre la flor abierta. Tocá la pantalla para empezar.

## El minuto

| Segundo | Imagen y sonido |
| --- | --- |
| 0 | La perla refleja el horizonte. Cuatro notas de cristal acompañan la caída. |
| 6,4 | El impacto levanta una corona de gotas. Las hebras de la perla se extienden en el agua. |
| 12 | La cámara mira desde arriba. El anillo se pliega en diez puntas y vuelve al centro. |
| 18 | El violonchelo retoma las cuatro notas mientras sube el capullo. |
| 24 | Se abren diez pétalos exteriores, ocho intermedios y seis interiores. |
| 42 | El polen se dispersa. La melodía vuelve una octava más arriba y aparece la perla. |
| 46 a 60 | La perla sube. El agua vuelve a quedar quieta y el último acorde enlaza con la caída. |

## Cómo está hecha

El [HTML](index.html) contiene el reproductor, la partitura de Web Audio y un fragment shader de WebGL 2 en una sola pasada, sin texturas. El bloque `scene` se puede pegar en **Image** de Shadertoy para ver el recorrido automático.

Cada pétalo tiene dos curvaturas. El shader lleva el rayo al sistema de coordenadas del pétalo y resuelve una ecuación cuadrática. De las dos intersecciones conserva la más cercana que cae dentro de la silueta. El color de cada hebra se forma con diez muestras del espectro. La pendiente de las ondas desvía un segundo rayo para dibujar el reflejo.

El reproductor envía al shader la posición y la fuerza del gesto, el giro y las últimas seis ondas. La partitura comparte el reloj con la imagen. Las notas que tocás con el dedo se suman a las cuerdas, el arpa y el cristal.

`?desde=22` entra en el segundo 22. `#7` fija la semilla de la portada. También funcionan los [parámetros de Tornasol](../NOTAS.md#variantes).

Si WebGL 2 no está disponible, el navegador carga [una grabación](recorrido.mp4) con la semilla 7. Conserva las notas al tocar, las ondas y el movimiento de la vista. En ese modo la apertura de los pétalos sigue la grabación.
