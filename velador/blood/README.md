# Velador in Blood

[<img src="../cover.jpg" alt="A full moon over a building at night, with a few windows lit" width="100%">](https://franpiaggio.github.io/demos/velador/blood/)

[Open](https://franpiaggio.github.io/demos/velador/blood/) · [Debug and free camera](https://franpiaggio.github.io/demos/velador/blood/debug/) · [The JavaScript version](../)

The same piece as [Velador](../), with its engine written in [Blood](https://github.com/anomalyco/blood) and compiled to WebAssembly. The picture is the same, so the [notes](../NOTES.md) of the other version explain this one too. Here the take goes a little faster, 40 seconds instead of 44, and the debug mode is simpler.

## Debug mode

[Open the debug mode](https://franpiaggio.github.io/demos/velador/blood/debug/). It also opens with the `D` key or with `?debug` in the address.

* **Free look.** On a phone, the stick moves you and dragging anywhere else looks around. On a computer, move with the keys and look with the mouse. The demo waits where you left it, and a line shows the path it follows.
* **Layers.** Wireframe, clay, normals, depth and draw calls, next to the demo. Drag the divider to see more of one or the other.
* **Back to demo.** Takes the camera back and closes the layers.

| Key | Action |
| --- | --- |
| `F` | Free look, and back to the demo. |
| `W` `A` `S` `D` or the arrows | Move. |
| `E` and `Q` | Go up and down. |
| `Shift` | Go faster. |
| `L` | Open or close the layers. |
| `1` to `5` | Choose a layer. |
| `Space` | Pause or go on. |

## What is Blood and what is not

| Part | Where |
| --- | --- |
| The engine: reading the meshes, the camera of the take, what is drawn in each frame and in which order, the blend with the previous frames, the focus, the resolution that adapts to the GPU, the gestures, the free camera and the layers of the debug mode | Blood, in [`src/`](src/) |
| What runs on the GPU | GLSL, because Blood does not compile to the GPU. It travels as text in [`src/shaders.blood`](src/shaders.blood) |
| The light, with its bounces and soft shadows | Worked out in advance with a ray tracer in C++. It comes in the data of the other version |
| WebGL calls, downloads, images, the clock, fingers and keys | JavaScript, in [`index.html`](index.html) |
| The buttons of the debug panel | JavaScript, in [`debug.js`](debug.js) |

## Compared with the JavaScript version

* **Same picture.** 350 frames compared, and every pixel is equal: the whole take, each layer and a flight with the free camera, on a wide screen and on a tall one. Only the line of the path is drawn in another way.
* **Less processor.** 0.4 ms per frame against 0.7 ms, measured in Chrome on Linux. The work of the GPU is the same.
* **Small.** The engine weighs 456 KB, 159 KB compressed. The meshes, the textures and the light are the files of the other version.

## Build

With Blood 0.0.30:

```sh
sh build.sh
```
