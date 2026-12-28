// Time is sampled from a periodic wind record. This keeps paused frames,
// low frame rates, the offline render and seeks on exactly the same pose.
export const period = 28;
const hz = 90, samples = hz * period;
const clamp = x => Math.min(1, Math.max(0, x));

// Each pulse has its own attack, decay and direction. Quiet intervals are
// important: fine leaves should settle instead of constantly oscillating.
const squalls = [
  // peak, rise, fall, pressure, sideways pressure
  [1.76,.79,1.83,.80,.11], [2.57,.43,.94,.27,-.12],
  [5.12,1.20,1.90,-.18,.12], [7.83,1.52,2.25,.57,.29],
  [9.22,.49,1.44,.37,.11], [12.45,.56,1.07,.22,-.19],
  [15.75,1.25,2.63,.98,-.12], [16.72,.46,.88,.22,.16],
  [19.89,.85,1.6,-.19,.18], [22.35,.68,1.49,.42,.29],
  [23.93,.95,2.06,.54,.05], [27.75,1.37,1.12,.17,-.08]
];

function windRecord(){
  const out = new Float32Array(samples*2);
  for(let i=0;i<samples;i++){
    const t=i/hz;
    for(const [peak,up,down,x,y] of squalls){
      const d=t-peak-period*Math.round((t-peak)/period);
      const k=clamp(1-Math.abs(d)/(d<0 ? up : down));
      const f=k*k*(3-2*k);
      out[i*2]+=f*x;
      out[i*2+1]+=f*y;
    }
    const phase=i*2*Math.PI/samples;
    const force=.025+.079*Math.abs(out[2*i]);
    out[i*2]+=force*(Math.sin(phase*23)+.57*Math.sin(phase*43+2.3));
    out[i*2+1]+=force*(Math.cos(phase*19+.8)+.47*Math.cos(phase*39));
  }
  return out;
}

// A bank of damped oscillators. Dense wood takes longer to load and is
// slower to return than a flowering shoot. Warm up for a full cycle.
function response(record, frequency, damping) {
  const track=new Float32Array((samples+1)*2);
  const w=2*Math.PI*frequency/hz;
  for(let axis=0;axis<2;axis++){
    let x=0,v=0;
    for(let k=0;k<2*samples;k++){
      const i=2*(k%samples)+axis;
      v+=w*w*(record[i]-x)-2*damping*w*v;
      x+=v;
      track[i]=x;
    }
    track[2*samples+axis]=track[axis];
  }
  return track;
}
const record=windRecord();
const tracks=Array.from({length:16},(_,i)=>response(record,.56+.107*i+.005*i*i,.53-.012*i));

export const atlasWidth=256;

// Two RGBA texels per joint, first the world position and load, then a unit
// quaternion. Children are always appended after their parent, including at
// a fork. Every branch, petiole and raceme reads the very same attachment.
export function createRig(segments){
  const count=segments.length/8+1;
  const height=Math.ceil(count*2/atlasWidth);
  const data=new Float32Array(height*atlasWidth*4);
  data[2]=6; data[7]=1;
  const links=new Float32Array(count*12);
  for(let i=1; i<count; i++){
    const s=(i-1)*8, j=i*12;
    const parent=segments[s], x=segments[s+1],y=segments[s+2],z=segments[s+3];
    const dx=x-segments[s+4],dy=y-segments[s+5],dz=z-segments[s+6];
    const length=Math.hypot(dx,dy,dz);
    const r=segments[s+7];
    const flex=clamp(.0075/r);
    const seed=.5+.5*Math.sin(37.9*i+3.5*x-4*y);
    // A fork inherits the wake of the limb it grows on. Arrival varies
    // across the crown, with small variations in the lee of other shoots.
    const wake=.82*links[parent*12+11]+.18*(seed-.5);
    const arrival=.18*x+.083*y+.064*(z-6)+wake*.58;
    const bend=length*(.00065+.115*flex*flex)*(.83+.34*seed);
    links.set([parent*8,dx,dy,dz, dx/length,dy/length,dz/length,
               bend*.5, (period-arrival)*hz,Math.floor(11*flex+4*seed),
               .75+.34*seed,wake],j);
  }
  // Long, heavily laden arms bend less at the base than short sprays.
  // Compute the longest supported span once, walking from tips to trunk.
  const span=new Float32Array(count);
  for(let i=count-1;i>0;i--){
    const j=12*i, parent=links[j]/8;
    const lever=span[i]+Math.hypot(links[j+1],links[j+2],links[j+3]);
    span[parent]=Math.max(span[parent],lever);
    links[j+7]*=1.45/(1+(.055+.008*lever*lever)*lever*lever);
  }
  function pose(seconds){
    const clock=(seconds%period+period)%period*hz;
    for(let j=12,k=8;k<8*count;j+=12,k+=8){
      const parent=links[j];
      const row=tracks[links[j+9]];
      const at=(clock+links[j+8])%samples;
      const n=Math.floor(at),f=at-n,idx=n*2;
      const wind=row[idx]+(row[idx+2]-row[idx])*f;
      const side=row[idx+1]+(row[idx+3]-row[idx+1])*f;
      const dx=links[j+1],dy=links[j+2],dz=links[j+3];
      const ax=links[j+4],ay=links[j+5],az=links[j+6];
      const force=wind*links[j+10], breeze=side+force*(.21+links[j+11]), lift=-.32*force+.49*side;
      // Torque is perpendicular to the segment and the load. Compose the
      // small local bend with the inherited rotation, never scale a segment.
      const bend=links[j+7];
      const u=(ay*lift-az*breeze)*bend;
      const v=(az*force-ax*lift)*bend;
      const w=(ax*breeze-ay*force)*bend;
      const a=data[parent+4],b=data[parent+5],c=data[parent+6],d=data[parent+7];
      let x=a+u*d+v*c-w*b,y=b+v*d+w*a-u*c,z=c+w*d+u*b-v*a,h=d-u*a-v*b-w*c;
      const inv=1/Math.sqrt(x*x+y*y+z*z+h*h);
      x*=inv;y*=inv;z*=inv;h*=inv;
      const tx=2*(y*dz-z*dy),ty=2*(z*dx-x*dz),tz=2*(x*dy-y*dx);
      data[k]=data[parent]+dx+h*tx+y*tz-z*ty;
      data[k+1]=data[parent+1]+dy+h*ty+z*tx-x*tz;
      data[k+2]=data[parent+2]+dz+h*tz+x*ty-y*tx;
      data[k+3]=force;
      data[k+4]=x;data[k+5]=y;data[k+6]=z;data[k+7]=h;
    }
    return data;
  }
  return {width:atlasWidth,height,count,pose};
}
