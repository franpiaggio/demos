# Sima

[Abrir](https://franpiaggio.github.io/visualizador/sima/) · [El ojo](https://franpiaggio.github.io/visualizador/sima/#16) · [El sol entre los puentes](https://franpiaggio.github.io/visualizador/sima/#29) · [Las costillas y la puerta](https://franpiaggio.github.io/visualizador/sima/#43) · [La escalera](https://franpiaggio.github.io/visualizador/sima/#50) · [Los huecos de cerca](https://franpiaggio.github.io/visualizador/sima/#55) · [El borde](https://franpiaggio.github.io/visualizador/sima/#61) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Sima. Un pozo de hormigón visto desde arriba, con un ojo redondo de anillos en la pared, un puente que entra en él y la misma estructura repetida más chica hacia el fondo" width="100%">](https://franpiaggio.github.io/visualizador/sima/)

Un pozo cuadrado de hormigón que no tiene fondo. Cada nivel es el de arriba, girado un cuarto de vuelta y 18% más chico, así que lo que abajo se ve diminuto es igual de gigante cuando la cámara llega. Las paredes tienen huecos que repiten el mismo dibujo adentro. En una hay un ojo de 380 metros, con anillos cada vez más chicos y más hondos, y un puente que entra en él. Una escalera con escalones de seis metros baja de terraza en terraza y tampoco termina.

La cámara cae casi todo el tiempo. En 74 segundos da seis vueltas al pozo y termina en un lugar 117 veces más chico que el del comienzo, idéntico.

Corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin modelos, texturas ni descargas. La luz se calcula al abrir la página. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las once partes. |
| `#29` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Caída libre por el medio del pozo. |
| 8 | La misma vista del comienzo, una vuelta más abajo. |
| 16 | El ojo de frente. Hay una sola persona, parada en el puente. |
| 23 | La cámara sigue cayendo y mira hacia arriba. |
| 29 | El sol entre los puentes. |
| 38 | Las torres y los bloques, en la bruma. |
| 43 | Las costillas, con la puerta en el medio. |
| 50 | La escalera que va de una terraza a la otra. |
| 55 | La pared de huecos, de cerca. |
| 61 | Pasa el borde de la terraza y vuelve a caer. |
| 74 | Seis vueltas más abajo, todo igual. |

## Cómo está hecho

El antialias temporal y el reproductor son los de [Losa](../losa/NOTAS.md). Esto es lo nuevo:

1. **La repetición.** Hay una sola pared, que cambia en cada uno de los cuatro giros: el ojo, los bloques, las torres y las costillas. Todo lo demás es un cuarto de vuelta y una multiplicación por 0,82, hacia arriba y hacia abajo. Cada cuatro niveles el giro se completa, y la vuelta entera es una copia exacta de la anterior, con la luz incluida.
2. **Los rayos.** Todo son cajas, salvo el ojo, que son cilindros. Cada rayo se resuelve con cuentas exactas, sin marchar. Va nivel por nivel en la dirección en que apunta y corta cuando lo que falta queda más lejos de lo que ya tocó.
3. **Los huecos.** Son una alfombra de Sierpinski con profundidad: cada cuadrado tiene un hueco en el tercio del medio, los ocho cuadrados de alrededor hacen lo mismo y en el fondo de cada hueco empieza otra vez. Se calculan solo en la cara que toca el rayo, y cada tamaño se apaga antes de volverse más fino que un píxel.
4. **La luz que rebota.** Al abrir la página salen rayos desde cada punto de cada cara, en todas las direcciones. Lo que tocan devuelve la luz que ya tenía guardada, y en ocho pasadas se suman los rebotes. Queda en una textura de 768 × 930, o de la mitad en el teléfono. Alcanza con una sola vuelta del pozo, porque las demás son iguales.
5. **Las sombras.** En los bordes se sigue un rayo hasta un punto al azar del disco del sol, que tiene el tamaño del real. Donde la sombra es muy blanda se usa la luz guardada, que no tiene grano.
6. **La bruma.** Es más densa cuanto más abajo, en la misma proporción en que se achica el pozo, así que a cada escala se ve igual. El sol que llega a cada punto del aire está en un volumen de 96 × 96 × 160 que cubre una vuelta. La altura va en logaritmo: al terminar abajo empieza otra vez arriba.
7. **La inclinación del sol.** Entra más empinado que las paredes. Si no, a los niveles de abajo no llegaría nunca.
8. **El bucle.** La altura de la cámara también va en logaritmo, y baja siempre en la misma proporción. Cada cuadro se calcula como si estuviera en la primera vuelta, para que los números no pierdan precisión. La historia del antialias descuenta el cambio de tamaño al cerrar el bucle.
9. **La persona.** Hay una cada seis vueltas, así que nunca se ven dos. La cámara no pasa a menos de 130 metros.
10. **El arranque.** Antes de mostrar nada mide cinco momentos del recorrido y elige cuántas muestras calcular en ese equipo.
11. **Sonido.** Un acorde que baja siempre y no llega nunca: cuando una voz se pierde en lo grave, otra entra arriba. Baja media octava por vuelta y sigue a la cámara. Encima hay una piedra que rebota de nivel en nivel, y cada golpe llega antes, más agudo y más débil que el anterior.

## Referencias

- La [alfombra de Sierpinski](https://en.wikipedia.org/wiki/Sierpi%C5%84ski_carpet), de Wacław Sierpiński (1916).
- Las [*Cárceles*](https://en.wikipedia.org/wiki/Carceri_d%27invenzione), de Giovanni Battista Piranesi (1750), por los puentes y las escaleras que no llevan a ningún lado.
- El sonido que baja sin fin es de Roger Shepard, y la versión continua, de Jean-Claude Risset. En [Wikipedia](https://en.wikipedia.org/wiki/Shepard_tone).
- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
