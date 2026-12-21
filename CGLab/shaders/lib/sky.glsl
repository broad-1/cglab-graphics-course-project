#ifndef CGLAB_SKY
#define CGLAB_SKY
vec3 sunlightColor() {
    float d = dayAmount();
    float elevation = abs(sunDirection().y);
    vec3 daylight = mix(vec3(3.1, 1.15, 0.40), vec3(3.4, 3.15, 2.65), smoothstep(0.02, 0.5, elevation));
    return mix(vec3(0.075, 0.105, 0.19), daylight, d) * mix(1.0, 0.38, rainStrength);
}
vec3 skyRadiance(vec3 ray, bool disks) {
    vec3 s = sunDirection();
    float day = dayAmount(), h = saturate(ray.y);
    vec3 zenith = mix(vec3(0.004, 0.010, 0.026), vec3(0.10, 0.28, 0.65), day);
    vec3 horizon = mix(vec3(0.018, 0.025, 0.055), vec3(0.68, 0.78, 0.86), day);
    vec3 c = mix(horizon, zenith, pow(h, 0.45));
    float dusk = exp(-abs(s.y) * 9.0) * pow(saturate(dot(ray, safeNormalize(vec3(s.x, 0.12, s.z)))), 5.0);
    c += vec3(0.8, 0.20, 0.045) * dusk;
    if (ray.y < 0.0) c = mix(horizon * 0.5, c, exp(ray.y * 10.0));
    c = mix(c, mix(vec3(0.04, 0.055, 0.075), vec3(0.35, 0.40, 0.46), day), rainStrength * 0.82);
    if (disks) {
        float sd = dot(ray, s), md = dot(ray, -s);
        c += vec3(14.0, 10.0, 5.0) * smoothstep(0.99972, 0.99985, sd) * day * (1.0 - rainStrength);
        c += vec3(0.65, 0.80, 1.1) * smoothstep(0.9993, 0.99965, md) * (1.0 - day) * (1.0 - rainStrength);
        // Stereographic projection: star density stays uniform from zenith to horizon.
        float star = pow(hash12(floor(ray.xz / max(1.0 + ray.y, 0.05) * 1300.0)), 2000.0);
        c += vec3(star) * (1.0 - day) * smoothstep(0.0, 0.2, ray.y) * (1.0 - rainStrength);
    }
#if CLOUDS == 1
    if (ray.y > 0.015) {
        vec2 plane = (cameraPosition.xz + ray.xz * (180.0 - cameraPosition.y) / max(ray.y, 0.03)) * 0.0016;
        float n = fbm(plane + vec2(frameTimeCounter * 0.002, 0.0));
        float cloud = smoothstep(0.51 - rainStrength * 0.10, 0.74, n) * smoothstep(0.01, 0.12, ray.y);
        c = mix(c, mix(vec3(0.06, 0.08, 0.12), vec3(1.05, 1.03, 0.98), day), cloud * 0.88);
    }
#endif
#ifdef CGLAB_NETHER
    c = mix(vec3(0.055, 0.012, 0.007), vec3(0.18, 0.055, 0.025), h);
#endif
#ifdef CGLAB_END
    c = mix(vec3(0.025, 0.012, 0.055), vec3(0.035, 0.022, 0.085), h);
#endif
    return max(c, vec3(0));
}
#endif
