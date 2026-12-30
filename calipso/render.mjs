import {effect, frame, target} from 'vgpu';

export async function renderer(gpu, output, shaders, composite) {
  const layer = target(gpu, {size: output.size});
  const final = target(gpu, {size: output.size});
  const passes = shaders.map(shader => effect(gpu, shader, {
    set:{frame:{screen:[1,1,0,0],pointer:[0,0,0,0]}}
  }));
  const split = effect(gpu, composite, {set:{stage:layer.color, scene:final.color, divider:0}});
  await Promise.all([...passes.map(pass=>pass.compile(layer)),split.compile(output)]);
  let last = '';
  return function draw(index, ratio, time, yaw, tilt, zoom) {
    const [w,h] = output.size;
    if (layer.size[0] !== w || layer.size[1] !== h) {
      layer.resize(output.size);
      final.resize(output.size);
      split.set({stage:layer.color, scene:final.color});
    }
    const height = Math.min(h,w/1.16);
    const values = {frame:{screen:[w,height,time,(h-height)/2],pointer:[yaw,tilt,zoom,3.5]}};
    const key = [index,w,h,time,yaw,tilt,zoom].join('/');
    split.set({divider:ratio*w});
    frame(gpu, f => {
      if (key !== last) {
        f.pass(layer,passes[index].set(values));
        f.pass(final,passes[5].set(values));
        last=key;
      }
      f.pass(output,split);
    });
  };
}
