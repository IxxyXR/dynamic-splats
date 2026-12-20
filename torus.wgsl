uniform flowParams: vec3f;
var<private> flowColor: vec4f;
var<private> flowScale: vec3f;
var<private> flowRotation: vec4f;
fn getCenter() -> vec3f {
    let seed = loadSeed();
    let t = uniform.flowParams.x;
    let u = seed.x + t * (0.36 + 0.13 * seed.z);
    let phase = 3.0 * u - t;
    let v = seed.y + uniform.flowParams.y * (phase + sin(phase + t * 0.3)) + t * seed.w * 0.4;
    let r = 0.56 + 0.16 * sin(5.0*u + t) + seed.z * 0.28;
    let ring = 2.0 + r * cos(v);
    let pulse = pow(0.5 + 0.5 * cos(4.0*u - 2.3*t + seed.y), 4.0);
    let tint = mix(vec3f(0.035,0.5,0.94),vec3f(0.28,1.0,0.77),seed.w);
    let hue = mix(tint,vec3f(1.0,0.37,0.12),smoothstep(0.15,0.85,sin(seed.y)));
    flowColor = vec4f(mix(hue,vec3f(1.0,0.93,0.76),pulse*0.64),0.27+0.48*pulse);
    flowScale = vec3f(0.035,0.009,0.009)*(0.75+seed.w*0.6+pulse*0.35)*uniform.flowParams.z;
    let a = -0.5*(u+1.5707963);
    flowRotation = vec4f(0.0,sin(a),0.0,cos(a));
    return vec3f(ring*cos(u),r*sin(v)+0.42*sin(2.0*u+t),ring*sin(u));
}
fn getColor() -> vec4f { return flowColor; }
fn getScale() -> vec3f { return flowScale; }
fn getRotation() -> vec4f { return flowRotation; }
