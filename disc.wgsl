uniform warp: vec3f; // shape, amount, animation time
uniform chaos: vec4f; // amplitude, frequency, time, scatter flag
fn surface(xy: vec2f) -> vec3f {
    let r = length(xy);
    let a = atan2(xy.y,xy.x);
    let m = uniform.warp.y;
    let mode = i32(uniform.warp.x);
    let t = uniform.warp.z;
    var p = vec3f(xy,0.0);
    if(mode == 0){
        p.z = 0.22*m*r*r*(sin(3.0*a-2.0*t+3.0*r)+0.48*cos(2.0*a+t));
    } else if(mode == 1 && m>0.0001){
        let bend = 3.14159*m;
        let arc = xy.x*bend;
        p = vec3f(sin(arc)/bend,xy.y,(cos(arc)-0.5*(1.0+cos(bend)))/bend);
    } else if(mode == 2){
        let h = clamp(0.986-1.972*(r*r-0.015625)/0.984375,-0.9999,0.9999);
        let ball = 0.81*vec3f(xy/r*sqrt(1.0-h*h),h);
        p = mix(p,ball,m);
    } else if(mode == 3){
        p.z = m*0.85*(xy.x*xy.x-xy.y*xy.y);
    } else if(mode == 4){
        let angle = xy.x*m*3.14159;
        p = vec3f(xy.x,xy.y*cos(angle),xy.y*sin(angle));
    }
    if(uniform.chaos.x>0.0 && uniform.chaos.w<0.5){
        // Smooth, deterministic displacement in disc coordinates.
        let v = vec3f(xy*uniform.chaos.y,uniform.chaos.z);
        let q = sin(v.xyx+v.yxy*vec3f(0.65,-0.8,1.35)+v.z*vec3f(1.1,0.9,-0.8));
        p += uniform.chaos.x*(0.34*q+0.18*sin(q.zxy+v.yxy*2.1-v.z));
    }
    return p;
}
// Real and imaginary parts of (N.V + i T.V)^l are real spherical
// harmonics of degree l because N and T form an orthonormal pair.
fn squareComplex(z: vec2f) -> vec2f {
    return vec2f(z.x*z.x-z.y*z.y,2.0*z.x*z.y);
}
fn discCenter() -> vec3f {
    let s = loadSeed();
    let a = s.x;
    let r = sqrt(mix(0.015625,1.0,s.w));
    let radial = vec2f(cos(a),sin(a));
    let tangent = vec2f(-radial.y,radial.x);
    let xy = radial*r;
    var center = surface(xy);
    let dr = surface(xy+0.0005*radial)-surface(xy-0.0005*radial);
    let da = surface(xy+0.0005*tangent)-surface(xy-0.0005*tangent);
    let n = normalize(cross(dr,da));
    let along = normalize(da);
    let across = cross(along,n);
    if(uniform.chaos.w>0.5 && uniform.chaos.x>0.0){
        let phase = fract(s.xyz*vec3f(71.71,53.39,99.13))*6.283185;
        center += uniform.chaos.x*0.68*sin(phase+uniform.chaos.z*vec3f(1.0,1.31,0.79));
    }
    let pos = 2.48*center;
    let view = normalize(uniform.eye-pos);
    let stretch = select(1.0,1.0+0.62*uniform.warp.y,uniform.warp.x==2.0);
    let size = 0.0118*uniform.flowParams.z*stretch;
    flowScale = vec3f(size,size,0.002);
    flowRotation = select(normalize(vec4f(-n.y,n.x,0.0,1.0+n.z)),vec4f(1.0,0.0,0.0,0.0),n.z < -0.99999);

    // Rotate the optical frame independently of the surface.
    let angle = uniform.optics.x*0.54;
    let axis = cos(angle)*along+sin(angle)*across;
    let v = vec2f(dot(view,n),dot(view,axis));
    let b2 = squareComplex(v);
    let b4 = squareComplex(b2);
    let b8 = squareComplex(b4);
    let b16 = squareComplex(b8);
    let phase = vec3f(0.0,2.0944,4.18879)+vec3f(4.5*r);
    let spectrum = b8.x*cos(phase)+b8.y*sin(phase);
    let glint = 0.5*(b16.x+b8.x);
    let groove = 0.035*sin(484.0*r)+0.016*sin(927.0*r);
    var color = vec3f(0.42,0.46,0.55)+groove;
    var alpha = 0.96;
    var shine = 0.47*spectrum+vec3f(0.24*b2.x+0.22*glint);
    if(r<0.335){
        color=vec3f(0.22,0.3,0.39);
        alpha=0.14;
        shine=vec3f(0.24*b4.x);
    }
    if(r>0.335 && r<0.406){
        color=vec3f(0.46,0.52,0.61)+0.08*sin(a*120.0);
        shine=vec3f(0.39*b4.x);
    }
    if(abs(r-0.29)<0.009 || abs(r-0.408)<0.006 || r>0.986){
        color=vec3f(0.075,0.09,0.14);
        shine=vec3f(0.06*b2.x);
    }
    if(r<0.143 || abs(r-0.333)<0.007 || abs(r-0.299)<0.004 || r>0.994){
        color=vec3f(0.72,0.81,0.91);
        shine=vec3f(0.26*b4.x);
        alpha=0.93;
    }
    flowColor=vec4f(max(vec3f(0.01),color+uniform.optics.y*shine),alpha);
    return pos;
}
