#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
#include "/lib/shadows.glsl"
#include "/lib/sky.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 4 */
void main(){
    vec3 p=viewPosition(texcoord,min(texture(depthtex0,texcoord).r,0.999999));
    vec3 ray=relativeWorld(p);
    float distanceLimit=min(length(ray),120.0);
    vec3 direction=safeNormalize(ray);
    float dt=distanceLimit/float(FOG_STEPS);
    float transmittance=1.0;
    vec3 scatter=vec3(0);
#if VOLUMETRIC_FOG == 1 && (DEBUG_VIEW == 0 || DEBUG_VIEW == 9)
    float jitter=hash12(gl_FragCoord.xy);
    float g=0.45,mu=dot(direction,lightDirection());
    float phase=(1.0-g*g)/(4.0*PI*pow(max(1.0+g*g-2.0*g*mu,0.01),1.5));
    for(int i=0;i<FOG_STEPS;++i){
        vec3 samplePosition=direction*(float(i)+jitter)*dt;
        float altitude=cameraPosition.y+samplePosition.y;
        float density=(0.002+0.005*exp(-max(altitude-62.0,0.0)*0.045))*FOG_DENSITY;
        density*=1.0+rainStrength*1.8;
        if(isEyeInWater==1) density=0.055;
        float extinction=exp(-density*dt);
        float visibility=rawShadow(samplePosition);
        vec3 source=skyRadiance(vec3(0,1,0),false)*0.35 + sunlightColor()*phase*visibility*3.0;
        if(isEyeInWater==1) source=vec3(0.02,0.16,0.20);
#ifdef CGLAB_NETHER
        source=vec3(0.23,0.065,0.025);
#endif
#ifdef CGLAB_END
        source=vec3(0.10,0.055,0.17);
#endif
        scatter+=transmittance*(1.0-extinction)*source;
        transmittance*=extinction;
    }
#endif
    gl_FragData[0]=vec4(scatter,transmittance);
}
