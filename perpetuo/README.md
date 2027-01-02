# Perpetuo

[<img src="cover.jpg" alt="A concrete tower with lit windows among chess pieces as tall as buildings, at dawn" width="100%">](https://franpiaggio.github.io/demos/perpetuo/)

[Open](https://franpiaggio.github.io/demos/perpetuo/)

A concrete tower at dawn, with the door and the windows lit. The camera climbs it, and on the roof there is a game of chess half played. On that board stands the same tower, and there it starts again. One take of 34 seconds, without cuts or sound.

The game is a perpetual check, and each lap is one more move. Black checks, white has a single legal answer, and every four laps the position repeats. One of the four is `2kr3r/Q2n1p2/1p2p3/1B6/P2P2q1/3N4/5P1P/1R3RK1 w - - 0 1`, and the tower is the rook on f1.

Tap or press `Space` to pause, drag to look around, and use the left and right arrows to jump.

## What is Blood and what is not

| Part | Where |
| --- | --- |
| The engine: the shapes, the game, the camera, the shadows, the reflections, what is drawn in each frame, the focus, the resolution that adapts to the GPU and the gestures | [Blood](https://github.com/anomalyco/blood), in [`src/`](src/) |
| The light that bounces, worked out in advance with a path tracer | Blood, in [`light/`](light/). A Python script cleans it and packs it |
| What runs on the GPU | GLSL, because Blood does not compile to the GPU. It travels as text in [`src/gpu.blood`](src/gpu.blood) |
| WebGL calls, downloads, images, the clock, fingers and keys | JavaScript, in [`index.html`](index.html) |

All the shapes are made by code when the page opens, except the knight. The knight, the concretes and the sky are from [Poly Haven](https://polyhaven.com), CC0.

## Build

With Blood 0.0.30:

```sh
sh build.sh
```

To work out the light again, run `sh light/build.sh` and then `python3 light/bake.py`.
