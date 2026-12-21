#ifndef CGLAB_FILL
#define CGLAB_FILL
// OptiFine supplies two propagated light levels, not individual lamp positions.
// A soft shoulder preserves mid-level light on walls away from the source.
vec3 diffuseFill(float sky, float block, float ao, vec3 normal) {
    float daylight = dayAmount();
    float upward = max(normal.y, 0.0);
    vec3 skyTint = mix(vec3(0.025, 0.038, 0.075), vec3(0.20, 0.28, 0.40), daylight);
    float skyAccess = 0.07 + 0.93 * sky * sky;
    vec3 ambient = skyTint * skyAccess * (0.65 + 0.35 * upward);
    float lampPower = pow(block, 2.4);
    vec3 lamp = vec3(1.8, 0.87, 0.32) * lampPower;

    // Favor broad, near-neutral reflected daylight along open walls. Both
    // sources vanish in a sealed, unlit room. Full skylight retains contrast.
    float opening = smoothstep(0.0, 0.48, sky) * (1.0 - 0.65 * sky);
    vec3 skyBounce = vec3(0.29, 0.32, 0.36) * opening * daylight;
    float lampSpread = max(pow(block, 1.25) - lampPower, 0.0);
    vec3 lampBounce = vec3(0.90, 0.74, 0.53) * lampSpread;
    float occlusion = mix(1.0, ao, 0.65);
    vec3 skyLight = ambient * ao + BOUNCE_FILL * skyBounce * occlusion;
    return skyLight * (1.0 - rainStrength * 0.35) + lamp + BOUNCE_FILL * lampBounce * occlusion;
}
#endif
