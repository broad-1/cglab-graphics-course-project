#ifndef CGLAB_RAYTRACE
#define CGLAB_RAYTRACE
// Perspective-correct screen traversal, using interpolated Q=P/w and k=1/w.
// A single visible depth layer limits all screen-space reflection/GI queries.
bool traceScreenRay(vec3 origin, vec3 direction, float distanceLimit, int steps, float jitter,
                    out vec2 hitUV, out float hitDistance) {
    float reach = distanceLimit;
    if (direction.z > 0.001) reach = min(reach, (-near * 1.15 - origin.z) / direction.z);
    if (reach < 0.15) return false;
    vec3 end = origin + direction * reach;
    vec4 h0 = gbufferProjection * vec4(origin, 1), h1 = gbufferProjection * vec4(end, 1);
    if (h0.w <= 0.0 || h1.w <= 0.0) return false;
    float k0 = 1.0 / h0.w, k1 = 1.0 / h1.w;
    vec2 uv0 = h0.xy * k0 * 0.5 + 0.5, uv1 = h1.xy * k1 * 0.5 + 0.5;
    vec3 q0 = origin * k0, q1 = end * k1;
    int count = max(4, min(steps, int(length((uv1 - uv0) * vec2(viewWidth, viewHeight)))));
    float previousT = 0.0, previousGap = -1e5;
    for (int i = 0; i < 48; ++i) {
        if (i >= count) break;
        float t = min((float(i) + 0.55 + jitter * 0.4) / float(count), 1.0);
        vec2 uv = mix(uv0, uv1, t);
        if (!insideScreen(uv)) break;
        vec3 ray = mix(q0, q1, t) / mix(k0, k1, t);
        float depth = texture(depthtex0, uv).r;
        if (depth >= 0.999999) { previousT = t; previousGap = -1e5; continue; }
        vec3 surface = viewPosition(uv, depth);
        float gap = surface.z - ray.z;
        float thickness = 0.18 + length(ray - origin) * 0.045;
        if (gap > 0.0 && previousGap <= 0.0) {
            float low = previousT, high = t;
            for (int j = 0; j < 5; ++j) {
                float mid = (low + high) * 0.5;
                vec2 mu = mix(uv0, uv1, mid);
                vec3 mp = mix(q0, q1, mid) / mix(k0, k1, mid);
                float sz = viewPosition(mu, texture(depthtex0, mu).r).z;
                if (sz > mp.z) high = mid; else low = mid;
            }
            vec2 candidate = mix(uv0, uv1, high);
            vec3 rp = mix(q0, q1, high) / mix(k0, k1, high);
            float error = viewPosition(candidate, texture(depthtex0, candidate).r).z - rp.z;
            if (error >= -0.02 && error < thickness && length(rp - origin) > 0.12) {
                hitUV = candidate; hitDistance = length(rp - origin); return true;
            }
        }
        previousGap = gap; previousT = t;
    }
    hitUV = vec2(0); hitDistance = reach;
    return false;
}
#endif
