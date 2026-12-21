in vec2 vUV;
in vec2 vLight;
in vec4 vColor;
in vec3 vNormal;
in vec3 vTangent;
in float vHandedness;
in vec3 vWorld;
flat in float vMaterial;
#if defined(PASS_PARTICLE) && !defined(CGLAB_NETHER) && !defined(CGLAB_END)
#include "/lib/water_particles.glsl"
#endif
void main() {
    vec4 sprite = texture(gtexture, vUV);
    vec4 c = sprite * vec4(vColor.rgb, 1.0);
#ifdef PASS_BASIC
    c = vColor;
#endif
    if (c.a < max(alphaTestRef, 0.10)) discard;
#if defined(PASS_PARTICLE) && !defined(CGLAB_NETHER) && !defined(CGLAB_END)
    if (isEyeInWater == 1 && writeWaterParticle(sprite)) return;
#endif
#ifdef PASS_ENTITY
    c.rgb = mix(c.rgb, entityColor.rgb, entityColor.a);
#endif
    vec3 base = srgbToLinear(clamp(c.rgb, 0.0, 1.0));
    vec3 n = safeNormalize(vNormal);
    if (!gl_FrontFacing) n = -n;
    float rough = 0.78, reflectance = 0.04, emission = 0.0, ao = clamp(vColor.a, 0.25, 1.0);
    if (abs(vMaterial - 10006.0) < 0.5) { rough = 0.25; reflectance = 255.0 / 255.0; }
    if (abs(vMaterial - 10007.0) < 0.5) { rough = 0.10; reflectance = 0.04; }
    if (abs(vMaterial - 10004.0) < 0.5) emission = 1.0;
    if (abs(vMaterial - 10005.0) < 0.5) emission = 1.8;
#ifdef PASS_EMISSIVE
    emission = max(emission, 1.0);
#endif
#if PBR_MODE == 1
    vec4 nm = texture(normals, vUV), sm = texture(specular, vUV);
    vec2 xy = nm.rg * 2.0 - 1.0;
    vec3 tangentNormal = vec3(xy.x, -xy.y, sqrt(max(1.0 - dot(xy, xy), 0.0)));
    vec3 tangent = safeNormalize(vTangent - n * dot(n, vTangent));
    if (dot(tangent, tangent) > 0.5) {
        vec3 bitangent = cross(n, tangent) * (vHandedness < 0.0 ? -1.0 : 1.0);
        n = safeNormalize(mat3(tangent, bitangent, n) * tangentNormal);
    }
    ao = nm.b;
    rough = max(1.0 - sm.r, 0.045);
    reflectance = sm.g;
    float e = floor(sm.a * 255.0 + 0.5);
    if (e < 254.5) emission = max(emission, e / 254.0);
#endif
    float sky = saturate((vLight.y - 0.03125) / 0.9375);
    float wet = wetness * smoothstep(0.65, 1.0, sky) * smoothstep(0.4, 0.9, n.y);
    rough = mix(rough, min(rough, 0.13), wet * 0.75);
    base *= 1.0 - wet * 0.12;
    float category = abs(vMaterial - 10003.0) < 0.5 ? 0.5 : 0.0;
#ifdef PASS_HAND
    // First-person models use a compressed depth range, unlike world geometry.
    category = 2.0;
#elif defined(PASS_ENTITY)
    category = 1.0;
#endif
    // OptiFine injects an alpha test on color attachment zero. Keep opaque alpha one.
    gl_FragData[0] = vec4(base, 1.0);
    gl_FragData[1] = vec4(octEncode(n), rough, reflectance);
    gl_FragData[2] = vec4(saturate((vLight.x - 0.03125) / 0.9375), sky, emission, category > 0.25 ? -category : ao);
}
