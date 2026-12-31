# Velador

[En español](NOTAS.md)

[Open](https://franpiaggio.github.io/demos/velador/) · [The balconies](https://franpiaggio.github.io/demos/velador/#9) · [The room](https://franpiaggio.github.io/demos/velador/#18) · [The table](https://franpiaggio.github.io/demos/velador/#31) · [The square](https://franpiaggio.github.io/demos/velador/#40.8) · [Debug](https://franpiaggio.github.io/demos/velador/debug/) · [All the demos](../)

[<img src="cover.jpg" alt="A full moon over a building at night, with a few windows lit" width="100%">](https://franpiaggio.github.io/demos/velador/)

A full moon over a building at night. The camera climbs past the balconies, enters a room on the seventh floor, and there it makes sense: on the table there is a model of that same building, and the moon is the lamp that lights it. In Spanish, a velador is a bedside lamp.

Then it moves closer to the model, comes down to the square and looks up. The moon is in the sky again.

It is a single 44 second take, on a loop, with no people and no sound. It is not a fragment shader like [Fanal](../fanal/): these are meshes with the light worked out in advance. The first visit downloads about 17 MB.

| Gesture or key | Action |
| --- | --- |
| Tap | Pause or go on. |
| Press and hold | Freeze while it lasts. |
| Drag | Look around. When you let go, the camera returns to its place. |
| `←` and `→` | Jump from one moment to another. |
| `Space` | Pause or go on. |
| `#31` in the address | Start at that second. |
| `?speed=1.5` | Speed up the take. |
| `D` | Open the debug mode. |

## Debug mode

[<img src="debug/cover.jpg" alt="The same table split in half: the final frame on the left and the triangle mesh on the right" width="100%">](https://franpiaggio.github.io/demos/velador/debug/)

[Open the debug mode](https://franpiaggio.github.io/demos/velador/debug/). It also opens with the `D` key or with `?debug` in the address. It lives in [`debug.js`](debug.js), which downloads only when needed.

* **Views.** Wireframe, clay, normals, depth and draw calls, with a divider to compare them with the final frame. In the wireframe, gold is the room and blue is the city. In depth, the distance doubles every ten curves, and the brightest one is where the focus is. In draw calls, each colour is one call.
* **Free camera.** First person, with no walls. On a phone, walk with the stick on the left, drag anywhere else to look, and use the two buttons to go up and down. On a computer, use the keys below and the mouse: a click captures it and `Esc` lets it go. The speed follows the size of the place, so when you get close to the model you shrink with it. You can walk into its street, go up to the seventh floor and find another model on the table. The focus adjusts to what is in front of you, and the path of the take stays drawn as a line.
* **Layers.** Textures, normal maps, baked light, moonlight, reflections, depth of field, bloom and antialiasing, each with its own switch.
* **Times.** The line at the bottom keeps what the GPU takes at each moment of the take. If the browser does not lend that clock, it shows the time between frames.
* **Share.** The link keeps the moment, the view, the layers and the camera.

| Key | Action |
| --- | --- |
| `1` to `6` | Choose the view. |
| `C` | Compare with the final frame. |
| `F` | Free the camera or go back to the take. |
| `W` `A` `S` `D` or the arrows | Move with the free camera. |
| `E` and `Q` | Go up and down. |
| `Shift` | Go faster. |
| Wheel | Move forward or back. |
| `Esc` | Go back to the take, then close. |

## The take

| Second | What you see |
| --- | --- |
| 2 | The moon alone, above the building. It starts here. |
| 9 | The balconies, one by one. |
| 14 | An open door on the seventh floor. |
| 18 | The room: the bookcase, the fan and a table against the window. |
| 24 | The light on the table is a moon on a stand. |
| 31 | The model is the same building, a hundred times smaller. |
| 37 | The rod leaves the frame and the model becomes a city. |
| 41 | The square, at street level. |
| 44 | The camera looks up and the moon is back. |

## How it is made

1. **The room is inside the model.** The model is 1:100, and on its seventh floor there is the same room with the same table. At the end of the lap the camera is in the same place, a hundred times closer. The last frame is equal to the first.
2. **The night is at infinity.** The sky and the city in the background depend only on where you look. They are the same at any scale, so nothing has to fade for the loop.
3. **The rod is always there.** From the street you cannot see it because it stays above the frame, and so does the window of the room. The camera aims with the moon resting on the top edge, and that is worked out again for each screen shape. If you drag down to look higher, it shows up. The only thing that changes is the glass of the globe: smooth on the table, with the marks of the moon from the street. The change happens in the square, with the lamp out of the frame. The moon is placed as seen from Buenos Aires, with the south on top.
4. **The light.** Bounces and soft shadows were worked out in advance with a ray tracer, and they travel inside the meshes. The direct light of the globe and its highlights are computed live, as those of a sphere. No image keeps data in its alpha channel: iPhones wipe the colour wherever alpha is zero, so alpha travels as a separate grey image and goes back to its channel on the GPU.
5. **The reflections.** At load, it stores how the room looks in every direction, from the middle and from the table. Each reflection comes from there, corrected by the distance to the walls.
6. **The focus.** Each point blurs according to how far it is from where the lens is looking. In the street the lens is more closed and at the table more open, as in a close photo. The lights in the background are circles.
7. **What moves.** The fan, the curtains, the leaves and the steam from the cup. Everything completes a whole number of turns per loop.
8. **No flicker.** Each frame is drawn shifted by a fraction of a pixel and added to the previous ones, looking for where each point was before the camera moved.
9. **The right size.** At load, it tries two moments to see how long the GPU takes. The resolution drops a little before it is needed and corrects itself while it runs.

## Where things come from

The building, the street, the room, the desk, the lamp, the books, the plans, the rug and the city in the background are made with code for this piece.

The other objects and the textures are from [Poly Haven](https://polyhaven.com/), under the [CC0 license](https://polyhaven.com/license), simplified and with less resolution:

* **Models:** `Camera_01`, `anthurium_botany_01`, `binder_notebook`, `calathea_orbifolia_01`, `ceiling_fan`, `ceramic_vase_01`, `covered_car`, `exterior_aircon_unit`, `fern_02`, `grass_medium_01`, `hanging_picture_frame_01`, `measuring_tape_01`, `metal_stool_02`, `mid_century_lounge_chair`, `modern_arm_chair_01`, `modern_ceiling_lamp_01`, `modern_coffee_table_01`, `modern_wooden_cabinet`, `modified_thermos`, `modular_street_seating`, `outdoor_table_chair_set_01`, `pachira_aquatica_01`, `painted_wooden_chair_02`, `planter_pot_clay`, `potted_plant_02`, `potted_plant_04`, `rollershutter_door`, `round_spectacles`, `shrub_03`, `sofa_02`, `stationery_supplies`, `tea_set_01`, `throw_pillows_01`, `tree_small_02`, `wooden_table_02`.
* **Textures:** `asphalt_02`, `bitumen`, `brick_wall_006`, `brown_leather`, `concrete_pavement`, `concrete_wall_004`, `concrete_wall_008`, `granite_tile`, `grass_ground`, `grey_plaster`, `herringbone_parquet`, `leafy_grass`, `oak_veneer_01`, `painted_metal_shutter`, `painted_plaster_wall`, `red_brick_pavers`, `rough_linen`, `terrazzo_tiles`, `walnut_veneer`, `white_plaster_02`, `white_stucco`.

The moon uses the colour map of the [CGI Moon Kit](https://svs.gsfc.nasa.gov/4720/), by NASA's Scientific Visualization Studio, made with photos from the LRO probe.
