# Velador

[In English](NOTES.md)

[Abrir](https://franpiaggio.github.io/demos/velador/) · [Los balcones](https://franpiaggio.github.io/demos/velador/#9) · [La pieza](https://franpiaggio.github.io/demos/velador/#18) · [La mesa](https://franpiaggio.github.io/demos/velador/#31) · [La plaza](https://franpiaggio.github.io/demos/velador/#40.8) · [Debug](https://franpiaggio.github.io/demos/velador/debug/) · [Todas las demos](../)

[<img src="cover.jpg" alt="La luna llena sobre un edificio de noche, con algunas ventanas encendidas" width="100%">](https://franpiaggio.github.io/demos/velador/)

La luna llena sobre un edificio, de noche. La cámara sube por los balcones, entra en una pieza del séptimo piso y ahí se entiende: sobre la mesa hay una maqueta de ese mismo edificio, y la luna es el velador que la alumbra.

Después se acerca a la maqueta, baja a la plaza y mira para arriba. La luna está otra vez en el cielo.

Es una sola toma de 44 segundos, en bucle, sin personas y sin sonido. No es un fragment shader como [Fanal](../fanal/): son mallas con la luz calculada de antemano. La primera vez baja unos 17 MB.

| Gesto o tecla | Acción |
| --- | --- |
| Toque | Pausar o seguir. |
| Mantener apretado | Frenar mientras dura. |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| `←` y `→` | Saltar de un momento a otro. |
| `Espacio` | Pausar o seguir. |
| `#31` en la dirección | Empezar en ese segundo. |
| `?speed=1.5` | Acelerar el recorrido. |
| `D` | Abrir el modo debug. |

## Modo debug

[<img src="debug/cover.jpg" alt="La misma mesa partida al medio: a la izquierda el cuadro final y a la derecha la malla de triángulos" width="100%">](https://franpiaggio.github.io/demos/velador/debug/)

[Abrir el modo debug](https://franpiaggio.github.io/demos/velador/debug/). También se abre con la tecla `D` o con `?debug` en la dirección. Está en [`debug.js`](debug.js), que se baja solo cuando hace falta.

El panel está en inglés.

- **Vistas.** Wireframe, Clay, Normals, Depth y Draw calls, con un divisor para compararlas con el cuadro final. En la malla, lo dorado es la pieza y lo azul es la ciudad. En Depth, cada diez curvas la distancia se duplica, y la más clara es donde está el foco. En Draw calls, cada color es una llamada de dibujo.
- **Free camera.** En primera persona y sin paredes. En el celular se camina con la palanca de la izquierda, se mira arrastrando en cualquier otro lado y hay dos botones para subir y bajar. En la computadora, con las teclas de abajo y el mouse: un clic lo captura y `Esc` lo suelta. La velocidad acompaña el tamaño del lugar, así que al acercarte a la maqueta te achicás con ella y podés entrar en su calle, subir al séptimo y encontrar otra maqueta en la mesa. El foco se ajusta solo a lo que tenés adelante, y el recorrido de la toma queda dibujado como una línea.
- **Layers.** Texturas, relieve, luz calculada, luz de la luna, reflejos, foco, resplandor y suavizado, cada una se apaga por separado.
- **Tiempos.** La línea de abajo guarda lo que tarda la placa en cada momento de la toma. Si el navegador no presta ese reloj, muestra el tiempo entre cuadros.
- **Share.** El enlace guarda el momento, la vista, las capas y la cámara.

| Tecla | Acción |
| --- | --- |
| `1` a `6` | Elegir la vista. |
| `C` | Comparar con el cuadro final. |
| `F` | Soltar la cámara o volver al recorrido. |
| `W` `A` `S` `D` o las flechas | Moverse con la cámara libre. |
| `E` y `Q` | Subir y bajar. |
| `Shift` | Ir más rápido. |
| Rueda | Avanzar o retroceder. |
| `Esc` | Volver al recorrido y después cerrar. |

## La toma

| Segundo | Qué se ve |
| --- | --- |
| 2 | La luna sola, arriba del edificio. Acá empieza. |
| 9 | Los balcones, uno por uno. |
| 14 | Una puerta abierta en el séptimo. |
| 18 | La pieza: la biblioteca, el ventilador y una mesa contra la ventana. |
| 24 | La luz de la mesa es una luna con pie. |
| 31 | La maqueta es el mismo edificio, cien veces más chico. |
| 37 | La vara sale de cuadro y la maqueta pasa a ser una ciudad. |
| 41 | La plaza, a la altura de la calle. |
| 44 | La cámara mira para arriba y vuelve a estar la luna. |

## Cómo está hecha

1. **La pieza está adentro de la maqueta.** La maqueta es 1:100 y en su séptimo piso está la misma pieza, con la misma mesa. Al terminar la vuelta, la cámara quedó en el mismo lugar, cien veces más cerca. El último cuadro es igual al primero.
2. **La noche está en el infinito.** El cielo y la ciudad del fondo dependen solo de hacia dónde se mira. Se ven igual a cualquier escala, así que no hace falta fundir nada para repetir.
3. **La vara siempre está.** Desde la calle no se ve porque queda arriba del cuadro, igual que la ventana de la pieza. La cámara apunta con la luna apoyada contra el borde de arriba, y esa cuenta se rehace según la forma de cada pantalla. Si arrastrás hacia abajo para mirar más arriba, aparece. Lo único que cambia es el vidrio del globo, que en la mesa es liso y en la calle tiene las manchas de la luna. El cambio pasa en la plaza, con la lámpara fuera de cuadro. La luna está puesta como se ve desde Buenos Aires, con el sur arriba.
4. **La luz.** Los rebotes y las sombras suaves se calcularon antes, con un trazador de rayos, y viajan guardados en las mallas. La luz directa del globo y sus brillos se calculan en vivo, como los de una esfera. Ninguna imagen guarda datos en el canal alfa: los iPhone borran el color donde el alfa vale cero, así que el alfa viaja aparte, en gris, y vuelve a su canal en la placa de video.
5. **Los reflejos.** Al abrir se guarda cómo se ve la pieza en todas las direcciones, desde el medio y desde la mesa. Cada reflejo sale de ahí, corregido por la distancia a las paredes.
6. **El foco.** Cada punto se desenfoca según qué tan lejos está de donde mira la lente. En la calle la lente está más cerrada y en la mesa más abierta, como en una foto de cerca. Las luces del fondo son círculos.
7. **Lo que se mueve.** El ventilador, las cortinas, las hojas y el vapor de la taza. Todo da una cantidad entera de vueltas por bucle.
8. **Sin titileo.** Cada cuadro se dibuja corrido una fracción de píxel y se suma a los anteriores, buscando dónde estaba cada punto antes de que se moviera la cámara.
9. **Tamaño justo.** Al abrir se prueban dos momentos para ver cuánto tarda la placa de ese equipo. La resolución baja un poco antes de que haga falta y se corrige mientras corre.

## De dónde salen las cosas

El edificio, la calle, la pieza, la mesa de trabajo, la lámpara, los libros, los planos, la alfombra y la ciudad del fondo están hechos con código para esta pieza.

Los demás objetos y las texturas son de [Poly Haven](https://polyhaven.com/), con [licencia CC0](https://polyhaven.com/license), simplificados y con menos resolución:

- **Modelos:** `Camera_01`, `anthurium_botany_01`, `binder_notebook`, `calathea_orbifolia_01`, `ceiling_fan`, `ceramic_vase_01`, `covered_car`, `exterior_aircon_unit`, `fern_02`, `grass_medium_01`, `hanging_picture_frame_01`, `measuring_tape_01`, `metal_stool_02`, `mid_century_lounge_chair`, `modern_arm_chair_01`, `modern_ceiling_lamp_01`, `modern_coffee_table_01`, `modern_wooden_cabinet`, `modified_thermos`, `modular_street_seating`, `outdoor_table_chair_set_01`, `pachira_aquatica_01`, `painted_wooden_chair_02`, `planter_pot_clay`, `potted_plant_02`, `potted_plant_04`, `rollershutter_door`, `round_spectacles`, `shrub_03`, `sofa_02`, `stationery_supplies`, `tea_set_01`, `throw_pillows_01`, `tree_small_02`, `wooden_table_02`.
- **Texturas:** `asphalt_02`, `bitumen`, `brick_wall_006`, `brown_leather`, `concrete_pavement`, `concrete_wall_004`, `concrete_wall_008`, `granite_tile`, `grass_ground`, `grey_plaster`, `herringbone_parquet`, `leafy_grass`, `oak_veneer_01`, `painted_metal_shutter`, `painted_plaster_wall`, `red_brick_pavers`, `rough_linen`, `terrazzo_tiles`, `walnut_veneer`, `white_plaster_02`, `white_stucco`.

La luna usa el mapa de color del [CGI Moon Kit](https://svs.gsfc.nasa.gov/4720/), del Scientific Visualization Studio de la NASA, hecho con fotos de la sonda LRO.
