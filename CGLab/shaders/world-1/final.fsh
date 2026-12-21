#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
in vec2 texcoord;
vec3 tone(vec3 c){
    c=max(c*EXPOSURE,vec3(0));
    c=(c*(2.51*c+0.03))/(c*(2.43*c+0.59)+0.14);
    c=mix(vec3(luminance(c)),c,SATURATION);
    return linearToSrgb(clamp(c,0.0,1.0));
}
vec3 sampleDisplay(vec2 uv){
    vec3 hdr=texture(colortex3,uv).rgb;
#if DEBUG_VIEW == 0
    hdr+=texture(colortex7,uv).rgb*BLOOM_STRENGTH;
    return tone(hdr);
#else
    return linearToSrgb(clamp(hdr,0.0,1.0));
#endif
}
void main(){
    vec3 c=sampleDisplay(texcoord);
#if FXAA == 1 && DEBUG_VIEW == 0
    vec2 px=1.0/vec2(viewWidth,viewHeight);
    vec3 left=sampleDisplay(texcoord-vec2(px.x,0)),right=sampleDisplay(texcoord+vec2(px.x,0));
    vec3 up=sampleDisplay(texcoord+vec2(0,px.y)),down=sampleDisplay(texcoord-vec2(0,px.y));
    float lc=luminance(c),ll=luminance(left),lr=luminance(right),lu=luminance(up),ld=luminance(down);
    float low=min(lc,min(min(ll,lr),min(lu,ld))),high=max(lc,max(max(ll,lr),max(lu,ld)));
    if(high-low>max(0.04,high*0.13)){
        float horizontal=abs(ll+lr-2.0*lc),vertical=abs(lu+ld-2.0*lc);
        vec2 axis=horizontal>vertical?vec2(0,px.y):vec2(px.x,0);
        vec3 filtered=(sampleDisplay(texcoord+axis*0.5)+sampleDisplay(texcoord-axis*0.5))*0.5;
        // Optional conservative smoothing, disabled by default at native resolution.
        c=mix(c,filtered,0.28);
    }
#endif
    c+=(hash12(gl_FragCoord.xy)-0.5)/255.0;
    gl_FragColor=vec4(clamp(c,0.0,1.0),1);
}
