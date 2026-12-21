#ifndef CGLAB_MATH
#define CGLAB_MATH
const float PI = 3.141592653589793;
float saturate(float x) { return clamp(x, 0.0, 1.0); }
vec3 safeNormalize(vec3 v) { return v * inversesqrt(max(dot(v, v), 1e-12)); }
float luminance(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }
vec3 srgbToLinear(vec3 c) {
    return mix(c / 12.92, pow(max((c + 0.055) / 1.055, vec3(0.0)), vec3(2.4)), step(vec3(0.04045), c));
}
vec3 linearToSrgb(vec3 c) {
    c = max(c, vec3(0.0));
    return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}
float hash12(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.0973, 0.1099));
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}
float valueNoise2(vec2 p) {
    vec2 b = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash12(b), hash12(b + vec2(1, 0)), f.x),
               mix(hash12(b + vec2(0, 1)), hash12(b + 1.0), f.x), f.y);
}
float fbm(vec2 p) {
    float r = 0.0, a = 0.5;
    for (int i = 0; i < 4; ++i) { r += a * valueNoise2(p); p = mat2(1.7, -1.2, 1.2, 1.7) * p + 13.0; a *= 0.5; }
    return r;
}
vec2 octEncode(vec3 n) {
    n /= max(abs(n.x) + abs(n.y) + abs(n.z), 1e-6);
    vec2 v = n.xy;
    if (n.z < 0.0) v = (1.0 - abs(v.yx)) * mix(vec2(-1), vec2(1), step(vec2(0), v));
    return v * 0.5 + 0.5;
}
vec3 octDecode(vec2 e) {
    vec2 f = e * 2.0 - 1.0;
    vec3 n = vec3(f, 1.0 - abs(f.x) - abs(f.y));
    float t = clamp(-n.z, 0.0, 1.0);
    n.xy += mix(vec2(t), vec2(-t), step(vec2(0), n.xy));
    return safeNormalize(n);
}
vec3 viewPosition(vec2 uv, float depth) {
    vec4 p = gbufferProjectionInverse * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return p.xyz / p.w;
}
vec3 relativeWorld(vec3 v) { return (gbufferModelViewInverse * vec4(v, 1.0)).xyz; }
vec3 viewNormal(vec3 n) { return safeNormalize(mat3(gbufferModelView) * n); }
vec3 sunDirection() { return safeNormalize(mat3(gbufferModelViewInverse) * sunPosition); }
vec3 lightDirection() { return safeNormalize(mat3(gbufferModelViewInverse) * shadowLightPosition); }
float dayAmount() { return smoothstep(-0.12, 0.12, sunDirection().y); }
bool insideScreen(vec2 p) { return all(greaterThan(p, vec2(0.002))) && all(lessThan(p, vec2(0.998))); }
mat3 tangentBasis(vec3 n) {
    vec3 t = safeNormalize(cross(abs(n.y) < 0.95 ? vec3(0, 1, 0) : vec3(1, 0, 0), n));
    return mat3(t, cross(n, t), n);
}
vec3 cosineHemisphere(vec2 u) {
    float r = sqrt(u.x), a = 2.0 * PI * u.y;
    return vec3(r * cos(a), r * sin(a), sqrt(max(1.0 - u.x, 0.0)));
}
#endif
