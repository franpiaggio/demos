# Hilo

[Abrir](https://franpiaggio.github.io/demos/tornasol/hilo/) · [Ritmo 1,5×](https://franpiaggio.github.io/demos/tornasol/hilo/?ritmo=1.5) · [Con las formas de la portada](https://franpiaggio.github.io/demos/tornasol/hilo/#7) · [Volver a Tornasol](../)

[<img src="cover.jpg" alt="Hilo, cintas de luz coral, amarilla y azul sobre fondo oscuro" width="100%">](https://franpiaggio.github.io/demos/tornasol/hilo/#7)

Un hilo de luz blanca cruza la oscuridad. Un pliegue lo abre en colores, cada color toma su camino, después se trenzan y vuelven a ser un solo hilo. El recorrido dura 80 segundos y se repite. La pieza completa está en [`index.html`](index.html): un fragment shader en WebGL 2, una sola pasada, sin texturas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Tocar | Suma el sonido y lanza un pulso que enciende el polvo. |
| Mantener y arrastrar | Sostener la cinta y tirar de ella. Cerca del dedo el espectro se abre más. Si tirás de más, se escapa. |
| Soltar | Pulsa la cinta como una cuerda. La nota depende de dónde soltaste: grave a la izquierda, aguda a la derecha. |
| `Espacio` | Pausar o reanudar. En pausa se puede seguir tirando de la luz. |
| `←` y `→` | Saltar al acto anterior o al siguiente. |
| `M` | Silenciar. |

Cada carga elige las formas al azar entre mil. Para repetir unas, agregá su número al final de la dirección, como en `#7`.

Para cambiar el ritmo del guion, agregá `?ritmo=` antes del número. Con `?ritmo=1.5` el recorrido dura 53 segundos. Las cintas se mueven igual: solo se acortan los cambios.

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Polvo en la oscuridad. Una chispa traza un hilo blanco de izquierda a derecha. Un bordón en mi. |
| 6 | Un pliegue recorre el hilo. A su paso se tiñe y se despliega en cinta. |
| 12 | De la cinta se despegan otras tres. El bordón se abre en acorde. |
| 46 | Las cintas se acercan y se enroscan. |
| 64 | Destello, un solo hilo, y otra chispa lo borra. |

## Cómo se construye un cuadro

1. **Seguir el guion.** `story()` convierte el segundo del recorrido en cuatro valores: espectro abierto, cintas separadas, trenza y destello. `unfold()` atrasa la apertura según la posición, así el pliegue viaja por el hilo. `reach()` da el tramo visible entre las dos chispas.
2. **Trazar la hoja.** `sheet()` devuelve un campo escalar. La cinta es la franja donde ese campo vale cerca de cero. Una onda larga la curva y `twist` cambia la pendiente. Donde la pendiente sube, la cinta se afina. Ahí mismo entran el dedo, que acerca la cinta hacia él, y el pulso, que la hace vibrar.
3. **Abrir el espectro.** `ribbon()` recorre doce longitudes de onda. Cada una corta el campo en un nivel apenas distinto. En el centro se superponen todas y se ve el color de la lámpara. En los bordes quedan separadas y aparece el arcoíris. Con el espectro cerrado todas pesan lo mismo y la luz es blanca.
4. **Sumar polvo y grano.** `dust()` reparte motas en tres planos. Las iluminan las cintas, el anillo del pulso y el destello. El grano cambia 24 veces por segundo y también desplaza las muestras del espectro, así las doce bandas no se notan.

No hay textos en pantalla. El reproductor repite los tiempos del guion en `acts` y `story` para los saltos de acto y el sonido. Si cambiás uno, cambiá el otro.

El sonido son seis voces de Web Audio. Tres sostienen el mi mientras la luz es una. Las otras tres completan el acorde cuando las cintas se separan y se apagan cuando vuelven. Un filtro se abre junto con el espectro.

Si el equipo no llega a 40 cuadros por segundo, `frame()` baja la resolución interna. Con `prefers-reduced-motion` la pieza arranca en pausa.

## Llevarlo a Shadertoy

El bloque `scene` de `index.html` usa la firma `mainImage` y solo necesita `iResolution`, `iTime` e `iMouse`. Pegalo en la pestaña **Image**. Ahí el mouse sostiene la cinta, `SEED` vale cero, el ritmo es 1 y no hay pulsos ni sonido.

Para probar otras formas, cambiá `FLOW` (dirección general), `BANDS` (muestras del espectro) o los anchos y tonos de las cuatro llamadas a `ribbon()` en `mainImage`.
