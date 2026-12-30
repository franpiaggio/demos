// Imprime una variante de Calipso. El archivo fuente queda intacto.
import {readFileSync} from 'node:fs';

const mode = process.argv[2];
const debug = new Map([
  ['normal', '0.5 + 0.5*n'],
  ['profundidad', 'vec3(1.0 - clamp((nearT - length(ro) + 1.0), 0.0, 1.0))'],
  ['ruido', 'vec3(clamp(0.5 + zone, 0.0, 1.0))'],
  ['albedo', 'cloudTops(n,t)'],
  ['sombra', 'vec3(shadow)']
]);
if (!/^[1-6]$/.test(mode) && !debug.has(mode)) {
  console.error('Uso: node examples/etapa.mjs [1-6|normal|profundidad|ruido|albedo|sombra]');
  process.exit(1);
}
let src = readFileSync(new URL('../shaders/calipso.glsl', import.meta.url), 'utf8');
function edit(pattern, replacement) {
  const updated = src.replace(pattern, replacement);
  if (updated === src) throw Error('Revisá el bloque de Calipso que coincide con ' + pattern);
  src = updated;
}

if (debug.has(mode)) {
  // Dejamos la esfera aislada y mostramos el valor crudo, sin exposición.
  if (mode === 'ruido') edit(/return albedo\*exp2\(.*?\);/, 'return ' + debug.get(mode) + ';');
  const value = mode === 'ruido' ? 'cloudTops(n,t)' : debug.get(mode);
  edit(/    vec3 c = vec3\(0\.0\);[\s\S]*?    if \(b < 1\.0\+aa\)/,
       '    vec3 c = vec3(0.0);\n    if (b <= 1.0)');
  edit(/        vec3 day =[\s\S]*?    fragColor =/, '        c = ' + value + ';\n    }\n    fragColor =');
} else {
  const step = Number(mode);
  if (step < 6) {
    edit(/    if \(b > 1\.0-aa\).*\n/, '');
    edit(/    c = satellite\(.*\n/g, '');
  }
  if (step < 5) {
    edit(/    float zenith =[\s\S]*?    if \(r>/, '    if (r>');
    edit(/        surface \+= .*\n/, '');
    edit('*(1.0-0.51*limb*limb)', '');
  }
  if (step < 4) {
    edit(/    if \(r>[\s\S]*?    c \*= max/, '    c *= max');
    edit(/        if \(n.y < 0\.0\) \{[\s\S]*?        \}\n/, '');
  }
  if (step === 1) edit('cloudTops(n,t)', 'vec3(0.45)');
  if (step === 2) {
    edit(/    float shear =[\s\S]*?    float cloud =/,
         '    float zone = 0.0, flow = 0.0, cirrus = 0.0;\n    float y = p.y;\n    float cloud =');
  }
}
process.stdout.write(src);
