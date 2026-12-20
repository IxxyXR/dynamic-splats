uniform eye: vec3f;
uniform optics: vec3f;

// Zonal spherical harmonics. By the addition theorem each P_l(dot(axis,view))
// evaluates all 2l+1 rotated coefficients of band l without storing them.
// Weights expand ((1+x)/2)^3, giving a nonnegative directional lobe.
fn lobe(axis: vec3f, view: vec3f) -> f32 {
    let x = dot(axis, view);
    let p2 = 0.5 * (3.0*x*x - 1.0);
    let p3 = 0.5 * x * (5.0*x*x - 3.0);
    return 0.25 + 0.45*x + 0.25*p2 + 0.05*p3;
}

fn getCenter() -> vec3f {
    if (uniform.optics.z > 1.5) { return discCenter(); }
    if (uniform.optics.z > 0.5) { return torusCenter(); }
    let s = loadSeed();
    let t = uniform.flowParams.x;
    let u = s.x - 3.14159;
    let v = s.w*2.0-1.0;
    let strand = round(s.y/1.256637)-2.0;
    let wave = u*1.42 - t*0.88;
    let roll = u*1.25 + 0.9*sin(wave) + 0.43*t;
    let width = 0.67 + 0.31*cos(wave*1.5);
    let rib = floor(54.0*v)/54.0;
    let edge = pow(abs(v), 3.0);
    let fin = 0.13*sin(rib*32.0 + 2.0*wave) + 0.07*sin(6.0*u-t+strand);
    let spread = width*(rib + 0.24*strand) + 0.035*s.z;
    let lift = fin + 0.12*strand + s.z*(0.038+0.22*edge);
    let pos = vec3f(u+0.21*v*v+0.11*strand,
        0.65*sin(wave)+0.19*u + spread*cos(roll)-lift*sin(roll),
        0.73*cos(wave)+spread*sin(roll)+lift*cos(roll));
    let slope = atan(0.19+0.92*cos(wave)-spread*sin(roll)*(1.25+1.278*cos(wave)));
    flowRotation = vec4f(0.0,0.0,sin(slope*0.5),cos(slope*0.5));
    let size = uniform.flowParams.z*(0.55 + 0.52*abs(s.z)+0.35*edge);
    flowScale = vec3f(0.029,0.005,0.006)*size;

    // Optical time changes only the axes of the RGB harmonics.
    let view = normalize(uniform.eye-pos);
    let a = u*2.65 + rib*3.5 + strand*0.53 - uniform.optics.x*1.85 + 0.26*s.z;
    let tilt = 0.62*sin(roll+rib*4.0+strand) + 0.2*s.z;
    let axis = vec3f(sin(a)*cos(tilt),sin(tilt),cos(a)*cos(tilt));
    let crossAxis = vec3f(cos(a),0.0,-sin(a));
    let jade = vec3f(0.025,0.97,0.84);
    let violet = vec3f(0.53,0.14,1.0);
    let amber = vec3f(1.0,0.57,0.12);
    let gold = smoothstep(0.55,0.95,abs(v));
    let base = vec3f(0.016,0.049,0.19);
    let light = jade*lobe(axis,view) + violet*lobe(crossAxis,view)
              + mix(vec3f(0.035,0.16,0.8),amber,gold)*lobe(-axis,view);
    let color = base + mix(vec3f(0.12,0.33,0.42),light,uniform.optics.y);
    flowColor = vec4f(color*(0.83+0.43*s.z+0.18*edge),0.63);
    return pos;
}
