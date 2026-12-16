// El navegador lee los .wgsl ya compilados. Este paso sólo hace falta al editar los .glsl.
import {execFileSync} from 'node:child_process';
import {mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';

const dir = fileURLToPath(new URL('./shaders/', import.meta.url));
const tmp = mkdtempSync(join(dir, 'build-'));
const header = `#version 450
layout(set=0,binding=0,std140) uniform Frame {
    vec4 screen;
    vec4 pointer;
} frame;
#define iResolution vec3(frame.screen.xy, 1.0)
#define iTime frame.screen.z
#define iCamera frame.pointer
#define iCameraTime frame.pointer.w
layout(location=0) out vec4 finalColor;
`;
const footer = `
void main(){
    vec2 coord=vec2(gl_FragCoord.x, frame.screen.y-gl_FragCoord.y+frame.screen.w);
    mainImage(finalColor,coord);
}
`;
try {
  for (const file of readdirSync(dir).filter(name => name.endsWith('.glsl'))) {
    const name = file.slice(0, -5);
    const input = join(tmp, name + '.frag.glsl');
    writeFileSync(input, header + readFileSync(join(dir, file), 'utf8') + footer);
    execFileSync(process.env.NAGA || 'naga', [input.slice(dir.length), name + '.wgsl'], {cwd:dir, stdio:'inherit'});
  }
} finally {
  rmSync(tmp, {recursive:true, force:true});
}
