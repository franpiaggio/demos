# Eco

[<img src="cover.jpg" alt="Una figura de campera naranja sobre una pasarela frente a la rueda de acero" width="100%">](https://franpiaggio.github.io/visualizador/eco/)

[Recorrido](https://franpiaggio.github.io/visualizador/eco/) · [Ir al cruce](https://franpiaggio.github.io/visualizador/eco/?t=6) · [Frente](https://franpiaggio.github.io/visualizador/eco/?vista=frente) · [Oblicua](https://franpiaggio.github.io/visualizador/eco/?vista=oblicua) · [Capas y GLSL](https://franpiaggio.github.io/visualizador/eco/?making=1)

Desde la pasarela apenas se ve a la persona de naranja. Al levantar la mirada, las puntas de acero se juntan y vuelven a separarse. La cámara atraviesa el hueco. Doce aros se encienden uno tras otro y abren una salida sobre las nubes. Del otro lado, otra torre despliega sus costillas. La toma dura 30 segundos y vuelve a empezar en la pasarela.

La rueda conserva los 18 pivotes, los 36 brazos y las 576 copas del [estudio de Di-Octo de Anthony Howe](../di-octo/#reconstrucción). Ahí están [las referencias del mecanismo](../di-octo/#referencias). Las torres, la escala monumental y la respuesta al cruce son parte de esta ficción.

## Controles

Tocá la escena para escuchar el recorrido. El parlante activa o silencia el sonido. Arrastrá para mirar alrededor durante el viaje o para girar alrededor de la escultura en una vista fija. Usá dos dedos o la rueda para hacer zoom. Volvé al recorrido con doble clic o desde el selector de vistas.

| Tecla | Acción |
| --- | --- |
| Espacio | Pausar o reanudar |
| C | Volver a la aproximación al centro |
| 1 a 4 | Recorrido, frente, oblicua y pasarela |
| Flechas izquierda y derecha | Retroceder o avanzar un cuarto de segundo |
| M | Mostrar u ocultar las capas y el código bajo la escena |

## Cómo se hizo

La cámara asciende hasta el eje de la rueda durante los primeros dos segundos y cruza su plano a los 8,6 segundos. Los brazos completan tres vueltas por ciclo. La apertura surge de la trayectoria de las copas al girar sobre los pivotes. La cámara y el giro comparten un reloj con las luces del túnel y el sonido de los impactos.

Todo el visor está en `index.html`. WebGL 2 dibuja el metal con instancias de superficies paramétricas. Un fragment shader intersecta cada rayo con la arquitectura de hormigón, integra las nubes y escribe la profundidad que se usa para situar el acero. La última pasada compone el resplandor. El navegador sintetiza el aire, las resonancias de metal y los ecos en estéreo. La escena no descarga modelos, imágenes ni pistas de audio.

## Comprobaciones

Desde esta carpeta, `python3 ../di-octo/comprobar.py index.html` calcula las separaciones entre las piezas del mecanismo durante el giro. El [estudio original](../di-octo/#implementación) detalla el alcance de esa prueba.

Con Node.js y NumPy instalados, `python3 cruce.py --margen .45` evalúa la trayectoria del visor a 120 muestras por segundo entre los segundos 6,5 y 10. Mide la distancia del ojo a los triángulos de las copas y los flejes. El mínimo de las 421 muestras es 0,5024 radios del aro. La cota adicional que imprime el programa supone interpolación lineal entre muestras.
