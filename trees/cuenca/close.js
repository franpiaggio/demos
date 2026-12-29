// Material variants for the camera that moves through the actual treetop.
// Leave the shader sources of the stationary Trees views unchanged.
export function refine(bloom,timber,green,base) {
  // A corolla has a shallow cup. Giving its petals depth prevents two
  // overlapping racemes from exchanging their entire silhouettes in a frame.
  // Fade and defocus inside the near limit without shrinking the blossom.
  const flowers = {...bloom,
    vert:bloom.vert
      .replace('out vec2 st;', 'out vec2 st; flat out vec2 flowerSize;')
      .replace('float r=a.w*uView.z/z*smoothstep(.16,.41,z);',`
        flowerSize=vec2(z,a.w);
        float r=a.w*uView.z/z;`),
    frag:bloom.frag
      .replace('in vec2 st;', 'in vec2 st; flat in vec2 flowerSize;')
      .replace('if(r>1.+.78/max(params.z,.25))discard;',`
        float depth=flowerSize.x;
        float inFocus=smoothstep(.31,1.32,depth);
        float coverage=smoothstep(.225,.76,depth);
        if(r>1.12+.86/max(params.z,.25)||coverage<.006)discard;`)
      .replace('float detail=smoothstep(1.55,4.8,params.z);',`
        float detail=smoothstep(1.65,5.8,params.z)*(.16+.84*inFocus);`)
      .replace('float aa=min(1.4,.78/max(params.z,.25));',`
        float aa=min(1.4,.91/max(params.z,.25))+.153*(1.-inFocus);`)
      .replace('float large=smoothstep(7.,22.,params.z);',`
        float large=smoothstep(7.,22.,params.z)*inFocus;`)
      .replace('color=vec4(c,min(1.,alpha*1.16));',`
        float bowl=.36*r*r+.037*r*fold;
        gl_FragDepth=1.-.08/max(.08,depth-flowerSize.y*min(.43,bowl));
        color=vec4(c,coverage*min(1.,alpha*1.12));`)
  };
  // Resolve the true front surface of the thick limbs. Each span is the
  // convex hull of two balls. Adjacent spans share a ball at the joint.
  // Centre the quadratic on the first ball to keep small radii precise.
  const woodMaterial=`
    vec3 timberColor(vec3 P,vec3 N,float facing,float depth){
      vec2 f=vec2(P.x-.58*P.y+.24*P.z,.67*P.y+.23*P.x+.74*P.z);
      vec2 g2=vec2(P.x+.61*P.y-.41*P.z,.86*P.y-.31*P.x+.19*P.z);
      vec2 uvBark=f+vec2(.042*noise(f*7.),.021*noise(f*18.));
      float px=depth/(uView.y*uView.z*max(.27,facing));
      float grit=.685+.29*noise(uvBark*vec2(32.,20.))+.32*noise(g2*28.)+
            .42*(noise(f*85.)-.5)*(1.-smoothstep(.38,1.25,85.*px))+
            .42*(noise(g2*153.)-.5)*(1.-smoothstep(.38,1.25,153.*px));
      float sun=max(0.,dot(N,normalize(vec3(-.57,.84,.43))));
      float ambient=.84+.26*noise(f*6.)+.32*max(0.,N.z);
      float side=.67+.33*max(.0,facing);
      float light=ambient*side+sun*sun*(.42+.62*noise(f*2.));
      vec3 bark=vec3(.148,.1,.073)*light*grit+vec3(.019,.015,.016);
      return bark+vec3(.089,.043,.017)*exp(-6.*length(uv()-uSun.xy));
    }`;
  const solid=`
    vec2 radius=widths.xy*widths.zw/uView.z;
    if(max(radius.x,radius.y)>.022){
      vec3 A=vec3(line.xy/uView.z,1.)*widths.z;
      vec3 B=vec3(line.zw/uView.z,1.)*widths.w;
      vec3 V=normalize(vec3(uv()/uView.z,1.));
      vec3 D=B-A;
      float dr=radius.y-radius.x,g=dot(V,A),j=dot(V,D);
      vec3 pa=A-V*g,pb=B-V*(g+j);
      float a2=radius.x*radius.x-dot(pa,pa);
      float b2=radius.y*radius.y-dot(pb,pb);
      float t=a2>=0.?-sqrt(max(a2,0.)):1.e4;
      float u=0.;
      if(b2>=0. && j-sqrt(max(b2,0.))<t){t=j-sqrt(max(b2,0.));u=1.;}
      float inv=1./max(1.e-9,dot(D,D)-dr*dr);
      float k=radius.x*dr-dot(pa,D);
      float aa=1.-j*j*inv,bb=j*k*inv;
      float discr=bb*bb+aa*(a2+k*k*inv);
      if(discr>=0. && aa>1.e-6){
        float hit=(bb-sqrt(discr))/aa;
        float axis=(k+hit*j)*inv;
        if(hit<t && axis>=0. && axis<=1.){t=hit;u=axis;}
      }
      if(t>100.)discard;
      float depth=(g+t)*V.z;
      if(depth<.08)discard;
      gl_FragDepth=depthFor(depth);
      vec3 n=normalize(V*t-pa-D*u);
      vec3 N=uRight*n.x+uUp*n.y+uLook*n.z;
      vec3 P=uEye+ray(uv())*depth;
      color=vec4(timberColor(P,N,-dot(n,V),depth),1.);
      return;
    }`;
  // Thin twigs retain analytic screen-space coverage near pixel size.
  const branches = {...timber,
    vert:timber.vert
      .replace('if(depth.x<.12){',`
        vec2 radii=vec2(a.w,b.w);
        if(depth.x<.12){
          float along=(.12-depth.x)/(depth.y-depth.x);
          rest.xy=mix(rest.xy,rest.zw,along);
          radii.x=mix(radii.x,radii.y,along);`)
      .replace('if(depth.y<.12){',`
        if(depth.y<.12){
          float along=(.12-depth.y)/(depth.x-depth.y);
          rest.zw=mix(rest.zw,rest.xy,along);
          radii.y=mix(radii.y,radii.x,along);`)
      .replace('widths=vec4(vec2(a.w,b.w)*uView.z/depth','widths=vec4(radii*uView.z/depth')
      .replace('float w=max(widths.x,widths.y)', 'float w=(max(radii.x,radii.y)>.022?1.67:1.)*max(widths.x,widths.y)'),
    frag:timber.frag
      .replace('void main(){',woodMaterial+'\nvoid main(){'+solid)
      .replace(/    \/\/ A translucent cap[^]*?float z=mix\(widths.z,widths.w,h\);/,`
        float z=1./mix(1./widths.z,1./widths.w,h);
        // Opaque joint caps seal the adjoining limb in the depth buffer.
        // Only the two side contours should carry fractional coverage.
        if(rad>1.18 && (h<=0. || h>=1.)){
          if(dist>rad)discard;
          alpha=1.;
        }
        if(alpha<.012)discard;
        float along=h*z/widths.w;`)
      .replace('vec2 f=mix(rest.xy,rest.zw,h)', 'vec2 f=mix(rest.xy,rest.zw,along)')
      .replace('grit=.32+noise(f*66.)*.80+noise(f*174.)*.53;',`
        float footprint=z/(uView.y*uView.z);
        float detail=smoothstep(1.8,4.3,rad);
        grit=.985+detail*(.80*(noise(f*66.)-.5)*(1.-smoothstep(.33,1.1,66.*footprint))
            +.53*(noise(f*174.)-.5)*(1.-smoothstep(.33,1.1,174.*footprint)));`)
      .replace('edges*=.71+.55*noise(f*7.);','edges*=mix(1.,.71+.55*noise(f*7.),detail);')
  };
  // The blades use homogeneous projection. gl_FragCoord.w is reciprocal
  // view-space depth and stays continuous across all eight leaf panels.
  const leaves={...green,
    frag:green.frag
      .replace('float fine=1.-smoothstep(.017,.071,px);',`
        float z=1./gl_FragCoord.w;
        float visible=smoothstep(.21,.84,z);
        float fine=(1.-smoothstep(.017,.071,px))*smoothstep(.34,1.3,z);`)
      .replace('float edge=1.-smoothstep(w-aaf,w+aaf,abs(x));',`
        aaf+=.18*(1.-visible);
        float edge=visible*(1.-smoothstep(w-aaf,w+aaf,abs(x)));`)
  };
  // Filter the bark grain as each octave drops below pixel resolution.
  const trunk={...base,frag:base.frag
    .replace('6.19+surface.x*2.', '5.93+surface.x*2.+.083*n.x-.056*n.y')
    .replace('void main(){',woodMaterial+'\nvoid main(){')
    .replace('color=vec4(rgb+vec3(.023,.020,.019),min(.64,z*.18));',`
      vec3 N=vec3(n.x,-n.y,.016);
      vec3 wood=timberColor(uEye+rd*z/rd.z,N,-dot(N,normalize(rd)),z/rd.z);
      color=mix(vec4(rgb+vec3(.023,.020,.019),min(.64,z*.18)),vec4(wood,1.),smoothstep(4.06,5.35,p.y));`)
    .replace('float dp=.0009+.0008*z;',`
      float footprint=z/(uView.y*uView.z*rd.z);
      float dp=max(.0009+.0008*z,.82*footprint);`)
    .replace('grain*=1.+.23*(noise(barkUV*238.)-.5);',`
      grain*=1.+.23*(noise(barkUV*238.)-.5)*(1.-smoothstep(.27,1.,238.*footprint));
      grain=mix(grain,1.,.71*smoothstep(.34,1.23,146.*footprint));`)};
  return [flowers,branches,leaves,trunk];
}

