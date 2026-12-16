const triangle = `@vertex fn vertexMain(@builtin(vertex_index) i:u32) -> @builtin(position) vec4f {
    return vec4f(f32((i<<1u)&2u)*2.0-1.0, f32(i&2u)*2.0-1.0, 0.0, 1.0);
}`;

async function source(id, extension) {
  const response = await fetch(`shaders/${id}.${extension}`);
  if (!response.ok) throw Error(`${response.url} (${response.status})`);
  return response.text();
}

function cache(compile) {
  const entries = new Map();
  return id => {
    if (!entries.has(id)) {
      entries.set(id, compile(id).catch(error => {
        entries.delete(id);
        throw error;
      }));
    }
    return entries.get(id);
  };
}

export async function webgpu(canvas, lost) {
  const gpu = navigator.gpu;
  if (!gpu) throw Error('WebGPU no disponible');
  const adapter = await gpu.requestAdapter({powerPreference: 'high-performance'});
  if (!adapter) throw Error('No hay adaptador para WebGPU');
  const context = canvas.getContext('webgpu');
  if (!context) throw Error('No hay contexto para WebGPU');
  const device = await adapter.requestDevice();
  device.lost.then(info => {
    if (info.reason !== 'destroyed') lost(info.message);
  });
  device.addEventListener('uncapturederror', event => lost(event.error));
  const format = gpu.getPreferredCanvasFormat();
  context.configure({device, format, alphaMode: 'opaque'});
  const frame = device.createBuffer({
    size: 32, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST
  });
  const vertex = {module: device.createShaderModule({code: triangle}), entryPoint: 'vertexMain'};

  const load = cache(async id => {
    const module = device.createShaderModule({label: id, code: await source(id, 'wgsl')});
    const pipeline = await device.createRenderPipelineAsync({
      label: id, layout: 'auto', vertex,
      fragment: {module, entryPoint: 'main', targets: [{format}]}
    });
    const inputs = device.createBindGroup({
      layout: pipeline.getBindGroupLayout(0),
      entries: [{binding: 0, resource: {buffer: frame}}]
    });
    return {pipeline, inputs};
  });

  function draw({pipeline, inputs}, values) {
    device.queue.writeBuffer(frame, 0, values);
    const encoder = device.createCommandEncoder();
    const pass = encoder.beginRenderPass({
      colorAttachments: [{
        view: context.getCurrentTexture().createView(),
        loadOp: 'clear', storeOp: 'store', clearValue: [0,0,0,1]
      }]
    });
    pass.setPipeline(pipeline);
    pass.setBindGroup(0, inputs);
    pass.draw(3);
    pass.end();
    device.queue.submit([encoder.finish()]);
  }

  return {canvas, load, draw, name: 'WebGPU', dispose: () => device.destroy()};
}

export function webgl(canvas, lost) {
  const gl = canvas.getContext('webgl2', {
    alpha: false, antialias: false, depth: false, powerPreference: 'high-performance'
  });
  if (!gl) throw Error('WebGL 2 no disponible');
  canvas.addEventListener('webglcontextlost', event => {
    event.preventDefault();
    lost('Se perdió el contexto WebGL');
  });
  const parallel = gl.getExtension('KHR_parallel_shader_compile');
  const programs = [];
  function shader(type, text) {
    const s = gl.createShader(type);
    gl.shaderSource(s, text);
    gl.compileShader(s);
    return s;
  }
  const vertex = shader(gl.VERTEX_SHADER, `#version 300 es
    void main(){
      gl_Position=vec4(float((gl_VertexID<<1)&2)*2.-1.,float(gl_VertexID&2)*2.-1.,0.,1.);
    }`);

  const load = cache(async id => {
    const body = await source(id, 'glsl');
    const fragment = shader(gl.FRAGMENT_SHADER, `#version 300 es
      precision highp float;
      precision highp int;
      uniform vec4 uViewport;
      uniform vec4 iCamera;
      #define iResolution vec3(uViewport.xy,1.0)
      #define iTime uViewport.z
      #define iCameraTime iCamera.w
      out vec4 colorOut;
      ${body}
      void main(){ mainImage(colorOut,gl_FragCoord.xy-vec2(0.,uViewport.w)); }
    `);
    const program = gl.createProgram();
    gl.attachShader(program, vertex);
    gl.attachShader(program, fragment);
    gl.linkProgram(program);
    if (parallel) {
      while (!gl.isContextLost() && !gl.getProgramParameter(program, parallel.COMPLETION_STATUS_KHR))
        await new Promise(requestAnimationFrame);
    }
    const ok = gl.getProgramParameter(program, gl.LINK_STATUS);
    const log = ok ? '' : gl.getShaderInfoLog(fragment) || gl.getProgramInfoLog(program);
    gl.deleteShader(fragment);
    if (!ok) {
      gl.deleteProgram(program);
      throw Error(id + ' ' + log);
    }
    programs.push(program);
    return {
      program,
      screen: gl.getUniformLocation(program, 'uViewport'),
      camera: gl.getUniformLocation(program, 'iCamera')
    };
  });

  function draw({program, screen, camera}, values) {
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.useProgram(program);
    gl.uniform4fv(screen, values, 0, 4);
    gl.uniform4fv(camera, values, 4, 4);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
  function dispose() {
    gl.deleteShader(vertex);
    for (const program of programs) gl.deleteProgram(program);
  }
  return {canvas, load, draw, name: 'WebGL 2', dispose};
}
