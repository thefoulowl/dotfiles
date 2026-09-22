//!HOOK MAIN
//!BIND HOOKED
//!DESC industrial smoke — procedural wallpaper, drawn per frame on the GPU

/* The whole wallpaper lives here: graphite field, engineering grid, horizon,
 * amber brackets, and smoke that is advected by a slow curling flow field.
 * Nothing loops — the flow is driven by mpv's frame counter, so the motion
 * never returns to a previous state the way a video does.
 *
 * Driven by: mpvpaper -o "--glsl-shader=<this>" <monitor> av://lavfi:nullsrc
 */

const vec3  BG     = vec3(0.043, 0.047, 0.055);   // #0b0c0e
const vec3  GRID   = vec3(0.082, 0.090, 0.106);
const vec3  GRID2  = vec3(0.118, 0.129, 0.149);
const vec3  DIM    = vec3(0.227, 0.243, 0.275);
const vec3  SMOKE  = vec3(0.395, 0.415, 0.460);
const vec3  AMBER  = vec3(0.878, 0.627, 0.188);   // #e0a030
const float FPS    = 20.0;   // matches livepaper's default rate

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);                   // smoothstep interpolation
    float a = hash(i), b = hash(i + vec2(1, 0));
    float c = hash(i + vec2(0, 1)), d = hash(i + vec2(1, 1));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

/* Octave counts are deliberately small and explicit. Smoke this soft gets
 * nothing from the 5th octave except GPU time — the visible shape comes from
 * the warping, not the detail. */
float fbm2(vec2 p) {
    float v = 0.5 * vnoise(p);
    return v + 0.25 * vnoise(p * 2.02 + vec2(17.3, 9.1));
}

float fbm3(vec2 p) {
    float v = 0.5 * vnoise(p);
    p = p * 2.02 + vec2(17.3, 9.1);  v += 0.25 * vnoise(p);
    p = p * 2.02 + vec2(9.7, 31.4);  return v + 0.125 * vnoise(p);
}

float fbm4(vec2 p) {
    float v = 0.5 * vnoise(p);
    p = p * 2.02 + vec2(17.3, 9.1);  v += 0.25  * vnoise(p);
    p = p * 2.02 + vec2(9.7, 31.4);  v += 0.125 * vnoise(p);
    p = p * 2.02 + vec2(23.1, 5.5);  return v + 0.0625 * vnoise(p);
}

/* a slowly rotating flow field: smoke drifts, curls, and changes its mind */
vec2 flow(vec2 p, float t) {
    float a = fbm2(p * 0.6 + vec2(t * 0.05, t * 0.03)) * 6.2831;
    vec2 curl = vec2(cos(a), sin(a));
    vec2 wind = vec2(0.055 * sin(t * 0.07) + 0.035, -0.045 - 0.02 * cos(t * 0.05));
    return curl * 0.22 + wind;
}

vec4 hook() {
    vec2 res = target_size;
    vec2 uv  = HOOKED_pos;
    vec2 px  = uv * res;
    float ar = res.x / res.y;
    vec2 p   = vec2(uv.x * ar, uv.y);
    float t  = float(frame) / FPS;

    /* ── base ────────────────────────────────────────────────────── */
    vec3 col = BG;

    /* ── smoke: fbm advected through the flow, twice warped ──────── */
    vec2 q  = p * 2.6;
    vec2 f1 = flow(q, t);
    /* the second warp reuses the first, rotated — a second flow() lookup cost
       as much as the rest of the shader and looked no different */
    vec2 f2 = vec2(-f1.y, f1.x) * 1.3;
    float w1 = fbm3(q + f1 * t * 0.9);
    float w2 = fbm3(q * 1.05 + f2 * t * 0.7 + w1 * 1.3);
    float d  = fbm4(q * 0.62 + w2 * 0.9 + f1 * t * 0.45);

    /* smoothstep, not pow: hard curves are what made it look like stone */
    d = smoothstep(0.28, 0.72, d);

    /* where smoke lives: a broad drifting body, thinner high and at the edges */
    /* a soft blob that wanders: smoke gathers somewhere and moves on */
    vec2 c = vec2(0.34 + 0.16 * sin(t * 0.043) + 0.06 * sin(t * 0.017),
                  0.74 + 0.10 * cos(t * 0.031));
    float body = 1.0 - smoothstep(0.05, 0.58, length((uv - c) * vec2(ar * 0.58, 1.0)));
    body = max(body, (1.0 - smoothstep(0.62, 1.0, uv.y)) * 0.30);   // haze along the floor
    body *= 0.75 + 0.25 * fbm2(q * 0.35 + t * 0.02);                 // ragged, not a disc
    float dens = d * body * 0.68;          // no edge falloff: it reaches the sides

    col = mix(col, SMOKE, clamp(dens, 0.0, 1.0));

    /* ── amber: an ember low in the smoke ─────────────────────────── */
    vec2 ember = vec2((0.34 + 0.16 * sin(t * 0.043)) * ar, 0.90);
    float gl = exp(-length(p - ember) * 16.0) * (0.6 + 0.2 * sin(t * 0.8));
    col += AMBER * gl * 0.40 * (0.5 + dens);

    /* a little grain so flat areas don't band on a dark panel */
    col += (hash(px + fract(t)) - 0.5) * 0.006;

    return vec4(col, 1.0);
}
