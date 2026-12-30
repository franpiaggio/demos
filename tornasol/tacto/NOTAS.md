# Tacto

[Tocar las láminas](https://franpiaggio.github.io/demos/tornasol/tacto/) · [Volver a Tornasol](../)

Las cincuenta láminas de [Láminas](../laminas/), para tocar. Son el mismo shader 2D y las mismas composiciones, en las mismas ocho familias, y cada familia responde al dedo a su manera. Al soltar, todo vuelve solo a su lugar. No tiene sonido.

## Qué hace el dedo en cada familia

| Familia | Apoyar y arrastrar | Un toque corto |
| --- | --- | --- |
| Brasa | La luz del valle sigue al dedo. | La luz se aviva. |
| Prisma | Los velos se encienden donde tocás, el arco iris se abre y el foco corre por su curva hasta ahí. | El foco destella. |
| Aurora | Donde tocás, los trazos entran en foco: más finos y más encendidos. | Un fogonazo en ese lugar. |
| Trama | Los puntos se encienden bajo el dedo y quedan prendidos un rato por donde pasó. | Suelta un aro de puntos que se abre. |
| Cometa | La estela se arquea para pasar por donde está el dedo. | Saltan chispas. |
| Seda | Se estira desde donde se la agarra y vuelve como una cuerda. El lustre gira con el dedo. Con varios dedos, hasta cuatro agarres. | — |
| Bruma | El cauce se abre bajo el dedo y la luz corre por la orilla hasta él. | El foco se aviva. |
| Destello | El dedo mueve el sol: las laderas encendidas cambian de lado y los destellos se juntan cerca. | Suelta una onda en el agua. |

En cualquier familia, un toque corto también muestra los controles. Con mouse alcanza con pasar por encima: el cursor pesa un poco menos que un dedo apoyado.

El grano y el polvo no responden: son la película, y lo que se mueve es la luz.

## Cómo se recorre

- El índice muestra las cincuenta miniaturas por familia. Tocar una la abre a pantalla completa.
- La plantilla se cambia con las flechas de abajo o con las del teclado. Deslizar ya no la cambia, porque el dedo ahora juega con la lámina. Cada paso cambia también de familia, así que cambia la manera de responder.
- Los círculos, o arriba y abajo en el teclado, cambian el color entre los de su familia.
- La dirección guarda la lámina y el color: `#27` o `#27-3`.
- Escape, el botón de cerrar o atrás vuelven al índice.

## Cómo está hecho

La página lleva la cuenta del dedo y se la pasa al shader en unos pocos uniformes. Las medidas van con el centro de la pantalla en cero y el lado corto midiendo uno.

| Uniforme | Qué lleva |
| --- | --- |
| `iFinger` | Dónde está el dedo (x, y), cuánto pesa (de 0 a 1) y el fogonazo del último toque. |
| `iTap` | Dónde fue el último toque corto (x, y) y hace cuánto. |
| `iTrail[8]` | Por dónde pasó el dedo: ocho migas (x, y) con lo que les queda de fuerza. |
| `iPull[4]`, `iPress` | Para Seda: dónde se agarró cada dedo (x, y), cuánto tiró (x, y) y cuánto está apoyado. |
| `iRing[3]` | Para Destello: centro (x, y), radio y fuerza de cada onda. |

El peso del dedo sube rápido al apoyarlo y baja despacio al soltar. Como cada familia mezcla su estado de reposo con el del dedo según ese peso, lo que el dedo movió vuelve solo y sin golpe. La posición lo sigue sin saltar. Seda es la única con resorte: el agarre vuelve con poca vibración y el tirón está limitado a 0,24 lados cortos, porque más que eso la lámina se pliega sobre sí misma.

Con `prefers-reduced-motion` las láminas no se mueven solas, pero siguen respondiendo al dedo.
