#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/buffers.glsl"
#include "/lib/math.glsl"
#include "/lib/brdf.glsl"
#include "/lib/shadows.glsl"
#include "/lib/sky.glsl"
#include "/lib/handlight.glsl"
#include "/lib/fill.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 3 */
void main() {
    vec4 al = texture(colortex0, texcoord);
    float d = texture(depthtex0, texcoord).r;
    vec3 p = viewPosition(texcoord, min(d, 0.999999));
    if (d >= 0.999999) {
        gl_FragData[0] = vec4(skyRadiance(safeNormalize(mat3(gbufferModelViewInverse)*p), true),1);
        return;
    }
    vec4 mat = texture(colortex1, texcoord), illum = texture(colortex2, texcoord);
    vec3 n = octDecode(mat.rg), world = relativeWorld(p);
    vec3 v = safeNormalize(mat3(gbufferModelViewInverse) * -p), l = lightDirection();
    float sky = illum.g, block = illum.r, ao = illum.a < 0.0 ? 1.0 : illum.a;
    float shadow = surfaceShadow(world, n);
    vec3 direct = evaluateBRDF(al.rgb,n,v,l,mat.z,mat.w) * sunlightColor() * shadow;
    vec3 hand = handheldLighting(p,n,al.rgb);
    vec3 color = direct + al.rgb * diffuseFill(sky, block, ao, n) + hand;
    color += al.rgb * illum.b * 3.5;
#if defined(CGLAB_NETHER) || defined(CGLAB_END)
    vec3 localLight = vec3(1.8,0.87,0.32) * pow(block, 2.4);
#endif
#ifdef CGLAB_NETHER
    color = al.rgb * (vec3(0.15,0.045,0.025)+localLight) + al.rgb*illum.b*3.5 + hand;
#endif
#ifdef CGLAB_END
    color = al.rgb * (vec3(0.12,0.08,0.22)+localLight) + al.rgb*illum.b*3.5 + hand;
#endif
    color *= 1.0 - saturate(blindness + darknessFactor * 0.75);
    color += al.rgb * nightVision * 0.35;
#if DEBUG_VIEW == 1
    color = al.rgb;
#elif DEBUG_VIEW == 2
    color = n * 0.5 + 0.5;
#elif DEBUG_VIEW == 3
    color = vec3(shadow);
#elif DEBUG_VIEW == 4
    color = vec3(sky,block,0);
#elif DEBUG_VIEW == 5
    color = vec3(mat.z);
#elif DEBUG_VIEW == 6
    color = al.rgb * illum.b * 3.5;
#endif
    gl_FragData[0] = vec4(clamp(color,vec3(0),vec3(64)),1);
}
