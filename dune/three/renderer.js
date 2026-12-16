import * as THREE from './vendor/three.module.js';

// No scene vertices. The three IDs simply cover the viewport.
const vertexShader = `
void main() {
  vec2 corner = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
  gl_Position = vec4(corner * 2.0 - 1.0, 0., 1.);
}`;

export function createDune(canvas, source) {
  const renderer = new THREE.WebGLRenderer({
    canvas, alpha: false, depth: false, antialias: false, stencil: false,
    powerPreference: 'high-performance'
  });
  renderer.autoClear = false;
  let failure;
  renderer.debug.onShaderError = (gl, program, vert, frag) => {
    failure = new Error([gl.getProgramInfoLog(program), gl.getShaderInfoLog(vert),
      gl.getShaderInfoLog(frag)].filter(Boolean).join('\n') || 'GLSL');
  };
  const uniforms = {
    uResolution: { value: new THREE.Vector2() },
    uTime: { value: 0 },
    uLook: { value: new THREE.Vector2() }
  };
  const material = new THREE.RawShaderMaterial({
    name: 'Dune', glslVersion: THREE.GLSL3, uniforms, vertexShader,
    fragmentShader: source.replace(/^#version 300 es\s*/, ''),
    depthTest: false, depthWrite: false, toneMapped: false, blending: THREE.NoBlending
  });
  const screen = new THREE.BufferGeometry();
  screen.setDrawRange(0, 3);
  const pass = new THREE.Mesh(screen, material);
  pass.frustumCulled = false;
  pass.matrixAutoUpdate = false;
  const camera = new THREE.Camera();
  function resize(w, h) {
    renderer.setSize(Math.round(w), Math.round(h), false);
    renderer.getDrawingBufferSize(uniforms.uResolution.value);
  }
  function draw(seconds, x = 0, y = 0) {
    uniforms.uTime.value = seconds;
    uniforms.uLook.value.set(x, y);
    renderer.render(pass, camera);
    if (failure) throw failure;
  }
  function dispose() {
    screen.dispose();
    material.dispose();
    renderer.dispose();
  }
  return { draw, resize, dispose, info: renderer.info };
}
