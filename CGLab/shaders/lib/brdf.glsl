#ifndef CGLAB_BRDF
#define CGLAB_BRDF
vec3 fresnelSchlick(float vh, vec3 f0) { return f0 + (1.0 - f0) * pow(1.0 - saturate(vh), 5.0); }
vec3 conductorF0(int code) {
    // F0 from the public labPBR n/k table, evaluated as ((n-1)^2+k^2)/((n+1)^2+k^2).
    if (code == 230) return vec3(0.531, 0.547, 0.572);
    if (code == 231) return vec3(0.944, 0.776, 0.373);
    if (code == 232) return vec3(0.912, 0.914, 0.920);
    if (code == 233) return vec3(0.550, 0.556, 0.554);
    if (code == 234) return vec3(0.926, 0.721, 0.504);
    if (code == 235) return vec3(0.632, 0.626, 0.642);
    if (code == 236) return vec3(0.679, 0.643, 0.588);
    if (code == 237) return vec3(0.962, 0.949, 0.922);
    return vec3(-1.0);
}
void decodeReflectance(vec3 albedo, float codeValue, out vec3 f0, out float metal) {
    int code = int(floor(codeValue * 255.0 + 0.5));
    metal = code >= 230 ? 1.0 : 0.0;
    vec3 predefined = conductorF0(code);
    f0 = metal > 0.5 ? (predefined.x >= 0.0 ? predefined * albedo : albedo) : vec3(clamp(codeValue, 0.02, 0.898));
}
vec3 evaluateBRDF(vec3 base, vec3 n, vec3 v, vec3 l, float rough, float code) {
    float nl = saturate(dot(n, l)), nv = max(dot(n, v), 0.002);
    if (nl <= 0.0) return vec3(0);
    vec3 h = safeNormalize(v + l), f0;
    float metal;
    decodeReflectance(base, code, f0, metal);
#if PHONG_MODE == 1
    return (base * (1.0 - metal) / PI + f0 * pow(saturate(dot(reflect(-l, n), v)), 48.0) * 2.0) * nl;
#else
    float alpha = max(rough * rough, 0.003), a2 = alpha * alpha;
    float nh = saturate(dot(n, h)), vh = saturate(dot(v, h));
    float denom = nh * nh * (a2 - 1.0) + 1.0;
    float D = a2 / max(PI * denom * denom, 1e-7);
    float Gv = 2.0 * nv / max(nv + sqrt(a2 + (1.0 - a2) * nv * nv), 1e-5);
    float Gl = 2.0 * nl / max(nl + sqrt(a2 + (1.0 - a2) * nl * nl), 1e-5);
    vec3 F = fresnelSchlick(vh, f0);
    vec3 spec = D * Gv * Gl * F / max(4.0 * nv * nl, 1e-5);
    vec3 diffuse = (1.0 - F) * (1.0 - metal) * base / PI;
    return (diffuse + spec) * nl;
#endif
}
#endif
