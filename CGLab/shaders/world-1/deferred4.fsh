#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
#include "/lib/brdf.glsl"
#include "/lib/raytrace.glsl"
#include "/lib/sky.glsl"
in vec2 texcoord;
vec3 upsampleIndirect(vec2 uv,vec3 p,vec3 n){
    vec2 resolution=vec2(textureSize(colortex5,0));
    vec2 anchor=(floor(uv*resolution-0.5)+0.5)/resolution;
    vec3 sum=vec3(0);float total=0.0;
    for(int y=0;y<=1;++y)for(int x=0;x<=1;++x){
        vec2 at=clamp(anchor+vec2(x,y)/resolution,vec2(0.001),vec2(0.999));
        vec4 meta=texture(colortex6,at);
        vec2 delta=abs((at-uv)*resolution);
        float w=max(1.0-delta.x,0.001)*max(1.0-delta.y,0.001);
        w*=exp(-abs(meta.z+p.z)/max(0.10,-p.z*0.01));
        w*=pow(max(dot(octDecode(meta.xy),n),0.0),32.0);
        sum+=texture(colortex5,at).rgb*w;total+=w;
    }
    return total>1e-5?sum/total:vec3(0);
}
/* RENDERTARGETS: 3,7 */
void main(){
    vec3 color=texture(colortex3,texcoord).rgb;
    float d=texture(depthtex0,texcoord).r;
    vec4 material=texture(colortex1,texcoord),base=texture(colortex0,texcoord);
    vec3 gi=vec3(0);
    if(d<0.999999 && (DEBUG_VIEW == 0 || DEBUG_VIEW == 7)){
        vec3 p=viewPosition(texcoord,d),n=octDecode(material.xy);
        gi=upsampleIndirect(texcoord,p,n);
        vec3 v=safeNormalize(mat3(gbufferModelViewInverse)*-p);
        vec3 f0;float metal;decodeReflectance(base.rgb,material.w,f0,metal);
        color+=base.rgb*(1.0-metal)*gi*GI_STRENGTH;
        vec3 reflected=reflect(-v,n);
        vec3 environment=skyRadiance(reflected,false)*pow(texture(colortex2,texcoord).g,2.0);
        vec3 reflection=environment;
#if SSR == 1
        if(material.z<0.55){
            vec2 hit;float distanceHit;
            vec3 nv=viewNormal(n);
            if(traceScreenRay(p+nv*0.08,viewNormal(reflected),36.0,SSR_STEPS,hash12(gl_FragCoord.xy),hit,distanceHit)){
                float edge=smoothstep(0.0,0.08,min(min(hit.x,hit.y),min(1.0-hit.x,1.0-hit.y)));
                reflection=mix(environment,texture(colortex3,hit).rgb,edge);
            }
        }
#endif
        vec3 F=fresnelSchlick(dot(n,v),f0);
        color+=reflection*F*pow(1.0-material.z,2.0);
    }
#if DEBUG_VIEW == 7
    color=gi;
#elif DEBUG_VIEW == 8
    color=vec3(texture(colortex6,texcoord).a/40.0);
#endif
    gl_FragData[0]=vec4(color,1);
    gl_FragData[1]=vec4(color,1);
}
