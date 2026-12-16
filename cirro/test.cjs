const fs=require('fs'),vm=require('vm'),assert=require('node:assert/strict')
const {execFileSync}=require('child_process')
const original=execFileSync(process.argv[2]||'python3',['-c','import build,sys;sys.stdout.buffer.write(build.program())'],{encoding:'utf8'})
const p=fs.readFileSync('index.html')
assert(p.length<=4096)
const [_,boot]=p.toString().match(/<script>(.*?)<\/script>/s)
let done=0
vm.runInNewContext(boot,{Response,DecompressionStream,document:{
  open(){assert.equal(done++,0)},
  write(html){
    assert.equal(done++,1)
    assert(html.includes('<script>'+original+'</script>'))
    assert(!/\b(fetch|XMLHttpRequest|import|WebSocket)\b|\bsrc=/.test(html))
    new vm.Script(original)
  },
  close(){assert.equal(done++,2)}
}})
process.once('beforeExit',()=>{assert.equal(done,3);console.log('Packing round-trip passed',p.length)})

// Run the minified player with mock browser APIs. Test the
// timeline through uniforms so the tests do not depend on minified names.
function playerTest(src,autoplay) {
  const shaders=[],frames=[],starts=[]
  let next, samples, draws=0
  const math=Object.create(Math)
  math.random=()=>[.25,.75,.92][draws++]
  const noop=()=>{}
  const gl={
    createProgram:noop, createShader:noop, shaderSource:(_,s)=>shaders.push(s),
    compileShader:noop,attachShader:noop,linkProgram:noop,useProgram:noop,
    bindTexture:noop, createTexture:noop,texParameteri:noop,viewport:noop,
    texImage3D(...args){
      // Preserve linear filtering precision on steep faces. The red field is
      // uploaded as normalized float samples and stored at half precision.
      assert.deepEqual(args.slice(0,9),[32879,0,33325,128,128,128,0,6403,5126])
      const field=args.at(-1)
      assert.equal(field.length,128**3)
      assert.equal(field.BYTES_PER_ELEMENT,4)
      for(const value of field)assert(value>=0 && value<=1)
    },
    getUniformLocation:(_,name)=>name,
    uniform4f(name,...args){assert.equal(name,'r');frames.push(args)},
    drawArrays(mode,first,count){assert.deepEqual([mode,first,count],[4,0,3])}
  }
  class AudioContext {
    state=autoplay?'running':'suspended'
    resume(){this.state='running'}
    createBuffer(channels,length,rate){
      assert.deepEqual([channels,length,rate],[2,384000,8000])
      samples=[new Float32Array(length),new Float32Array(length)]
      return {getChannelData:i=>samples[i]}
    }
    createBufferSource(){return {start:(_,t)=>starts.push(t),connect:noop}}
  }
  const env={
    c:{getContext:type=>{assert.equal(type,'webgl2');return gl}},
    innerWidth:1170,innerHeight:2532,devicePixelRatio:1,AudioContext,
    Math:math,requestAnimationFrame:fn=>{next=fn}
  }
  vm.runInNewContext(src,env)
  assert.equal(shaders.length,2)
  // The note and sample counters must have distinct names after minification.
  const ref={}
  vm.runInNewContext('A=new AudioContext\n'+fs.readFileSync('src/chords.js','utf8'),{
    AudioContext:class {createBuffer(_,n){
      ref.data=[new Float32Array(n),new Float32Array(n)]
      return {getChannelData:i=>ref.data[i]}
    }}
  })
  assert.deepEqual(samples,ref.data)
  const at=t=>{const run=next;next=null;run(1000*t);return frames.at(-1)}
  const tap=x=>env.onpointerup({x,y:100})
  assert.equal(env.onpointerdown,undefined)
  assert.equal(env.onpointermove,undefined)
  assert.equal(draws,1)
  at(0)
  const start=at(0)
  assert.equal(start[3],-1)
  assert.deepEqual(starts,autoplay?[0]:[])
  for(let i=1;i<=11;i++)at(i/15)
  const reduced=frames.at(-1)[0]
  assert(reduced<start[0])
  for(let i=1;i<=12;i++)at(11/15+i/60)
  assert(frames.at(-1)[0]>reduced)
  at(9)
  tap(1000)
  assert.equal(at(10)[3],-1)
  tap(100)
  assert.equal(at(16)[3],-1)
  tap(1000)
  assert.equal(at(21)[3],-1)
  const first=autoplay?0:9
  assert.deepEqual(starts,[first])
  assert.equal(at(49)[2],48)
  assert.equal(next,null)
  assert.equal(draws,1)
  // A replay draws a fresh path, independent of which side was tapped.
  tap(100)
  assert.equal(draws,2)
  at(50)
  assert.deepEqual(at(50).slice(2),[0,1])
  tap(30)
  assert.deepEqual(at(71).slice(2),[21,1])
  assert.equal(at(99)[2],48)
  assert.equal(next,null)
  // Consecutive draws can select the same path.
  tap(30)
  at(100)
  assert.deepEqual(at(100).slice(2),[0,1])
  assert.deepEqual(at(148).slice(2),[48,1])
  assert.equal(next,null)
  assert.equal(draws,3)
  assert.deepEqual(starts,[first,0,0])
  console.log('Score, resolution, random paths and replay passed with autoplay',autoplay)
}
playerTest(original,false)
playerTest(original,true)
