# Limbo

[Abrir](https://franpiaggio.github.io/visualizador/space/limbo/) · [La tormenta](https://franpiaggio.github.io/visualizador/space/limbo/#16) · [La luna](https://franpiaggio.github.io/visualizador/space/limbo/#38) · [Las torres](https://franpiaggio.github.io/visualizador/space/limbo/#61) · [El eclipse](https://franpiaggio.github.io/visualizador/space/limbo/#71) · [Volver a Space](../)

[<img src="cover.jpg" alt="Un planeta de nubes a contraluz, casi todo en sombra. Un anillo de cientos de hilos le pasa por delante y se corta donde cae la sombra del planeta" width="100%">](https://franpiaggio.github.io/visualizador/space/limbo/)

En astronomía el limbo es el borde visible de un planeta. Casi todo pasa ahí: donde la luz llega rasante, las nubes tienen volumen y el aire se tiñe.

Es un gigante de nubes con anillos, filmado en siete planos lentos y casi siempre de lejos. Hay algo muy chico cerca de algo enorme: una luna, tres naves, un relámpago.

Dura 80 segundos y corre sola, en bucle y sin sonido. Está entera en [`index.html`](index.html), sin modelos, imágenes ni librerías.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pasar al plano siguiente. En el tercio izquierdo, volver. |
| Mantener apretado | Frenar. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Cambiar de plano. |
| `Espacio` | Pausar o reanudar. |
| `#38` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## Los planos

| Segundo | Qué se ve |
| --- | --- |
| 0 | El anillo de canto es un hilo de luz. La cámara sube y se abre en cientos de vueltas. |
| 13 | Una tormenta que gira despacio, cruzada por la sombra del anillo. |
| 24 | La cara de noche. La luz atraviesa el anillo desde atrás y abajo hay relámpagos. |
| 35 | Al ras del anillo. Una luna barre un hueco y deja olas en los bordes. |
| 47 | El anillo pasa por delante del planeta. |
| 58 | Torres de nubes a contraluz. Tres naves cruzan el horizonte. |
| 68 | El sistema entero. La estrella se esconde atrás y queda un aro. |

## Cómo está hecho

1. **El mapa.** Al abrir se calculan seis caras de 1024 × 1024 con la altura, cuánto hierve cada zona y el color. Las bandas se dejan arrastrar treinta pasos por un viento con remolinos y siete tormentas las enroscan. De ahí salen las hebras. En un teléfono las caras son de 640.
2. **Nubes con volumen.** No es una esfera pintada. `campo()` junta la altura del mapa con un cubo de ruido hecho de bolas sobre bolas, y `camina()` avanza cada rayo hasta chocar con eso. Por eso las torres recortan el borde del planeta. En la tormenta y en las torres se suma un nivel más fino, y en las torres además se abultan las paredes.
3. **Sombras largas.** Desde cada punto se camina hacia la estrella para ver si algo la tapa. En el borde del día quedan prendidas solo las puntas.
4. **El aire.** `aire()` suma la bruma en unas pocas paradas a lo largo del rayo. La luz rasante pierde primero el azul: arriba llega blanca, más abajo dorada y al final roja. La misma cuenta tiñe el borde de la sombra que el planeta deja en el anillo.
5. **El anillo.** Es una sola línea de hasta 8192 valores, de adentro para afuera, con el espesor, el brillo y el color de cada hilo. Del lado de la luz refleja y del otro la deja pasar, así lo que era claro se vuelve negro. Cada hilo tira su sombra sobre las nubes.
6. **La luna del hueco.** `tejido()` ondula los bordes por donde la luna ya pasó y levanta picos que tiran sombra. Pasa de verdad: Cassini fotografió las olas de Dafne y las sombras del borde del anillo B de Saturno.
7. **Relámpagos.** Cada plano tiene los suyos, siempre en el mismo momento. Un golpe y tres réplicas que prenden la nube desde adentro.
8. **Cambiar de plano.** La luz se apaga como si pasara por el borde del planeta: dorada, roja, negra. El plano siguiente empieza al revés.
9. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores. Para eso guarda a qué distancia está cada punto, busca dónde caía antes de que se moviera la cámara y descarta lo que no coincide.
10. **Vertical y horizontal.** El guion trae una corrección de encuadre por plano para las pantallas altas.
11. **Tamaño justo.** La página trae una estimación de cuánto tarda cada plano. Al abrir prueba dos y ve cuánto más rápida o más lenta es la placa de ese equipo. La resolución cambia en el corte, a oscuras, y se corrige mientras corre.

## Referencias

- Un [video de lantian9454891](https://x.com/lantian9454891/status/2137545957700952391), por el contraluz y la manera de mostrar un planeta de lejos. El planeta y los encuadres son propios.
- Las fotos de Cassini en Saturno: el planeta tapando al Sol, las olas de Dafne y las sombras del anillo en el equinoccio.
