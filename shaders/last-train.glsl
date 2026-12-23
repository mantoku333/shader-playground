// Last Train / Image pass / no textures
// Drag sideways for parallax, up for night. Try PARALLAX = 0.0.
const float PARALLAX = 1.0;
const float NIGHT = 0.22;
const float LIGHTS = 0.48;

// 同じ区画には、どのフレームでも同じ乱数を返す。
float pick(vec2 cell) {
    vec2 q = fract(cell * vec2(0.1031, 0.1379));
    q += dot(q, q.yx + 27.31);
    return fract(q.x * q.y * 31.73);
}

// ビルを1層描く。xをずらすと街全体が横に流れる。
vec3 block(vec3 bg, vec2 p, float depth, float motion) {
    p.x += 137.0 * depth + motion;
    float pitch = 12.0 + 9.0 * depth;
    float id = floor(p.x / pitch);
    float x = mod(p.x, pitch);
    float r = pick(vec2(id, depth + 4.0));
    float roof = floor(8.0 + (1.0 - depth) * 26.0 + r*r*44.0);
    float y = p.y;
    vec3 ink = mix(vec3(.39,.28,.50), vec3(.065,.059,.18), depth);
    // 屋上アンテナと航空障害灯
    if (r > .75 && abs(x - 4.0) < .6) {
        if (y == roof + 6.0) return vec3(1.,.26,.29);
        if (y >= roof && y < roof + 6.0) return ink;
    }
    if (y >= roof || x >= pitch - 1.0) return bg;
    if (x < 1.0 || y == roof - 1.0) return ink + vec3(.16,.09,.11);
    vec2 w = vec2(x, roof-y-2.0);
    vec2 cell = floor(w / vec2(4.,3.));
    float seed = pick(cell + vec2(37.*id, 19.*depth));
    vec3 lamp = mix(vec3(.36,.75,1.), vec3(1.,.74,.45), step(.53,r));
    if (mod(w.x,4.) < 2.0 && mod(w.y,3.) < 1.0 && seed < LIGHTS)
        return mix(ink, lamp, (.25+.7*depth)*(.5+.5*fract(seed*26.)));
    return ink * (x > pitch*.72 ? .78 : 1.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    // 画面の高さを180ドットに固定。p.y = 0 が対岸。
    vec2 p = floor((fragCoord - vec2(.5,.28)*iResolution.xy)*180./iResolution.y);
    vec2 mouse = clamp(iMouse.xy/iResolution.xy,0.,1.);
    float par = iMouse.z > 0. ? mouse.x*1.6 : PARALLAX;
    float night = iMouse.z > 0. ? mouse.y : NIGHT;
    float t = iTime;
    vec2 q = p;

    // 水面では街を上下反転。走査線ごとに横にずらすと光が揺れる。
    float wave = pick(vec2(p.y, floor(p.x/12. + t*1.7)));
    if (p.y < 0.) {
        q.y = floor(-p.y*1.55 + 3.*wave);
        q.x += floor((wave-.5)*(3.-p.y*.43) + 2.*sin(p.y*1.8+t*2.));
    }
    float h = clamp(q.y/130.,0.,1.);
    vec3 dusk = mix(vec3(1.,.55,.39), vec3(.51,.31,.62), smoothstep(.1,.57,h));
    dusk = mix(dusk,vec3(.045,.065,.24),smoothstep(.42,1.,h));
    vec3 sky = mix(dusk, mix(vec3(.21,.26,.56),vec3(.018,.02,.11),h),night);
    float star = pick(q+11.);
    if (star > .991) sky += (.54+.32*sin(3.*t+star*9500.))*h;
    vec2 moon = q - vec2(57.,84.);
    sky += vec3(.5,.22,.08)*exp(-length(moon)*.055);
    if (length(moon) < 15.) sky = vec3(1.,.91,.71);
    vec2 cloud = vec2(q.x*.019+t*.021,q.y*.32);
    if (pick(floor(cloud)) > .79 && q.y < 80. && fract(cloud.y)<.5)
        sky = mix(sky,vec3(.76,.44,.57),.34*(1.-night));

    // ここが視差の実験。par = 0 なら3層とも同じ速さ。
    vec3 col = sky;
    for (int i=0; i<3; ++i) {
        float d = float(i)*.5;
        float speed = 3. + par * 21. * d*d;
        col = block(col, q, d, floor(t*speed));
    }
    if (p.y < 0.) {
        col *= vec3(.52,.59,.82)*(.42+wave*.65);
        col += vec3(.025,.035,.105);
        if (wave>.905) col += vec3(.21,.13,.22);
        float shimmer = exp(-abs(q.x-57.)*.051);
        col += vec3(.94,.55,.24)*shimmer*(.12+.8*step(.74,wave));
    }
    // 至近距離の橋の欄干と架線。画面の外から次の柱がやってくる。
    float rail = p.x + floor(t*(3.+par*110.));
    float pole = mod(rail+121.,264.);
    vec3 iron = vec3(.029,.026,.091);
    float wire = floor(103.+.0008*(pole-132.)*(pole-132.));
    if (p.y == wire || p.y == wire+6.) col = mix(col,iron,.78);
    if (abs(p.y+33.)<=1. || (p.y < -33. && mod(rail,38.)<3.) || p.y< -46.) col=iron;
    if (p.y == -31.) col=vec3(.35,.26,.42);
    if (pole<5. || (abs(p.y-115.)<1.5 && (pole<17. || pole>252.))) col=iron;
    if (pole==4. && mod(p.y,5.)<3. && abs(p.y-4.)<8.) col=vec3(.82,.52,.29);
    fragColor = vec4(col,1.);
}
