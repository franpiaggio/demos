import {prepareShader} from '@vgpu/wgsl/prepare';
import {build} from 'esbuild';
import {readFileSync as read,writeFileSync as write} from 'node:fs';
const source=p=>read(p,'utf8');
const prepare=p=>prepareShader(source(p));
const shaders=[1,2,3,4,5,6].map(i=>prepare('shaders/'+i+'.wgsl'));
const composite=prepare('compare.wgsl');
const r=await build({entryPoints:['app.mjs'],bundle:true,minify:true,write:false,format:'iife',
  define:{DATA:JSON.stringify({shaders,composite})}});
const licenses=['LICENSE','node_modules/vgpu/LICENSE','node_modules/@vgpu/core/LICENSE','node_modules/@vgpu/wgsl/LICENSE'].map(source).join('\n');
write('index.html',source('page.html').replace('/* APP */',()=>r.outputFiles[0].text)+'\n<!--\n'+licenses+'\n-->');
