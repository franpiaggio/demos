# Video de la primera edición

[Reproducir con sonido](https://franpiaggio.github.io/demos/umbral/) · [Volver a Umbral](../)

Acá están los fragmentos del montaje de un minuto. `init.mp4` contiene los datos de inicialización. Los 30 segmentos, de `seg00.m4s` a `seg29.m4s`, contienen el audio y la imagen. Para reproducir la pieza completa, usá el [reproductor](../index.html) o la [lista HLS](../umbral.m3u8).

Los navegadores con HLS nativo leen la lista. En los demás, el reproductor intenta agregar cada segmento a MediaSource. Si esa opción falla, arma un MP4 en memoria. Al cambiar la segmentación, actualizá también la lista de partes y la duración en el reproductor.
