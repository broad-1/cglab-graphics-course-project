#ifndef CGLAB_SHADOWS
#define CGLAB_SHADOWS
const vec2 shadowDisk[16] = vec2[16](
    vec2(-0.62,-0.40),vec2(0.19,-0.85),vec2(0.75,-0.35),vec2(-0.18,0.12),
    vec2(-0.82,0.24),vec2(0.30,0.47),vec2(0.79,0.44),vec2(-0.31,0.83),
    vec2(0.02,-0.36),vec2(-0.94,-0.11),vec2(0.48,-0.68),vec2(-0.43,-0.78),
    vec2(0.54,0.03),vec2(-0.52,0.43),vec2(0.13,0.94),vec2(0.91,0.10));
vec3 shadowCoordinate(vec3 p) {
    vec4 h = shadowProjection * shadowModelView * vec4(p, 1.0);
    return h.xyz / h.w * 0.5 + 0.5;
}
float rawShadow(vec3 p) {
#if SHADOWS == 0 || defined(CGLAB_NETHER) || defined(CGLAB_END)
    return 1.0;
#else
    vec3 q = shadowCoordinate(p);
    if (any(lessThan(q, vec3(0.002))) || any(greaterThan(q, vec3(0.998)))) return 1.0;
    return step(q.z - 0.00035, texture(shadowtex0, q.xy).r);
#endif
}
float surfaceShadow(vec3 p, vec3 n) {
#if SHADOWS == 0 || defined(CGLAB_NETHER) || defined(CGLAB_END)
    return 1.0;
#else
    float nl = saturate(dot(n, lightDirection()));
    vec3 q = shadowCoordinate(p + n * (0.025 + 0.045 * (1.0 - nl)));
    if (any(lessThan(q, vec3(0.002))) || any(greaterThan(q, vec3(0.998)))) return 1.0;
    // Orthographic receiver plane. Each texel has its own expected depth on
    // a sloping surface, even when the whole footprint is on the same wall.
    vec3 lightNormal = mat3(shadowModelView) * n;
    float nz = max(abs(lightNormal.z), 0.15) * (lightNormal.z < 0.0 ? -1.0 : 1.0);
    vec2 depthSlope = -lightNormal.xy / nz * shadowProjection[2][2]
                    / vec2(shadowProjection[0][0], shadowProjection[1][1]);
    vec2 resolution = vec2(textureSize(shadowtex0, 0));
    float bias = 0.000055 + 0.00008 * (1.0 - nl);
    float spacing = 1.0;
#if SOFT_SHADOWS == 2
    float blockers = 0.0, sum = 0.0;
    for (int i = 0; i < 8; ++i) {
        vec2 uv = (floor(q.xy * resolution + shadowDisk[i] * 5.0) + 0.5) / resolution;
        float gap = q.z + dot(depthSlope, uv - q.xy) - texture(shadowtex0, uv).r;
        if (gap > bias) { sum += gap; blockers += 1.0; }
    }
    if (blockers > 0.0) spacing = clamp(1.0 + sum / blockers * 65.0, 1.0, 2.5);
#endif
#if SOFT_SHADOWS == 0
    return step(q.z - bias, texture(shadowtex0, q.xy).r);
#else
    float visibility = 0.0, total = 0.0;
    vec2 center = q.xy * resolution;
    for (int y = 0; y < 4; ++y) for (int x = 0; x < 4; ++x) {
        vec2 texel = floor(center + (vec2(x,y) - 1.5) * spacing) + 0.5;
        vec2 delta = texel - center;
        vec2 tent = max(vec2(0.0), 2.0 - abs(delta) / spacing);
        float weight = tent.x * tent.y;
        float receiver = q.z + dot(depthSlope, delta / resolution);
        float caster = texture(shadowtex0, texel / resolution).r;
        visibility += weight * step(receiver - bias, caster);
        total += weight;
    }
    float edge = smoothstep(shadowDistance * 0.80, shadowDistance, length(p.xz));
    return mix(visibility / max(total, 0.001), 1.0, edge);
#endif
#endif
}
#endif
