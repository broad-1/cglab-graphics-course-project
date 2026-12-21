#ifndef CGLAB_HANDLIGHT
#define CGLAB_HANDLIGHT
// Camera-relative light positions follow both hands. No OptiFine Dynamic Lights required.
float handVisibility(vec3 surface, vec3 lightPosition) {
    float visibility=1.0;
    // Depth-only visibility is approximate and has no off-screen information.
    for(int i=1;i<=5;++i){
        float t=float(i)/6.0;
        vec3 q=mix(lightPosition,surface,t);
        vec4 h=gbufferProjection*vec4(q,1);
        if(h.w<=0.0)continue;
        vec2 uv=h.xy/h.w*0.5+0.5;
        if(!insideScreen(uv))continue;
        // Match the depth and material mask at the same pixel. Projecting
        // the first-person hand as a world blocker creates a second silhouette.
        ivec2 pixel=ivec2(uv*vec2(textureSize(depthtex0,0)));
        float z=texelFetch(depthtex0,pixel,0).r;
        if(z>=0.999999)continue;
        float sceneZ=viewPosition(uv,z).z;
        if(sceneZ>q.z+0.18 && sceneZ<q.z+2.0
           && texelFetch(colortex2,pixel,0).a > -1.5) visibility*=0.35;
    }
    return visibility;
}
vec3 handheldLighting(vec3 viewPos, vec3 worldNormal, vec3 base){
#if HAND_LIGHT == 1
    vec3 normal=viewNormal(worldNormal);
    vec3 total=vec3(0);
    for(int hand=0;hand<2;++hand){
        float level=float(hand==0?heldBlockLightValue:heldBlockLightValue2);
        if(level<0.5)continue;
        vec3 lp=vec3(hand==0?0.32:-0.32,-0.28,-0.22);
        vec3 delta=lp-viewPos;
        float dist=length(delta),range=HAND_LIGHT_RANGE*level/14.0;
        if(dist>=range)continue;
        float cutoff=pow(saturate(1.0-pow(dist/max(range,0.1),4.0)),2.0);
        float intensity=(level/14.0)*HAND_LIGHT_STRENGTH*cutoff/(1.0+dist*dist*0.20);
        float nl=max(dot(normal,safeNormalize(delta)),0.12);
        total+=base*vec3(2.6,1.35,0.56)*intensity*nl*handVisibility(viewPos,lp);
    }
    return total;
#else
    return vec3(0);
#endif
}
#endif
