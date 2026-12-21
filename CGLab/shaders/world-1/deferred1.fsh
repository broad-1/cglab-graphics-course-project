#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
#include "/lib/raytrace.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 4 */
void main() {
    float depth = texture(depthtex0, texcoord).r;
    vec3 estimate = vec3(0);
    float occlusion = 0.0;
#if SSGI == 1
    if (depth < 0.999999) {
        vec3 p = viewPosition(texcoord,depth);
        vec3 n = viewNormal(octDecode(texture(colortex1,texcoord).rg));
        mat3 basis = tangentBasis(n);
        vec2 scramble = vec2(hash12(gl_FragCoord.xy), hash12(gl_FragCoord.yx + 37.0));
        vec2 sequence = fract(scramble + float(frameCounter % 1024) * vec2(0.75487767, 0.56984029));
        for(int i=0;i<GI_RAYS;++i) {
            vec2 u = vec2((float(i) + sequence.x) / float(GI_RAYS), fract(sequence.y + float(i)*0.618034));
            vec3 direction = basis * cosineHemisphere(u);
            vec2 hit; float lengthHit;
            if(traceScreenRay(p+n*0.085,direction,12.0,GI_STEPS,sequence.y,hit,lengthHit)) {
                vec3 hn=viewNormal(octDecode(texture(colortex1,hit).rg));
                float facing=smoothstep(-0.1,0.35,dot(hn,-direction));
                vec3 incoming=texture(colortex3,hit).rgb;
                // Block lighting already represents direct lamp emission. Only
                // gather the reflected part, avoiding bright, sparse lamp hits.
                float emission = texture(colortex2,hit).b;
                vec3 reflected = max(incoming - texture(colortex0,hit).rgb * emission * 3.5, vec3(0));
                reflected *= min(1.0, 1.35 / max(luminance(reflected), 0.001));
                estimate += reflected * facing;
                occlusion += facing * exp(-lengthHit*0.7);
            }
        }
        estimate /= float(GI_RAYS);
        occlusion /= float(GI_RAYS);
    }
#endif
    gl_FragData[0]=vec4(estimate,occlusion);
}
