in vec2 vUV;
in vec2 vLight;
in vec4 vColor;
in vec3 vNormal;
in vec3 vTangent;
in float vHandedness;
in vec3 vWorld;
flat in float vMaterial;
void main(){
    vec4 texel=texture(gtexture,vUV)*vColor;
    if(texel.a<0.015) discard;
    vec2 uv=gl_FragCoord.xy/vec2(viewWidth,viewHeight);
    vec3 world=vWorld,n=safeNormalize(vNormal);
    vec3 p=(gbufferModelView*vec4(world,1)).xyz;
    vec3 v=safeNormalize(-world);
    bool water=abs(vMaterial-10001.0)<0.5;
    vec3 background=texture(colortex7,uv).rgb;
    float skylight=saturate((vLight.y-0.03125)/0.9375);
    vec3 color;
    float opacity=texel.a;
    if(water){
#if WATER_WAVES == 1
        vec2 w=(world+cameraPosition).xz;
        float t=frameTimeCounter;
        vec2 slope=vec2(0.055*cos(dot(w,vec2(1.2,0.7))+t*1.4),
                        0.04*cos(dot(w,vec2(-0.6,1.6))-t*1.1));
        slope+=vec2(0.02*sin(w.y*3.4+t*2.0),0.02*cos(w.x*3.1-t*1.8));
        n=safeNormalize(n+vec3(slope.x,0,slope.y));
#endif
        vec3 nv=viewNormal(n);
        vec2 refractedUV=clamp(uv+nv.xy*0.012,vec2(0.002),vec2(0.998));
        float bd=texture(depthtex1,refractedUV).r;
        vec3 behind=viewPosition(refractedUV,min(bd,0.999999));
        if(behind.z>p.z){refractedUV=uv;bd=texture(depthtex1,uv).r;behind=viewPosition(uv,min(bd,0.999999));}
        float thickness=clamp(length(behind-p),0.0,24.0);
        vec3 transmittance=exp(-vec3(0.23,0.075,0.035)*thickness);
        vec3 underwater=texture(colortex7,refractedUV).rgb*transmittance;
        underwater+=vec3(0.015,0.14,0.18)*(1.0-transmittance)*(0.15+0.85*skylight);
        vec3 reflected=reflect(-v,n);
        vec3 reflection=skyRadiance(reflected,false);
#if SSR == 1
        vec2 hit;float hitDistance;
        if(traceScreenRay(p+nv*0.08,viewNormal(reflected),48.0,SSR_STEPS,hash12(gl_FragCoord.xy),hit,hitDistance)){
            float edge=smoothstep(0.0,0.1,min(min(hit.x,hit.y),min(1.0-hit.x,1.0-hit.y)));
            reflection=mix(reflection,texture(colortex7,hit).rgb,edge);
        }
#endif
        float fresnel=0.02+0.98*pow(1.0-saturate(dot(n,v)),5.0);
        color=mix(underwater,reflection,fresnel);
        color+=evaluateBRDF(vec3(0),n,v,lightDirection(),0.10,0.02)*sunlightColor()*surfaceShadow(world,n);
        opacity=1.0;
    }else{
        vec3 base=srgbToLinear(texel.rgb);
        float block=saturate((vLight.x-0.03125)/0.9375);
        color=base*(vec3(0.14,0.20,0.29)*skylight+vec3(1.8,0.9,0.4)*pow(block,2.4)+0.04);
        color+=evaluateBRDF(base,n,v,lightDirection(),0.35,0.04)*sunlightColor()*surfaceShadow(world,n);
#ifdef PASS_GLOW
        color+=base*2.0;
#endif
#ifdef PASS_WEATHER
        color=mix(vec3(0.20,0.27,0.36),vec3(0.55,0.65,0.75),dayAmount());
#endif
    }
#if DEBUG_VIEW > 0
    color=texture(colortex7,uv).rgb;
#endif
    gl_FragData[0]=vec4(clamp(color,vec3(0),vec3(64)),opacity);
}
