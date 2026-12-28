// Run with Node 22.7+ from the repository root: node --test trees/wind.test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import {grow,orbitDuration,views} from './tree.js';

function distance(p,a,b){
  return Math.hypot(p[a]-p[b],p[a+1]-p[b+1],p[a+2]-p[b+2]);
}

for(const [i,view] of views.entries()){
  test(view.name+' · articulaciones, longitudes y cierre del ciclo',()=>{
    const {rig,branches,flowers,leaves}=grow(i);
    const initial=rig.pose(0).slice();
    const length=new Float64Array(rig.count);
    assert.equal(initial.length,rig.width*rig.height*4);
    assert.equal(rig.count,branches.length/8+1);
    const valid=id=>Number.isInteger(id)&&id>0&&id<rig.count;
    for(let k=0;k<branches.length;k+=8){
      const parent=branches[k],child=branches[k+4];
      assert.equal(child,k/8+1);
      assert(parent>=0&&parent<child&&Number.isInteger(parent));
      length[child]=distance(initial,8*child,8*parent);
      assert(length[child]>0);
    }
    for(let k=7;k<flowers.length;k+=8)assert(valid(flowers[k]));
    const groups=new Set();
    for(let k=0;k<leaves.length;k+=8){
      assert(valid(leaves[k]));
      groups.add(leaves[k]);
    }
    assert(groups.size>0);
    const anchors=[...groups].map(id=>8*id);
    let excursion=0;
    for(let frame=1;frame<=112;frame++){
      const data=rig.pose(orbitDuration*frame/112);
      assert.deepEqual(data.subarray(0,8),initial.subarray(0,8));
      for(let n=1;n<rig.count;n++){
        const k=8*n,parent=8*branches[k-8];
        assert(Math.abs(distance(data,k,parent)-length[n])<.000005);
        const q=Math.hypot(data[k+4],data[k+5],data[k+6],data[k+7]);
        assert(Math.abs(q-1)<.000001);
      }
      for(const k of anchors){
        excursion=Math.max(excursion,Math.hypot(data[k]-initial[k],data[k+1]-initial[k+1]));
      }
    }
    assert(excursion>.01,'Los tallos quedaron inmóviles');
    assert.deepEqual(rig.pose(orbitDuration),initial);
    // Seeking and pausing must not depend on the previous frame rate.
    const sample=rig.pose(1.125).slice();
    rig.pose(18);
    assert.deepEqual(rig.pose(1.125),sample);
  });
}
