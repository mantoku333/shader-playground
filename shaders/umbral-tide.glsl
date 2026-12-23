// UMBRAL TIDE  /  Shadertoy Image pass, no channels
// Adapted from 261223 C (渦潮) [313] by メタグルスル · https://www.shadertoy.com/view/sfffzl
// Based on XorDev · https://x.com/XorDev/status/2135570031555514519
// CC BY-NC-SA 4.0 · https://creativecommons.org/licenses/by-nc-sa/4.0/
// Changes: curved axis, spiral folds, two-tone emission, controls and tone mapping.

const float SPEED = 0.56;
const float TWIST = 1.65;
const float TURBULENCE = 1.0;
const float GLOW = 0.98;
const float HUE = 0.0;
const int STEPS = 96;

// RGBのグレー軸を中心に色を回転
vec3 tint(vec3 col, float angle) {
    const vec3 axis = vec3(0.57735027);
    return max(vec3(0.), col*cos(angle) + cross(axis,col)*sin(angle)
               + axis*dot(axis,col)*(1.-cos(angle)));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = 6.3 + iTime*SPEED;
    vec2 uv = (2.*fragCoord-iResolution.xy)/iResolution.y;
    vec2 aim = iMouse.z > 0. ? (2.*iMouse.xy-iResolution.xy)/iResolution.y : vec2(0.);
    vec3 ray = normalize(vec3(uv - .48*aim, 1.12));
    vec3 light = vec3(0.);
    float travel = 0.;

    for(int k=0; k<STEPS; ++k) {
        vec3 pos = ray*travel;
        // 曲がったトンネル。奥ほど軸のずれが大きくなる
        float depth = pos.z*.125;
        vec2 bend = vec2(cos(.43*t+.72*depth),sin(.62*t+.61*depth));
        vec2 xy = pos.xy - bend*min(.44*depth,2.5);
        float a = k == 0 ? 0. : atan(xy.y,xy.x+1e-6);
        float phi = a + TWIST*log(1.+depth*.48) - .24*t;
        float r = length(xy) - 9.;
        // 二重らせん状のうねりを、円筒座標に重ねる
        float fold = 2.*phi + .55*t;
        vec3 p = vec3(phi, -depth-t, r+.84*sin(fold)+.26*cos(3.*fold));
        for(int n=1; n<=9; ++n) {
            float f = float(n);
            p += TURBULENCE*sin(f*p.yzx + t + float(k+1)*.123 + .135*travel)/f;
        }
        // 光の膜に近いほど小さく前進し、細かい筋を拾う
        vec3 ridges = .19*(1.-cos(6.*p));
        float ds = max(.003, .19*length(vec4(ridges,p.z)));
        travel += ds;
        float side = sin(phi+.39+.42*(p.x-phi)+.21*sin(p.y));
        vec3 ice  = vec3(.24,.59,1.02);
        vec3 fire = vec3(1.04,.66,.31);
        vec3 color = mix(ice,fire,smoothstep(-.37,.37,side));
        float beam = clamp(.5+.5*cos(fold+.38*p.z-.32),0.,1.);
        float energy = .22 + .96*beam*beam;
        color += vec3(.26,.28,.23)*pow(beam,5.) + .16*exp(-9.*ds);
        light += color*energy/(ds*travel);
    }
    vec3 hdr = tint(light * (.061*GLOW),HUE);
    vec3 col = tanh(hdr*hdr*.87 + .053*hdr);
    col += vec3(.006,.009,.027)*(1.-col);
    fragColor = vec4(col,1.);
}
