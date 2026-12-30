# Vela

[Abrir](https://franpiaggio.github.io/demos/vela/) · [El farol](https://franpiaggio.github.io/demos/vela/#26) · [Una sola luz, desde arriba](https://franpiaggio.github.io/demos/vela/#43) · [El primer rayo](https://franpiaggio.github.io/demos/vela/#65.5) · [La sombra](https://franpiaggio.github.io/demos/vela/#97) · [La estructura otra vez](https://franpiaggio.github.io/demos/vela/#106.5) · [Volver al proyecto](../)

[<img src="cover.jpg" alt="Vela, una persona con un farol, a lo lejos, frente a tres anillos de hormigón y un sol eclipsado" width="100%">](https://franpiaggio.github.io/demos/vela/)

La estructura de [Vigilia](../vigilia/NOTAS.md), sin la multitud. Queda una sola persona, siempre a lo lejos: la cámara nunca se le acerca a menos de 57 metros. Camina sobre cemento mojado hasta donde cae la luz, mira el eclipse y enciende el único farol. Cuando vuelve el día lo apaga y se va, y a mitad de camino se da vuelta. El diseño es propio y no copia un monumento real.

Dura dos minutos y corre sola, en bucle y sin cortes. La pieza completa está en [`index.html`](index.html), sin texturas ni descargas. El sonido se genera en el navegador.

| Gesto o tecla | Acción |
| --- | --- |
| Arrastrar | Mirar alrededor. Al soltar, la cámara vuelve a su lugar. |
| Toque o `M` | Activar o apagar el sonido. |
| `Espacio` | Pausar o reanudar. En pausa la imagen se sigue afinando. |
| `←` y `→` | Saltar entre las doce partes. |
| `#26` en la dirección | Empezar en ese segundo. |
| `?ritmo=1.5` | Acelerar el recorrido. |

## El recorrido

| Segundo | Qué pasa |
| --- | --- |
| 0 | Alguien camina a lo lejos. Los charcos devuelven los anillos. |
| 12 | La luna ya tapa parte del sol. |
| 23 | La persona se queda parada. El último destello y la oscuridad. |
| 26 | Enciende el farol. |
| 43 | El punto más alto, con el eclipse sobre las alas y una sola luz abajo. |
| 57 | De frente al hueco, con el sol negro en el medio. |
| 66 | El primer rayo. |
| 77 | La cámara entra en el anillo chico y da la vuelta ahí adentro. |
| 84 | La llanura, con la sombra de los anillos dibujada en el piso. Ella apaga el farol y se va. |
| 97 | Desde arriba. La cámara gira y la sombra de la persona parece la aguja de un reloj de sol. |
| 107 | La vista sube del piso a los anillos. |
| 115 | La persona se da vuelta y regresa. |

## Cómo está hecho

El hormigón, las sombras en un plano, la bruma, el eclipse, el antialias temporal y el bucle son los de [Vigilia](../vigilia/NOTAS.md). Esto es lo que cambia:

1. **La persona.** `figure()` dibuja una silueta con abrigo que sirve desde cualquier lado, camina y mueve los brazos. La misma función hace el cuerpo, la sombra y el reflejo. Desde arriba se suman los hombros y la cabeza.
2. **La distancia.** `air()` devuelve la bruma completa y también la que hay hasta la persona. Así el fondo se pierde en la niebla y ella no.
3. **El agua.** Los charcos salen de sumar ruidos de distinto tamaño. El borde es nítido cerca y se ablanda lejos. Donde hay agua el reflejo muestra los huecos de los anillos; en el cemento húmedo apenas se adivinan.
4. **El farol.** Un núcleo que nunca se achica a menos de un punto, un halo en la niebla, un círculo de luz en el piso y una estela en el agua. El cuerpo tapa la mitad del halo que le queda atrás.
5. **Antialias que la sigue.** La reconstrucción de la imagen conoce la caminata. Busca a la persona, su sombra y su reflejo donde estaban en el cuadro anterior, para que no dejen estela.
6. **Sonido.** Viento, tres resonancias graves, los pasos a lo lejos, alguna gota y un fósforo. El primer rayo abre el acorde de menor a mayor.

El bloque `scene` funciona solo: se puede pegar en la pestaña **Image** de [Shadertoy](https://www.shadertoy.com/new), donde corre en una pasada y sin el antialias.

## Referencias

- [glsl-studies](https://github.com/gokayfem/glsl-studies), de gokayfem. De ahí salen las ideas del hormigón encofrado (`urban/02`) y de la reproyección (`showcases/temporal`). El código es propio.
- Curva de color AgX de Troy Sobotka, con el ajuste polinómico de Benjamin Wrensch (MIT).
