# Eco

[<img src="cover.jpg" alt="Di-Octo vista de costado sobre una pasarela entre torres de hormigón y nubes" width="100%">](https://franpiaggio.github.io/visualizador/eco/)

[Recorrido](https://franpiaggio.github.io/visualizador/eco/) · [Aproximación lateral](https://franpiaggio.github.io/visualizador/eco/?t=4) · [Plano frontal](https://franpiaggio.github.io/visualizador/eco/?t=9.5) · [Ir al cruce](https://franpiaggio.github.io/visualizador/eco/?t=13.1) · [Frente](https://franpiaggio.github.io/visualizador/eco/?vista=frente) · [Oblicua](https://franpiaggio.github.io/visualizador/eco/?vista=oblicua) · [Capas y GLSL](https://franpiaggio.github.io/visualizador/eco/?making=1)

Desde lejos se ve el perfil de la rueda, a la altura de las torres. La cámara se acerca por un costado, se alinea con el centro y se detiene. Durante 4,6 segundos, la única referencia que cambia es la silueta de acero. Cuando las puntas se separan, la cámara atraviesa el hueco. La galería desemboca en otra vista lateral sobre las nubes.

La pieza conserva los 18 pivotes, los 36 brazos y las 576 copas del [estudio de Di-Octo de Anthony Howe](../di-octo/#reconstrucción). Ahí están [las referencias del mecanismo](../di-octo/#referencias). La escala monumental y el lugar son imaginarios.

## Controles

Tocá la escena para escuchar el recorrido. El parlante activa o silencia el sonido. Arrastrá para mirar alrededor durante el viaje o para girar alrededor de la escultura en una vista fija. Usá dos dedos o la rueda para hacer zoom. Al soltar o dejar de usar la rueda, la cámara vuelve suavemente al encuadre actual, incluso en pausa. El recorrido sigue mientras mirás alrededor. Si elegiste una vista fija, vuelve a esa vista. Para pasar de una vista fija al recorrido, hacé doble clic o elegí **Recorrido** en el selector.

| Tecla | Acción |
| --- | --- |
| Espacio | Pausar o reanudar |
| C | Volver a la aproximación al centro |
| 1 a 4 | Recorrido, frente, oblicua y pasarela |
| Flechas izquierda y derecha | Retroceder o avanzar un cuarto de segundo |
| M | Mostrar u ocultar las capas y el código bajo la escena |

## Cómo se hizo

La toma dura 30 segundos. Arranca a 64° del eje y a una distancia de 22,8 radios del aro. La cámara describe un arco con entrada y salida suaves, a velocidad angular constante en el tramo intermedio. Mantiene el horizonte nivelado, la misma altura y la misma focal. Se detiene a 5,7 radios del centro entre los segundos 9,5 y 14,1. Después avanza en línea recta y cruza el plano de la rueda a los 18,6 segundos. La velocidad de salida de la galería coincide con la de la siguiente aproximación.

Los brazos completan dos vueltas por ciclo. Las copas, los flejes y sus sombras se mueven con ellos. Las torres, las luces, los doce aros de la galería y las nubes permanecen fijos. Los programas GLSL reciben la posición de la cámara y la fase del mecanismo. El entorno se calcula sin reloj de animación.

Todo el visor está en `index.html`. WebGL 2 dibuja el metal con instancias de superficies paramétricas. Un fragment shader intersecta cada rayo con la arquitectura de hormigón, integra las nubes y escribe la profundidad que se usa para situar el acero. Para separar el acero del hormigón oscuro, la última pasada combina el resplandor con la misma curva AgX de [Arca](../arca/), ajustada a los reflejos de las copas. Las sombras son frías y las luces altas toman un tono marfil. El navegador sintetiza el viento y la resonancia del acero en estéreo. La escena no descarga modelos, imágenes ni pistas de audio.

## Comprobaciones

Desde esta carpeta, `python3 ../di-octo/comprobar.py index.html` calcula las separaciones entre las piezas del mecanismo durante el giro. El [estudio original](../di-octo/#implementación) detalla el alcance de esa prueba.

Con Node.js y NumPy instalados, `python3 cruce.py --margen .45` evalúa la trayectoria del visor a 120 muestras por segundo entre los segundos 15 y 22. Mide la distancia del ojo a los triángulos de las copas y los flejes. El mínimo de las 841 muestras es 0,5529 radios del aro. La cota adicional que imprime el programa supone interpolación lineal entre muestras.
