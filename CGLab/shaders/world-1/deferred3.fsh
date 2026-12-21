#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 5,6 */
void main(){
    float d=texture(depthtex0,texcoord).r;
    vec3 p=viewPosition(texcoord,min(d,0.999999));
    vec3 n=octDecode(texture(colortex1,texcoord).rg);
    vec4 current=texture(colortex4,texcoord);
    float age=1.0,valid=0.0;
#if TEMPORAL_GI == 1
    vec3 world=relativeWorld(p)+cameraPosition-previousCameraPosition;
    vec4 previous=gbufferPreviousProjection*gbufferPreviousModelView*vec4(world,1);
    vec2 uv=previous.xy/max(previous.w,1e-5)*0.5+0.5;
    if(frameCounter>2 && d<0.999999 && previous.w>0.0 && insideScreen(uv)
       && length(cameraPosition-previousCameraPosition)<4.0 && frameTime<0.3) {
        vec4 meta=texture(colortex6,uv),history=texture(colortex5,uv);
        vec3 pn=octDecode(meta.xy);
        float expected=-(gbufferPreviousModelView*vec4(world,1)).z;
        float category=max(-texture(colortex2,texcoord).a,0.0);
        bool stable=abs(meta.z-expected)<max(0.12,expected*0.015) && dot(pn,n)>0.93;
        if(stable && meta.a>0.0 && category<0.75) {
            vec3 low=current.rgb,high=current.rgb;
            vec2 pixel=2.0/vec2(viewWidth,viewHeight);
            for(int y=-1;y<=1;++y) for(int x=-1;x<=1;++x){
                vec3 v=texture(colortex4,texcoord+vec2(x,y)*pixel).rgb;
                low=min(low,v);high=max(high,v);
            }
            vec3 padding=vec3(0.10)+(high-low)*0.30;
            history.rgb=clamp(history.rgb,low-padding,high+padding);
            age=min(meta.a+1.0,40.0);
            float weight=min(1.0-1.0/age,0.975);
            if(category>0.25) weight=min(weight,0.45);
            current=mix(current,history,weight);
            valid=1.0;
        }
    }
#endif
    gl_FragData[0]=vec4(clamp(current.rgb,vec3(0),vec3(8)),current.a);
    gl_FragData[1]=vec4(octEncode(n),-p.z,d<0.999999?age:0.0);
}
